Commit: 0db1227d

# Security Review — feat/git-exec-state-c2 (dispatch 2, final confirming pass 3)

**Scope:** whole branch, `git diff main...HEAD` (merge base e9e38cce), read whole from `final3.diff`; surrounding code read in `devcontainer-config/cc-exit-scan.sh`, `scripts/lib/dev-cycle-read.sh` (`check_answer`, `answers_index`, `OPTION_AWK`, `ANSWER_AWK`, `ANSWERS_FILE_AWK`, `main_file`, `git_harden`), `scripts/d6.sh`, `devcontainer-config/install.sh` (`install_devcontainer`, `extract_commit`)
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final3-r{1,2,3}.md` (none found a code defect that writes a wrong baseline); rubric `docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md`
**Threat model:** `docs/constraints.md` on main, H1, H2 and S1, as quoted in the review brief.

## Trust Boundary Map

```
B1: [loop-writable git state in the main checkout: .git/config, hooks, worktrees/*, embedded repos, ~/.gitconfig] → [git_exec_snapshot tag mode (image copy, read-only, runs nothing)] → [raw tagged records]
B2: [raw tagged records (context field, C positions)] → [GES_PERL: drop by worktree context, hash, entry-order] → [kept records, digest text, baseline file]
B3: [image payload: commit's cc-exit-scan.sh / cc-gitdir.sh] → [install.sh install_devcontainer staging, tree_hash, Dockerfile root chown] → [/opt/claude-workflows/devcontainer-config/ sourced by the lib by physical path]
B4: [owner/agent text on main: questions entry answer lines, Opened: field, docs/human-author/answers-* lines] → [check_answer + GES_SEEN_AWK + ges_seen_files] → [ges_baseline writes cw-git-exec-state]
B5: [kept records (hashed)] → [section 7c output, you: fyi entry quoting records] → [questions.md on main, a committed file]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | git config, hooks, attributes, `.git` files, worktree private dirs in the main checkout | runtime-mutable (any loop) | UNTRUSTED for exec (never run: hardened git, `--no-includes`, `--file`, find/stat only); UNTRUSTED for display (scan_vis) and for secrets (values hashed) |
| S2 | `~/.gitconfig`, XDG config/attributes in the container | runtime-mutable (any loop) | UNTRUSTED, same as S1; recorded in the main context via `_snap_extra` |
| S3 | the context field and C positions in raw records | derived by the scan from S1 paths | trusted as the scan's own value toward the drop decision only for plain paths; a non-plain context is never dropped |
| S4 | questions entry text (answer lines, Opened:, hash line) on main's commit | runtime-mutable (agent-written, owner-answered) | UNTRUSTED toward the accept decision; the accept must be positive (seen/[1]/keep) and hash-bound |
| S5 | owner answers files on main | runtime-mutable (owner-written) | authority for objections; read through the answer grammar |
| S6 | `cc-exit-scan.sh`, `cc-gitdir.sh`, `git-exec-state.sh` image copies | deploy-time (root-owned, release only) | trusted (code) |
| S7 | `$HOME`, `XDG_CONFIG_HOME` env | session env | trusted for path choice (no container override of `GIT_CONFIG_GLOBAL` found in `devcontainer-config/`) |

What enters from outside: S1/S2 git state a loop can write, and S4/S5 answer text. The design keeps S1/S2 data-only (H1: the gate code is the image copy, resolved by physical path; d6 runs `/opt/claude-workflows/scripts/dev-cycle.sh`). The one write is `ges_baseline`, gated on an ANSWERED entry whose answer starts seen/[1]/keep, every compared answers-file line agreeing, and a single hash line equal to the current hash. The assumption under review is that every channel an owner uses to object is read before that write.

## Findings

#### 1. The objection check reads only what check_answer's answer grammar reads, so three honest-slip shapes of an objection are silence and the baseline is written

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:127-134` (`ges_seen_files`, window at `:131`), `:155-156` (`ges_baseline`'s accept); rule source `scripts/lib/dev-cycle-read.sh:1268-1270` (answers_index's documented known limit), `ANSWER_AWK` `!done` (first answer line wins), `ANSWERS_FILE_AWK` `match(t, /^Q-[0123456789]+:/)`
**Boundary:** B4
**Move:** 5 (invert the model: what objection does the rule not see?), 11 (bypass enumeration of the accept guard)
**Confidence:** Low (mechanism executed; each case needs the entry to read `seen` while the owner objected elsewhere, so it also needs an agent recording slip or the owner writing both)
**Legibility-target:** research doc section 6 ("Every answers-file line for the ID that `check_answer` compares ... must read the same way") and its Residuals list, which names neither the real-but-wrong Opened: case nor the first-line rule for the accept

The accept rule reverses check_answer's polarity: for check_answer an unread line can only fail to approve, but here an unread objection lets the baseline be written. The objection reader reuses the answer grammar, so it inherits three blind spots. Executed with `gsec/probe2.txt` through the real `scripts/dev-cycle.sh --git-exec-baseline Q-001`. Each output line is verbatim:

```
[2027-01-15 | - **Answer:** seen | Q-001: no, find out who added this first] -> baseline written: 69829a58... ; baseline=yes
[2026-12-01 | - **Answer:** seen/- **Answer:** no, revert it first | ] -> baseline written: 69829a58... ; baseline=yes
[2026-12-01 | Q-001: seen/Q-001: no wait, revert | ] -> baseline written: 69829a58... ; baseline=yes
[2026-12-01 | - **Answer:** seen | **Q-001:** no] -> baseline written: 69829a58... ; baseline=yes
```

(a) A real day that is wrong (future-dated, e.g. a typo of 2026-12-08 as 2027-01-15) in Opened: windows out every answers file added and changed before it: `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue`. check_answer documents this as a known limit ("A wrong but real day is not caught", `dev-cycle-read.sh:1268`). The A9 fix (`realday "$o" || o=""`) closes only the non-real-day case. (b) A second answer line in the entry is never read, because ANSWER_AWK takes the first (`!done { ... done = 1 }`). (c) An answers-file line outside the `Q-NNN:` grammar (bold `**Q-001:**`, an indent) is not a row at all. The baseline then accepts whatever the hash covers, a plant included. For comparison, the controls behave as intended: a non-real Opened: (`2026-12-31 (est.)`), `- Q-001: no`, a bare `Q-001:` with the objection on the next line, and `Q-001: [2]` all decline or refuse.

**Recommendation:** Because an objection can only decline, `ges_seen_files` can read every row for the ID without the Opened: window. The cost is that an old colliding ID line declines (fail closed, and the next entry gets a new ID). Also decline when the entry body holds any later answer line for the ID that does not read keep. Otherwise, add (a) to (c) to the research doc's residuals as limits of the shared answer grammar.

#### 2. Out of scope (constraints S1): a crafted branch subsection can drop an entry from the entry-order record

**Severity:** Informational — out of scope (constraints S1)
**Location:** `scripts/lib/git-exec-state.sh` GES_PERL, `$seq{"$t\t$x"}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /`
**Boundary:** B2
**Move:** 11
**Confidence:** Medium (traced, not executed)
**Legibility-target:** GES_DATA's comment ("Data-only keys ... outside the hash and the entry order")

`GES_DATA` is `branch\..*\.(vscode-merge-base|...)` followed by a space. It is applied to the raw `key value` text, and a subsection can hold a space, so `[branch "a.vscode-merge-base b"] remote = x` (key `branch.a.vscode-merge-base b.remote`) matches and is left out of entry-order. The entry's own C record is still kept and hashed: its subsection is not plain, so it becomes `branch.#h.remote`, which `GES_ALLOW` does not match. The change therefore still shows. Only a re-order or a repeat of such an entry would go unflagged. It needs a deliberately crafted subsection.

**Recommendation:** None needed under S1. If GES_DATA is touched, anchor it on a subsection without spaces (`branch\.[^ ]*\.(...) `).

## Untested bypass candidates

- **Accept rule (B4):** an answers-file path containing a tab, which would shift `IFS=$'\t' read -r id p l _ d c _` fields. Not tested: answers-file names are owner-chosen and a tab is implausible.
- **Accept rule (B4):** `seen, but revert X` and `seen: no` read as keep under the inherited leading-token rule. This is the documented Q-434 [2] grammar ("starting seen"), so it is not a finding. Not executed this pass.
- **Drop rule (B2):** a context-key collision in `_snap_once`'s `"$_snap_tag|$1"` between two worktree tags whose `%q` forms contain `\|`. Traced: main's `-|` prefix cannot collide, because every worktree tag starts with `/` or `$'`. Cross-worktree collisions need `|` in worktree paths. Not executed.
- **Drop rule (B2):** a submodule checked out inside a loop worktree (gitdir under `P/modules/`). Traced: the nested walk in context P records files under P that make the layout check fail, so P is not dropped, and the main-context re-walk keeps them (over-report). Not executed.
- **Staging (B3):** `assemble` creating `claude-home/devcontainer-config` before the new `mkdir`. That would exit 1 with no ERROR line, which fails closed and is rubric C12. Not executed.

## Endorsement Claims

- **Claim:** In launcher mode (two arguments), the branch's `git_exec_snapshot` emits the same records as main's on a fixture with an inside and an outside linked worktree, an embedded repo with a hook, a bare local remote, an insteadOf rule with a relative base, a relative hooksPath and a path-valued `branch.*.pushRemote`.
  **Location:** `devcontainer-config/cc-exit-scan.sh:999-1095`
  **Evidence:** executed
  **Verified:** `gsec/probe1.txt` sourced main's scan (from `git show main:`) and the branch's on one fixture: `rc main=0 branch=0 lines main=59 branch=59`, `IDENTICAL`.
  **Not verified:** the host's bash and git versions (the research doc's host `Host-tool-tested:` step), and fixtures with submodules or a symlinked `worktrees/`.
  **route: code-fact-check**
- **Claim:** A third argument other than `tags`, an empty string included, makes `git_exec_snapshot` return 1 and print a reason instead of reading in launcher mode (C11).
  **Location:** `devcontainer-config/cc-exit-scan.sh:1003`
  **Evidence:** executed
  **Verified:** `gsec/probe1.txt`: `git_exec_snapshot "$R" "$R" ""` gave `rc=1 -> unknown snapshot mode`. The bats case covers `tag`.
  **Not verified:** callers other than `ges_snapshot` and `cc-isolated.sh:938` (none found by grep in `devcontainer-config/` and `scripts/`).
  **route: code-fact-check**
- **Claim:** With an Opened: that `realday` rejects (`2026-12-31 (est.)`), an answers-file prose objection declines and no baseline is written (A9).
  **Location:** `scripts/lib/git-exec-state.sh:155-156`
  **Evidence:** executed
  **Verified:** `gsec/probe2.txt` case 2: `declined: ... ; baseline=no`. Fact-check r1's E7 mutation shows the bats case fails without the line.
  **Not verified:** a real but wrong Opened: day (Finding 1a: not covered).
  **route: code-fact-check**
- **Claim:** An answers-file `Q-001: [2]` against an entry reading `seen` gives `refuse baseline:` and leaves the baseline unwritten. A bare `Q-001:` line with the objection on the next line, and a `- Q-001: no` line, give `declined:` and leave it unwritten.
  **Location:** `scripts/lib/git-exec-state.sh:141-157`
  **Evidence:** executed
  **Verified:** `gsec/probe2.txt` cases 5-7, `baseline=no` on each.
  **Not verified:** answers files that `answers_index` lists in `ANS_BAD` (check_answer's refusal path, read only).
- **Claim:** The digest and baseline mode, run through d6, source the scan from `/opt/claude-workflows/devcontainer-config/`, resolved by physical path from the image's `scripts/lib/`, and not from a working-tree copy.
  **Location:** `scripts/lib/git-exec-state.sh:12`, `scripts/d6.sh:36-80`
  **Evidence:** read-static
  **Verified:** d6 execs `bash "$D6_OPT/scripts/$s"` with a literal `D6_OPT`. `GES_SCAN` is `cd -P` of the lib's dir `/../..`. The bats case shows a decoy beside a linked `scripts/` is not sourced.
  **Not verified:** the built image's owner and mode on the two staged files (the research doc's `stat` host step).
  **route: code-fact-check**
- **Claim:** The baseline written is the same kept-record file whose hash was compared with the entry's single hash line. Nothing is re-read between the hash and the write.
  **Location:** `scripts/lib/git-exec-state.sh:160-164`
  **Evidence:** read-static
  **Verified:** `ges_hash "$2/now"`, then `cat -- "$2/now"` into a `mktemp` in the common dir, then `mv -f`. The only intervening calls are `ges_base` and `mktemp`.
  **Not verified:** concurrent writers to `$2/now` (it is under `ges_run`'s private temp dir).

## Primitive sweep

Primitive: process exec / shell interpolation (`perl -e`, `awk` programs, `git` subprocesses, `source`)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:66` `perl -e "$GES_PERL" "$GES_DATA"` | S6 code constant; S1 records on stdin | records are data on stdin; `$data` is a code constant | cleared: no S1 text in argv or program |
| `git-exec-state.sh:132` awk `"$GES_SEEN_OPT"'NR == n ...'` with `-v id -v n` | S4/S5 via `-v`; program is S6 | values only as `-v` and stdin | cleared |
| `git-exec-state.sh:151-152` awk `$FENCE_AWK$GES_ENTRY_AWK` / `$GES_SEEN_AWK` | S4 stdin, ID via `-v` | `^Q-[0-9]+$` checked in dev-cycle.sh before use | cleared |
| `git-exec-state.sh:19` `source "$GES_SCAN"` | S6 (physical path) | regular file, not a link, `bash -n` | cleared (H1 holds via d6, endorsement 5) |
| `cc-exit-scan.sh` `_snap_config` `git config --file "$f" --no-includes --list` from `/` | S1 paths | argv element, hardened env, `cd /` | cleared: unchanged by this branch except tagging |
| `install.sh:511-512` `mkdir`, `extract_commit ... devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` | S6 commit content | `git archive` of `STAGED_COMMIT`, fixed path list | cleared (rubric C12 for the missing ERROR line) |
| `dev-cycle.sh` `ges_run ges_baseline "${CHECK_ARGS[0]}"` | operator argv | `^Q-[0-9]+$`, exactly two args | cleared |

Primitive: path construction or write (`mv`, `mktemp`)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:163-164` `mktemp "$b.XXXXXX"`, `mv -f "$t" "$b"` | `git rev-parse --git-common-dir` (hardened) | `[[ ! -d "$b" ]]`; a symlink at `$b` is replaced, not followed (`mv` renames over it) | cleared; a loop editing the baseline is out of scope (S1, research pre-mortem 7) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | The objection check reads only what the answer grammar reads: a real but wrong Opened:, a second entry answer line, and an off-grammar `**Q-NNN:**` line are silent, and the baseline is written | Medium | B4 | `scripts/lib/git-exec-state.sh:127-156` | Low |
| 2 | A crafted branch subsection with a space is left out of entry-order (its C record still shows) | Informational (S1) | B2 | `scripts/lib/git-exec-state.sh` GES_PERL `$seq` | Medium |

## Overall Assessment

The previous pass's fixes hold. A9 closes the non-real-day Opened: case (executed). C11 refuses any third argument but `tags`, including an empty one (executed). A11's skill wording matches `GES_ENTRY_AWK`'s fence skip. Launcher mode still emits records byte-identical to main's (executed). The drop rule, the main-wins dedupe, `_snap_extra`, the queue tags, hashing and the install.sh staging showed no new way to hide a record. The paths traced only over-report. The one in-scope item is Finding 1. The accept rule can still write a baseline over an owner's objection when that objection sits where the shared answer grammar does not look: a future-dated real Opened:, a second answer line in the entry, or a bold `**Q-NNN:**` line. Each needs the entry to read `seen` while the owner objected elsewhere, so confidence is low. The fix is small and local: read objections unwindowed and from every answer line, since an objection can only decline. Otherwise, list the cases as residuals. It is fixable in place, not architectural. Within the code paths read there are no other findings. Endorsement claims 1-3 and 5 are routed for execution-backed verdicts.

## Goal-Alignment Note

The branch's goal is a digest section that tells the owner when what git runs has changed, and records a new baseline only with the owner's assent (Q-434 [2]). The scan side serves that goal and is conservative: every traced ambiguity over-reports, and failures print NOT checked. Finding 1 is the one place where the assent half falls short of the goal. Assent is inferred from the absence of a recognized objection, and the recognizer is the answer grammar built for approvals. No finding pulls against the goal or asks for a user hold. The recommended fix keeps the accept fully autonomous and only widens what counts as "no".
