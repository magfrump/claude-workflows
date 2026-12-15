Commit: 486b3096

# Security Review — feat/git-exec-state-accept-rule (final confirming pass, iteration 4)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (13 files), HEAD 486b3096
**Date:** 2026-12-14
**Based on:** Stage-1 merged code-fact-check summary (k=3; `docs/reviews/code-fact-check-report-2026-12-14-git-exec-state-accept-rule-final3-r{1,2,3}.md`)
**Threat model:** `main:docs/constraints.md` H1, S1 (as pasted in the brief and checked against `git show main:docs/constraints.md`)

## Trust Boundary Map

```
B1: questions-file text on main (owner answers, agent records) → GES_ENTRY_AWK + check_answer + GES_ADDED_AWK → accept decision (ges_baseline)
B2: owner answers files on main (docs/human-author/answers-*)  → GES_FILE_AWK (ges_names, reads_ok)           → accept decision (ges_baseline)
B3: main's history of the questions files                       → ges_filed (newest filing commit)             → the "filed copy" subtracted from today's entry
B4: agent-writable git config / hooks / attributes (main checkout, container global config) → cc-exit-scan.sh tag-mode snapshot (git config --file --no-includes from /) → digest records + hash
B5: baseline file in the common git dir (agent-writable)        → ges_section header/regular-file check        → "unchanged" verdict in the digest
B6: CLI argument Q-NNN                                          → dev-cycle.sh regex ^Q-[0-9]+$                → awk program text (ges_files BEGIN block), awk -v
```

Input-source classification:

```
S1: questions.md / questions-archive.md on MAIN_SHA — runtime-mutable (any session commits) — UNTRUSTED toward the accept decision
                                                         (honest mis-records and moves are in S1's scope); trusted for nothing executable
S2: docs/human-author/answers-* on MAIN_SHA          — runtime-mutable (owner)               — trusted as the owner's word, UNTRUSTED for shape (typos)
S3: git history of the questions files (git log -G)  — runtime-mutable                       — UNTRUSTED for "which commit filed the entry"
S4: git config / hooks / attributes in the checkout  — runtime-mutable (agent-writable)      — UNTRUSTED for exec sinks (H1: input, never logic);
                                                         read as data only
S5: cw-git-exec-state baseline in .git               — runtime-mutable (agent-writable)      — UNTRUSTED; a hostile rewrite is out of scope (S1)
S6: CLI arg Q-NNN                                     — request-time                          — UNTRUSTED until the regex; then code-shaped
S7: cc-exit-scan.sh / cc-gitdir.sh, the lib          — deploy-time (image payload via install.sh; GATE_CODE keeps self-merges off them) — trusted
```

What crosses: owner/agent text in S1–S3 decides whether S4's current state becomes the new baseline, which silences 7c's "changed" report for that state. Nothing from S4 reaches an exec sink: the scan reads config with `git config --file F --no-includes` from `/` and hooks/attributes as file metadata. The diff's main security assumption is that the "filed copy" from S3 holds no owner answer, so that subtracting it leaves exactly the owner's later lines. F1 breaks that assumption.

## Findings

#### 1. An objection inside a re-filed copy is subtracted, so a later `seen` writes the baseline the owner declined (fact-check F1)

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:180-193` (ges_filed), `:150-158` (GES_ADDED_AWK), `:219` (case arm); design record `docs/working/research-2026-12-07-git-exec-state-c2.md:191`
**Boundary:** B3 → B1
**Move:** 11 (bypass enumeration), 5 (invert the model)
**Confidence:** High that the mechanism works (executed twice, below). Medium that an honest slip reaches it: it needs two independent slips together.
**Legibility-target:** the orchestrator, and the owner through the rubric row. The fix is about 4 lines in `ges_baseline`.

Evidence (verbatim):
- `:183` `# ... So an entry re-filed, or moved in two commits, counts from its newest filing.`
- `:153-154` `FNR == NR { c[t]++; next }` / `c[t] > 0 { c[t]--; next }`
- `:219` `"keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;`
- research `:191` `Newest filing, not oldest: ... the cost is that a pre-filled answer in a re-filing adds nothing, which declines (rule 2 asks for an added line).`

How it happens: ges_filed treats the newest commit that adds the entry while none of its parents holds it as the commit that filed the entry. A two-commit move (remove the entry from questions.md, then add it to the archive) counts as a filing. So does a wipe-and-restore of a questions file, which really happened with append scripts (memory: "open(p,"w") before reading wipes the file"), or a branch that does either and is merged, because `git log` follows a merged branch's non-merge commits. The filed copy then already holds the owner's objection, and GES_ADDED_AWK subtracts it as if it were part of the filing. While no line has been added, the entry declines ("no line added"), as research `:191` says. The next accept-shaped line added to the entry (`seen`, `[1]`, `keep`) is the only added line, so the rule returns `ok`. check_answer still reads `drop`, but the case arm at `:219` lets drop and done through. I ran both shapes from my scratch dir with copies of the fact-check probe, `sec/probe_a.sh` and `sec/probe_b.sh`:
- `Q-001: [2]` objection: `drop Q-001` then `baseline written: 9d78e12d…`
- `Q-001: revert this, please` objection: `unrecognized Q-001` then `baseline written: ddf14274…`

The second shape matters: rejecting `drop` and `done` alone does not close the gap, because a free-text objection reads `unrecognized`, the same reading as `seen`.

Honest-slip analysis (S1): every step is something a same-uid loop or the owner does without hostile intent. The steps are: (a) the owner objects in the entry and the state has not been reverted yet; (b) a slip re-files the entry (a partly staged archive move, or a restore after a wipe, in its own commit); (c) an accept-shaped line later lands on the entry. That could be the agent recording another entry's `seen` under the wrong ID, or the owner acknowledging the entry after objecting. No planted config, refs or crafted commits are needed, so S1 does not exclude it, and by the floor rule the severity is Medium. Several things keep it from going higher. It needs (a), (b) and (c) together. It needs the state to still hash exactly to the entry's hash line (`:249`). And the harm is lost detection: a git exec state the owner declined stops being reported as "changed" in 7c. Nothing runs. (If (c) is really the owner changing their mind, accepting is arguably right, but the documented rule says any non-ok added line declines. The code fails open against its own spec.)

This is the same convergence pattern as R2. The filed copy is one more copy of the entry, and in this direction it is wider than the answer reading: it can hold an answer line that check_answer reads while GES_ADDED_AWK cannot see it.

**Recommendation:** In ges_baseline, after ges_filed:
1. Decline when the filed copy holds any line that check_answer's answer rule would treat as an answer line (after an optional `- `, starts with `ID:` or a `**Answer:` / `**Answer (` / `**Answered` label, any case) and that line fails reads_ok. A real filing never pre-fills an answer, so this declines nothing legitimate.
2. Also decline when check_answer's own reading (or the entry's reading in rows 17–19) is `drop` or `done`. By reading OPTION_AWK and reads_ok: a line reads_ok accepts reads only `keep` (`ID: [1]`, `ID: keep`) or `unrecognized` (`ID: seen`), or is not an answer line at all (bare `seen`). So these readings can only come from a line that was not added, and declining them loses no legitimate accept.

Add the two-commit-move probe as a bats case, and correct research `:191`.

## Untested bypass candidates

- **Zero-padded ID in an answers file (`Q-0001: [2]`).** `ges_names` reduces the match to `Q-0001`, which is not `Q-001`, so GES_FILE_AWK does not read the line. Not tested: I did not check whether check_answer's ANSWERS_FILE_AWK reads the line. If it does not, the breadth is the same and there is no regression. If it does, the lib is narrower in the accepting direction.
- **ID collision between concurrent sessions (memory: questions.md ID collisions).** Two entries share an ID across commits, and ges_filed's newest filing is the other entry's filing. Not tested. By reading, a different filed copy subtracts fewer lines, so more lines count as added and it tends to decline. One combination was not traced: a collision together with the Finding 1 shape.
- **An answer recorded only by a merge's conflict resolution.** ges_filed's comment says the merge is skipped, so the rule refuses or counts from an older filing. Not exercised.

Traced or tested and cleared:
- A fenced `**Status:** ANSWERED` (R2): `:139` takes the header only from the first unfenced Needs line (`!f && !hdr`). The fact-check executed 33 shapes.
- The entry in both files: refused at `:229`.
- A Unicode or soft hyphen in an answers-file ID: `ges_ids` folds runs of non-ASCII bytes to `-`, so the line is read and declines.
- `(from docs/human-author/answers-…:N)` on an entry line with no matching file line: the entry line itself still has to read ok, and GES_FILE_AWK still scans every answers file independently.
- A direct write of the baseline by a loop: out of scope (constraints S1), Informational, not filed.

## Endorsement Claims

- **Claim:** The ID that reaches awk program text in `ges_files` has already matched `^Q-[0-9]+$`.
  **Location:** `scripts/dev-cycle.sh:145-146`, `scripts/lib/git-exec-state.sh:202`
  **Evidence:** read-static
  **Verified:** I read the `--git-exec-baseline` argument check (`[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]]`) and found that `ges_run ges_baseline "${CHECK_ARGS[0]}"` is the only caller.
  **Not verified:** Whether any other entry point sources the lib and calls `ges_baseline` or `ges_files` directly. Only the test file was grepped, not run.
  **route: code-fact-check**
- **Claim:** The 7c snapshot reads git config only as data (`git config --file F --no-includes`, run from `/`), with no hook, filter or fsmonitor invocation.
  **Location:** `devcontainer-config/cc-exit-scan.sh:379, 513, 639, 719`
  **Evidence:** read-static
  **Verified:** I grepped every `git` invocation in the scan. All are `git --no-pager config` with `--no-includes`.
  **Not verified:** The contents of `src[@]` at `:639` (built above that line) for the global-config path.
  **route: code-fact-check**
- **Claim:** The baseline is written by mktemp-in-place plus `mv -f`, and the write refuses when the baseline path is a directory.
  **Location:** `scripts/lib/git-exec-state.sh:250-251`
  **Evidence:** read-static
  **Verified:** I read the two lines. `mktemp -- "$b.XXXXXX"` is in the same directory, and `mv -f` renames over a link rather than following it.
  **Not verified:** Behaviour when the common git dir is on a filesystem where rename is not atomic.
- No path writes a baseline without `S<TAB>ANSWERED`. The fact-check verified this (executed). It is not re-claimed here. Finding 1 shows that ANSWERED plus an `ok` added-lines result is not sufficient.

## Primitive sweep

Primitive: program text built from input (awk/perl `-e`), and `source`

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:202` `printf 'BEGIN { id = "%s" }' "$1"` | S6 | regex `^Q-[0-9]+$` at dev-cycle.sh:146 | cleared |
| `scripts/lib/git-exec-state.sh:174, 237` `awk -v id=...` | S6 | regex (awk -v escape processing has no effect on `Q-[0-9]+`) | cleared |
| `scripts/lib/git-exec-state.sh:66` `perl -e "$GES_PERL" "$GES_DATA"` | S7 (static program), S4 on stdin as data | static program; records are only split and hashed | cleared |
| `scripts/lib/git-exec-state.sh:19` `source "$GES_SCAN"` | S7 | physical path, regular file, `bash -n`; GATE_CODE keeps self-merges off it | cleared (the H1 interim exception covers WT runs) |
| `scripts/dev-cycle.sh:235` `source "$GES_LIB"` | S7 | regular file, not a link, `bash -n` | cleared |

Primitive: file write

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:251` baseline `mv -f` | S1–S4 decide whether it runs | accept rule | Finding 1 (decision can be wrong); write mechanics cleared |
| `scripts/lib/git-exec-state.sh:64-66, 72-76, 88, 236` temp files under `$2` / `$TMPDIR` | internal | `ges_run` mktemp -d, rm -rf | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Re-filed copy holding an objection is subtracted; later `seen` writes the declined baseline (F1) | Medium | B3→B1 | `scripts/lib/git-exec-state.sh:180-193, 150-158, 219` | High (mechanism), Medium (honest reachability) |

## Overall Assessment

The changeset's exec-facing surface is sound within the code paths read. Agent-writable git state reaches the scan only as data, as H1 requires. The scan and gate files are now in GATE_CODE. The only program-text interpolation is behind a strict ID regex. The remaining issue is in the accept decision, the convergence pattern again. The newest-filing choice makes the filed copy able to hold the owner's own objection, and the case arm at `:219` ignores check_answer's `drop`/`done`. With that, a two-commit move or a wipe-and-restore followed by an accept-shaped line writes a baseline the owner declined (executed for both `[2]` and free-text objections). The route is an honest slip, with low likelihood and no code execution (the loss is a 7c "changed" signal). The fix is small and needs no redesign: decline on a pre-filled answer line in the filed copy that fails reads_ok, and on a `drop`/`done` reading. The research doc's `:191` sentence also needs correcting. Fix it before merge. Endorsement claims are pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule/docs/reviews/security-review-2026-12-14-git-exec-state-accept-rule-final3.md (first line `Commit: 486b3096`), structured per the security-reviewer skill.
- Answered: F1 is an honest-slip route (S1 does not exclude it): the owner objects in the entry, a slip re-files the entry, and an accept-shaped line comes later. Severity Medium by the floor rule. Reproduced for `drop` and `unrecognized` objections. A two-part fix is proposed, and refusing `drop` alone would not be enough. No other copy of the entry grammar that accepts more than check_answer was found within the paths read.
- Out of scope: a loop writing the baseline directly or planting history or config (S1, deliberately hostile); F2 (fails safe, so not a security issue); performance of the whole-tree scan.
- Escalate: to the orchestrator and owner, F1's fix choice. Option one keeps the newest filing and declines when the filed copy holds an answer line that fails reads_ok (recommended). Option two compares against the oldest filing, which the research doc rejected for re-filings.
