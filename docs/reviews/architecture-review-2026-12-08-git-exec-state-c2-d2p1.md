Commit: 09aa2e88

# Architecture Review — feat/git-exec-state-c2, dispatch 2 loop pass 1

**Scope:** `git diff 88bd68ab..HEAD` (438d1444, 09aa2e88; review artifacts excluded), mainly `devcontainer-config/cc-exit-scan.sh` (tag mode), `scripts/lib/git-exec-state.sh` (`ges_global`, `GES_PERL`, `GES_SEEN_AWK`, `ges_baseline`) and their tests. Branch history before 88bd68ab is context only.
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-d2p1.md` (0 Incorrect; claim 1, the scan header's shared-locals list, is Stale). Trust boundaries come from `docs/reviews/security-review-2026-12-07-git-exec-state-c2-final2.md` (Commit: 88bd68ab, the review base). Its B3 describes the old `GES_PERL` drop rules that this diff replaces, so B3's transition point is out of date. B1, B2 and B5 still hold.

Scope check: in scope. Public API: `git_exec_snapshot` gains a third argument. Data model: tag mode adds a record format, with a context field on every record and a position on C records. Cross-module coupling: `ges_global` and `GES_SEEN_AWK` depend on other modules' internals.

## Dependency Map

- `scripts/dev-cycle.sh` → `scripts/lib/dev-cycle-read.sh` (`check_answer`, `ANSWER_AWK`/`OPTION_AWK`, `FENCE_AWK`, `main_entry`, `MAIN_SHA`) and → `scripts/lib/git-exec-state.sh`.
- `scripts/lib/git-exec-state.sh` → `devcontainer-config/cc-exit-scan.sh` (the image copy, sourced). The lib uses it in three ways:
  1. **The public entry points:** `git_exec_snapshot` (now with the `tags` argument), `scan_diff`, `scan_vis`.
  2. **The scan's private helpers:** `_snap_config` and `_snap_opt`, called from `ges_global` under about 35 re-declared private locals. The diff adds `_snap_tagon`, `_snap_tag`, `_snap_utags` and `_snap_ntags`.
  3. **The tag-mode record format:** `GES_PERL` parses it and dies on any other shape.
- `scripts/lib/git-exec-state.sh` → `scripts/lib/dev-cycle-read.sh`. `GES_SEEN_AWK` is built when the lib is sourced, by text substitution on `ANSWER_AWK`.
- `devcontainer-config/cc-isolated.sh` (the host launcher) → `cc-exit-scan.sh`, calling with two arguments (tag mode off).

Direction: the volatile digest lib depends on the stable host tool, which is the right way round for code. One edge points the other way, and only in documentation: the host tool's header now names its downstream consumer and asks maintainers to mirror renames there. No circular code dependency.

## Findings

#### 1. `ges_global`'s content coupling to the scan's private locals grows, although the cost that justified it no longer applies

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:22-33`, `devcontainer-config/cc-exit-scan.sh:163-170, 187-188`
**Move:** 7 (coupling surface), 3 (module boundary)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
local _snap_tagon=1 _snap_tag=-
local -A _snap_seen=() _snap_rnames=() _snap_rwseen=() _snap_rhc=() _snap_lgc=()
local -a _snap_names=() ... _snap_lgv=() _snap_utags=() _snap_ntags=()
```
(git-exec-state.sh:24-26, the middle of the array list elided) and, in the scan's header:
```
# That lib's ges_global also calls _snap_config and _snap_opt itself, declaring
# the locals they read: a renamed local or record field needs the same change there.
```

**The problem.** `ges_global` reaches into the scan's private implementation: its dynamically scoped locals and its `_snap_*` helpers. This is content coupling, and every new piece of scan state now needs a matching edit in a second file under `scripts/`. Dispatch 2 shows the cost: four new names had to be copied into `ges_global`.

**The safety net has a gap.** A missed scalar kills the run under `set -u`, and `ges_run` reports that as NOT checked. A missed append-only array does not die, as the research doc concedes ("a renamed append-only array does not"). The header's shared-locals list (`cc-exit-scan.sh:163-170`) is where a maintainer would look for the names to mirror, and it is already stale: it omits `_snap_tagon`, `_snap_tag`, `_snap_utags`, `_snap_ntags` and `_snap_hit_g` (fact-check claim 1, Stale).

**Why the old reason no longer holds.** Dispatch 1 chose this coupling so the host tool would not change ("Left out of this branch to keep host tools untouched", the old research-doc text at line 383). Dispatch 2 edits the host tool anyway and pays for the `Host-tool-tested:` step. A small public entry point would now cost only marginally more, and the private-names contract between the scan and the lib could then be removed. That entry point would be something like `git_exec_snapshot_files <ws> <config>... -- <attributes>...`, or a fourth argument to `git_exec_snapshot` listing extra global files, so the scan declares its own locals.

**Security implication:** this moves the B2 transition point (`[container ~/.gitconfig, XDG ...] → [ges_global via _snap_config]`, from `docs/reviews/security-review-2026-12-07-git-exec-state-c2-final2.md`, Commit: 88bd68ab) into the scan's public surface. The boundary's source and destination stay the same, but the security reviewer should confirm the new entry point fails closed the same way.

**Recommendation:** Add a public scan function for "snapshot these extra config and attribute files in tag mode" that declares its own locals, and make `ges_global` call it. If that is deferred, at least update the shared-locals list at `cc-exit-scan.sh:163-170` so the mirror contract is accurate, and list it as a residual.

#### 2. `GES_SEEN_AWK` extends the shared answer rule by rewriting `ANSWER_AWK`'s source text

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:127-130, 144-148`; `scripts/lib/dev-cycle-read.sh:1164-1169`
**Move:** 7 (coupling surface), 8 (extension points)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
GES_SEEN_AWK='function option(span,   s) { s = span; sub(/^[ \t*]+/, "", s); if (tolower(substr(s, 1, 4)) == "seen") s = "keep" substr(s, 5); return option0(s) }
'"${ANSWER_AWK/function option(/function option0(}"
```
and the shared lib's own description of its consumers, which does not mention this one:
```
# OPTION_AWK is the option rule alone (the leading-token reading above), which
# ANSWER_AWK starts with and ANSWERS_FILE_AWK (an owner's answers file) shares:
# one rule for what an answer's text means (S3).
```

**What works.** Reusing the option rule satisfies S3: there is one word test, and `seenx` is rejected for the same reason `keepx` is (fact-check claim 25, Verified).

**What is fragile.** The reuse works by patching the other module's source text. Three things it now depends on are not part of any contract:
1. The literal spelling `function option(` in `dev-cycle-read.sh`.
2. That spelling appearing exactly once.
3. `ANSWER_AWK` being set before this lib is sourced. The substitution runs at source time; fact-check claim 21 hit `ANSWER_AWK: unbound variable` when the order was wrong.

**What a change upstream would do.** Someone who reformats `OPTION_AWK` (for example `function option (span`) gets no warning from `dev-cycle-read.sh`, whose comment lists only `ANSWER_AWK` and `ANSWERS_FILE_AWK` as consumers. The substitution would silently not apply. awk would then see `option` defined twice and stop with a parse error, and `ges_baseline` would refuse with a misleading reason: "`... could not be read from the default branch`". That fails closed (H2), and bats test 6 would catch it, so the harm is limited to a confusing diagnosis.

**A related structural point.** The accept decision is now made by two readers. `check_answer` reconciles the entry with the owner's answers files (its rows 16-21), and its verdict is then discarded in favour of `GES_SEEN_AWK`, which reads only the entry. I checked the conflicting case: `check_answer` refuses an entry answered `seen` when an answers file says `[2]` (probe output: `skip Q-001: its entry in docs/working/questions.md reads unrecognized but docs/human-author/answers-owner:1 reads drop`). So no answer can override the owner today. The cost is that an owner answering `Q-NNN: seen` in an answers file, on an entry marked ANSWERED with no answer line, gets `declined:` (probe: `check_answer` printed `unrecognized Q-001`; `GES_SEEN_AWK` finds no answer line). The answers-file channel can never accept a baseline, and nothing names that limit.

**Recommendation:**
- Make the extension point explicit in the shared lib: for example an `alias` awk variable that `OPTION_AWK` consults (`awk -v alias=seen:keep`), so `ges_baseline` gets `check_answer`'s own reconciled verdict with `seen` counted as keep.
- At minimum, name `GES_SEEN_AWK` as a consumer in `OPTION_AWK`'s comment.
- Have `ges_load` (or source time) check `[[ "$GES_SEEN_AWK" == *"function option0("* ]]` and refuse with a clear reason.
- Record the answers-file limit as a residual.

#### 3. The worktree context is ambient state carried by dynamic scope and three parallel queue arrays

**Severity:** Minor
**Location:** `devcontainer-config/cc-exit-scan.sh:442, 480, 489-496, 535, 827, 876-884, 1028-1029, 1046`
**Move:** 8 (extension points), 7
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
_snap_urls+=("$1"); _snap_ubases+=("$2"); _snap_utags+=("$_snap_tag")
```
```
_snap_hit_t+=("${_snap_rbases[ri]}${u:${#p}}"); _snap_hit_b+=("${_snap_ubases[ui]}"); _snap_hit_g+=("${_snap_utags[ui]}")
```
```
      _snap_tag=-; _snap_q="${g%/*}"
      if [ -n "$_snap_tagon" ] && [ -n "$g" ] && [ "${_snap_q##*/}" = worktrees ]; then _snap_tag="$(printf '%q' "$g")"; fi
```

**How the context travels.** `_snap_add` stamps whatever `_snap_tag` holds at the moment a record is appended. The context is set in four places: two `local` shadows, the embedded-repo loop and the names queue. Each deferred queue must carry a parallel `*tags` array so the context can be restored when the queue drains. The fact-check (claim 5) confirmed the current walk sets it correctly.

**The drift risk.** The rule is implicit. Any new queue, or any new walk entry point added later, must remember to capture and restore `_snap_tag`. If it forgets, its records take the last context set, and nothing fails. The embedded loop also leaves `_snap_tag` at the last `.git`'s context when it ends. Today no record is written before the names queue resets it, but that is an ordering property nobody states.

**Why it can matter.** `GES_PERL` drops a whole standard worktree context, so a main-context record mislabelled as a worktree's, whose path falls under that worktree's dirs, would be hidden rather than over-reported.

**Recommendation:** In the header, state the invariant: every queue pushes a tag beside its entry, and every drain restores it. Reset `_snap_tag=-` after the embedded loop. Consider a test that adds a record after each queue drain and checks its tag.

#### 4. The rule for "is this worktree in git's standard layout" now exists twice, in two languages

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:51-57` (`GES_PERL`) vs `devcontainer-config/cc-exit-scan.sh:1182-` (`scan_std_worktrees`)
**Move:** 2 (responsibility), 7
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by) { my ($c, $h, $odd, @d) = (0, 0, 0);
```
(the head of `GES_PERL`'s layout test, lines 51-57, truncated here: the remainder checks `commondir` against `../..`, a missing `hooks` dir, no other record and at most one `.git`), against the scan's bash rule:
```
    [[ "$n" =~ ^[A-Za-z0-9._-]+$ ]] && [ "$n" != . ] && [ "$n" != .. ] || return 1
    p="$common/worktrees/$n"
```

**The duplication.** The research doc rejected design option B because "the scan would own the 'standard layout' rule a second time beside `scan_std_worktrees`". Under option A the second copy still exists. It moved into `GES_PERL` instead of the scan. The two rules already differ:
- `scan_std_worktrees` requires the private dir to be `$common/worktrees/<plain name>`.
- `GES_PERL` accepts any plain absolute context path that the scan tagged. The scan tags any `.git` whose target's parent directory is named `worktrees`.

**Why this is acceptable for now.** This duplication predates the diff (dispatch 1's `%cand` rule), and the new rule is much smaller and better contained. The two rules sit at different inputs: a diff checked against the disk, and a per-snapshot record set.

**What it costs later.** A change to what counts as a loop worktree has to be made in both places, and no test pins that they agree.

**Recommendation:** Name the twin rule in both places' comments. Optionally, have the scan emit the layout verdict per context in tag mode (it already knows the context and its records), so both consumers share one predicate. This is a follow-up, not a fix for this pass.

#### 5. A host tool's header now names a downstream consumer and its private reach

**Severity:** Informational
**Location:** `devcontainer-config/cc-exit-scan.sh:178-188`
**Move:** 1 (dependency direction)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
# Tag mode (git_exec_snapshot's third argument; the dev-cycle digest's section 7c,
# scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it):
```

**Assessment.** As documentation this is the right call: it closes dispatch 1's rubric item A5 (the header half), and a maintainer of the stable host tool needs to know a consumer exists. But it is the visible symptom of finding 1. The lower-level module carries knowledge of its consumer's internals ("a renamed local or record field needs the same change there"). If finding 1 is fixed with a public entry point, this paragraph shrinks to "tag mode's one user is the digest".

**Recommendation:** No action beyond finding 1.

## What Looks Good

- **Tag mode is a clean seam, and it satisfies S3 (one code path).**
  - Every append goes through `_snap_add` and every dedupe through `_snap_once`. Tag mode changes only the trailing field, the C position and the seen-set key.
  - With the flag off, `_snap_tag` is always `-`. Launcher output is byte-identical to the base (fact-check claim 6: `cmp` identical, 217 launcher tests pass).
  - The bats test "tag mode only adds fields" pins the relationship between the two modes.
  - The argument is a data-enrichment flag, not control coupling that forks the logic. The only behavioural difference is that tag mode re-walks a resource a worktree context reached first, which the scan's header documents.
- **The redesign moves knowledge to where it is produced.** Dispatch 1's convergence diagnosis was that the wrapper re-derived from path shapes what the scan knew while walking. Tag mode fixes that structurally. `GES_PERL` lost `@hp`, `@rel`, `@rr` and the dotgit-hash candidate matching, which was the source of every dispatch-1 edge finding.
- **The record contract is strict and fails closed.** `GES_PERL` checks arity per record type (`F`=5, `C`=5 with a numeric position, `W`=4) and dies on anything else. A future change to the record format surfaces as NOT checked, never as silently misparsed data (H2).
- **The entry-order record (A13)** is derived in the consumer from the scan's position field. The host report keeps its format, and order sensitivity stays a digest concern.
- **The two `local _snap_tag="$_snap_tag"` shadows** (in `_snap_nested` and `_snap_walk_hits`) keep the context change scoped to the call, so it cannot leak to the caller's later records.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `ges_global`'s content coupling to the scan's private locals grows; a public entry point is now cheap | Coupling | `scripts/lib/git-exec-state.sh:22-33`, `cc-exit-scan.sh:163-170` | High |
| 2 | `GES_SEEN_AWK` patches `ANSWER_AWK`'s text; a second reader replaces `check_answer`'s verdict; the answers-file route cannot accept | Coupling | `scripts/lib/git-exec-state.sh:127-148` | High |
| 3 | The worktree context is ambient state; every queue must carry a parallel tag array | Minor | `cc-exit-scan.sh:442-1046` | Medium |
| 4 | The standard-layout rule exists twice (`GES_PERL` and `scan_std_worktrees`) and already differs | Minor | `git-exec-state.sh:51-57`, `cc-exit-scan.sh:1182-` | Medium |
| 5 | The host tool's header names a downstream consumer's private reach | Informational | `cc-exit-scan.sh:178-188` | High |

Rubric mapping: 1 and 2 are 🟡 Must Address; 3, 4 and 5 are 🟢 Consider. Nothing is 🔴.

## Overall Assessment

The redesign improves the structure. Tag mode puts the "which walk reached this" fact where it is known, shrinks `GES_PERL` to a strict, fail-closed consumer of a typed record format, and leaves the launcher's path byte-identical. That is a sound, single-path seam.

The most important remaining concern is that the lib still reaches into the scan's private state (`ges_global`, finding 1), and this diff widens that reach. The reason for accepting it was "don't touch the host tool", and dispatch 2 has now touched the host tool. A second, smaller instance of the same pattern is `GES_SEEN_AWK`'s text patch of `ANSWER_AWK` (finding 2).

All of the issues can be fixed in place, and none of them hides a plant today: every coupling failure mode fails closed or is test-pinned.

## Goal-Alignment Note

The goal is to review the branch in a review-fix loop before merge. This pass found no Structural issues, and none of the findings blocks merge on correctness.

The two Coupling findings are about the cost of future changes, not current behaviour. Both can be fixed cheaply in place: a public entry point in the scan for the global files, and a named, guarded extension point for `seen`. Each could also be deferred as a documented residual, with the header's shared-locals list corrected either way (fact-check claim 1, Stale).

One cross-module item needs an owner-facing decision: an answer written in an answers file can never accept a baseline. If the owner expects their answers-file channel (Q-345) to work for 7c entries, that is a behaviour gap. Otherwise it is a residual to state.
