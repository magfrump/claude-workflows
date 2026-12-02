# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate`)
**Scope:** partial, loop pass 2: `git diff 91cea010..2e41610f` (commits 8e19e840, pass 1's review artifacts, of which only the rubric is checked here; and 2e41610f, the fix): `workflows/review-fix-loop.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`, `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md`, and commit 2e41610f's message. Commit 91cea010 is context only.
**Commit:** 2e41610f
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-01
**Total claims checked:** 28
**Summary:** 20 verified, 3 mostly accurate, 1 stale, 4 incorrect, 0 unverifiable (sub-claims 2a/2b and 8a/8b are counted separately, and the Submitted Claims section holds 1 of the 28)

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read. No logged pattern matches a claim here. Claim 8b (a `Loop closed at` sha that "narrows the next review's range") states a behavior no code has. It may qualify for the log; it is not appended because this run writes nothing in the worktree except this file (see the Goal-Alignment Note).

Execution provenance. Every probe ran under `timeout` in fresh `mktemp -d` dirs under `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc2/`, written `FC2/` below. Git was 2.39.5, the probes ran 2026-12-02T06:19–06:23Z, and probe repos ran with `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`. The block under test was extracted from `git show 2e41610f:workflows/review-fix-loop.md` with the bats file's own awk program, into `FC2/block.sh`. The worktree's `git status --short` was empty before and after. No probe process was left running (checked with `ps`).
- `FC2/probe.sh` → `FC2/probe-out.txt`. 30 block scenarios S1–S12 plus mutants. The start time and exit code are in `FC2/probe-ts.txt` (exit 0, 2026-12-02T06:20:12Z). The repos are in `FC2/probe.Ohvz/`.
- `FC2/oldcmd-out.txt`: 91cea010's one-line command, rerun against the S3 and S2 repos (2026-12-02T06:22:07Z).
- `FC2/bats-run.txt` and `FC2/bats-ts.txt`: `bats test/skills/review-fix-discipline.bats`, run in the worktree root, exit 0, 2026-12-02T06:20:20Z. `FC2/lint.txt`: `scripts/hermeticity-lint --root .`, run in the worktree root, exit 0.
- `FC2/mutants.sh` → `FC2/mut-out.txt` (exit 0, 2026-12-02T06:20:44Z; copies in `FC2/mut.C0qi/`). In that file, a printed "(bats exit N)" is grep's status, not bats's. The pass/fail evidence is the presence or absence of `not ok` lines.
- `FC2/gitdir.trez/bats-gitdir.txt` and `FC2/gitdir.trez/ts.txt`: the run case with an inherited `GIT_DIR` that pointed at a scratch "outer" repo (2026-12-02T06:21:01Z, bats exit 0).
- `FC2/size.txt`: pr-prep step 1a's size count (2026-12-02T06:22:56Z).

---

## Claim 1: Rubric Fixed notes for A1, A2, A4, A5, C1, C2, C3, C5, C6, C7

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:21-25`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each named row's "Fixed in the iteration-1 fix commit (...)" note matches a change in 2e41610f that removes the finding as stated: A1, A2, A4, A5, C1, C2, C3, C5, C6 and C7 (C4, C8 and C9 stay open and C10 is S1-scoped). Does not establish A3, which is Claim 2, and does not establish whether the fixes are complete beyond each row's stated finding.

The rows checked, each against the fix commit:
- **A1** ("conflicted paths filter; code conflicts keep the cap decision"). The block at `workflows/review-fix-loop.md:37` reads `printf '%s\n' "$out" | sed 1d | grep -qv -e '^docs/' -e '^$' && exit 1`. Executed: a resolved docs-only conflict exits 0 (S3, S6b, S7c), and a code conflict exits 1 (S4, S4b, S5, S6, S7, S8) (`FC2/probe-out.txt`).
- **A2** ("merge base of HEAD and main"). `:36` reads `"$(git merge-base HEAD refs/heads/main)"`. Executed: S2 (a gap fix with no merge after main moved code) exits 0, and the `refs/heads/main` mutant exits 1.
- **A4**. `:41` reads `writes \`Cap-exempt: <REVIEWED sha>, exit 0\` in the commit body`.
- **A5**. `:32` reads "a failure-pattern gap the merge gate named".
- **C1**. `:32` links `[auto send-back](../skills/dev-cycle/SKILL.md#7-collect)`.
- **C2**. `:35` sets `REVIEWED=$(sed -n ...)` and quotes `"$REVIEWED"`.
- **C3**. `:41` reads "proceeds to Phase 2 of pr-prep".
- **C5**. `:32` reads "the loop's rubric ([code-review Step 1](...))".
- **C6**. Research doc `:48` reads "Post-cap `docs/` content ... gets no critic read".
- **C7**. Research doc `:16` reads "S4 (mechanical steps in tested scripts)".

**Evidence:** `workflows/review-fix-loop.md:32-41`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:16,48`, `FC2/probe-out.txt`

---

## Claim 2a: Rubric A3 Fixed note, mechanism: "read from the rubric, ancestor check"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the block takes `REVIEWED` from `$RUBRIC` and exits 1 when it is not an ancestor of HEAD. Does not establish that a rubric line naming HEAD, or a post-fix sha, is refused: it is not (Claim 2b; probe S9h).

```bash
# workflows/review-fix-loop.md:35
REVIEWED=$(sed -n 's/^Loop closed at //p' "$RUBRIC"); git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1
```

Executed. A child commit of HEAD with HEAD's tree exits 1 (S9f), and the same case with the ancestor check deleted exits 0 (S9f-mutant-noanc). A rubric naming HEAD after an unreviewed code edit still exits 0 (S9h). The note acknowledges this ("a wrong rubric line").

**Evidence:** `workflows/review-fix-loop.md:35`, `FC2/probe-out.txt` (S9f, S9f-mutant-noanc, S9h)

---

## Claim 2b: Rubric A3 Fixed note, parenthetical: "a wrong rubric line predates this change"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:23`
**Type:** Behavioral / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether, before this branch, any code or rule consumed the sha on a `Loop closed at` line. Does not establish how likely a wrong line is in practice.

This note shortens the research doc's argument (Claim 8b): a wrong `Loop closed at` sha "already narrows the next review's range". code-review Step 1 uses the line's presence, not its sha:

```text
# skills/code-review/SKILL.md:121-123
... If that file carries a `Loop closed at <sha>` line under
its `Commit:` line, the previous loop has ended and this pass starts a new one: use full-branch
scope, treat the file as having no short-circuit marker, ...
```

The range comes from the `Commit:` stamp (`SKILL.md:116-120`, "The rubric's stamp is its first line, `Commit: <sha>`. ... the scope is `<sha>..HEAD`"). Outside review artifacts, the only reader of the line's sha is the new block. That is paraphrased, with no quote available, because the claim is about absence: `rg -n 'Loop closed at' --glob '!docs/reviews/**' --glob '!docs/working/**' .` finds the sha read only at `workflows/review-fix-loop.md:35`, and the other hits are prose and test fixtures. So a wrong sha on that line had no effect before 2e41610f. This change makes it the input that lets a pass skip the cap decision. The exposure is new, not inherited.

**Evidence:** `skills/code-review/SKILL.md:113-130`, `skills/code-review/references/rubric.md:25`, `workflows/review-fix-loop.md:30,35`

---

## Claim 3: Rubric ✅ Confirmed Good rows: "The command fails closed on a conflict, a bad or empty sha, and a code edit" and "The bats case fails if the sentence, the command or the closing clause is removed"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:56-57`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers whether the two rows, written in 8e19e840 about 91cea010's one-line command and its pin, still describe the tree at 2e41610f. Does not re-verify the rows as of 91cea010, which pass 1 did.

Both rows describe the replaced command, and 2e41610f did not edit them. That is paraphrased, with no quote available, because the claim is about rows the fix commit's rubric diff leaves untouched: `git diff 8e19e840 2e41610f -- <rubric>` changes only the Scope line and rows A1–A5, C1–C3 and C5–C7. Row 1 fails at 2e41610f: the block now exits 0 on a docs-only conflict by design (S3: `exit 0`). Row 2 fails too. The sentence case no longer greps for the command (the `-` lines at `test/skills/review-fix-discipline.bats` in the 2e41610f diff remove the `git diff --quiet "$(git merge-tree ...` pin). Removing the block now fails the run case instead: the `noblock` mutant gives `not ok 6 ... no bash block under the send-back paragraph` (`FC2/mut-out.txt`). The current equivalents hold: the block fails closed on a code conflict, a bad, empty or non-ancestor sha, and a code edit (S4–S9).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:56-57`, `FC2/probe-out.txt`, `FC2/mut-out.txt`

---

## Claim 4: "The gap remedies edit `docs/` (...; a renumbered FP number also cited in `scripts/` would edit code, and then the check fails). A conflict's remedy changes no reviewed code only when the conflict lies under `docs/`; a conflict in code ... keeps the cap decision"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the block's outcomes: exit 1 for a code edit after review (S9j) and for a code conflict however it is resolved (S4 ours, S4b combined), and exit 0 for docs-only remedies (S1, S2, S3). Does not establish that every loop-fixable gap in dev-cycle step 7 is docs-only. The doc itself names the `scripts/` exception.

Executed outcomes: `S9j-code-edit: exit 1`, `S4: exit 1`, `S4b: exit 1`, `S2: exit 0`, `S3: exit 0` (`FC2/probe-out.txt`). The cited "fact-check claim 10a" exists in pass 1's report (`## Claim 10a: "Both remedies change no reviewed code: one merges main in"`), which this file now replaces.

**Evidence:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13`, `workflows/review-fix-loop.md:35-38`, `FC2/probe-out.txt`

---

## Claim 5: "`docs/constraints.md`: H2 (fail closed), S3 (one source per rule), S4 (mechanical steps in tested scripts), S8 (small)."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the S4 gloss that this range changed. Does not re-check H2, S3 or S8, which are unchanged since pass 1.

`docs/constraints.md:18` reads: "S4: Put mechanical steps in tested scripts rather than prose; ...".

**Evidence:** `docs/constraints.md:18`

---

## Claim 6: A1 account: "any conflict, docs-only ones included, conflicted again in merge-tree and exited 128 ... The block now takes merge-tree's conflicted paths (`--name-only --no-messages`) and exits 1 only when one lies outside `docs/` ... Probed: a modify/delete conflict the loop kept would pass a check that read only the tree (exit 0), so the path filter, not the conflict markers, is the guard."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old command's 128 on a resolved docs-only conflict, the new block's exit on conflicted paths in and out of `docs/` (content, binary, modify/delete, rename/rename, rename/delete), and the no-filter mutant's exit 0 on a kept modify/delete conflict. Does not establish behavior under merge drivers or attributes in the checkout (S1-scoped, rubric C10).

- The old command, rerun on the S3 repo, gives `fatal: bad revision '<tree>\n100644 ... 1 docs/x.md ...'` and `old command (docs-only conflict, resolved): exit 128` (`FC2/oldcmd-out.txt`).
- The new block: S3 docs content conflict `exit 0`, S6b docs binary conflict `exit 0`, S7c docs rename/delete `exit 0`, S6 code binary conflict `exit 1`, S7 code rename/rename `exit 1`, and S8 `Docs/` (capitalised) conflict `exit 1`. The filter is case-sensitive, as `:(top,exclude)docs/` is on this filesystem.
- Modify/delete kept by the loop: `S5: exit 1`, and `S5-mutant-nofilter: exit 0`, because the tree merge-tree writes keeps the modified file (`FC2/probe-out.txt`).
- On git 2.39.5, `--name-only` lists a conflicted path once, not once per stage. The S3 raw output is `<tree>` then `docs/x.md`, against three stage lines (`1`, `2`, `3`) without `--name-only`.

**Evidence:** `workflows/review-fix-loop.md:36-37`, `FC2/probe-out.txt` (S3–S8), `FC2/oldcmd-out.txt`

---

## Claim 7: A2: "merging `REVIEWED` with the current main failed a gap fix that did not merge main once main moved code. The block merges `REVIEWED` with `git merge-base HEAD refs/heads/main`"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old and new outcomes for a gap fix with no merge after main moved code. Does not establish behavior when the merge base is undefined: no `refs/heads/main` fails closed (S11, exit 128).

The old command gives `old command (gap fix no merge, main moved code): exit 1` (`FC2/oldcmd-out.txt`). The new block gives `S2: exit 0`, and the `refs/heads/main` mutant gives `S2-mutant-mainref: exit 1` (`FC2/probe-out.txt`). The block text is `"$(git merge-base HEAD refs/heads/main)"` (`workflows/review-fix-loop.md:36`).

**Evidence:** `workflows/review-fix-loop.md:36`, `FC2/oldcmd-out.txt`, `FC2/probe-out.txt`

---

## Claim 8a: A3, mechanism: "The block reads it from the rubric's `Loop closed at` line and requires it to be an ancestor of HEAD. A wrong sha written into the rubric itself is not caught"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers reading `REVIEWED` from the rubric, the ancestor check, and the admitted gap: a rubric naming HEAD after a code edit exits 0. Does not establish the doc's reason for accepting the gap (Claim 8b).

Executed outcomes: `S9f-not-ancestor: exit 1`, `S9h-HEAD-itself-after-code-edit: exit 0`, `S9a-no-line: exit 1`, and two identical lines `exit 1`. The `REVIEWED` value then holds a newline: `fatal: Not a valid object name <sha>\n<sha>`. The other cases: CRLF `exit 1`, bogus sha `exit 1`, short 8-hex sha `exit 0`, a blob sha `exit 1`, and `RUBRIC` unset `exit 1` (`FC2/probe-out.txt`).

**Evidence:** `workflows/review-fix-loop.md:35`, `FC2/probe-out.txt` (S9a–S9k, S12)

---

## Claim 8b: "that slip already narrows the next review's range, so it predates this change"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:34`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what a `Loop closed at` line's sha controls in code-review Step 1 and elsewhere outside review artifacts. Does not establish the effect of a wrong `Commit:` stamp, which does set the range but is not what the block reads.

A `Loop closed at` line forces full-branch scope whatever its sha:

```text
# skills/code-review/SKILL.md:121-123
If that file carries a `Loop closed at <sha>` line under
its `Commit:` line, the previous loop has ended and this pass starts a new one: use full-branch
scope, ...
```

The workflow says the same: "a `Loop closed at` line resets the review range" (`workflows/review-fix-loop.md:30`). No code reads the sha except this block. That is paraphrased, with no quote available, because it is a claim of absence, from the `rg` in Claim 2b. So a wrong sha did not narrow any range before this change, and the exposure it opens (S9h: exit 0 after an unreviewed code edit) comes with this change. The precise version: "a wrong sha on that line is not caught; before this change nothing read it". A reader who accepts the gap because "it predates this change" is misled.

**Evidence:** `skills/code-review/SKILL.md:113-130`, `workflows/review-fix-loop.md:30,35`, `FC2/probe-out.txt` (S9h)

---

## Claim 9: "A4, A5: the pass writes `Cap-exempt: <REVIEWED sha>, exit 0` in its commit body; "the gate" became "the merge gate"."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:35`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that both edits are in the workflow paragraph. Does not establish that "merge gate" is the sources' own name (Claim 20) or that anything parses `Cap-exempt:`. Nothing does: it is a record.

`workflows/review-fix-loop.md:41` reads "writes `Cap-exempt: <REVIEWED sha>, exit 0` in the commit body", and `:32` reads "a failure-pattern gap the merge gate named". The bats sentence case pins the first (`test/skills/review-fix-discipline.bats:76`).

**Evidence:** `workflows/review-fix-loop.md:32,41`, `test/skills/review-fix-discipline.bats:76-77`

---

## Claim 10: "Moving the block into the gate (`scripts/build-loop.sh`, security finding 1's first remedy) is out of this brief's scope ("no gate change is needed"). Instead the bats case runs the workflow's own block in a scratch repo"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:36`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the brief quote, the security report's remedy, and the run case extracting and running the block from `$LOOP` in a `BATS_TEST_TMPDIR` repo under the default environment. Does not establish isolation when a `GIT_DIR` is inherited (Claim 26), so the H3 "hermetic" reading holds only for a run with no `GIT_DIR` set.

The brief at 47cabb98, line 35, reads "`scripts/build-loop.sh` and other gate code: no gate change is needed." Security finding 1's recommendation reads "compute the exemption in a script ... The best home is the gate's own copy, `build-loop.sh --status/--check`" (`docs/reviews/security-review-2026-12-01-auto-send-back.md`, Finding 1). The bats helper extracts from `$LOOP` (`test/skills/review-fix-discipline.bats:83-88`). The mutants on temp copies of `workflows/review-fix-loop.md` change the run case's outcome (`FC2/mut-out.txt`), so the test reads the prose block.

**Evidence:** `git show 47cabb98:docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md` line 35, `test/skills/review-fix-discipline.bats:83-96`, `FC2/mut-out.txt`

---

## Claim 11: "`REVIEWED` is the `Loop closed at` sha in the loop's rubric (code-review Step 1); with no such line the block exits 1."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the exit code when the line is missing. Does not establish which file the loop sets `RUBRIC` to: that is prose, per Step 1's "loop's rubric" definition.

`S9a-no-line: exit 1`. With no line, `REVIEWED` is empty and `git merge-base --is-ancestor "" HEAD` fails, giving `fatal: Not a valid object name` and then `|| exit 1` (`FC2/probe-out.txt`).

**Evidence:** `workflows/review-fix-loop.md:35`, `FC2/probe-out.txt`

---

## Claim 12: "Pins: two cases ... one that runs the block (seven outcomes). Mutants checked: without the path filter, with `refs/heads/main` for the merge base, and without the ancestor check, the run case fails."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count of seven `check` outcomes and the three named mutants, plus three more (no `^docs/` filter, no bash block, a diff forced to 0), each failing the run case. Does not establish coverage of rename, binary or `Docs/` cases, which the probe covered and the test does not.

The run case calls `check` seven times: lines 112, 118, 121, 126, 131, 134 and 138 (`test/skills/review-fix-discipline.bats`). Each mutant fails `not ok 6` at the case its fix guards: nofilter at `:131` "a modify/delete conflict kept by the loop exited 0", mainref at `:112` "docs-only gap fix without a merge: exit 1, want 0", and noanc at `:138` "a REVIEWED that is not an ancestor of HEAD exited 0". The extra mutants fail at `:118`, `:94` and `:121`. The unmutated control copy has no `not ok` line (`FC2/mut-out.txt`).

**Evidence:** `test/skills/review-fix-discipline.bats:90-139`, `FC2/mutants.sh`, `FC2/mut-out.txt`

---

## Claim 13: "the merge gate's own checks still run on the new tip"; "the merge gate's self-merge path floor still bounds it (security finding 2)"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:47-48`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that dev-cycle step 7 gates a new tip (only a tip already sent back skips the gate) and that security finding 2 names the path floor. Does not establish what the floor refuses, which comes from the security report's read of the gate code, not re-read here.

Dev-cycle reads "A tip already sent back is never gated again (the rule above): it is only re-dispatched" (`skills/dev-cycle/SKILL.md:815-816`), so the gate checks the send-back pass's new commit like any ready tip. The security report reads "bounded only by the gate's path floor" (`docs/reviews/security-review-2026-12-01-auto-send-back.md`, Finding 2, Recommendation).

**Evidence:** `skills/dev-cycle/SKILL.md:796-816`, `docs/reviews/security-review-2026-12-01-auto-send-back.md` (Finding 2)

---

## Claim 14: "`bats test/skills/review-fix-discipline.bats`: 7/7 pass."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the suite at 2e41610f in this sandbox. Does not establish a pass under an inherited `GIT_DIR` (Claim 26): it also passes then, but it writes to the wrong repository.

Command: `bats test/skills/review-fix-discipline.bats`. It ran in the worktree root, exited 0, at 2026-12-02T06:20:20Z. Output: `1..7` then `ok 1` … `ok 7` (`FC2/bats-run.txt`).

**Evidence:** `FC2/bats-run.txt`, `FC2/bats-ts.txt`

---

## Claim 15: "# The bash block under the send-back paragraph, run as the loop runs it."

**Location:** `test/skills/review-fix-discipline.bats:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the awk program extracts the first `bash` fence after the paragraph's first sentence and that the case runs it with `bash` and `RUBRIC` exported, as `:32` prescribes. Does not establish what happens if a second `bash` fence appears between the sentence and this block (none does now).

```bash
# test/skills/review-fix-discipline.bats:83-88
sendback_block() {
  awk '/A send-back with an unchanged code diff needs no cap decision/ { on = 1 }
       on && /^```bash$/ { inb = 1; next }
       inb && /^```$/ { exit }
       inb' "$LOOP"
}
```

The test then runs `export RUBRIC="$repo/docs/reviews/rubric.md"` (`:106`) and `check() { rc=0; bash "$blk" >/dev/null 2>&1 || rc=$?; }` (`:107`). The extraction gives exactly the four lines `:35-38` (`FC2/block.sh`, produced by the same awk program).

**Evidence:** `test/skills/review-fix-discipline.bats:82-107`, `workflows/review-fix-loop.md:32-39`, `FC2/block.sh`

---

## Claim 16: Run-case comments and fail messages for outcomes 1–6

**Location:** `test/skills/review-fix-discipline.bats:109-134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each comment and `fail` message describes the setup before it: the docs gap fix with no merge after main moved `m.txt`, the clean merge then docs-only conflict resolved ours, the code edit, the `a.txt` code conflict resolved ours, the modify/delete of `k.txt` kept, and the rubric with no line. Does not establish outcome 7 (Claim 17).

The traced setups, each matching its message:
- `:110-112`: main appends to `m.txt`, the branch edits only `docs/x.md`, then `"docs-only gap fix without a merge"`.
- `:114-118`: `git merge -q --no-edit main` (clean), main appends to `docs/x.md`, the conflicting merge is resolved with `--ours docs/x.md`, then `"docs-only conflict"`.
- `:120-121`: `printf 'z\n' >> m.txt`, then `"a code edit after review"`.
- `:123-126`: main appends to `a.txt`, conflict, `--ours a.txt`, then `"a code conflict resolved by the loop"`.
- `:128-131`: main drops `ma` and `git rm`s `k.txt`, which the branch modified; `git add k.txt` keeps it; then `"a modify/delete conflict kept by the loop"`.
- `:133-134`: `printf 'Commit: x\n' > "$RUBRIC"`, then `"a rubric with no Loop closed at line"`.

Each mutant in Claim 12 fails at the message its fix guards, which confirms each case exercises what its message names (`FC2/mut-out.txt`).

**Evidence:** `test/skills/review-fix-discipline.bats:96-134`, `FC2/mut-out.txt`

---

## Claim 17: "# A sha off this branch whose code matches HEAD (a docs-only commit on a side branch)."

**Location:** `test/skills/review-fix-discipline.bats:135`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what `:136` builds and that the case tests the ancestor check. Does not establish anything about a real docs-only side-branch commit, which would also differ from HEAD under `docs/`.

```bash
# test/skills/review-fix-discipline.bats:136-138
  local side; side=$(git commit-tree -p HEAD -m side "$(git rev-parse 'HEAD^{tree}')")
  printf 'Loop closed at %s\n' "$side" > "$RUBRIC"
  check; [ "$rc" -ne 0 ] || fail "a REVIEWED that is not an ancestor of HEAD exited 0"
```

"Off this branch" and "code matches HEAD" are right, and the noanc mutant fails here (Claim 12). The parenthetical is loose. The commit is an empty child of HEAD (its tree is HEAD's tree), so it changes nothing, under `docs/` or anywhere else, and no ref points at it, so it is on no branch. The precise version: "an unreferenced child of HEAD with HEAD's tree".

**Evidence:** `test/skills/review-fix-discipline.bats:135-138`, `FC2/mut-out.txt`

---

## Claim 18: The run case is hermetic with respect to network tools

**Location:** `test/skills/review-fix-discipline.bats:90-139`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the case spawns only `git`, `bash`, `awk` and coreutils, with no `claude`, `curl`, `gh` or `wget`, and that the repo's hermeticity lint passes. Does not establish isolation from the caller's git environment (Claim 26), and `scripts/confine-tests.sh` could not run (pass 1: no confinement primitive).

The case's commands are `awk`, `git init/config/add/commit/checkout/merge/reset/rm/commit-tree/rev-parse`, `printf`, `mkdir` and `bash "$blk"`, and the block itself calls `sed`, `git`, `grep`, `head` and `printf`. That is paraphrased, with no quote available, because the claim covers the absence of network tools across 50 lines. `scripts/hermeticity-lint --root .` gives `159 test file(s) checked, no unstubbed network spawns.` and exit 0 (`FC2/lint.txt`).

**Evidence:** `test/skills/review-fix-discipline.bats:90-139`, `FC2/lint.txt`

---

## Claim 19: Links `[auto send-back](../skills/dev-cycle/SKILL.md#7-collect)` and `[code-review Step 1](../skills/code-review/SKILL.md#step-1-determine-scope)`, and "for a conflict with the default branch or a failure-pattern gap"

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that both anchors match headings (by GitHub's slug rule) whose sections hold what the paragraph uses them for: the auto send-back rule and its two refusal reasons, and the definition of "the loop's rubric" and `Loop closed at`. Does not establish that any renderer or link checker in the repo validates the anchors.

- `skills/dev-cycle/SKILL.md:790` is `### 7. Collect`, which slugs to `7-collect`. Within it, `:807-810` reads "**Auto send-back** (no owner entry). A ready branch refused below for a conflict with the default branch (`conflicts with the default branch`), or for failure-pattern gaps ... goes straight back to its loop".
- `skills/code-review/SKILL.md:95` is `### Step 1: Determine scope`, which slugs to `step-1-determine-scope`. `:113` reads "The loop's rubric is the file with the latest date in its name among those whose name is exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`", and `:127-128` reads "it adds `Loop closed at <reviewed HEAD sha>` under the rubric's `Commit:` line".

**Evidence:** `skills/dev-cycle/SKILL.md:790,807-830`, `skills/code-review/SKILL.md:95,113-130`

---

## Claim 20: "a failure-pattern gap the merge gate named"

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether dev-cycle step 7 or `scripts/build-loop.sh` call this check "the merge gate". Does not establish that a reader would mistake the referent, since the gate that refuses with `failure-pattern gaps` is unambiguous in context.

The referent is right (the `build-loop.sh --check` gate whose `refuse` line step 7 reads), but neither source uses the name. Dev-cycle step 7 says "the gate": "so the gate is not run on it again" (`skills/dev-cycle/SKILL.md:804`) and "Sent back for you: the gate refused TIP" (`:1209`). `build-loop.sh` says `#   --check   the gate (D7)` (`scripts/build-loop.sh:335`), with the trailer `Build-loop-gate: STEM` (`:510`). That is paraphrased, with no quote available, because the claim covers absence: `rg -n -i 'merge gate' skills/dev-cycle/SKILL.md scripts/build-loop.sh` has no hit. Step 7's `merge-gate-STEM-SHA12` slug (`skills/dev-cycle/SKILL.md:864`) means a merge touching the gate's own code, a different sense. The precise version: "the gate (`build-loop.sh --check`) named".

**Evidence:** `skills/dev-cycle/SKILL.md:804,864,1209`, `scripts/build-loop.sh:335,510`

---

## Claim 21: "if this block, run with `bash` and `RUBRIC` set to the loop's rubric ..., exits 0" / "It exits 0 when, outside `docs/`, the tip is the reviewed tip plus what the default branch brought in and every conflict lay under `docs/`. ... Any other exit, a missing `Loop closed at` line's included, means the cap decision comes first."

**Location:** `workflows/review-fix-loop.md:32-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exit 0 ⇔ (`REVIEWED` from `$RUBRIC` is an ancestor of HEAD) ∧ (no path conflicted by merge-tree(merge-base(HEAD, `refs/heads/main`), `REVIEWED`) lies outside `docs/`) ∧ (HEAD's tree equals that merge's tree at every path outside `docs/`), across 30 scenarios, from the root or a subdirectory with an absolute `RUBRIC`. Does not establish: behavior with a remote-only or non-`main` default branch (fails closed, S11); quoted unusual-character paths (by reading: merge-tree quotes them, so they fail the `^docs/` match and the check fails closed, not probed); a relative `RUBRIC` from a subdirectory (fails closed, S10b); or what "the loop's rubric" holds when the loop ended on a CONDITIONAL PASS with no `Loop closed at` line (then exit 1).

Executed outcomes (`FC2/probe-out.txt`):
- **Exit 0:** S1 clean merge plus a docs edit, S2 gap fix with no merge after main moved code, S3 docs content conflict, S6b docs binary conflict, S7b main's rename `docs/x.md→src/x.md` merged cleanly, S7c docs rename/delete conflict, S9d short sha, S9g HEAD itself with no edit, S10a subdirectory with absolute `RUBRIC`, and S10c root with relative `RUBRIC`.
- **Non-zero:** S4 and S4b code conflict (ours, combined), S5 modify/delete, S6 code binary conflict, S7 code rename/rename, S8 `Docs/` conflict, S9a no line, S9b two lines, S9c CRLF, S9e bogus sha, S9f non-ancestor, S9j code edit, S9k `RUBRIC` unset, S10b relative `RUBRIC` in a subdirectory, S11 no `refs/heads/main` (exit 128), and S12 a blob sha.
- **`out=$(...)` failure fails closed.** When `git merge-base` or `git merge-tree` errors (S11: `merge-tree:  - not something we can merge`), `out` is empty. Line 3's `grep -qv` then finds nothing, and line 4 runs `git diff --quiet "" HEAD`, which gives `fatal: bad revision ''`, exit 128.
- One case exits 0 for a reason the sentence does not name. A rubric line naming HEAD after an unreviewed code edit exits 0 (S9h). That is within the sentence's terms, because `REVIEWED` is then HEAD. The research doc owns this gap (Claim 8b).

**Evidence:** `workflows/review-fix-loop.md:32-41`, `FC2/block.sh`, `FC2/probe.sh`, `FC2/probe-out.txt`

---

## Claim 22: "and proceeds to Phase 2 of pr-prep"

**Location:** `workflows/review-fix-loop.md:41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the wording matches the file's exit conditions. Does not establish whether Phase 2 is the right next step for a send-back.

Exit condition 1 reads "Proceed to Phase 2 of pr-prep." (`workflows/review-fix-loop.md:59`), and condition 2 reads "proceed to Phase 2" (`:60`). The heading `### Phase 2: Packaging` is at `workflows/pr-prep.md:297`.

**Evidence:** `workflows/review-fix-loop.md:59-60`, `workflows/pr-prep.md:297`

---

## Claim 23: Commit 2e41610f body: "The one-line merge-tree command could never pass a conflict send-back, failed a gap fix that did not merge main, and took a hand-typed REVIEWED. The block reads REVIEWED from the rubric, requires it to be an ancestor of HEAD, merges it with the main commit HEAD holds, and lets only conflicts under docs/ through. The bats case runs the block."

**Location:** commit `2e41610f` message, body lines 3–7
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each clause against the old command (`FC2/oldcmd-out.txt`) and the new block (`FC2/probe-out.txt`). Does not establish anything about commits outside this range.

All clauses hold except one, which is missing a qualifier. The old command failed a gap fix with no merge only once main had moved code: in S2, main moved `m.txt` and the old command exited 1. With main unmoved, its merge-tree of `REVIEWED` with main is `REVIEWED`'s tree and a docs-only gap fix passes. That is paraphrased, with no quote available, because it is inferred from the merge-tree semantics, and pass 1's report recorded the same as claim 3b. The precise version: "failed a gap fix that did not merge main once main moved code", which is how the research doc's A2 line words it.

**Evidence:** `git show 2e41610f` (message), `FC2/oldcmd-out.txt`, `FC2/probe-out.txt`

---

## Claim 24: "Size: 89 code lines against main"

**Location:** commit `2e41610f` message, body line 9
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers pr-prep step 1a's count (`workflows/pr-prep.md:91`) for `main...2e41610f`. Does not establish the size gate's verdict, which holds either way (~800 limit). This is a record finding about an unmerged commit message.

Command: `git diff --numstat main...2e41610f -- ':(top)' ':(top,exclude)docs/' | awk '{ n += $1 + $2 } END { print n+0 }'`. It ran in the worktree root, exited 0, at 2026-12-02T06:22:56Z, and printed `70 0 test/skills/review-fix-discipline.bats`, `11 0 workflows/review-fix-loop.md` and `81` (`FC2/size.txt`). `main..2e41610f` also gives 81: main's tip, 70cf29cb (21:55), predates the commit (22:15), so main had not moved. The count is 81, not 89.

**Evidence:** `workflows/pr-prep.md:91`, `FC2/size.txt`

---

## Claim 25: Commit 2e41610f Notes: "the gate-script remedy for security finding 1 is out of the brief's scope; the bats case tests the prose block in place instead."

**Location:** commit `2e41610f` message, Notes line
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the brief's scope line and the test's in-place extraction. Does not judge the scope call.

The brief at 47cabb98, line 35, reads "`scripts/build-loop.sh` and other gate code: no gate change is needed." The test extracts from `"$LOOP"` (`test/skills/review-fix-discipline.bats:83-88`; Claim 15).

**Evidence:** `git show 47cabb98:docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md` line 35, `test/skills/review-fix-discipline.bats:83-88`

---

## Submitted Claims

## Claim 26: "The test ... cannot touch the worktree's git state."

**Submitted by:** review orchestrator (pass 2 brief, claim 5; the research doc's "(S4, H3)" at `:36` implies the same)
**Location:** `test/skills/review-fix-discipline.bats:96-104`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the run case under an inherited `GIT_DIR`, the case `test/hooks/hermetic-git.bash` names ("a run from a git hook, say"). Under the default environment (no `GIT_DIR`, as in this sandbox and as no installed git hook runs bats today), the case does keep to `BATS_TEST_TMPDIR`, and the worktree's status was unchanged across all runs. Not probed: `GIT_INDEX_FILE` or `GIT_WORK_TREE`, or a global `core.hooksPath` or `commit.gpgsign`.

```bash
# test/skills/review-fix-discipline.bats:101-104
  repo="$BATS_TEST_TMPDIR/r"
  git init -q -b main "$repo"
  cd "$repo" || return 1
  git config user.email t@t; git config user.name t
```

The case does not clear git's local env vars. The repo's own helpers do: `unset $(git rev-parse --local-env-vars)` (`test/hooks/hermetic-git.bash:39`, and `test/lib/build-loop-fixtures.bash:15`, whose comment at `:11` reads "An inherited GIT_DIR (a run from a git hook, say) would send every ...").

The probe ran the case from a temp copy with `GIT_DIR` pointing at a scratch "outer" repo that held 1 commit on `main`. Bats passed (`ok 1`). Afterwards the outer repo held 10 commits, branches `feat main`, and HEAD `refs/heads/feat`. The fixture's `init`, `gap`, `md`, `rmk` and `res` commits went into it, and the case's `git reset -q --hard HEAD~1` on `main` (`:128`) ran against it (`FC2/gitdir.trez/bats-gitdir.txt`; the outer repo's state after the run is in `FC2/gitdir.trez/outer-after.txt`). Run that way from inside the worktree, the case would commit to, move branches of, and hard-reset the worktree's repository.

**Evidence:** `test/skills/review-fix-discipline.bats:96-139`, `test/hooks/hermetic-git.bash:13-15,39`, `test/lib/build-loop-fixtures.bash:11-15`, `FC2/gitdir.trez/bats-gitdir.txt`, `FC2/gitdir.trez/ts.txt`, `FC2/gitdir.trez/outer-after.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2b** (`docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:23`): "a wrong rubric line predates this change" is false. Nothing read the `Loop closed at` sha before this block, so the exposure is new. Reword the note, or close the exposure.
- **Claim 8b** (`docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:34`): "that slip already narrows the next review's range" is false. The line forces full-branch scope whatever its sha (`skills/code-review/SKILL.md:121-123`), and a rubric line naming HEAD after a code edit exits 0 (S9h).
- **Claim 24** (commit `2e41610f`): pr-prep 1a's count is 81 code lines, not 89.
- **Claim 26** (`test/skills/review-fix-discipline.bats:96-104`, submitted): under an inherited `GIT_DIR`, the run case commits to and hard-resets that repository. The repo's `unset $(git rev-parse --local-env-vars)` pattern (`test/hooks/hermetic-git.bash`) is absent.

### Stale
- **Claim 3** (`docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:56-57`): both Confirmed Good rows describe 91cea010's command and its string pin, which 2e41610f replaced. A docs-only conflict now exits 0 by design, and the run case, not a string grep, now catches a removed block.

### Mostly Accurate
- **Claim 17** (`test/skills/review-fix-discipline.bats:135`): the side commit is an empty, unreferenced child of HEAD, not "a docs-only commit on a side branch".
- **Claim 20** (`workflows/review-fix-loop.md:32`): neither dev-cycle step 7 nor `build-loop.sh` calls it "the merge gate". They say "the gate" (`--check`), and step 7's `merge-gate-` slug means something else.
- **Claim 23** (commit `2e41610f`): "failed a gap fix that did not merge main" needs "once main moved code".

### Unverifiable
- None.

---

## Goal-Alignment Note

**Success criterion (verbatim):** a report saved to docs/reviews/code-fact-check-report.md in the worktree (overwrite pass 1's), structured per the code-fact-check skill, header including `**Commit:** 2e41610f` and `**Replication:** k=1 (loop pass, decision 031)`.

**Answered:**
- The report is saved at this path and overwrites pass 1's. It is structured per the skill, with the seven mandatory fields plus `Legibility-target` on each claim, and the header carries both required lines.
- The six claim groups the brief named are covered:
  1. The block's exit semantics (Claim 21) were executed across 30 scenarios. These include every case the brief listed: clean merge, gap fix with no merge, docs and code conflicts, modify/delete, binary, rename, missing and multiple lines, non-ancestor sha, HEAD as `REVIEWED`, subdirectory, relative `RUBRIC`, and the `--name-only` format (once per path) with `Docs/` case-sensitivity. The `out=$(...)` failure case fails closed.
  2. Both links resolve (Claim 19).
  3. "Phase 2" matches (Claim 22). "Merge gate" is not the sources' term (Claim 20).
  4. In the research doc's iteration-1 section, all claims hold (Claims 6, 7, 8a, 9, 10, 11, 12 and 14, including the modify/delete probe, the three named mutants, 7/7 and seven outcomes) except 8b.
  5. The bats comments and messages are Claims 15–17, hermeticity is Claim 18, and the worktree-state claim is Claim 26.
  6. The commit message is Claims 23–25. The rubric's Fixed notes are Claims 1, 2a, 2b and 3.

**Out of scope:**
- Pass 1's agent reports other than the rubric.
- Commit 91cea010, which is context.
- Whether the design choices are right: Phase 2 as the next step, keeping the check in prose rather than in the gate, and the S9h exposure's severity, which is for the security critic.
- Findings needing a hostile author (S1).

**Escalate:**
- Claim 8b and 2b's mechanism: the accepted residual "a wrong sha in the rubric" is a new exposure, not a pre-existing one. This bears on rubric A3's Fixed status, and the orchestrator should weigh it with the security critic.
- Claim 26: the run case lacks the repo's own `GIT_DIR` guard (`test/hooks/hermetic-git.bash`).

**Questions/Decisions:**
- Claim 8b may qualify for `docs/reviews/hallucination-patterns.md`: it describes a behavior that does not exist, a `Loop closed at` sha narrowing the review range. It was not appended, because this brief allows writing only this file. The orchestrator can append it if it agrees.
