Commit: 72bc6a96

# Code Fact-Check Report

**Repository:** /workspace (claude-workflows), worktree `/workspace/.worktrees/wt-2026-12-01-live-verify-hook-says-what-it-sees`
**Scope:** branch `docs/live-verify-hook-says-what-it-sees`, full branch `git diff a54d6b0e..72bc6a96` excluding `docs/reviews/`: `hooks/live-verify-gate.sh` (comment lines), `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`, and the commit messages of 9e59f2cf, d5070e26, caa4a100, 72bc6a96 (127bf0c1's known wrong reason is not re-reported)
**Checked:** 2026-12-02 (UTC; probes 07:32 to 07:35Z)
**Commit:** 72bc6a96
**Replication:** final confirming pass, replicate r2 of k=3
**Total claims checked:** 32
**Summary:** 27 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim matches a logged pattern. One new near-miss: the hook's pattern comment calls `-cKEY=VALUE` a git option, and git 2.39.5 rejects that spelling (Claim 28b). It is Mostly accurate, not Incorrect, so it is not logged here. This pass was told to edit no file but this report, so the log was not touched either way.

Execution provenance. Each executed claim names its command. The cwd is the worktree unless the claim says otherwise. Raw output is in the scratch dir `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-live-verify-hook-says-what-it-sees/fcF2/` (called SCRATCH below):
- `SCRATCH/probe.sh` → `SCRATCH/probe-out.txt`. This is a hook probe in a fresh `mktemp -d` fixture built the way the suite's `make_repo` builds one, with `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1` and `GIT_CEILING_DIRECTORIES` set. It ran at 2026-12-02T07:34:47Z and exited 0. Groups A to G below refer to sections of that output.
- `timeout 600 bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats test/hooks/hermetic-git.bats test/link-claude-home-wiring.bats` → `SCRATCH/bats4.txt`. Exit 0, 1..89, 89 ok, 0 not ok. 07:32:04Z to 07:32:50Z.
- `timeout 300 scripts/hermeticity-lint --root .` → `SCRATCH/lint.txt`. Exit 0, 07:32Z.
- The comment-only pipeline (Claim 7) → `SCRATCH/comment-only.txt`. 0 bytes; rg's exit 1 means no match. 07:32:04Z.
- `timeout 60 scripts/confine-tests.sh --probe` → `SCRATCH/confine.txt`. Exit 3, 07:35:24Z.
- `grep -inE 'live-verify|trailer|hook.*(cwd|directory)|git -C' docs/failure-patterns.md` → `SCRATCH/fp.txt`. Exit 1, 0 bytes, 07:35:24Z.
No process was left running (`jobs -p` printed nothing after each probe).

---

## Claim 1: "Its section 2 and the tests pin: with the hook outside DIR, `git -C DIR commit` and `cd DIR && git commit` are not seen (exit 0 from a non-repository, the other repository's index judged from a second repository); `git -C SUBDIR commit` and `cd SUBDIR && git commit` inside the hook's repository are seen."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:11`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nine KNOWN GAP and control cases and the "not a gap" case in `test/hooks/live-verify-gate.bats`, plus section 2 of the 11-25 research doc. It does not establish anything about linked worktrees, which no test pins (see Claim 23).

The test file pins these cases. Its four "not seen" cases are named, for example, `@test "KNOWN GAP: git -C REPO commit, hook run from a directory that is no repository: not seen (exit 0 today; the header promises 2)"` (`test/hooks/live-verify-gate.bats:580`). The wrong-index case is `"KNOWN GAP: the hook judges the index of the repository it runs in, so a commit of no gated file elsewhere is blocked (exit 2 today ...)"` (`:649`). The subdirectory case is `"not a gap: a commit made from a subdirectory of the repository the hook runs in is seen (cd SUBDIR && git commit, git -C SUBDIR commit)"` (`:674`). All 89 cases in the four suites pass (`SCRATCH/bats4.txt`). Section 2's table in the 11-25 doc lists the same rows: `| 9 | both forms, REPO has only src/a.txt staged | second repository with a gated file staged | no | exit 0 | exit 2, naming the second repository's file | wrong index |` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:54`).

**Evidence:** `test/hooks/live-verify-gate.bats:580-686`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:37-64`, `SCRATCH/bats4.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "the header (lines 1 to 51) said what it enforces and where it reads `-F` files, but not which commits it never sees"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's header at a54d6b0e. It does not establish anything about the code below the header.

At a54d6b0e the header ended at `# project directory). Disable with CC_LIVE_VERIFY_GATE_DISABLE=1.` (line 51). Line 52 was blank and line 53 was `# No \`set -e\`...`, as the diff hunk `@@ -49,6 +49,30 @@` shows. No header line before 51 named the hook's working directory or the forms it misses (paraphrased — no quote available because the claim is about the absence of text across 51 lines).

**Evidence:** `git diff a54d6b0e..72bc6a96 -- hooks/live-verify-gate.sh`, `hooks/live-verify-gate.sh:1-51`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Other suites naming the hook (`test/scripts/live-verify-trailer-scan.bats`, `test/hooks/hermetic-git.bats`, `test/link-claude-home-wiring.bats`) do not pin the forms."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:13`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which files name the hook and whether they feed the hook a `-C`/`cd` commit payload. It does not establish what those suites do pin.

`rg -l 'live-verify-gate' test/` returns exactly these three files plus `test/hooks/live-verify-gate.bats`. None of the three feeds the hook a `git -C`/`cd DIR &&` commit payload. Their `git -C` hits are fixture setup, for example `git -C "$V" -c user.name=v ... commit -q --allow-empty -m only` (`test/hooks/hermetic-git.bats:63`).

**Evidence:** `test/hooks/hermetic-git.bats:63`, `test/scripts/live-verify-trailer-scan.bats:288-297`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "a linked worktree nested below the hook's directory, the build-loop layout, is not seen"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `cd NESTED_WT && git commit` and `git -C NESTED_WT commit` with the hook at the main worktree's top. It does not establish behaviour when the hook's own directory is the nested worktree; there the hook sees the commit (probe group A, third line).

Probe group A, with a gated file staged only in `.wt/w1` (a linked worktree of `repo`) and the hook run from `repo`: `cd .wt/w1 && git commit -m x ... -> exit 0` and `git -C .wt/w1 commit -m x ... -> exit 0`. The same commit with the hook run from `w1` gave `exit 2 devcontainer-config/egress/base.txt`. The cause is that the hook reads `files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0` (`hooks/live-verify-gate.sh:99`) in its own directory. Build loops do use this layout: the worktree under review is `/workspace/.worktrees/wt-...`, nested below `/workspace`.

**Evidence:** `hooks/live-verify-gate.sh:96-104`, `SCRATCH/probe-out.txt` (group A)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "Failure-pattern grep: no matches found (`grep -inE 'live-verify|trailer|hook.*(cwd|directory)|git -C' docs/failure-patterns.md`)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that exact grep. It does not establish whether a broader grep (the 11-25 doc's grep found FP-062 and FP-076) would bear on this change.

Command: `grep -inE 'live-verify|trailer|hook.*(cwd|directory)|git -C' docs/failure-patterns.md`, cwd the worktree. Exit 1 with empty output at 2026-12-02T07:35:24Z.

**Evidence:** `SCRATCH/fp.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "The scan suite pins a digest of the hook's code lines, so any non-comment edit to the hook turns it red."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the digest's filter in the scan suite. It does not establish anything about the scan script's own reading of the patterns.

The digest is taken as `grep -vE '^[[:space:]]*(#|$)' ... | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin` (`test/scripts/live-verify-trailer-scan.bats:295`). So two kinds of non-comment edit leave it unchanged: blank-line edits, and edits to the values of the two pattern lines `enforcement=` and `host_tools=`. A precise version would say "any edit to a non-comment, non-blank line other than the two pattern values". The research doc's own Verification bullet (line 31) already says this precisely.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`
**Legibility-target:** for-author

---

## Claim 7: "Comment-only check: `git diff -U0 a54d6b0e -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` prints nothing ... No changed file is one the hook gates ... The comment-only check shows the edit cannot move ... [the] digest"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook diff at 72bc6a96 (a clean worktree), which file paths the gate's patterns match, and the digest. It does not establish that 127bf0c1's message gives the right reason (already recorded).

The pipeline printed nothing at 07:32:04Z (`SCRATCH/comment-only.txt`, 0 bytes). There are 30 changed `#` lines. The branch changes only `hooks/`, `guides/` and `docs/` paths. The gate's patterns are anchored at `^devcontainer-config/`: `enforcement='^devcontainer-config/(Dockerfile|...|egress/)'` (`hooks/live-verify-gate.sh:109`) and `host_tools='^devcontainer-config/(...)'` (`:117`). The digest drops `^[[:space:]]*(#|$)` lines (Claim 6), so `#` lines cannot move it. The digest case also passes (`ok 66 the hook's code is the code the scan was written against`).

**Evidence:** `hooks/live-verify-gate.sh:109,117`, `test/scripts/live-verify-trailer-scan.bats:295-296`, `SCRATCH/comment-only.txt`, `SCRATCH/bats4.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "`bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats test/hooks/hermetic-git.bats test/link-claude-home-wiring.bats`: 89 ok, 0 failures"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four suites at 72bc6a96. It does not establish anything about the rest of the suite.

Command as quoted, under `timeout 600`, cwd the worktree: exit 0 with `1..89`, 89 `ok` and 0 `not ok`, 07:32:04Z to 07:32:50Z.

**Evidence:** `SCRATCH/bats4.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "`scripts/hermeticity-lint --root .`: exit 0." (Verification and Final test gate)

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:33`, `:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at 72bc6a96. It does not establish that the suites are confined (the lint is triage).

`timeout 300 scripts/hermeticity-lint --root .` exited 0 at 07:32Z. Its output ends `NOTE: this is triage, not proof — in-process HTTP is out of scope by design.`

**Evidence:** `SCRATCH/lint.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox at 07:35Z. It does not establish the result on another host.

`timeout 60 scripts/confine-tests.sh --probe` exited 3 with the first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `SCRATCH/confine.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Run at d5070e26 ...: `scripts/run-tests.sh --jobs 4`: exit 0, 3074 ok, 0 not ok (two report-dependent suites not run ...)"; "`scripts/health-check.sh`: exit 0, 'All checks passed.'. During the full test run, `test/scripts/health-check.bats` waited several minutes on the shared lock `/workspace/.git/health-check.lock` ..."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:39-44`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the orchestrator's captured gate logs match the stated numbers and timing. It does not establish a re-run: the full suite and health check were not re-executed, per the brief. The "waited several minutes" detail is not in any log.

These gate results are executable guarantees, so without re-running them the verdict is capped at Unverifiable. The blocker is the brief's instruction not to re-run the full suite (cost). The captured logs agree with every stated number. `runtests.txt` (in the parent scratch dir) ends `ok 3074 untrack of an untracked pair is a no-op ...` and has 3074 `ok` and 0 `not ok` lines. Its first line is `=== NOT RUN: 2 report-dependent suite(s) — no generated reports for their skill ===`, and `runtests.done` holds `exit=0`. `health2.txt` ends `All checks passed.`. The log timestamps (23:22 and 23:29 local) fall after d5070e26 (23:10:24) and before caa4a100 (23:29:59). Since d5070e26, only this doc has changed outside `docs/reviews/` (`git diff --stat d5070e26..72bc6a96 -- . ':!docs/reviews'`: 1 file). The lock path is consistent with `lk="$d/health-check.lock"`, where `d` is `--git-common-dir` (`scripts/health-check.sh:1153-1154`). The two re-runnable parts of this section were executed and pass: Claims 8 and 9.

**Evidence:** parent scratch `runtests.txt`, `runtests.done`, `health2.txt`; `scripts/health-check.sh:1143-1166`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "Its sentence '`hooks/live-verify-gate.sh` refuses the commit otherwise' is true only for commits the hook sees, and build-loop commits are not among them." Suggested wording: "... refuses such a commit when it sees it; it does not see one made from another directory (its header says which), so write the trailer either way ..."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:49`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the factual content of the suggested wording. It does not establish anything about the owner's choice of words. "From another directory" in the suggestion is coarser than the header's "another checkout"; the parenthetical defers to the header.

`CLAUDE.md:11` reads `` `hooks/live-verify-gate.sh` refuses the commit otherwise (log rows 45, 61, 71). `` and the quote is exact. The brief keeps `CLAUDE.md` out of scope: `4. Leave CLAUDE.md's sentence about the hook as it is` (`docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md:21`). For build-loop commits being unseen, see Claims 4 and 20.

**Evidence:** `CLAUDE.md:11`, `docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md:21`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "`guides/cc-isolated-usage.md`'s sentence on host-only tools named three; the hook gates four, with `cc-verify.sh` (added 2026-10-20)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:50`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's regex and the date `cc-verify` entered it. It does not establish that `host_tool_files()` in `cc-isolated.sh` matches (a bats case pins that; it passes in `SCRATCH/bats4.txt`).

The hook has `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:117`). The old guide line was `` (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`) carry `Host-tool-tested:` `` (diff). `git log -G'cc-verify' -- hooks/live-verify-gate.sh` gives `d5fa26c15 2026-10-20 feat(cc-verify): unit 2 of 2 ...`.

**Evidence:** `hooks/live-verify-gate.sh:117`, `guides/cc-isolated-usage.md:974`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "the hook's comment above its commit pattern said it accepts `-c` options; `git -c KEY=VALUE commit` is not matched."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old comment text and the spaced `-c` form. It does not cover the attached form (Claim 28b).

The old comment was `-# Only \`git commit\` (possibly after other commands in a chain, possibly with -C/-c` (diff). Probe group D: `git -c commit.gpgsign=false commit -m x ... -> exit 0` and `git -C . -c a=b commit -m x ... -> exit 0`, with a gated file staged, while `git commit -m x` gave `exit 2`.

**Evidence:** `hooks/live-verify-gate.sh:87-91`, `SCRATCH/probe-out.txt` (group D)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "The host-only tools (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh`) carry `Host-tool-tested:` instead."

**Location:** `guides/cc-isolated-usage.md:973-975`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's `host_tools` regex. It does not establish that the regex's lack of an end anchor (it also gates siblings such as `cc-push.sh.orig`) is mentioned in the guide.

The guide's four names match `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:117`).

**Evidence:** `hooks/live-verify-gate.sh:117`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "it reads only the index of the worktree it runs in" (both guides)

**Location:** `guides/cc-isolated-usage.md:976`, `guides/devcontainer-setup.md:266-267`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which worktree and which git state the hook reads. It does not establish anything about message (`-F`) files, which the hook also reads relative to its own directory.

The point the sentence carries holds: the hook reads its own worktree and no other. "Only the index" is narrower than the code, though. With `-a`/`--all`, the hook also reads that worktree's unstaged tracked changes:
```bash
# hooks/live-verify-gate.sh:99-104
files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0
commit_all=0
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
  files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"
fi
```
A precise version: "it reads only the worktree it runs in (its index, plus unstaged changes for `-a`)". The header's own wording at `:53-54` ("lists the commit's files from the index of the worktree it runs in") has the same simplification. This is low-stakes, because no reader is misled about *which* worktree.

**Evidence:** `hooks/live-verify-gate.sh:96-104`, `hooks/live-verify-gate.sh:137-140`
**Legibility-target:** for-author

---

## Claim 17: "a commit made in another checkout (`git -C DIR commit`, `cd DIR && git commit`) goes unchecked (or is judged by the wrong index)" (both guides)

**Location:** `guides/cc-isolated-usage.md:976-978`, `guides/devcontainer-setup.md:267-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no-repository, second-repository, nested-repository and nested-linked-worktree layouts with the hook at the other checkout's top. It does not establish what Claude Code passes as the hook's directory in every session (the 11-25 doc's section 3 observed this only once).

The bats KNOWN GAP cases pass (Claim 1). Probe groups A, B, C and G agree. A nested linked worktree gave `exit 0` (A). A nested separate repository, `git -C inner commit -m x ... -> exit 0`, was unchecked (B). A commit of only `src/a.txt` in the linked worktree, made while the main worktree had a gated file staged, gave `git -C .wt/w1 commit -m unrelated ... -> exit 2 devcontainer-config/egress/base.txt`, which is the wrong index (C). From a non-repository the hook gave `exit 0` (G).

**Evidence:** `hooks/live-verify-gate.sh:99`, `test/hooks/live-verify-gate.bats:580-672`, `SCRATCH/probe-out.txt` (groups A, B, C, G)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "and so do some commits from the right place" / "some commits from the right place go unchecked too"

**Location:** `guides/cc-isolated-usage.md:978-979`, `guides/devcontainer-setup.md:269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four forms in probe group F and the spaced `-c` form in group D. It does not establish completeness of the misses.

From inside the repository: `git add devcontainer-config/egress/base.txt && git commit -m x ... -> exit 0`, `git commit -m x devcontainer-config/egress/base.txt ... -> exit 0` (path not staged), `git commit -m "docs: the Live-verified: rule" ... -> exit 0` (staged) and `git -c commit.gpgsign=false commit -m x ... -> exit 0` (staged).

**Evidence:** `SCRATCH/probe-out.txt` (groups D, F)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "the [hook's header](../hooks/live-verify-gate.sh) ('WHICH COMMITS IT SEES') names the main ones" / "says what it checks and names the main misses"

**Location:** `guides/cc-isolated-usage.md:979`, `guides/devcontainer-setup.md:270`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the link resolves and that the paragraph exists and names misses without claiming to list them all. It does not establish anything about how a markdown renderer shows a `.sh` link.

From `guides/`, `../hooks/live-verify-gate.sh` resolves to the hook. The hook's header has `# WHICH COMMITS IT SEES. It lists the commit's files from the index of the` (`hooks/live-verify-gate.sh:53`) and calls its right-worktree list `among others` (`:65`), so "names the main" fits.

**Evidence:** `hooks/live-verify-gate.sh:53-75`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "that is how build loops and the dev cycle commit" (guide) / "Build loops and the dev cycle commit this way." (header)

**Location:** `guides/devcontainer-setup.md:268-269`, `hooks/live-verify-gate.sh:64`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the dev cycle's prescribed land-step form and the recorded build-loop layout. It does not establish how every build loop's shell is placed in every session, which was inferred from one session in the 11-25 doc.

The dev cycle prescribes `` `git -C WT -c commit.gpgSign=false commit -q --no-verify -F `` (`skills/dev-cycle/SKILL.md:1126`), which is a `-C` commit into another worktree. Because of its spaced `-c` pair, it is also not matched by the pattern at all (probe group D). That makes it unseen for two reasons, not just "this way". For build loops, the 11-25 doc records `A build loop's shell runs where the orchestrator's sits, which is not the loop's own worktree (in this session it was /workspace for every command)` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:19`). Q-387 says the same in its interim: `which is how every build loop and the dev cycle commit` (`docs/working/watching.md`, Q-387 entry).

**Evidence:** `skills/dev-cycle/SKILL.md:32`, `skills/dev-cycle/SKILL.md:1126`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:19`, `docs/working/watching.md:187-199`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "It lists the commit's files from the index of the worktree it runs in, never from the directory the command names. So it checks a commit only when that commit's worktree is the hook's own: `git commit`, and `git -C SUBDIR commit` or `cd SUBDIR && git commit` with SUBDIR inside that same worktree, are checked (subject to the exceptions below)."

**Location:** `hooks/live-verify-gate.sh:53-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file-listing source and the SUBDIR forms with the hook at the worktree's top. It does not cover the `-a` widening (Claim 16), or a relative SUBDIR when the hook's directory differs from the shell's (the test comment at `test/hooks/live-verify-gate.bats:679-680` notes that limit).

Nothing in the hook reads `-C` or `cd` targets. The file list is `git diff --cached` at `:99`, and the only use of `-C` is inside the recognition regex at `:91` (paraphrased — no quote available because the claim covers the absence of any `-C`/`cd` parsing across the hook's 244 lines). The "not a gap" case exercises `cd devcontainer-config && git commit` and `git -C devcontainer-config commit`, wanting `[ "$status" -eq 2 ]` without the trailer and 0 with it (`test/hooks/live-verify-gate.bats:681-686`). It passes (`SCRATCH/bats4.txt`).

**Evidence:** `hooks/live-verify-gate.sh:91-104`, `test/hooks/live-verify-gate.bats:674-687`, `SCRATCH/bats4.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "A commit in any other checkout ... with DIR in another repository or another worktree (even one nested below the hook's directory), is not checked: from a directory that is no repository the hook exits 0, and from any other checkout (another repository, or another worktree of this one) it judges that checkout's index instead, which can also refuse an unrelated commit"

**Location:** `hooks/live-verify-gate.sh:57-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four outcomes (no repository, other repository, linked worktree, nested) and the false refusal from both another repository and another worktree. It does not establish what directory Claude Code gives the hook in practice.

The behaviour comes from `files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0` (`:99`). Outside a repository that command fails, so the hook exits 0. Probes: group G gave exit 0; groups A and B gave exit 0 for nested worktrees and nested repositories; group C gave exit 2 naming the other index's file, for a linked worktree. The bats case at `:649` pins the false refusal from a second repository.

**Evidence:** `hooks/live-verify-gate.sh:99`, `test/hooks/live-verify-gate.bats:649-672`, `SCRATCH/probe-out.txt` (groups A, B, C, G)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "(test/hooks/live-verify-gate.bats, the KNOWN GAP cases, pin the first two)"

**Location:** `hooks/live-verify-gate.sh:63-64`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which layouts the KNOWN GAP cases use. It does not establish how readers actually count "the first two".

The KNOWN GAP cases run the hook from `NOREPO` ("a directory in no repository") and `OTHER` ("a second repository with nothing staged"), through `norepo_dir` and `other_repo` (`test/hooks/live-verify-gate.bats:530-547`). The wrong-index case also runs from OTHER (`:649-672`). No case uses a linked worktree. The sentence is therefore correct if "the first two" means the first two of three hook locations: no repository, another repository, and another worktree. But the nearest list before the parenthetical, `(another repository, or another worktree of this one)`, has exactly two items. Read against that list, "the first two" would wrongly include the worktree case. A precise version: "pin the no-repository and other-repository cases; the other-worktree case is probed, not tested".

**Evidence:** `test/hooks/live-verify-gate.bats:525-547`, `test/hooks/live-verify-gate.bats:580-672`
**Legibility-target:** for-author

---

## Claim 24: "Unchecked even in the right worktree, among others (probed, not tested): files the same command stages (`git add F && git commit`), paths named on the commit itself and not staged (`git commit -m x PATH`), a trailer's name anywhere in the command text (read as the trailer), and spellings the pattern below does not match, such as `git -c KEY=VALUE commit`"

**Location:** `hooks/live-verify-gate.sh:64-69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each of the four forms and that the suite has no case for them. It does not establish that a trailer name in a `-F` file is equally lax (by the same reader it is, `msg` includes the file, but this was not probed).

All four forms gave exit 0 from the right worktree (probe groups D and F). The trailer reader is `grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"` (`:202`), which matches the name anywhere. The suite feeds the hook no such payload. The suite's `git -c ... commit` hits are fixture setup, such as `git -c commit.gpgsign=false commit -qm seed` (`test/hooks/live-verify-gate.bats:240`), and no hook payload contains `git add ... && git commit`, a pathspec commit or a prose trailer name (rg over the file). So "probed, not tested" holds.

**Evidence:** `hooks/live-verify-gate.sh:91,201-203`, `test/hooks/live-verify-gate.bats:240`, `SCRATCH/probe-out.txt` (groups D, F)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: "the full list is section 5 of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md"

**Location:** `hooks/live-verify-gate.sh:69-70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that section 5 exists, carries all four named forms and adds the rest of the probed misses. It does not establish that section 5 is exhaustive of every possible miss. "Full list" means the full list of what was probed.

Section 5 is `## 5. Other forms the hook does not see (probed, not tested here)` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86`). Its rows include `git add devcontainer-config/egress/base.txt && git commit -m x`, `git commit -m x devcontainer-config/egress/base.txt`, `git -c commit.gpgsign=false commit -m x` and `git commit -m "docs: explain the Live-verified: rule"`. It also lists quoted unicode names, `--no-pager`/`--git-dir=`, and `/usr/bin/git` / `bash -c` / subshell forms (`:92-99`).

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-102`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "The owner chose to leave it so (Q-379 [1]): write the trailer on every commit that changes a gated file, and treat this hook as a backstop."

**Location:** `hooks/live-verify-gate.sh:70-72`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the owner's answer and whether the rule contradicts the hook's comment-only narrowing (lines 29-38, 42). It does not establish that every agent follows the rule.

The archive records `Q-379: [1]` with `leave the hook as it is, say which commits it sees, and watch` (`docs/working/questions-archive.md:10860,10884`). The rule is stricter than the hook's own enforcement, which lets a comment-only change through without a trailer (`each staged set whose diff touches only comment/blank lines → needs no trailer`, `:42`). It does not contradict it: the header frames the hook as a backstop to a human rule, and `CLAUDE.md:11` states the rule without the narrowing. The scan script also lists comment-only commits and notes the hook asks them for no trailer (`test/scripts/live-verify-trailer-scan.bats:15`). So "every commit that changes a gated file" is consistent with the after-the-fact check, and a reader who writes a trailer on a comment-only change does nothing wrong.

**Evidence:** `hooks/live-verify-gate.sh:29-47`, `docs/working/questions-archive.md:10858-10884`, `CLAUDE.md:11`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "After the fact, scripts/live-verify-trailer-scan.sh lists commits on main that change a gated file with no trailer of its kind; the dev cycle's watch Q-387 (docs/working/watching.md) runs it."

**Location:** `hooks/live-verify-gate.sh:72-75`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's stated purpose and the watch's check line. It does not establish the script's correctness, which its own suite covers.

The script header says `# live-verify-trailer-scan.sh: list the commits on the default branch, after a` ... `lacks that file's trailer` (`scripts/live-verify-trailer-scan.sh:2-4`). Q-387's check is `` from a checkout of main, `bash scripts/live-verify-trailer-scan.sh CURSOR` `` (`docs/working/watching.md`, Q-387 "Check").

**Evidence:** `scripts/live-verify-trailer-scan.sh:1-30`, `docs/working/watching.md:187-199`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28a: "possibly with -C DIR or single-dash options written as one word, such as `-p` or `-cKEY=VALUE`, between `git` and `commit`; `-c KEY=VALUE` as two words is not matched"

**Location:** `hooks/live-verify-gate.sh:87-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex at `:91` for `-C DIR`, one-word single-dash words, and the spaced `-c` pair before or after `-C`. It does not establish whether git accepts every word the regex matches (Claim 28b).

The regex is `git([[:space:]]+-[A-Za-z][^[:space:]]*|[[:space:]]+-C[[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)` (`:91`). Its first alternative takes any `-<letter>…` word. Its second takes `-C` plus one word, and it is case-sensitive, so lowercase `-c` plus a separate word is not covered. Probe group D: `-ccommit.gpgsign=false` → exit 2, `-p` → exit 2, `-C .` → exit 2, `-C . -ca=b` → exit 2, `-c commit.gpgsign=false` → exit 0, `-C . -c a=b` → exit 0, `--no-pager` → exit 0 (consistent with "single-dash").

**Evidence:** `hooks/live-verify-gate.sh:91`, `SCRATCH/probe-out.txt` (group D)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28b: "single-dash options written as one word, such as ... `-cKEY=VALUE`"

**Location:** `hooks/live-verify-gate.sh:88`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether git 2.39.5 (the sandbox's git) accepts the attached `-c` spelling. It does not establish the behaviour of other git versions.

The regex does match `-cKEY=VALUE` (Claim 28a). But git does not accept that spelling as an option. Probe group E: `git -C $R -ccore.foo=bar config core.foo` printed `unknown option: -ccore.foo=bar` and exited 129, while the spaced `git -C $R -c core.foo=bar config core.foo` printed `bar` and exited 0. So the example names a word the pattern matches but no working commit can use. A reader may take it as a real git spelling that the hook sees. A precise version could use a real one-word option as the example (`-p`, `-P`), or say "any one-word `-X…` word, such as `-p`". The mechanism (what the regex matches) is right and nothing lands unchecked because of it. This was new in pass 2's fix, following pass-2 claim 21b's suggested text.

**Evidence:** `hooks/live-verify-gate.sh:88-91`, `SCRATCH/probe-out.txt` (group E)
**Legibility-target:** for-author

---

## Claim 29: Commit 9e59f2cf: "Header: checked per worktree, nested worktrees named; open-ended list of misses from the right worktree; the pre-existing -c comment corrected. Guides: the rule stated with no condition, the hook as a backstop, linked header; cc-verify.sh added to the host tools. Research doc: the correct reason no trailer is needed (no changed file is gated). Comment lines only in the hook."

**Location:** commit `9e59f2cf`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's own diff outside `docs/reviews/`. It does not re-check the content later revised by d5070e26.

`git show -U0 9e59f2cf -- hooks | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` printed nothing, so the hook change is comment lines only. The stat shows the hook, both guides, the research doc and review records. The final text carries each named item: worktree wording (`:53-60`), "among others" (`:65`), the `-c` comment (`:87-90`), `cc-verify.sh` in the guide (`guides/cc-isolated-usage.md:974`), and "No changed file is one the hook gates" (research `:31`) (paraphrased — no quote available because the claim spans five files' diffs and each item is quoted in Claims 7, 13, 21, 24 and 28a).

**Evidence:** `git show --stat 9e59f2cf`, `hooks/live-verify-gate.sh:53-90`, `guides/cc-isolated-usage.md:974-979`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: Commit d5070e26: "address review pass 2 (other worktrees judge the wrong index, one-word options, unstaged pathspec) ... Comment lines only in the hook. Guides say the header names the main misses. Research doc: the digest sentence."

**Location:** commit `d5070e26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's diff outside `docs/reviews/`. It does not establish anything about the review records it adds.

The hook diff filter printed no non-`#` line. The guide diffs are `-... lists them.` → `+... names the main ones.` and `-... lists what it checks and what it misses` → `+... says what it checks and names the main misses`. The research doc's change is the comment-only/digest bullet (line 31). The header text carrying "another worktree of this one", "written as one word" and "and not staged" is at `:62`, `:88` and `:67`.

**Evidence:** `git show -U0 d5070e26`, `hooks/live-verify-gate.sh:62,67,88`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: Commits caa4a100 and 72bc6a96: "docs(research): record the final test gate"

**Location:** commits `caa4a100`, `72bc6a96`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each commit changes. It does not cover the gate numbers themselves (Claim 11).

caa4a100 adds the `## Final test gate` section (9 lines, research doc only). 72bc6a96 changes one line in that section, the health-check bullet's note about the lock, and nothing else. The shared subject is accurate for both, though 72bc6a96's is less specific: it rewords the existing record rather than adding one.

**Evidence:** `git show --stat caa4a100 72bc6a96`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`): "any non-comment edit" turns the digest red. Blank-line edits and the two pattern values do not move the digest. Line 31 of the same doc has the precise wording.
- **Claim 16** (`guides/cc-isolated-usage.md:976`, `guides/devcontainer-setup.md:266`): "reads only the index". With `-a` the hook also reads the same worktree's unstaged changes. The worktree point holds. Low stakes.
- **Claim 23** (`hooks/live-verify-gate.sh:63-64`): "pin the first two" is ambiguous. The nearest list has exactly two items, and the second, another worktree, is not tested. Name the two cases instead: no repository and another repository.
- **Claim 28b** (`hooks/live-verify-gate.sh:88`): `-cKEY=VALUE` is matched by the regex, but git 2.39.5 rejects it (`unknown option`, exit 129). Use a real one-word option as the example, such as `-p` or `-P`.

### Unverifiable
- **Claim 11** (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:39-44`): the full `run-tests.sh` count (3074) and `health-check.sh` pass were not re-run, per the brief. The captured logs match every number, and the timing fits d5070e26. The "several minutes" wait is in no log.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a fact-check report saved at the OUTPUT PATH above, in the code-fact-check schema, with `Commit: 72bc6a96` at the top."
- Answered: All seven claim areas in the brief. (1) Header "WHICH COMMITS IT SEES": verified by bats and a fresh probe covering nested worktree, nested repository, wrong index via linked worktree, and no repository. "Pin the first two" is right only under the three-location reading (Claim 23). (2) The four right-worktree forms, "probed, not tested", and section 5 all hold. (3) The unconditional trailer rule is consistent with the comment-only narrowing. (4) The pattern comment is exact about the regex, but its `-cKEY=VALUE` example is a spelling git refuses. This is new; it was not in earlier passes. (5) Guides: four host tools are correct and the links resolve. "Only the index" is slightly narrow because of `-a`. (6) Research doc: every check re-run where cheap (89 ok, lint 0, confine exit 3, comment-only empty, failure-pattern grep empty). The full gate count was matched against logs, not re-run. (7) The four commit messages match their diffs.
- Out of scope: commit 127bf0c1's known wrong reason, which was not re-reported. The `docs/reviews/` records. Re-running the full suite and the health check.
- Escalate: none. All findings are comment/doc wording (amber at most under tier policy). None blocks merging a comment-only branch.
