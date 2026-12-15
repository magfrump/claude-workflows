Commit: 09aa2e88

# Security Review — feat/git-exec-state-c2, dispatch 2 loop pass 1

**Scope:** `git diff 88bd68ab..HEAD` (438d1444, 09aa2e88), saved at `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/p1.diff`; review artifacts excluded
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-d2p1.md` (0 Incorrect; Stale/Mostly-accurate 1, 10, 11, 13, 16, 19, 22, 30b, 30e)
**Threat model:** `docs/constraints.md` on main, H1, H2 and S1 as quoted in the shared review context

## Trust Boundary Map

```
B1: session-writable git state in the checkout (configs, hooks, worktree private dirs, .git files, remotes)  → git_exec_snapshot in tag mode (records + context tag + C position)  → GES_PERL tag drop / dedupe  → digest section 7c and the baseline file
B2: config values and URL-shaped keys/paths (userinfo, insteadOf keys, made-local URL paths)  → GES_PERL hashing (h16, nm, @-segment rule, missing-remote rule, entry-order hash)  → digest output and the committed hash line / baseline
B3: owner answer text on main (questions.md / archive entry line, docs/human-author/answers-* files)  → check_answer (validity, answers-file conflicts) + GES_SEEN_AWK (seen/[1]/keep)  → ges_baseline writes the baseline (the accept decision)
B4 (changed): host launcher cc-isolated.sh (host trust)  → git_exec_snapshot with no third argument (tag mode off)  → the launcher's exit scan records
```

| Source | Mutability | Trust classification (per sink) |
|---|---|---|
| S1: git state in the checkout and its worktrees' private dirs | runtime-mutable (any session, same uid) | UNTRUSTED toward the drop decision and display (it is exactly what is being detected); never executed by the reader (H1) |
| S2: config values / URL text (may hold secrets) | runtime-mutable | UNTRUSTED and SECRET toward output/baseline sinks: must be hashed |
| S3: answer lines in questions files and answers files on main | runtime-mutable (owner-written; agents record inline copies) | trusted as the owner's authority only where they agree; an inline copy is agent-written and may be a stale or wrong transcription |
| S4: scan-computed context tags (`%q` of a resolved private git dir) | derived from S1 path names | trusted toward the drop only when plain bytes (the regex at `GES_PERL` line 51); a session controls the names |
| S5: GES_DATA, GES_PERL, ANSWER_AWK, OPTION_AWK | code-constant | trusted |

What enters from outside is S1 (the state being audited), S2 (secrets inside it) and S3 (the owner's answer). The diff moves the "which worktree did this come from" decision from path-shape re-derivation in the wrapper (dispatch 1) into the scan (B1), adds an entry-order record (B2) and tightens the accept rule (B3). B4 is the host-side boundary: tag mode must be inert when off.

## Findings

#### 1. The seen-only accept rule reads only the entry's inline line; a prose objection in an answers file does not stop acceptance

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:135-148` (`ges_baseline`), with `scripts/lib/dev-cycle-read.sh:1469` (`check_answer`'s answers-file conflict test)
**Boundary:** B3
**Move:** 5 (invert the access control model), 11 (bypass enumeration)
**Confidence:** High for the mechanism (executed); Medium that it happens in practice (it needs the entry's recorded line and an answers-file line to disagree)
**Legibility-target:** the owner (whose Q-434 [2] rule this is) and the fixer of `ges_baseline`

**Evidence (verbatim):**

```
  [[ "$w" == keep ]] || { echo "declined: $1's answer does not start seen, [1] or keep, so the state is not accepted; revert or explain the change"; return; }
```
`w` comes from `GES_SEEN_AWK`, run only over `docs/working/questions.md` / `questions-archive.md`. The answers-file comparison is in `check_answer`:
```
  if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"; return; fi
```
`OPTION_AWK` reads both `seen` and any prose as `unrecognized`, so the two cannot conflict. Probe (`sec/probe2.sh`): the entry `- **Answer:** seen`, ANSWERED, current hash, and `docs/human-author/answers-owner` on main holding `Q-001: no, find out who added this first`:
```
answers file: Q-001: no, find out who added this first
baseline written: 9d934fd1c46e7528e1b15dd84ef82e14ae1da7a2d8148b99b3837cdb4c30b1ad
```
The same probe with `Q-001: [2]` in the answers file refuses (`... reads unrecognized but docs/human-author/answers-owner:1 reads drop`).

Q-434 [2] says only an answer starting `seen`, `[1]` or `keep` accepts, and anything else declines. The rule is applied to the inline copy only. An answers file is the owner's own channel (Q-345 [1]), and the inline line is usually an agent's transcription. Two cases slip through. In one, an agent records `seen` inline (a stale or wrong copy, an honest slip) while the owner's answers file holds a prose objection. In the other, the owner answers `seen`, later writes a prose retraction in an answers file, and the retraction is never compared. Either way the baseline accepts the state the owner objected to, which silences section 7c for that state until the next change. That is the hole A4/A12 asked to close, still open through a second channel. The safe direction also fails: an answers-file `seen` with no inline line is `declined`. That costs a usability round but stays fail-closed.

**Recommendation:** Run the seen mapping over the answers-file rows for the ID too: re-read each `ANS_ROWS` line text with `GES_SEEN_AWK`'s `option`, or expose a seen-aware reading from `check_answer`. Accept only when the entry line and every answers-file reading on or after Opened read `keep`. Add a test with the probe's two lines.

#### 2. The worktree drop also hides bare repos at a worktree-relative remote path, which the residuals do not name

**Severity:** Informational: out of scope (constraints S1) as an attack, since it needs a hook planted in the loop's own worktree. It is filed for the residual list.
**Location:** `scripts/lib/git-exec-state.sh:57-59` (GES_PERL drop), with `devcontainer-config/cc-exit-scan.sh` `_snap_entry_hooks` (remotes queued with `_snap_ntags`/`_snap_url` in context P, base W)
**Boundary:** B1
**Move:** 11
**Confidence:** High (executed)
**Legibility-target:** the research doc's Residuals reader (the owner reading what 7c does not see)

**Evidence (verbatim):**
```
    next if exists $drop{$t} && ($x eq $t || index($x, "$t/") == 0 || ($drop{$t} ne "" && ($x eq "$drop{$t}/.git" || index($x, "$drop{$t}/") == 0)));
```
Probe (`sec/probe1.sh`): main config `remote.up.url ./up.git` and `branch.main.pushRemote sub/pr.git`, with loop worktree `.worktrees/in`. `git init --bare .worktrees/in/up.git` plus `hooks/pre-receive`, and the same at `.worktrees/in/sub/pr.git`, give an empty diff ("P2" and "P3" sections). A non-bare repo there is still reported, because the embedded pass finds its `.git` in main context.

A push run in W to that remote runs the planted receive hook. Dispatch 1 intended this drop (the "local-path remote" half of C1's R7), and it runs only for git calls in W. The Residuals paragraph names only "a loop worktree's own relative-hooksPath hooks". A reader cannot tell that a bare repo at an in-worktree relative remote path is unseen too.

**Recommendation:** Add one clause to the residuals: "bare repos at a relative remote path inside a loop worktree (git in that worktree pushes there)".

#### 3. The unnormalised W-prefix test makes a `../`-relative remote flicker with loop-worktree presence (over-report, not hiding)

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:59`. The record comes from `_snap_remote` (`p="$base/$p"`, unnormalised).
**Boundary:** B1
**Move:** 11
**Confidence:** High (executed)
**Legibility-target:** the fixer; the owner only as attention cost

**Evidence (verbatim, raw tagged record):**
```
F	remote	/tmp/secprobe.zAJBkw/repo/.worktrees/in/../pd.git	missing	/tmp/secprobe.zAJBkw/repo/.git/worktrees/in
```
Fact-check claim 22 notes the string-prefix test. The probe shows it does not hide exec content. Only the `F remote W/../pd.git` record is dropped. `_snap_gitdir` resolves the repo with `pwd -P`, so the hook planted at `.worktrees/pd.git/hooks/pre-receive` is reported ("P1" section: `+ F hook .../.worktrees/pd.git/hooks/pre-receive`). Those records carry context P, though. With `git worktree remove` they vanish ("P4": seven `-` lines), and they come back when the next loop worktree exists. Under `remote.pushDefault ../pd.git`, each worktree's coming or going becomes a 7c change and an fyi entry. That trains a reflexive `seen`, which is the answer Finding 1 shows is under-checked.

**Recommendation:** Optional. Resolve `$x` lexically (collapse `/./` and `seg/../`) before the W test, or note the churn as a residual. Prefer the residual if a code change would reopen the drop's review.

## Untested bypass candidates

- **A second `Q-NNN:` answer line in the entry** (inline `seen` first, the owner's later `Q-001: no` below it). `ANSWER_AWK` sets `done` on the first line, so the later line is never read. Traced by reading only, not executed. This is the shared answer parser's existing rule, not new in this diff.
- **An agent-written gloss line opening with `- Q-NNN: seen ...` inside a filed fyi entry**, which would also need the entry marked ANSWERED. Global CLAUDE.md forbids such lines. Not executed.
- **A tag mode cap exhaustion** (tag mode walks some resources twice, raising `_snap_bytes` and the rewrite-pair and target counters). By reading, each cap fails closed (NOT checked), so it costs availability, not hiding. Not executed at the cap values.

## Tested bypass candidates (no finding)

| Candidate | How tested | Outcome |
|---|---|---|
| A hook in a nested worktree-of-a-worktree private dir (`P/worktrees/x`, commondir `../..` → P) | read `_snap_gitdir`/`_snap_nested` | P2's commondir walk of P runs in P2's context; records of P are outside P2 and kept; `P/hooks` or `P/config` present makes P odd |
| Main reaching a worktree resource (absolute hooksPath into P or W, remote at `.git/worktrees/in`) | read `_snap_once`; bats cases `in/h/pre-commit`, `in/u.git/hooks` | main context keeps it; P loses the record and fails the `$h`/`$c` test, so it is over-reported, never dropped |
| A non-plain (`$'...'`) path under P | read GES_PERL | fails both the odd test and the drop test, so it is printed (reported) |
| A second `.git` naming P, or a non-bare repo in W reached as a remote (`@d > 1`) | bats `x/.git  file`; read | P not dropped |
| `seenx`, `[2]`, `drop`, `[3]`, prose, ANSWERED with no answer line | bats test added in the diff | all `declined:` |
| The tag field reaching output | probe1 output (four-field lines); GES_PERL `pop @$f` before `%out` | not printed |
| Launcher mode unchanged (B4) | probe3: richer fixture (global relative hooksPath, relative insteadOf base, `../` and path-named remotes, an embedded repo with its own worktree, worktrees in and out of the checkout) | `EQUAL (65 records)` after stripping the tag and position; contexts `-`, `in`, `out`, `emb/.git/worktrees/embwt` |
| Other callers of `_snap_add`/`_snap_once` outside `git_exec_snapshot`/`ges_global` (a `set -u` crash in the launcher) | grep across `*.sh` excluding `external/` | none; both callers declare `_snap_tagon`, `_snap_tag`, `_snap_utags`, `_snap_ntags` |

## Endorsement Claims

- **Claim:** With no third argument, `git_exec_snapshot`'s records equal tag mode's records with the context field (and the C position) removed, on a fixture with insteadOf rewrites, path-named remotes and embedded-repo worktrees.
  **Location:** `devcontainer-config/cc-exit-scan.sh:190-200, 977-1060`
  **Evidence:** executed
  **Verified:** `sec/probe3.sh` diff of the two modes: equal, 65 records. The bats test "tag mode only adds fields" covers a smaller fixture.
  **Not verified:** the host's bash and git versions (the research doc's `Host-tool-tested:` host step), and fixtures with legacy `remotes/` files and container-form `.git` files.
  **route: code-fact-check**
- **Claim:** GES_PERL removes the context tag and the C position from every record before printing.
  **Location:** `scripts/lib/git-exec-state.sh:58-70`
  **Evidence:** executed
  **Verified:** probe1's filtered output lines have four fields, and no tag path appears; the code is read whole.
  **Not verified:** the NOT checked path (`GES_WHY`), which carries scan stderr, not records.
  **route: code-fact-check**
- **Claim:** The entry-order record's value is `hn()` of the joined raw entries, so no raw value appears in it. Its path field passes the final @-segment rule.
  **Location:** `scripts/lib/git-exec-state.sh:69-70`
  **Evidence:** read-static
  **Verified:** read lines 60 and 69-70. Their unsalted 64-bit strength matches the C records' (residual A7).
  **Not verified:** a config file whose path holds a token without `@` (the documented made-local residual), which this record now repeats once more per file.
- **Claim:** A worktree context is dropped only when the context's records under P are `P/commondir` with the `../..` hash and missing hooks dirs including `P/hooks`, with at most one dotgit record in the context. Records in other contexts are never dropped.
  **Location:** `scripts/lib/git-exec-state.sh:51-59`
  **Evidence:** read-static
  **Verified:** read the whole GES_PERL. Probes 1 and 3 exercised the drop and the keep.
  **Not verified:** what the scan does not record at all under P (pre-existing scan coverage, outside this diff).
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec / interpreter with built program text

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:76` `perl -e "$GES_PERL" "$GES_DATA"` | S5 (program, argv); S1 on stdin as data | code constants | cleared: S1 is stdin data only; `$data` interpolated into a regex is S5 |
| `scripts/lib/git-exec-state.sh:144-145` `awk -v id="$1" "$FENCE_AWK$GES_ENTRY_AWK"` / `"$FENCE_AWK$GES_SEEN_AWK"` | S5 program; `$1` from the CLI; S3 on stdin | `check_answer` validates `^Q-[0-9]+$` first | cleared |
| `scripts/lib/git-exec-state.sh:129-130` GES_SEEN_AWK built by `${ANSWER_AWK/function option(/function option0(}` | S5 | none needed | cleared: a pattern miss leaves two `option` definitions, awk errors, `ges_refuse` (fail closed) |
| `devcontainer-config/cc-exit-scan.sh` `git config --file "$f" --no-includes --null --list` (unchanged, `_snap_config`) | S1 path | runs from `/`, read-only | cleared (unchanged; pre-existing review) |

Primitive: path construction / prefix matching on S1 paths

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-exit-scan.sh` `_snap_nested` tag `printf '%q' "$real/${f%%/*}"` | S1/S4 | `pwd -P` real path | cleared: data only |
| `cc-exit-scan.sh` embedded pass tag `printf '%q' "$g"` | S1/S4 | `_snap_dotgit_target` resolves with `pwd -P` | cleared |
| `git-exec-state.sh:59` W-prefix `index($x, "$drop{$t}/")` | S1 | plain-bytes regex on P and W | Finding 3 (unnormalised `..`, over-report only) |
| `git-exec-state.sh:53` P-prefix `index($x, "$p/")` | S1 | plain-bytes regex on P | cleared: a non-plain child path fails both tests and is printed |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | The seen-only accept rule ignores answers-file prose that contradicts an inline `seen` | Medium | B3 | `scripts/lib/git-exec-state.sh:135-148`, `dev-cycle-read.sh:1469` | High (mechanism), Medium (likelihood) |
| 2 | Bare repos at worktree-relative remote paths are dropped and missing from the residuals | Informational, out of scope (constraints S1) | B1 | `scripts/lib/git-exec-state.sh:57-59` | High |
| 3 | The unnormalised `W/../` prefix makes a `../` remote's records flicker with loop worktrees | Informational | B1 | `scripts/lib/git-exec-state.sh:59` | High |

## Overall Assessment

The redesign holds on its main security claims, within the paths read and probed. The tag-based drop removes only records reached in a standard-layout loop worktree's own context and located under its private dir or working tree. Main-wins dedupe never suppresses a main-context walk. Every odd or non-plain case fails toward over-reporting. Tags and positions never reach output, and the entry-order record exposes only a hash. With tag mode off, the launcher's records are unchanged on a richer fixture than the bats test (B4). The one in-scope issue is on the accept side (Finding 1). Q-434 [2]'s seen-only rule is checked against the agent-recorded inline line alone. A prose objection the owner writes in an answers file is indistinguishable from `seen` in `check_answer`'s conflict test, so the baseline still accepts. That is fixable in place by applying the seen mapping to answers-file rows. Findings 2 and 3 are a residual-list line and an optional normalisation. There are no findings beyond these within the code paths read; the `route: code-fact-check` endorsement claims are pending execution verification.

## Goal-Alignment Note

The loop's goal is to land the C2 git-exec-state digest once its review-fix loop is clean. Dispatch 2 set out to close A4/A12 (the accept rule) and the wrapper's worktree-drop edge class. The drop redesign meets its goal: no hiding mechanism was found for state that runs outside a loop's own worktree. The accept-rule goal is met for the entry's own line but not for the answers-file channel, so A4/A12 is narrowed, not closed. Finding 1 should be fixed (or explicitly accepted) before the final confirming pass. Findings 2 and 3 need no code change to merge.
