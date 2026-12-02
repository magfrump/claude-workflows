# Code Fact-Check Report

Commit: 72bc6a96

**Repository:** /workspace (claude-workflows), worktree `/workspace/.worktrees/wt-2026-12-01-live-verify-hook-says-what-it-sees`
**Scope:** branch `docs/live-verify-hook-says-what-it-sees`, full diff `git diff a54d6b0e..72bc6a96` excluding `docs/reviews/`: `hooks/live-verify-gate.sh` (comment lines), `guides/devcontainer-setup.md`, `guides/cc-isolated-usage.md`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`, plus the commit messages of `git log a54d6b0e..72bc6a96`. Final confirming pass, replicate r3 of k=3.
**Checked:** 2026-12-01
**Total claims checked:** 33
**Summary:** 28 verified, 3 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Two logged patterns are about test tallies in commit messages and docs (entries for commit 59ca38f "85 tests" and commit 37c5ea9 "mode1-equiv 33"). The same kind of claim appears here (Claims 9 and 12), so both were checked against a run or marked Unverifiable. No claim below matches a logged pattern, and no Incorrect verdict was given, so the log has no new entry. This pass edits no file except this report.

Execution provenance. Every executed claim was run in the review sandbox on 2026-12-02 UTC (2026-12-01 local session date). Captured output is under `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-live-verify-hook-says-what-it-sees/fcF3/execution-logs/` (abbreviated below as `LOGS/`):

- `LOGS/probe-hook-72bc6a96.txt`: `timeout 120 bash probe.sh`. cwd: the scratch dir. Exit 0. Started 2026-12-02T07:32:38Z. The probe builds a repository the way the suite's `make_repo` does, with a linked worktree nested at `repo/.worktrees/wt`. It feeds the hook at 72bc6a96 a series of commands and runs it from the repository, from the nested worktree and from a directory that is no repository. It sets `GIT_CONFIG_GLOBAL=/dev/null` and `GIT_CEILING_DIRECTORIES`, and it removes its fixture when it finishes.
- `LOGS/comment-only-check.txt`: the research doc's comment-only check, verbatim. cwd: the worktree. It printed nothing. Run 2026-12-02T07:32:47Z.
- `LOGS/failure-grep.txt`: the research doc's failure-pattern grep, verbatim. grep exited 1 (no match). Run 2026-12-02T07:32:47Z.
- `LOGS/lint.txt`: `timeout 120 scripts/hermeticity-lint --root .`. cwd: the worktree. Exit 0. Run 2026-12-02T07:32:47Z.
- `LOGS/confine-probe.txt`: `timeout 60 scripts/confine-tests.sh --probe`. cwd: the worktree. Exit 3. Run 2026-12-02T07:32:47Z.
- `LOGS/bats-four-suites.txt`: `timeout 580 bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats test/hooks/hermetic-git.bats test/link-claude-home-wiring.bats`. cwd: the worktree. Exit 0. Ran 2026-12-02T07:33:02Z to 07:33:31Z. Plan `1..89`, 89 `ok` lines, 0 `not ok`.

Nothing started by this pass is still running.

---

## Claim 1: "Its section 2 and the tests pin: with the hook outside DIR, `git -C DIR commit` and `cd DIR && git commit` are not seen (exit 0 from a non-repository, the other repository's index judged from a second repository); `git -C SUBDIR commit` and `cd SUBDIR && git commit` inside the hook's repository are seen. Its section 5 probed ... `git add F && git commit`, `git -c K=V commit`, and others."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the 2026-11-25 doc's section 2 table, the bats file's last section and the doc's section 5 say what this line summarises. It does not establish the hook's behaviour (Claims 20 to 26 do).
**Legibility-target:** dev-cycle reviewer reading the research record

Section 2 of the 2026-11-25 doc has rows `| 1 | \`git -C REPO commit -m …\` | no repository | no | exit 2 | exit 0, no output | not seen |` and `| 9 | both forms ... | second repository with a gated file staged | no | exit 0 | exit 2, naming the second repository's file | wrong index |` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:43,51`). The tenth case is `@test "not a gap: a commit made from a subdirectory of the repository the hook runs in is seen (cd SUBDIR && git commit, git -C SUBDIR commit)"` (`test/hooks/live-verify-gate.bats:674`). Section 5 has the rows `git add devcontainer-config/egress/base.txt && git commit -m x` → `exit 0` and `git -c commit.gpgsign=false commit -m x` → `exit 0` (`...outside-repo-test.md:92,95`).

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:39-58,86-100`, `test/hooks/live-verify-gate.bats:580-690`

---

## Claim 2: "`hooks/live-verify-gate.sh`: the header (lines 1 to 51) said what it enforces and where it reads `-F` files, but not which commits it never sees."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's extent and content at a54d6b0e. It does not establish anything about lines after the header.
**Legibility-target:** dev-cycle reviewer

At a54d6b0e the header ends with `# project directory). Disable with CC_LIVE_VERIFY_GATE_DISABLE=1.` at line 51, followed by a blank line and `# No \`set -e\`: ...` (`git show a54d6b0e:hooks/live-verify-gate.sh`, lines 49-53). That header has no "WHICH COMMITS" paragraph (paraphrased, no quote available because the claim is about something missing: the diff adds the paragraph as new lines at `hooks/live-verify-gate.sh:52-75`).

**Evidence:** `hooks/live-verify-gate.sh:49-75` (at a54d6b0e and at 72bc6a96)

---

## Claim 3: "Other suites naming the hook (`test/scripts/live-verify-trailer-scan.bats`, `test/hooks/hermetic-git.bats`, `test/link-claude-home-wiring.bats`) do not pin the forms."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:13`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that exactly these three other files under `test/` name `live-verify-gate`, and that a regex search finds no stage-and-commit, pathspec or `-c K=V` command fed to the hook under `test/hooks/`. It does not establish a line-by-line read of the three suites.
**Legibility-target:** dev-cycle reviewer

`grep -rln 'live-verify-gate' test/` returns `test/link-claude-home-wiring.bats`, `test/scripts/live-verify-trailer-scan.bats`, `test/hooks/hermetic-git.bats` and `test/hooks/live-verify-gate.bats`. An `rg` for the right-worktree forms under `test/hooks/` finds only fixture commits that are never fed to the hook, such as `git -c commit.gpgsign=false commit -qm seed` (`test/hooks/live-verify-gate.bats:240`).

**Evidence:** `test/hooks/live-verify-gate.bats:240,367,454,490`

---

## Claim 4: "`guides/devcontainer-setup.md` (... which already said "a commit made from another directory, for one") and `guides/cc-isolated-usage.md` (... which said nothing about it)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pre-branch text of both paragraphs. It does not establish anything about other sections of the guides.
**Legibility-target:** dev-cycle reviewer

The removed lines in the diff are `-The hook checks a commit as the command runs, and it misses some: a commit made from` / `-another directory, for one.` (devcontainer-setup.md) and `-(\`cc-exit-scan.sh\`, \`cc-gitdir.sh\`, \`cc-push.sh\`) carry \`Host-tool-tested:\` instead. The full loop is in` (cc-isolated-usage.md). The latter has nothing on unseen commits.

**Evidence:** `guides/devcontainer-setup.md:266-271`, `guides/cc-isolated-usage.md:973-979` (diff a54d6b0e..72bc6a96)

---

## Claim 5: "a new `WHICH COMMITS IT SEES` paragraph right after "Message sources checked" (the brief's lines 40 to 51) ... (the hook reads one index, so a linked worktree nested below the hook's directory, the build-loop layout, is not seen)"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:19-20`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief's line reference, where the paragraph sits, and the nested-worktree behaviour in a fixture with the hook at the main worktree's top. It does not establish where Claude Code actually starts the hook in a live session (the 2026-11-25 doc's section 3 says that was not observed directly).
**Legibility-target:** dev-cycle reviewer; future fixer of the hook

The brief says `In the hook's header comment (around its lines 40 to 51, where it says what it checks)` (`docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md:19`). The new paragraph starts at `hooks/live-verify-gate.sh:53`, right after the "Message sources checked" lines 49-51. In the probe, a gated change was staged in a linked worktree nested at `repo/.worktrees/wt` and the hook ran from `repo`. Both `git -C …/repo/.worktrees/wt commit -m x` and `cd …/repo/.worktrees/wt && git commit -m x` gave `exit 0`, while `git commit -m x` run from inside the worktree gave `exit 2 | BLOCKED: …` (`LOGS/probe-hook-72bc6a96.txt`, section P1/P2).

**Evidence:** `docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md:19`, `hooks/live-verify-gate.sh:49-75`, `LOGS/probe-hook-72bc6a96.txt`

---

## Claim 6: "Failure-pattern grep: no matches found (`grep -inE 'live-verify|trailer|hook.*(cwd|directory)|git -C' docs/failure-patterns.md`)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this exact grep at 72bc6a96. It does not establish that no failure pattern bears on the topic under other wording (the 2026-11-25 doc's wider grep found FP-062).
**Legibility-target:** dev-cycle reviewer

Running the command verbatim printed no lines, and grep exited 1 (paraphrased, no quote available because the claim is that the output is empty, and the captured log holds only `grep-exit 1`).

**Evidence:** `docs/failure-patterns.md`, `LOGS/failure-grep.txt` (command as quoted; cwd: the worktree; exit 1; 2026-12-02T07:32:47Z)

---

## Claim 7: "The scan suite pins a digest of the hook's code lines, so any non-comment edit to the hook turns it red." / "`test/scripts/live-verify-trailer-scan.bats`'s digest of the hook (taken over its non-comment, non-blank lines, with the two pattern values blanked)"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27,31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the digest is computed over. It does not establish the "any non-comment edit" half for edits that only change the two pattern values: those are blanked, so they do not move the digest. Line 31 states that exception; line 27 does not.
**Legibility-target:** future editor of the hook

```bash
# test/scripts/live-verify-trailer-scan.bats:295-296
now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin)"
[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || { echo "the hook's code changed: its digest is now $now"; return 1; }
```

Line 27's "any non-comment edit" leaves out edits to the pattern values. That is the scan's intended blind spot, the line is only a gotcha, and line 31 gives the precise form, so it is not marked down.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`

---

## Claim 8: "Comment-only check: `git diff -U0 a54d6b0e -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` prints nothing ... No changed file is one the hook gates (its two patterns cover only `devcontainer-config/` paths ...), so no trailer is needed."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook diff from a54d6b0e to 72bc6a96 and the two gate regexes. It does not establish anything about commits made outside this range.
**Legibility-target:** dev-cycle reviewer

The command printed nothing (`LOGS/comment-only-check.txt`). Running the same pipeline over 127bf0c1..9e59f2cf and 9e59f2cf..d5070e26 also printed nothing. Both gate patterns are anchored on devcontainer-config: `enforcement='^devcontainer-config/(Dockerfile|…|egress/)'` and `host_tools='^devcontainer-config/(cc-exit-scan\.sh|…)'` (`hooks/live-verify-gate.sh:109,117`).

**Evidence:** `hooks/live-verify-gate.sh:109,117`, `LOGS/comment-only-check.txt` (cwd: the worktree; output empty; 2026-12-02T07:32:47Z)

---

## Claim 9: "`bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats test/hooks/hermetic-git.bats test/link-claude-home-wiring.bats`: 89 ok, 0 failures (the scan suite's digest case passes, so the code is unchanged)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four suites at 72bc6a96 in this sandbox. It does not establish the full suite (Claim 12).
**Legibility-target:** dev-cycle reviewer

The output starts with `1..89` and has 89 `ok` lines and 0 `not ok` lines. Exit 0.

**Evidence:** `LOGS/bats-four-suites.txt` (command as quoted under `timeout 580`; cwd: the worktree; exit 0; 2026-12-02T07:33:02Z)

---

## Claim 10: "`scripts/hermeticity-lint --root .`: exit 0." (lines 33 and 43)

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at 72bc6a96. It does not establish real hermeticity (the lint is triage, record 017).
**Legibility-target:** dev-cycle reviewer

The lint ended with `Ground truth: scripts/confine-tests.sh -- <your test command>` and exited 0.

**Evidence:** `LOGS/lint.txt` (cwd: the worktree; exit 0; 2026-12-02T07:32:47Z)

---

## Claim 11: "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox at review time. It does not establish the result on any other host.
**Legibility-target:** dev-cycle reviewer

The first line was `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, and the exit code was 3.

**Evidence:** `LOGS/confine-probe.txt` (cwd: the worktree; exit 3; 2026-12-02T07:32:47Z)

---

## Claim 12: "Run at d5070e26 ...: `scripts/run-tests.sh --jobs 4`: exit 0, 3074 ok, 0 not ok ...; `scripts/health-check.sh`: exit 0, "All checks passed.". During the full test run, `test/scripts/health-check.bats` waited several minutes on the shared lock ..."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:39-44`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing about the full-suite tally, the health-check result or the lock wait. The parts checked are in Claims 9, 10, 13 and 14.
**Legibility-target:** dev-cycle reviewer

This replicate was told it need not re-run the full suite and did not, and no captured output from the author's run is in the worktree (paraphrased, no quote available because the claim is a past run's console output, and no log file is referenced or present). Running the full suite and `scripts/health-check.sh` would verify the tallies. The lock wait was a one-off runtime event and cannot be reproduced.

**Evidence:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:39-44`

---

## Claim 13: "later commits change only this doc and review records"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers d5070e26..72bc6a96. It does not establish that results at d5070e26 carry over (Claim 12).
**Legibility-target:** dev-cycle reviewer

`git diff --stat d5070e26 72bc6a96` lists only `.../research-2026-12-01-live-verify-hook-says-what-it-sees.md | 9 +++++++++` (paraphrased, no quote available because this is diff-stat output, not file content).

**Evidence:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:37-44`

---

## Claim 14: "the scan suite's "the hook's code is the code the scan was written against" passes" and "the shared lock `/workspace/.git/health-check.lock`"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:42,44`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's name and that it passes now, and that the lock lives in the common git dir, which is `/workspace/.git` for this worktree. It does not establish that the wait happened (Claim 12).
**Legibility-target:** dev-cycle reviewer

The test exists as `@test "the hook's code is the code the scan was written against" {` (`test/scripts/live-verify-trailer-scan.bats:288`), and it passed in `LOGS/bats-four-suites.txt`. The lock path is built from the common git dir: `d="$(git -C "$REPO_ROOT" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"` and `lk="$d/health-check.lock"` (`scripts/health-check.sh:1153-1154`; excerpt ends :1154; enclosing `take_lock()` continues to :1172, read).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`, `scripts/health-check.sh:1150-1172`, `LOGS/bats-four-suites.txt`

---

## Claim 15: "Its sentence "`hooks/live-verify-gate.sh` refuses the commit otherwise" is true only for commits the hook sees, and build-loop commits are not among them."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:49`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the build-loop shell layout as the dev-cycle skill prescribes it. It does not establish that every build-loop commit takes this form.
**Legibility-target:** owner (the suggested CLAUDE.md wording is theirs to adopt)

CLAUDE.md says: "A change to an enforcement file needs a `Live-verified:` (or `Host-tool-tested:`) trailer ... `hooks/live-verify-gate.sh` refuses the commit otherwise (log rows 45, 61, 71)." The dev-cycle skill says every build loop's Bash call runs where the orchestrator's shell sits: "every build loop's and subagent's Bash call runs there too. So every command names its checkout (`cd WT && …`)" (`skills/dev-cycle/SKILL.md:33-34`).

**Evidence:** `CLAUDE.md` ("## Code", third bullet), `skills/dev-cycle/SKILL.md:28-36`

---

## Claim 16: "`guides/cc-isolated-usage.md`'s sentence on host-only tools named three; the hook gates four, with `cc-verify.sh` (added 2026-10-20)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and the date of the commit that added cc-verify.sh to the hook. It does not establish when cc-verify.sh first existed elsewhere.
**Legibility-target:** dev-cycle reviewer

`host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:117`). `git log -S'cc-verify' -- hooks/live-verify-gate.sh` gives `d5fa26c15 2026-10-20 feat(cc-verify): unit 2 of 2, ...`. The old guide line named `(\`cc-exit-scan.sh\`, \`cc-gitdir.sh\`, \`cc-push.sh\`)`.

**Evidence:** `hooks/live-verify-gate.sh:117`, `guides/cc-isolated-usage.md:974`

---

## Claim 17: "the hook's comment above its commit pattern said it accepts `-c` options; `git -c KEY=VALUE commit` is not matched."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:51`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old comment text and the two-word `-c` form. It does not establish the attached form (Claim 30).
**Legibility-target:** future editor of the hook

The old comment: `-# Only \`git commit\` (possibly after other commands in a chain, possibly with -C/-c` / `-# options between \`git\` and \`commit\`).` (diff a54d6b0e..72bc6a96). The probe gave `git -c KEY=VALUE commit -m x | cwd=repo | exit 0` with a gated file staged (`LOGS/probe-hook-72bc6a96.txt`).

**Evidence:** `hooks/live-verify-gate.sh:87-91`, `LOGS/probe-hook-72bc6a96.txt`

---

## Claim 18: "The host-only tools (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh`) carry `Host-tool-tested:` instead."

**Location:** `guides/cc-isolated-usage.md:973-975`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the four names match the hook's `host_tools` regex exactly. It does not establish that the regex matches `cc-isolated.sh`'s `host_tool_files()`; a bats test pins that, and this pass did not re-read it.
**Legibility-target:** guide reader committing a host-tool change

`host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:117`), and `if [ -n "$host_touched" ] && ! comment_only_diff "$host_touched"; then need+=("Host-tool-tested"); fi` (`hooks/live-verify-gate.sh:189`).

**Evidence:** `hooks/live-verify-gate.sh:117-119,187-190`

---

## Claim 19: "it reads only the index of the worktree it runs in" (both guides)

**Location:** `guides/cc-isolated-usage.md:976`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which worktree the hook reads. The same sentence is at `guides/devcontainer-setup.md:266-267`. It does not establish what is read for `-a`/`--all` commits, where the hook also reads that worktree's unstaged tracked changes.
**Legibility-target:** guide reader

The "worktree it runs in" half is right: every git call in the hook runs in the hook's own cwd. The "only the index" half leaves out `-a`:

```bash
# hooks/live-verify-gate.sh:99-104
files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0
commit_all=0
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
  files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"
fi
```

A precise version would be "it reads only the worktree it runs in (its index, plus its tracked changes for `-a`)". The miss does not change the guide's conclusion about other checkouts. Low priority.

**Evidence:** `hooks/live-verify-gate.sh:96-104,137-140`, `guides/devcontainer-setup.md:266-267`

---

## Claim 20: "a commit made in another checkout (`git -C DIR commit`, `cd DIR && git commit`) goes unchecked (or is judged by the wrong index), and so do some commits from the right place" / "some commits from the right place go unchecked too"

**Location:** `guides/cc-isolated-usage.md:977-978`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both forms from a non-repository and from another worktree, the wrong-index refusal, and several right-place misses. The same claims are at `guides/devcontainer-setup.md:267-269`. It does not establish behaviour under the live harness's actual hook cwd.
**Legibility-target:** guide reader

The probe output: from `norepo`, `git -C …/repo commit -m x | exit 0`. With a gated file staged in R and only `src/a.txt` staged in W, from `repo`, `git -C …/wt commit -m docs | exit 2 | BLOCKED: …` (the wrong index). From the right place, `git add … && git commit -m x | exit 0` and `git -c KEY=VALUE commit -m x | exit 0` (`LOGS/probe-hook-72bc6a96.txt`).

**Evidence:** `LOGS/probe-hook-72bc6a96.txt`, `test/hooks/live-verify-gate.bats:580-672`

---

## Claim 21: "the [hook's header](../hooks/live-verify-gate.sh) ("WHICH COMMITS IT SEES") names the main ones" / "says what it checks and names the main misses"

**Location:** `guides/cc-isolated-usage.md:979`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the link resolves from `guides/`, and that the named paragraph exists and names the checked forms and a non-exhaustive list of misses. The same claim is at `guides/devcontainer-setup.md:270`. It does not establish that the named misses are the most frequent ones; that is a judgment.
**Legibility-target:** guide reader

`guides/../hooks/live-verify-gate.sh` exists. The paragraph opens with `# WHICH COMMITS IT SEES. It lists the commit's files from the index of the` (`hooks/live-verify-gate.sh:53`) and says `Unchecked` / `# even in the right worktree, among others (probed, not tested):` (`hooks/live-verify-gate.sh:64-65`).

**Evidence:** `hooks/live-verify-gate.sh:53-75`

---

## Claim 22: "and that is how build loops and the dev cycle commit"

**Location:** `guides/devcontainer-setup.md:268-269`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit form the dev-cycle skill prescribes for the orchestrator and the shell layout it describes for build loops. It does not establish that every loop commit in practice uses that form.
**Legibility-target:** guide reader; dev-cycle maintainer

The orchestrator's land step: `Commit the index as staged ...: \`git -C WT -c commit.gpgSign=false commit -q --no-verify -F` (`skills/dev-cycle/SKILL.md:1126`). Build loops: `every build loop's and subagent's Bash call runs there too. So every command names its checkout (\`cd WT && …\`)` (`skills/dev-cycle/SKILL.md:33-34`). The orchestrator's form also carries `-c KEY=VALUE` as two words, so it is unseen for a second reason (Claim 30). The guide does not say this, and it does not need to.

**Evidence:** `skills/dev-cycle/SKILL.md:28-36,1124-1127`

---

## Claim 23: "It lists the commit's files from the index of the worktree it runs in, never from the directory the command names."

**Location:** `hooks/live-verify-gate.sh:53-54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "never from the directory the command names" half, which is verified: no code reads `-C`'s argument or a `cd` target. It does not establish the "from the index" half for `-a` commits, which also read the worktree's tracked changes.
**Legibility-target:** future editor of the hook

`files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0` (`hooks/live-verify-gate.sh:99`) plus, for `-a`, `files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"` (`:103`). No line uses the `-C` operand that the pattern at `:91` matches (paraphrased, no quote available because the claim is that code is missing; read across the whole file, lines 79-243). The comment at `:96`, "Files this commit would carry: the index, plus tracked modifications when -a/--all", states the `-a` case 40 lines below, so the omission here is a missing qualifier. Same point as Claim 19.

**Evidence:** `hooks/live-verify-gate.sh:91,96-104`

---

## Claim 24: "`git commit`, and `git -C SUBDIR commit` or `cd SUBDIR && git commit` with SUBDIR inside that same worktree, are checked (subject to the exceptions below)."

**Location:** `hooks/live-verify-gate.sh:55-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers relative SUBDIR forms with the hook at the worktree's top, from the bats test and the probe. It does not establish a nested linked worktree that sits inside the directory tree; the header excludes that case explicitly at :59-60.
**Legibility-target:** future editor of the hook; agent committing

The probe output: `cd devcontainer-config && git commit -m x | cwd=repo | exit 2` and `git -C devcontainer-config commit -m x | cwd=repo | exit 2`, as well as `git -C . commit` and `git -C. commit` → exit 2 (`LOGS/probe-hook-72bc6a96.txt`). The bats tenth case asserts `[ "$status" -eq 2 ]` for both forms (`test/hooks/live-verify-gate.bats:684-686`), and it passed in `LOGS/bats-four-suites.txt`.

**Evidence:** `test/hooks/live-verify-gate.bats:674-690`, `LOGS/probe-hook-72bc6a96.txt`, `LOGS/bats-four-suites.txt`

---

## Claim 25: "A commit in any other checkout ... with DIR in another repository or another worktree (even one nested below the hook's directory), is not checked: from a directory that is no repository the hook exits 0, and from any other checkout (another repository, or another worktree of this one) it judges that checkout's index instead, which can also refuse an unrelated commit"

**Location:** `hooks/live-verify-gate.sh:57-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the no-repository outcome, another repository (tests), another nested worktree (probe), and the false refusal for both. "That checkout" means the hook's own checkout; this reading follows from :53-54. It does not establish the live harness's hook cwd.
**Legibility-target:** future fixer of the gap

From `norepo`: `git -C …/repo commit -m x | exit 0`. Nested worktree, gated change staged only in W, hook in R: both forms gave `exit 0`. Gated change staged in R, an unrelated commit in W: both forms gave `exit 2 | BLOCKED` (`LOGS/probe-hook-72bc6a96.txt`). The tests cover another repository: `hook_from "$OTHER" "$c"` → `[ "$status" -eq 2 ] && [[ "$output" == *"devcontainer-config/egress/base.txt"* ]]` (`test/hooks/live-verify-gate.bats:662-663`).

**Evidence:** `test/hooks/live-verify-gate.bats:580-672`, `LOGS/probe-hook-72bc6a96.txt`

---

## Claim 26: "(test/hooks/live-verify-gate.bats, the KNOWN GAP cases, pin the first two)"

**Location:** `hooks/live-verify-gate.sh:63-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the reading in which the sentence lists three situations in order (a directory that is no repository, another repository, another worktree) and the "first two" are the first two of these. The KNOWN GAP cases pin exactly those two and nothing for another worktree. It does not establish the other reading, the first two items of the nearest parenthesis "(another repository, or another worktree of this one)". That reading would be wrong (no test uses a linked worktree), but a two-item list would be "both", so it is the less natural one.
**Legibility-target:** future fixer of the gap

All five KNOWN GAP cases use `norepo_dir` or `other_repo` only: `NOREPO="$TEST_TMPDIR/norepo"` and `OTHER="$TEST_TMPDIR/other"; make_repo "$OTHER"` (`test/hooks/live-verify-gate.bats:534,544-545`). No case calls `git worktree add` (paraphrased, no quote available because the claim is that something is missing; checked over the section at :498-690). The wrong-index refusal is pinned for another repository at `:649-672`.

**Evidence:** `test/hooks/live-verify-gate.bats:531-547,580-672`

---

## Claim 27: "Build loops and the dev cycle commit this way."

**Location:** `hooks/live-verify-gate.sh:64`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 22. It does not establish actual loop practice beyond the skill's prescription.
**Legibility-target:** future editor of the hook

`git -C WT -c commit.gpgSign=false commit -q --no-verify -F` (`skills/dev-cycle/SKILL.md:1126`) and `So every command names its checkout (\`cd WT && …\`)` (`skills/dev-cycle/SKILL.md:33-34`).

**Evidence:** `skills/dev-cycle/SKILL.md:28-36,1126`

---

## Claim 28: "Unchecked even in the right worktree, among others (probed, not tested): files the same command stages (`git add F && git commit`), paths named on the commit itself and not staged (`git commit -m x PATH`), a trailer's name anywhere in the command text (read as the trailer), and spellings the pattern below does not match, such as `git -c KEY=VALUE commit`"

**Location:** `hooks/live-verify-gate.sh:64-69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four forms, run with the hook in the right worktree, and that none of them is fed to the hook by `test/hooks/`. It does not establish the literal "anywhere": the trailer name must follow a start of line, a blank or a quote, so `fooLive-verified: x` is not read as the trailer (probed: exit 2). The narrowing does not change the point, which is that a mention counts.
**Legibility-target:** agent committing a gated change

The probe output, with a gated change unstaged: `git add … && git commit -m x | exit 0`, `git commit -m x devcontainer-config/egress/base.txt | exit 0`. With it staged: `git commit -m "docs: the Live-verified: rule" | exit 0`, `git -c KEY=VALUE commit -m x | exit 0`, against `git commit -m x | exit 2` (`LOGS/probe-hook-72bc6a96.txt`). The trailer reader is `grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"` (`hooks/live-verify-gate.sh:202`). "Not tested": an `rg` over `test/hooks/` for these forms finds only fixture commits (Claim 3).

**Evidence:** `hooks/live-verify-gate.sh:91,99,194-203`, `LOGS/probe-hook-72bc6a96.txt`

---

## Claim 29: "the full list is section 5 of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md"

**Location:** `hooks/live-verify-gate.sh:69-70`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the doc and section exist, that section 5 holds all four forms named in the header, and that several right-worktree misses are not in section 5 but in the same doc's bypass-family table. It does not establish that the table is exhaustive either.
**Legibility-target:** future fixer of the gap; agent deciding whether a form is covered

Section 5 is headed `## 5. Other forms the hook does not see (probed, not tested here)` and has rows for each of the four header forms (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-100`). It is not the full list. With the hook in the right worktree, the probe also found these unseen, none of which has a row in section 5:

- `GIT_INDEX_FILE=.git/alt git commit -m x | exit 0` (alternate index holds the gated change);
- `git rm -q devcontainer-config/egress/base.txt && git commit -m x | exit 0`;
- `git commit -i -m x devcontainer-config/egress/base.txt | exit 0` and `git commit -o … | exit 0` (`LOGS/probe-hook-72bc6a96.txt`).

They are listed only in the bypass-family table further down the same doc: `| C | Repository moved by environment or long options | \`GIT_DIR=\`, \`GIT_WORK_TREE=\`, \`GIT_INDEX_FILE=\`, …`, `| D | The command stages what it commits | \`git add F && git commit\`, \`git add -A && …\`, \`git rm\`, \`git mv\`, …` and `| E | The commit takes files the index does not hold yet | \`git commit PATH\`, \`-o\`, \`-i\`, \`--only\`, \`--include\` |` (`…outside-repo-test.md:186-188`). Family G (commits made by `git merge`, `cherry-pick`, `revert` and the like) and family P (`CC_LIVE_VERIFY_GATE_DISABLE=1` and missing wiring) are also only in the table. A precise version would be "the fuller list is section 5 and the bypass-family table of …". The header's "among others" already says its own list is open, so the harm is small. Section 5's own heading claims only "Other forms". Pass 2's Claim 19 Verified this pointer and scoped out exhaustiveness. This finding is new: it names concrete right-worktree misses that a reader of section 5 alone would not find.

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-102,180-200`, `LOGS/probe-hook-72bc6a96.txt`

---

## Claim 30: "-C DIR or single-dash options written as one word, such as `-p` or `-cKEY=VALUE`, between `git` and `commit`; `-c KEY=VALUE` as two words is not matched"

**Location:** `hooks/live-verify-gate.sh:87-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern's option group and the forms probed. It does not establish behaviour with quoted multi-word DIR operands or long options; the comment says "single-dash", and `--no-pager` is unmatched (probed: exit 0).
**Legibility-target:** future editor of the hook

```
# hooks/live-verify-gate.sh:91
grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-[A-Za-z][^[:space:]]*|[[:space:]]+-C[[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)'
```

The first alternative takes one blank-free word that starts with `-` and a letter. The second takes `-C` and the next word. A bare `-c` is one word, but `KEY=VALUE` after it fits neither alternative, so `commit` is not reached. The probe confirms: `git -c KEY=VALUE commit | exit 0`, `git -cKEY=VALUE commit | exit 2`, `git -p commit | exit 2`, `git -C . commit | exit 2`, `git --no-pager commit | exit 0` (`LOGS/probe-hook-72bc6a96.txt`).

**Evidence:** `hooks/live-verify-gate.sh:87-91`, `LOGS/probe-hook-72bc6a96.txt`

---

## Claim 31: "The owner chose to leave it so (Q-379 [1]): write the trailer on every commit that changes a gated file, and treat this hook as a backstop. After the fact, scripts/live-verify-trailer-scan.sh lists commits on main that change a gated file with no trailer of its kind; the dev cycle's watch Q-387 (docs/working/watching.md) runs it."

**Location:** `hooks/live-verify-gate.sh:71-75`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Q-379 answer, the Q-387 watch and the scan's stated range. "Write the trailer on every commit" is a rule for writers, stricter than the hook. It does not contradict the NARROWING paragraph (:29-38), which describes what the hook lets through, not what a writer should do. This verdict does not establish that a reader cannot take the rule to mean the hook refuses comment-only commits.
**Legibility-target:** agent committing a gated change; owner

The answer was recorded as `Q-379: [1]` (`docs/working/questions-archive.md:10860`), "leave the hook as it is, say which commits it sees, and watch" (`:10884`). The watch is `### Q-387 · live-verify-trailer-gap`, and it reads the scan (`docs/working/watching.md:187-196`). The scan's header: `# live-verify-trailer-scan.sh: list the commits on the default branch, after a` (`scripts/live-verify-trailer-scan.sh:2`). The scan also lists comment-only commits (`NOTES=("note: a commit that changes only comments or blank lines in a gated file is listed too; the hook asks those for no trailer"`, `test/scripts/live-verify-trailer-scan.bats:15`). So the unconditional writer's rule matches the after-the-fact check, and the header's NARROWING (`a change confined to comment and blank lines is let through`, `hooks/live-verify-gate.sh:31`) still truthfully describes the hook.

**Evidence:** `docs/working/questions-archive.md:10858-10884`, `docs/working/watching.md:187-196`, `scripts/live-verify-trailer-scan.sh:1-30`, `hooks/live-verify-gate.sh:29-38`

---

## Claim 32: Commit messages 9e59f2cf and d5070e26 ("Header: checked per worktree, nested worktrees named; open-ended list of misses from the right worktree; the pre-existing -c comment corrected ... Comment lines only in the hook." / "other worktrees judge the wrong index, one-word options, unstaged pathspec ... Comment lines only in the hook. Guides say the header names the main misses. Research doc: the digest sentence.")

**Location:** `git log a54d6b0e..72bc6a96` (9e59f2cf, d5070e26)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change against its commit's diff, and that both commits change only comment lines in the hook. It does not re-judge 9e59f2cf's "-c comment corrected": that commit changed it to "valueless single-dash options", which pass 2 found imprecise (its Claim 21b) and d5070e26 fixed. This is recorded history, with nothing new.
**Legibility-target:** reviewer reading the log

For each commit, the comment-only pipeline over `git diff -U0 127bf0c1 9e59f2cf -- hooks` and `git diff -U0 9e59f2cf d5070e26 -- hooks` printed nothing. d5070e26's diff changes `from another repository` to `from any other checkout (another repository, or another worktree`, the option comment to `single-dash options written as one word`, adds `and not staged`, changes `lists them`/`lists what it checks and what it misses` to `names the main ones`/`names the main misses`, and rewrites the digest sentence (paraphrased, no quote available because these are summaries of the diffs shown under `git diff 9e59f2cf d5070e26`).

**Evidence:** `hooks/live-verify-gate.sh:53-90`, `guides/cc-isolated-usage.md:976-979`, `guides/devcontainer-setup.md:266-271`

---

## Claim 33: Commit messages caa4a100 and 72bc6a96, both "docs(research): record the final test gate"

**Location:** `git log a54d6b0e..72bc6a96` (caa4a100, 72bc6a96)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the files touched. caa4a100 adds the "Final test gate" section (9 lines, research doc only). 72bc6a96 rewrites one line of it, the health-check entry. It does not establish the recorded run results (Claim 12), and the two identical subjects do not tell the commits apart.
**Legibility-target:** reviewer reading the log

`git show --stat caa4a100` gives `research-2026-12-01-live-verify-hook-says-what-it-sees.md | 9 +++++++++`. 72bc6a96 replaces `(the scratch copy of the hermetic-git suite waits on the shared health-check lock ...)` with `During the full test run, \`test/scripts/health-check.bats\` waited several minutes on the shared lock ...`. The subjects match what each commit touches. Whether the recorded gate happened as written cannot be checked here (Claim 12). That is why this claim is Unverifiable and not Verified.

**Evidence:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:37-44`

---

## Claims Requiring Attention

### Incorrect
- (none)

### Stale
- (none)

### Mostly Accurate
- **Claim 19** (`guides/cc-isolated-usage.md:976`, same text at `guides/devcontainer-setup.md:266-267`): "reads only the index" leaves out `-a`, where the hook also reads that worktree's tracked changes. Low priority; the conclusion about other checkouts holds.
- **Claim 23** (`hooks/live-verify-gate.sh:53-54`): the same qualifier. The `:96` comment covers it further down.
- **Claim 29** (`hooks/live-verify-gate.sh:69-70`): "the full list is section 5" is not the full list. With the hook in the right worktree, `GIT_INDEX_FILE=… git commit`, `git rm F && git commit` and `git commit -i/-o PATH` are unseen (probed: exit 0). Those families appear only in the same doc's bypass-family table (C, D, E; also G and P). Say "section 5 and the bypass-family table". New in this pass.
- **Claim 7**, partly (`docs/working/research-2026-12-01-…md:27`): "any non-comment edit ... turns it red" leaves out edits to the two blanked pattern values. Line 31 already states the exception, so this is not counted as Mostly accurate.

### Unverifiable
- **Claim 12** (`docs/working/research-2026-12-01-…md:39-44`): the full-suite tally (3074 ok), the `health-check.sh` result and the lock wait. Verifying them needs a full `scripts/run-tests.sh --jobs 4` and `scripts/health-check.sh` run, or the author's captured logs.
- **Claim 33** (commit messages caa4a100, 72bc6a96): the subjects match what the commits touch. The runs they record are unverified (Claim 12).

## Goal-Alignment Note
- **Success criterion (restated verbatim):** "a fact-check report saved at the OUTPUT PATH above, in the code-fact-check schema, with `Commit: 72bc6a96` at the top."
- **Answered:**
  - (1) Header: the worktree is the unit. SUBDIR forms are checked. Another repository and another worktree, nested included, are unchecked. A hook in no repository exits 0. From any other checkout the hook judges its own checkout's index and can refuse an unrelated commit. All of this was probed (Claims 24, 25). "Pin the first two" holds when the sentence is read as listing no-repository, another repository, another worktree: the tests pin the first two and no worktree case. The other reading is less natural and would be wrong (Claim 26). The build-loop and dev-cycle commit forms were confirmed from the skill (Claim 27).
  - (2) All four right-worktree forms reproduce, and none is in the hook tests (Claim 28). "The full list is section 5" is Mostly accurate. The bypass-family table holds more misses, and three were probed here (Claim 29).
  - (3) The unconditional trailer rule is a rule for writers, consistent with the NARROWING and with the scan (Claim 31).
  - (4) The pattern comment matches the regex exactly, checked by probe (Claim 30).
  - (5) Guides: the four host tools match, the links resolve, and the other-checkout and wrong-index statements were probed. "Reads only the index" leaves out the `-a` qualifier (Claims 18-22).
  - (6) Research doc: the comment-only check, failure grep, lint, confine probe and four-suite bats (89/0) were re-run and match. The digest description, the CLAUDE.md quote and the cc-verify date were checked. The full-suite tally and the health-check result are Unverifiable (Claims 1-17).
  - (7) Commit messages match their diffs (Claims 32, 33).
- **Out of scope:**
  - Re-running the full `scripts/run-tests.sh` and `scripts/health-check.sh`.
  - The immutable 127bf0c1 message (nothing new found).
  - Whether the live harness starts the hook in `/workspace` or in the shell's cwd.
  - Code-quality judgments on the hook.
- **Escalate:** None blocking. Claim 29 is the one new finding a fixer may want to act on (one comment line, comment-only). Claims 19 and 23 are optional qualifiers.
