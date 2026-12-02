# Code Fact-Check Report

**Repository:** /workspace (claude-workflows), worktree `/workspace/.worktrees/wt-2026-12-01-live-verify-hook-says-what-it-sees`
**Scope:** branch `docs/live-verify-hook-says-what-it-sees`, pass-1 fixes only: `git diff 127bf0c1..9e59f2cf` restricted to `hooks/live-verify-gate.sh`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`, plus the commit message of 9e59f2cf. The review records under `docs/reviews/` are not under review; `a54d6b0e..127bf0c1` is context only.
**Checked:** 2026-12-01
**Commit:** 9e59f2cf
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 24
**Summary:** 20 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim below matches a logged pattern. The one Incorrect (Claim 5) is a pointer to a doc section that does not exist yet. It is not a fabricated symbol or API, so it is not a log candidate. This pass was told to edit no file except this report, so the log was not touched either way.

Scratch dir for captured output (called `$S` below): `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-live-verify-hook-says-what-it-sees/fc2`.

**Probe P** (used by Claims 1, 7, 9, 11, 13-17, 21a, 21b): `timeout 120 bash probe.sh`, cwd `$S`, exit 0, 2026-12-02T06:59:12Z (UTC; 2026-12-01 local). It builds the suite's `make_repo` fixture in a fresh `mktemp -d` under `$S`, with global and system git config off and `GIT_CEILING_DIRECTORIES` set to the temp root. It feeds the hook at 9e59f2cf JSON payloads from chosen directories, in four groups:
- **A:** the same worktree, with a gated file staged.
- **B:** the same worktree, with a gated file changed but not staged.
- **C:** a linked worktree at `repo/.worktrees/wt`, nested below the hook's directory. C2 is the case where the hook's own worktree has a gated file staged and the commit, in the nested worktree, touches only `src/a.txt`.
- **D:** the hook run from a directory that is no repository, and from another repository.

At the end the probe deletes its fixture. Script: `$S/probe.sh`. Output: `$S/probe-output.txt`. No process was left running (checked with `ps` before writing this report).

**Check R** (used by Claims 2 and 4): run from the worktree as cwd at 2026-12-02T07:00:12Z. It ran the research doc's comment-only command (pipeline exit 1, meaning rg matched nothing) and the scan suite's digest expression, at HEAD and at a54d6b0e (both exit 0). Output: `$S/research-checks-output.txt`.

---

## Claim 1: "a linked worktree nested below the hook's directory, the build-loop layout, is not seen ... an open-ended "among others" list of the commonest misses from the right worktree (stage-and-commit in one call, paths named on the commit, a trailer's name anywhere in the command, `git -c K=V commit`)"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:20`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nested-worktree miss and the four listed misses as the hook at 9e59f2cf behaves in a `make_repo` fixture, and that the header's list now says "among others". It does not establish the harness's real hook cwd for build loops: that is the 2026-11-25 doc's section 3, which it marks [inferred].
**Legibility-target:** for-orchestrator-synthesis

Probe P, group C: with a gated file staged in `repo/.worktrees/wt` and the hook run in `repo`, `git -C <abs>/.worktrees/wt commit -m x`, `cd <abs>/.worktrees/wt && git commit -m x` and `git -C .worktrees/wt commit -m x` each gave `exit 0` with no output. The same `git commit -m x` with the hook run inside the worktree gave `exit 2 | BLOCKED: ...` (`$S/probe-output.txt`, group C). The four right-worktree misses are confirmed in Claim 17. The header text reads "Unchecked even in the right worktree, among others (probed, not tested)" (`hooks/live-verify-gate.sh:63-64`).

**Evidence:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:20`, `hooks/live-verify-gate.sh:53-71`, `$S/probe-output.txt`

---

## Claim 2: "Comment-only check: `git diff -U0 a54d6b0e -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` prints nothing: every added or removed line in the hook starts with `#`."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's diff from a54d6b0e to the 9e59f2cf working tree (clean), with `#` at column 0 after the +/- marker. It does not establish that the check would catch every non-comment edit: a hunk line that itself begins `--- ` or `+++ ` would be dropped by the second filter, and none occurs here.

Command as quoted, cwd the worktree, 2026-12-02T07:00:12Z. The pipeline exit was 1 and nothing was printed, so rg matched no line (`$S/research-checks-output.txt`). The same command with an explicit `a54d6b0e 9e59f2cf` range also printed nothing.

**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/research-checks-output.txt`

---

## Claim 3: "No changed file is one the hook gates (its two patterns cover only `devcontainer-config/` paths; the hook itself and the guides are not gated), so no trailer is needed."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two patterns against the branch's changed paths (`git diff --name-only a54d6b0e..9e59f2cf`, seven files under `docs/`, `guides/` and `hooks/`). It does not establish anything about the scan script's own judgement of these commits.
**Legibility-target:** for-orchestrator-synthesis

The two patterns are `enforcement='^devcontainer-config/(Dockerfile|...|egress/)'` (`hooks/live-verify-gate.sh:107`) and `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`:115`), and `[ -n "$touched" ] || exit 0` (`:119`) exits before any trailer check when neither matches. No changed path starts with `devcontainer-config/` (paraphrased — no quote available because the claim covers absence: the name list from `git diff --name-only a54d6b0e..9e59f2cf` holds only `docs/reviews/*`, `docs/working/*`, `guides/*` and `hooks/live-verify-gate.sh`). This fixes pass 1's Claim 5b.

**Evidence:** `hooks/live-verify-gate.sh:107,115-119`

---

## Claim 4: "The comment-only check is what keeps `test/scripts/live-verify-trailer-scan.bats`'s digest of the hook's code lines unchanged."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the digest is computed over, and that its value is unchanged at HEAD. It does not establish that the check *causes* anything: the check observes the diff, and the edit being comment-only is what leaves the digest alone.
**Legibility-target:** for-author

The digest is not of the code lines as written. It drops comment and blank lines, then blanks the two pattern values:

```bash
# test/scripts/live-verify-trailer-scan.bats:288-296 (excerpt :292-296; enclosing @test ends :297 — read)
now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin)"
[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || ...
```

Check R computed `77c07e9eabdc0e010ebea89b7886bddd9b08fe61` at both HEAD and a54d6b0e, which matches the pinned value (`$S/research-checks-output.txt`). The relationship is the right way round: every changed line starts with `#` at column 0 (Claim 2), and the digest's filter `^[[:space:]]*#` drops every such line, so a diff that passes the check cannot move the digest. Two things are imprecise. "Is what keeps" reads as cause; the precise version is "the comment-only check shows the edit cannot move the digest". And "the hook's code lines" leaves out that the two pattern values are blanked, so a change to a pattern would not move the digest either (that one is pinned by the scan reader's own cases instead).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`, `$S/research-checks-output.txt`

---

## Claim 5: "`scripts/health-check.sh` and `scripts/run-tests.sh`: see "Final test gate" below."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:35`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc as committed at 9e59f2cf. It does not establish whether the author means to add the section before merging; if it is added, this verdict lapses.
**Legibility-target:** for-author

The doc's headings are `# Research: ...` (`:1`), `## What I read (at a54d6b0e)` (`:9`), `## Design choices ...` (`:17`), `## Gotchas` (`:24`), `## Verification` (`:29`) and `## For the dev cycle` (`:37`). `rg -n 'Final test gate'` finds only this line (`:35`). Pass 1 found the same dangling pointer (its Claim 8, "the review rubric's pass notes below"). The fix renamed the target but did not add it. A reader following the pointer finds no results for the two gates. Fix: add the section with the gate results, or drop the pointer.

**Evidence:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:1,9,17,24,29,35,37`

---

## Claim 6: "`guides/cc-isolated-usage.md`'s sentence on host-only tools named three; the hook gates four, with `cc-verify.sh` (added 2026-10-20)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:41`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of four and the guide's old and new wording. It does not re-verify the date "2026-10-20", which is carried from the 2026-11-25 doc's section 4.
**Legibility-target:** for-orchestrator-synthesis

`host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:115`) matches `host_tool_files()`, which echoes the same four names (`devcontainer-config/cc-isolated.sh:212-217`). The pre-fix guide line read "(`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`)" (the `-` side of `git diff 127bf0c1..9e59f2cf -- guides/cc-isolated-usage.md`).

**Evidence:** `hooks/live-verify-gate.sh:115`, `devcontainer-config/cc-isolated.sh:212-217`, `guides/cc-isolated-usage.md:974`

---

## Claim 7: "the hook's comment above its commit pattern said it accepts `-c` options; `git -c KEY=VALUE commit` is not matched. Comment line only."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old comment's text, the spaced `-c KEY=VALUE` form, and that only comment lines changed. The new comment's own precision is Claim 21b.
**Legibility-target:** for-orchestrator-synthesis

The old comment was "possibly with -C/-c options between `git` and `commit`" (`-` side of the diff at `hooks/live-verify-gate.sh:79-80` in 127bf0c1). In Probe P group A, `git -c commit.gpgsign=false commit -m x` gave `exit 0`, while `git commit -m x` gave `exit 2` with the same file staged. "Comment line only" is Claim 2.

**Evidence:** `hooks/live-verify-gate.sh:86-89`, `$S/probe-output.txt`

---

## Claim 8: "The host-only tools (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh`) carry `Host-tool-tested:` instead."

**Location:** `guides/cc-isolated-usage.md:973-975`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the list matches the hook's `host_tools` pattern and `host_tool_files()`. It does not establish the hook's comment-only narrowing for these files, which the guide does not mention.
**Legibility-target:** for-orchestrator-synthesis

Same evidence as Claim 6. The hook asks for `Host-tool-tested` when `host_touched` is non-empty and its diff is not comment-only: `if [ -n "$host_touched" ] && ! comment_only_diff "$host_touched"; then need+=("Host-tool-tested"); fi` (`hooks/live-verify-gate.sh:187`).

**Evidence:** `hooks/live-verify-gate.sh:115,187`, `devcontainer-config/cc-isolated.sh:212-217`

---

## Claim 9: "it reads only the index of the worktree it runs in, so a commit made in another checkout (`git -C DIR commit`, `cd DIR && git commit`) goes unchecked (or is judged by the wrong index), and so do some commits from the right place"

**Location:** `guides/cc-isolated-usage.md:975-978`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the other-checkout cases (no repository, another repository, and a nested linked worktree, including a false refusal from the wrong index) and the existence of right-worktree misses. It does not cover one point: with `-a` the hook also reads its own worktree's unstaged diff, so "only the index" is exact only about *which worktree*, not index versus working tree.
**Legibility-target:** for-orchestrator-synthesis

The file list comes from `files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0` (`hooks/live-verify-gate.sh:97`), run in the hook's cwd. With `-a`, `git diff --name-only` of the same cwd is added (`:99-102`). Nothing in the hook reads the directory the command names (paraphrased — no quote available because the claim covers absence: no `cd` or `-C` value is extracted anywhere in `:76-241`, which was read whole).

Probe P shows each case:
- Group C: commits in another worktree give `exit 0`.
- Group D: from a directory that is no repository, the hook gives `exit 0`.
- Group D: from another repository with a gated file staged, a commit of only `src/a.txt` in REPO gets `exit 2`. This is the "wrong index" case.
- Group C2: the same false refusal happens across worktrees of one repository.
- Groups A and B: the right-place misses.

**Evidence:** `hooks/live-verify-gate.sh:97-102`, `$S/probe-output.txt`

---

## Claim 10: "the [hook's header](../hooks/live-verify-gate.sh) ("WHICH COMMITS IT SEES") lists them"

**Location:** `guides/cc-isolated-usage.md:979`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the relative link resolves from `guides/` and that the named paragraph lists both kinds of miss. It does not establish that it lists all of them; it says "among others" and points to section 5.
**Legibility-target:** for-orchestrator-synthesis

`ls guides/../hooks/live-verify-gate.sh` resolves. The header paragraph begins `# WHICH COMMITS IT SEES. It lists the commit's files from the index of the` (`hooks/live-verify-gate.sh:53`) and names both the other-checkout case (`:57-63`) and the right-worktree misses (`:63-69`).

**Evidence:** `hooks/live-verify-gate.sh:53-74`

---

## Claim 11: "It reads only the index of the worktree it runs in, so a commit made in another checkout (`git -C DIR commit`, `cd DIR && git commit`) goes unchecked (or is judged by the wrong index), ... some commits from the right place go unchecked too."

**Location:** `guides/devcontainer-setup.md:266-269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 9. The clause "that is how build loops and the dev cycle commit" was in the earlier commit (context) and rests on the 2026-11-25 doc's sections 3 and the Answer, which mark the harness cwd as [inferred]. It is not re-verified here.
**Legibility-target:** for-orchestrator-synthesis

The evidence is the same as Claim 9 (`hooks/live-verify-gate.sh:97-102`; Probe P groups A-D).

**Evidence:** `hooks/live-verify-gate.sh:97-102`, `$S/probe-output.txt`

---

## Claim 12: "The [hook's header](../hooks/live-verify-gate.sh) ("WHICH COMMITS IT SEES") lists what it checks and what it misses, so treat it as a backstop and write the trailer on every commit that changes a gated file."

**Location:** `guides/devcontainer-setup.md:270-271`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the link resolves (`guides/../hooks/live-verify-gate.sh` exists) and that the header lists both the checked and the missed cases. For how the trailer rule sits with the comment-only narrowing, see Claim 20.
**Legibility-target:** for-orchestrator-synthesis

The header says checked: "`git commit`, and `git -C SUBDIR commit` or `cd SUBDIR && git commit` with SUBDIR inside that same worktree, are checked" (`hooks/live-verify-gate.sh:55-57`). It says missed: "A commit in any other checkout ... is not checked" (`:57-60`) and "Unchecked even in the right worktree, among others" (`:63-64`).

**Evidence:** `hooks/live-verify-gate.sh:53-74`

---

## Claim 13: "It lists the commit's files from the index of the worktree it runs in, never from the directory the command names."

**Location:** `hooks/live-verify-gate.sh:53-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the worktree as the unit and the hook never reading the named directory. It does not cover `-a`, where the list also includes the same worktree's unstaged tracked changes (`:99-102`). The `-F` message file is likewise read relative to the hook's cwd (`:196`, covered by the pre-existing "Message sources" paragraph).
**Legibility-target:** for-orchestrator-synthesis

`files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0` (`:97`). In Probe P group C, the hook in the main worktree did not see a staged file in a nested linked worktree, but saw it when run inside that worktree. Each linked worktree has its own index, so "worktree" is the right unit; "repository" (the 127bf0c1 wording) was not.

**Evidence:** `hooks/live-verify-gate.sh:97-102`, `$S/probe-output.txt`

---

## Claim 14: "it checks a commit only when that commit's worktree is the hook's own: `git commit`, and `git -C SUBDIR commit` or `cd SUBDIR && git commit` with SUBDIR inside that same worktree, are checked (subject to the exceptions below)"

**Location:** `hooks/live-verify-gate.sh:54-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three forms with the hook at the worktree's top and a relative SUBDIR. It does not establish the case where the shell resolves a relative SUBDIR from a different cwd than the hook's; the bats case's own comment notes that limit (`test/hooks/live-verify-gate.bats:678-679`).
**Legibility-target:** for-orchestrator-synthesis

Probe P group A gave `exit 2 | BLOCKED` for `git commit -m x`, `git -C devcontainer-config commit -m x` and `cd devcontainer-config && git commit -m x`. The bats case "not a gap: a commit made from a subdirectory ..." asserts exit 2 without the trailer and 0 with it for both SUBDIR forms (`test/hooks/live-verify-gate.bats:674-690`).

**Evidence:** `test/hooks/live-verify-gate.bats:674-690`, `$S/probe-output.txt`

---

## Claim 15: "A commit in any other checkout, `git -C DIR commit` or `cd DIR && git commit` with DIR in another repository or another worktree (even one nested below the hook's directory), is not checked"

**Location:** `hooks/live-verify-gate.sh:57-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "not checked against DIR's own files" for another repository and for a nested linked worktree, with absolute and relative DIR. Whether such a commit can still be *refused* (wrongly) is Claims 16a and 16b. The nested-worktree case is probed only; no bats case pins it.
**Legibility-target:** for-orchestrator-synthesis

Probe P group C: three commands into the nested worktree `.worktrees/wt`, which had a gated file staged, gave `exit 0` with the hook in `repo`. Group D: `git -C REPO commit` from no repository and `cd REPO && git commit` from another clean repository both gave `exit 0`. These match the bats KNOWN GAP cases (`test/hooks/live-verify-gate.bats:580-610`).

**Evidence:** `test/hooks/live-verify-gate.bats:580-610`, `$S/probe-output.txt`

---

## Claim 16a: "from a directory that is no repository the hook exits 0, and from another repository it judges that repository's index instead, which can also refuse an unrelated commit (test/hooks/live-verify-gate.bats, the KNOWN GAP cases)"

**Location:** `hooks/live-verify-gate.sh:60-63`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two hook locations named and the cited tests. Whether these two exhaust where the hook can sit for an other-checkout commit is Claim 16b.
**Legibility-target:** for-orchestrator-synthesis

The bats case "KNOWN GAP: the hook judges the index of the repository it runs in, so a commit of no gated file elsewhere is blocked" asserts `[ "$status" -eq 2 ] && [[ "$output" == *"devcontainer-config/egress/base.txt"* ]]` for both forms with the hook in OTHER (`test/hooks/live-verify-gate.bats:649-672`). The non-repository cases assert `unseen_today` (`:580-586`, `:596-602`). Probe P group D reproduced both: `exit 0` from `norepo`, and `exit 2 | BLOCKED` from `other` for a commit of `src/a.txt` only. The non-repository exit comes from `|| exit 0` at `hooks/live-verify-gate.sh:97`.

**Evidence:** `test/hooks/live-verify-gate.bats:580-672`, `hooks/live-verify-gate.sh:97`, `$S/probe-output.txt`

---

## Claim 16b: (implied by the same sentence) the account of how an other-checkout commit fares names only "a directory that is no repository" and "another repository" as the hook's location

**Location:** `hooks/live-verify-gate.sh:60-63`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the case the header's next sentence calls the build-loop layout: the hook in the main worktree, the commit in another worktree of the *same* repository. It does not establish how often the main worktree has a gated file staged in practice. Medium confidence because the sentence can be read as illustrative rather than exhaustive.
**Legibility-target:** for-author

The sentence says a commit in "another worktree (even one nested below the hook's directory)" is not checked, then explains the outcome by the hook's location: "from a directory that is no repository the hook exits 0, and from another repository it judges that repository's index instead, which can also refuse an unrelated commit". For the build-loop layout ("Build loops and the dev cycle commit this way", `:63`), the hook is in neither: it sits in another worktree of the same repository and judges *its own worktree's* index. That can also refuse wrongly. Probe P group C2: the main worktree has `devcontainer-config/egress/base.txt` staged, and `git -C <abs>/.worktrees/wt commit -m docs` (whose worktree has only `src/a.txt` staged) gave `exit 2 | BLOCKED`. The same commit with the hook inside the worktree gave `exit 0`. A reader would conclude the false refusal needs a second repository. The guides avoid this by saying "(or is judged by the wrong index)" generally (`guides/cc-isolated-usage.md:977-978`, `guides/devcontainer-setup.md:268`). A precise version: "from any other checkout of a repository (another repository, or another worktree of this one) it judges that checkout's index instead, which can also refuse an unrelated commit". This is a comment-only fix.

**Evidence:** `hooks/live-verify-gate.sh:57-63,97`, `$S/probe-output.txt` (group C2)

---

## Claim 17: "Unchecked even in the right worktree, among others ...: files the same command stages (`git add F && git commit`), paths named on the commit itself (`git commit -m x PATH`), a trailer's name anywhere in the command text (read as the trailer), and spellings the pattern below does not match, such as `git -c KEY=VALUE commit`"

**Location:** `hooks/live-verify-gate.sh:63-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each of the four with the hook in the right worktree and a gated file changed. It does not cover the section-5 forms not listed here ("among others").
**Legibility-target:** for-orchestrator-synthesis

Probe P results:
- Group B, with the file changed but not staged: `git add devcontainer-config/egress/base.txt && git commit -m x` gave `exit 0`, and `git commit -m x devcontainer-config/egress/base.txt` gave `exit 0`. The control `git commit -am x` gave `exit 2`.
- Group A, with the file staged: `git commit -m "docs: explain the Live-verified: rule"` gave `exit 0`, and `git commit -m x # Live-verified:` gave `exit 0`. The control `git commit -m x` gave `exit 2`.
- Group A, `-c` spellings: `git -c commit.gpgsign=false commit -m x`, `git -C . -c k=v commit -m x` and `git -c k=v -C . commit -m x` each gave `exit 0`.

The code mechanisms behind these:
- Trailer by name anywhere: `grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"` with `msg="$cmd"` (`:192,199-201`).
- Staging and pathspec: the file list is the current index (`:97`), read before the command runs.

**Evidence:** `hooks/live-verify-gate.sh:89,97,192,199-201`, `$S/probe-output.txt`

---

## Claim 18: "(probed, not tested)"

**Location:** `hooks/live-verify-gate.sh:64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that no case in `test/hooks/live-verify-gate.bats` feeds the hook any of the four forms, and that section 5 records them as probes. It does not search other suites. The scan suite tests its *own* reading of a trailer name in a subject (`test/scripts/live-verify-trailer-scan.bats:84-89`), which is the scan, not the hook.
**Legibility-target:** for-orchestrator-synthesis

Every hook payload in the suite was listed with `rg -n 'payload ' test/hooks/live-verify-gate.bats` (paraphrased — no quote available because the claim covers absence across 50+ payload lines). Each one is `git commit` with `-m`/`-F`/`--file`/`-am`, `git -C`/`cd` with REPO or SUBDIR, `--amend --no-edit`, or a non-commit command. None is `git add ... && git commit`, a pathspec after the message, a `-c KEY=VALUE` spelling, or a message naming a trailer without being one. The `git add` and `git -c commit.gpgsign=false commit` lines in the file are fixture setup run directly, not hook input (e.g. `git -C "$1" -c commit.gpgsign=false commit -qm init`, `:46`). Section 5's heading reads "Other forms the hook does not see (probed, not tested here)" (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86`).

**Evidence:** `test/hooks/live-verify-gate.bats:38-47,80-690`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-102`

---

## Claim 19: "the full list is section 5 of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md"

**Location:** `hooks/live-verify-gate.sh:68-69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each of the four listed misses has a row in section 5, and that section 5 holds the further forms. It does not establish that section 5 is exhaustive of every possible bypass; the nested-worktree case, for one, lives in sections 2 and 3, not section 5.
**Legibility-target:** for-orchestrator-synthesis

Each listed miss has its own row in section 5:

| Listed miss | Section 5 row | Location |
|---|---|---|
| Stage and commit in one call | `git add devcontainer-config/egress/base.txt && git commit -m x` | `:92` |
| Path named on the commit | `git commit -m x devcontainer-config/egress/base.txt` | `:94` |
| `-c KEY=VALUE` spelling | `git -c commit.gpgsign=false commit -m x` | `:95` |
| Trailer's name in the command | `git commit -m "docs: explain the Live-verified: rule"` | `:99` |

The section also lists the quoted-name, `--no-pager`/`--git-dir`, and `/usr/bin/git`/`bash -c` forms (`:96-98`).

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-102`

---

## Claim 20: "write the trailer on every commit that changes a gated file, and treat this hook as a backstop" (with the guides' identical rule), read against the header's own NARROWING that a comment-only change needs no trailer

**Location:** `hooks/live-verify-gate.sh:70-71`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the unconditional rule contradicts what the hook or its after-the-fact scan enforces. It does not establish that the narrowing is restated near the rule (it is not), and it does not judge whether the owner wants comment-only commits to carry a trailer.
**Legibility-target:** for-orchestrator-synthesis

There is no contradiction a reader would act on wrongly. The rule asks for a superset of what the hook demands: the hook lets a comment-only set through with no trailer ("a change confined to comment and blank lines is let through", `:31`). A trailer on such a commit is accepted, not refused, since the hook exits 0 once each needed trailer is present (`:203-205`), so over-compliance costs nothing. The after-the-fact check agrees with the unconditional reading: the scan lists comment-only commits that lack a trailer ("note: a commit that changes only comments or blank lines in a gated file is listed too; the hook asks those for no trailer", `test/scripts/live-verify-trailer-scan.bats:15`). A reader who follows the rule therefore keeps the watch quiet, while one who leans on the narrowing would show up in the scan.

**Evidence:** `hooks/live-verify-gate.sh:29-38,183-188,203-205`, `test/scripts/live-verify-trailer-scan.bats:15,91-95`

---

## Claim 21a: "possibly with -C DIR ... between `git` and `commit`; `-c KEY=VALUE` is not matched"

**Location:** `hooks/live-verify-gate.sh:86-88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `-C DIR` (separate word) and the spaced `-c KEY=VALUE`, before or after `-C`. It does not cover the attached form `-cKEY=VALUE`, which is Claim 21b.
**Legibility-target:** for-orchestrator-synthesis

The pattern is `'(^|[;&|[:space:]])git([[:space:]]+-[A-Za-z][^[:space:]]*|[[:space:]]+-C[[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)'` (`:89`). The second alternative takes `-C` plus one word. With the spaced form, `-c` is taken as a lone option and `KEY=VALUE` does not start with `-`, so `commit` is never reached. Probe P group A gave `git -C . -p commit -m x` → `exit 2`, and `git -c commit.gpgsign=false commit -m x`, `git -C . -c k=v commit -m x` and `git -c k=v -C . commit -m x` → `exit 0`.

**Evidence:** `hooks/live-verify-gate.sh:89`, `$S/probe-output.txt`

---

## Claim 21b: "or valueless single-dash options between `git` and `commit`"

**Location:** `hooks/live-verify-gate.sh:86-87`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which single-word options the first alternative accepts. It does not establish anything about double-dash options beyond `--no-pager`, all of which the `-[A-Za-z]` start excludes.
**Legibility-target:** for-author

The first alternative `[[:space:]]+-[A-Za-z][^[:space:]]*` (`:89`) takes any single-dash word, including one with an attached value. Probe P group A: `git -ccommit.gpgsign=false commit -m x` gave `exit 2 | BLOCKED`, so the attached `-cKEY=VALUE` *is* matched even though it carries a value. `git -p commit -m x` gave `exit 2`. `git --no-pager commit -m x` gave `exit 0`, consistent with "single-dash". The comment errs only in the safe direction (it under-states what is matched), and its key point, that spaced `-c KEY=VALUE` is not matched, holds. A precise version: "or any single-dash option written as one word (`-p`, `-cKEY=VALUE`) ... `-c KEY=VALUE` as two words is not matched".

**Evidence:** `hooks/live-verify-gate.sh:89`, `$S/probe-output.txt`

---

## Claim 22: Commit 9e59f2cf's message: "Header: checked per worktree, nested worktrees named; open-ended list of misses from the right worktree; the pre-existing -c comment corrected. Guides: the rule stated with no condition, the hook as a backstop, linked header; cc-verify.sh added to the host tools. Research doc: the correct reason no trailer is needed (no changed file is gated). Comment lines only in the hook." Notes: "the earlier commit message's reason for needing no trailer was wrong; the research doc carries the correct one."

**Location:** commit 9e59f2cf message, body lines 1-4
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each item against `git diff 127bf0c1..9e59f2cf`. "cc-verify.sh added" is true for `guides/cc-isolated-usage.md`; `guides/devcontainer-setup.md`'s edited paragraph names no host tools. It does not cover the precision of the corrected `-c` comment (Claim 21b) or of the header's consequence clause (Claim 16b).
**Legibility-target:** for-orchestrator-synthesis

Each item checks out:
- "Checked per worktree, nested worktrees named": `hooks/live-verify-gate.sh:53-60` ("worktree it runs in", "another worktree (even one nested below the hook's directory)").
- "Open-ended list": "among others" (`:64`).
- "-c comment corrected": `:86-88`.
- "Rule stated with no condition", "backstop" and "linked header" in the guides: `guides/cc-isolated-usage.md:975-979` and `guides/devcontainer-setup.md:266-271` ("write the trailer on every commit that changes a gated file", "[hook's header](../hooks/live-verify-gate.sh)").
- `cc-verify.sh` added: `guides/cc-isolated-usage.md:974`.
- "Research doc: the correct reason": `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31` (Claim 3).
- "Comment lines only": Claim 2.
- The Note on the earlier message: 127bf0c1 said "Comment lines only in the hook ..., so no trailer is needed by its own rule". The hook gates no `hooks/` path (`:107,115,119`), so the comment-only rule never applies to it. The earlier reason was indeed wrong (pass 1, Claim 26b).

**Evidence:** `hooks/live-verify-gate.sh:53-71,86-89,107,115,119`, `guides/cc-isolated-usage.md:973-979`, `guides/devcontainer-setup.md:266-271`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:35`): "see "Final test gate" below" points at a section that does not exist (the doc ends with "For the dev cycle"). This is pass 1's Claim 8 again under a new target name. Add the section with the `health-check.sh` / `run-tests.sh` results, or drop the pointer.

### Stale
- (none)

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`): "is what keeps ... digest unchanged" reads as cause, and "code lines" leaves out the blanked pattern values. Say "the comment-only check shows the edit cannot move the scan suite's digest (non-comment lines, pattern values blanked)".
- **Claim 16b** (`hooks/live-verify-gate.sh:60-63`): the outcome is explained only for a hook in no repository or in another repository. In the build-loop layout (hook in another worktree of the same repository) it judges its own worktree's index and can also refuse an unrelated commit (probed: exit 2). Say "from any other checkout (another repository, or another worktree of this one) it judges that checkout's index".
- **Claim 21b** (`hooks/live-verify-gate.sh:86-87`): "valueless single-dash options": any one-word single-dash option is matched, including attached `-cKEY=VALUE` (probed: exit 2). Say "single-dash options written as one word; `-c KEY=VALUE` as two words is not matched".

### Unverifiable
- (none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a fact-check report saved to docs/reviews/code-fact-check-report-live-verify-hook-says-pass2.md in that worktree, in the code-fact-check schema, with `**Replication:** k=1 (loop pass, decision 031)` and `Commit: 9e59f2cf` in the header.
- Answered: the seven claim groups in the brief.
  - (1) The header's worktree-as-unit wording and the SUBDIR, nested-worktree, no-repository and other-repository statements are verified by probe and by the bats KNOWN GAP and "not a gap" cases (Claims 13-16a). The consequence clause omits the same-repository, other-worktree false refusal (16b, Mostly accurate).
  - (2) All four right-worktree misses reproduce (17). None is fed to the hook by the bats suite, so "probed, not tested" holds (18). Each has a row in section 5; the pathspec commit is there at `:94`, not only in a bypass table (19).
  - (3) The unconditional trailer rule does not contradict the narrowing in any way a reader would act on: it asks for a superset, and the trailer scan lists comment-only commits anyway (20).
  - (4) The pattern comment: the spaced `-c KEY=VALUE` is correctly "not matched", `--no-pager` is correctly excluded, and the attached `-cfoo=bar` is matched, so "valueless" is imprecise (21a, 21b).
  - (5) Guides: four host tools match `host_tools` and `host_tool_files()`, the index wording is right, "(or is judged by the wrong index)" is right, and both `../hooks/live-verify-gate.sh` links resolve (8-12).
  - (6) Research doc: the comment-only command prints nothing (2). "No changed file is gated" holds (3). The digest claim is right in substance but loose in wording (4). The "Final test gate" section does not exist (5).
  - (7) Commit 9e59f2cf's message holds item by item (22).
- Out of scope: hook behaviour changes and fix design (owner chose Q-379 [1]); the commits in `a54d6b0e..127bf0c1` (context only); the review records under `docs/reviews/`; running `scripts/run-tests.sh` and `scripts/health-check.sh` (the gates the missing section should report); updating `docs/reviews/hallucination-patterns.md` (no candidate, and edits beyond this report were not permitted).
- Escalate: none. The findings are one dangling pointer and three wording tightenings, all comment or prose edits the author can make on the branch with no owner decision.
