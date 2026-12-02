# Code Fact-Check Report

**Repository:** /workspace (claude-workflows), worktree `/workspace/.worktrees/wt-2026-12-01-live-verify-hook-says-what-it-sees`
**Scope:** branch `docs/live-verify-hook-says-what-it-sees`, `git diff a54d6b0e..HEAD` (4 files: `hooks/live-verify-gate.sh`, `guides/devcontainer-setup.md`, `guides/cc-isolated-usage.md`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`) plus the commit message of 127bf0c1; one adjacent pre-existing hook comment (Claim 25)
**Checked:** 2026-12-01
**Commit:** 127bf0c1
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 28
**Summary:** 21 verified, 3 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim below matches a logged pattern (the closest family, "test count claimed in a commit/research doc", was checked directly in Claim 6 and holds).

Scratch dir for all captured output (referred to as `$S` below): `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-live-verify-hook-says-what-it-sees/fc1`.

Probe P (used by Claims 12, 14, 17-19, 21): `timeout 60 bash probe.sh <worktree>/hooks/live-verify-gate.sh "$S"`, cwd `$S`, exit 0, 2026-12-02T06:50:10Z. It builds the suite's `make_repo` fixture in a fresh `mktemp -d` under `$S` (global/system git config disabled, `GIT_CEILING_DIRECTORIES` at the temp root), feeds the hook payloads from chosen directories, and deletes the fixture. Script `$S/probe.sh`, output `$S/probe-output.txt`.

---

## Claim 1: "Its section 2 and the tests pin: with the hook outside DIR, `git -C DIR commit` and `cd DIR && git commit` are not seen ... Its section 5 probed, with the hook in the right directory, more unseen forms: `git add F && git commit`, `git -c K=V commit`, and others."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the 2026-11-25 research doc's Answer/section 5 and the bats KNOWN GAP section say what this line summarises; does not establish the hook's behaviour itself (Claims 17-21 do).
**Legibility-target:** for-orchestrator-synthesis

The cited doc's Answer says "Run from a directory that is no repository, the hook's `git diff --cached` fails and the hook exits 0 ..." and "Run from a second repository, the hook reads that repository's index" (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:14-15`); its section 5 table has rows `git add devcontainer-config/egress/base.txt && git commit -m x` → exit 0 and `git -c commit.gpgsign=false commit -m x` → exit 0 (`...outside-repo-test.md:92,95`). The bats file's last section pins both directory cases (`test/hooks/live-verify-gate.bats:580-610`).

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:10-21,86-102`, `test/hooks/live-verify-gate.bats:498-690`

---

## Claim 2: "Failure-pattern grep: no matches found (`grep -inE 'live-verify|trailer|hook.*(cwd|directory)|git -C' docs/failure-patterns.md`)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted grep against the worktree's `docs/failure-patterns.md` at 127bf0c1; does not establish that no relevant pattern exists under other wording.
**Legibility-target:** for-orchestrator-synthesis

Command `grep -inE 'live-verify|trailer|hook.*(cwd|directory)|git -C' docs/failure-patterns.md`, cwd the worktree, exit 1 (no match), 2026-12-02T06:50:56Z; empty output captured.

**Evidence:** `$S/failure-grep.txt`

---

## Claim 3: "The scan suite pins a digest of the hook's code lines, so any non-comment edit to the hook turns it red."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of the digest assertion and its failure message; does not establish exactly which line edits move the digest (the test's own comment says trailing comments on code lines count as code).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/scripts/live-verify-trailer-scan.bats:296
[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || { echo "the hook's code changed: its digest is now $now"; return 1; }
```
(excerpt ends :296; the enclosing test's comment at :291-293 explains the digest covers code lines — read.)

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`

---

## Claim 4: "Comment-only check: `git diff -U0 -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` prints nothing: every added line in the hook starts with `#`."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the committed hook diff a54d6b0e..HEAD (re-run with that range, since the doc's form diffs the working tree, which is now clean); does not establish that the command as written in the doc was run before staging.
**Legibility-target:** for-orchestrator-synthesis

Command `git diff -U0 a54d6b0e..HEAD -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'`, cwd the worktree, final `rg` exit 1 (no lines), 2026-12-02T06:50:27Z. A count of removed non-header lines (`rg -c '^-[^-]'`) printed nothing: the diff only adds lines (`hooks/live-verify-gate.sh:52-67`, all `#`).

**Evidence:** `$S/comment-only-check.txt` (empty), `hooks/live-verify-gate.sh:52-67`

---

## Claim 5a: "no other gated file changed (the guides are not gated)"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four changed paths against the hook's `enforcement` and `host_tools` regexes at HEAD; does not establish anything about other gates (e.g. code-review mechanic 7, which uses the same set).
**Legibility-target:** for-orchestrator-synthesis

```bash
# hooks/live-verify-gate.sh:99,107
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
```
`git diff --name-only a54d6b0e..HEAD | grep -E '<both regexes>'`, cwd `$S` (with `git -C` the worktree), grep exit 1, 2026-12-02T06:52:25Z: no changed path matches.

**Evidence:** `hooks/live-verify-gate.sh:99,107`, `$S/changed-paths.txt`, `$S/gated-grep.txt`

---

## Claim 5b: "By the hook's own rule (the Q-009 narrowing) such a change needs no trailer; no other gated file changed"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether `hooks/live-verify-gate.sh` is a file the hook gates; does not dispute the conclusion (this commit needs no trailer), only the stated reason.
**Legibility-target:** for-author

The sentence treats the hook as a gated file exempted by the comment-only narrowing ("no *other* gated file"). The hook's two patterns (quoted in Claim 5a, `hooks/live-verify-gate.sh:99,107`) are anchored at `^devcontainer-config/`, so `hooks/live-verify-gate.sh` is never gated, comment-only or not; the check in Claim 5a found no changed path matching. The Q-009 narrowing (`comment_only_diff`, `hooks/live-verify-gate.sh:120-173`) is only reached for files in those sets (`[ -n "$touched" ] || exit 0`, `hooks/live-verify-gate.sh:111`). Low stakes: the conclusion holds, but a reader would infer that a code change to the hook needs a trailer from this hook, which it does not. Precise version: "No changed file is one the hook gates (it gates only `devcontainer-config/` paths)."

**Evidence:** `hooks/live-verify-gate.sh:99,107,111,120-173`, `$S/gated-grep.txt`

---

## Claim 6: "`bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats test/hooks/hermetic-git.bats test/link-claude-home-wiring.bats`: 89 ok, 0 failures"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:32`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four suites at 127bf0c1 in this sandbox; does not establish the full `run-tests.sh` gate (a full bats run, not started by this reviewer, was running in the same worktree concurrently).
**Legibility-target:** for-orchestrator-synthesis

Command `timeout 300 bats <the four files>`, cwd the worktree, exit 0, 2026-12-02T06:50:27Z; output starts `1..89`, 89 `ok` lines, 0 `not ok`.

**Evidence:** `$S/bats-output.txt`

---

## Claim 7: "`scripts/hermeticity-lint --root .`: exit 0." / "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:33-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands' exit codes and the probe's first line in this sandbox at 127bf0c1; does not establish behaviour on a host with a confinement primitive.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 scripts/hermeticity-lint --root .` exit 0; `timeout 30 scripts/confine-tests.sh --probe` exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`; cwd the worktree, 2026-12-02T06:50:56Z.

**Evidence:** `$S/lint.txt`, `$S/confine.txt`

---

## Claim 8: "`scripts/health-check.sh` and `scripts/run-tests.sh`: results in the review rubric's pass notes below."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:35`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc at 127bf0c1; does not establish whether a later commit or a separate rubric file will carry those results.
**Legibility-target:** for-author

Nothing is below: the doc's sections are `## What I read`, `## Design choices`, `## Gotchas`, `## Verification`, `## For the dev cycle` (headings at :9, :17, :24, :29, :37), and the doc ends at :41 with the cc-verify note (paraphrased — no quote available because the claim is about absence of a section; `grep -n 'rubric\|pass notes'` matches only line 35 itself). No rubric for this branch exists yet under `docs/reviews/`. Either add the results when the rubric exists, or reword to point at the rubric file by name.

**Evidence:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:9-41`

---

## Claim 9: "Its sentence "`hooks/live-verify-gate.sh` refuses the commit otherwise" is true only for commits the hook sees, and build-loop commits are not among them."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote's accuracy and the "build-loop commits are not seen" premise (via Claim 20); does not judge the suggested rewording.
**Legibility-target:** for-orchestrator-synthesis

`CLAUDE.md:11`: "A change to an enforcement file needs a `Live-verified:` (or `Host-tool-tested:`) trailer, ... `hooks/live-verify-gate.sh` refuses the commit otherwise (log rows 45, 61, 71)." Quote is exact.

**Evidence:** `CLAUDE.md:11`

---

## Claim 10: "`guides/cc-isolated-usage.md`'s sentence on host-only tools names three (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`); the hook gates four, with `cc-verify.sh` (added 2026-10-20)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:41`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guide sentence, the hook regex, and the commit that added `cc-verify` to the hook; does not check other docs listing three tools (the bats header at `test/hooks/live-verify-gate.bats:8` also lists three).
**Legibility-target:** for-orchestrator-synthesis

Guide: "The host-only tools (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`) carry `Host-tool-tested:` instead." (`guides/cc-isolated-usage.md:973-974`). Hook: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:107`). `git log -G'cc-verify' -- hooks/live-verify-gate.sh` earliest: `d5fa26c15 2026-10-20 feat(cc-verify): unit 2 of 2, hardening, row-71 wiring and usage`.

**Evidence:** `guides/cc-isolated-usage.md:973-974`, `hooks/live-verify-gate.sh:107`, `test/hooks/live-verify-gate.bats:8`

---

## Claim 11: "The hook reads the index of the directory it runs in, not of the one the command names"

**Location:** `guides/cc-isolated-usage.md:974-975`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file-listing and diff reads; does not establish the `-F` message-file read (also cwd-relative, header :49-51).
**Legibility-target:** for-orchestrator-synthesis

```bash
# hooks/live-verify-gate.sh:89
files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0
```
No `-C`, and nothing in the script parses a directory out of `$cmd` (paraphrased — no quote available because the claim covers absence of code; the only `-C` in the script is inside the commit-detection regex at :81). Probe P rows P3-git-C/P3b-cd (exit 0 for a staged gated file in DIR) and P6 (exit 2 naming the other repo's file) confirm.

**Evidence:** `hooks/live-verify-gate.sh:81,89,93,127,129`, `$S/probe-output.txt`

---

## Claim 12: "a `git -C DIR commit` or `cd DIR && git commit` from outside DIR goes unchecked"

**Location:** `guides/cc-isolated-usage.md:975-976`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook run from a non-repository, from another repository, and from the parent checkout of a nested linked worktree; does not establish behaviour for submodules.
**Legibility-target:** for-author

Right for the case that matters (DIR is another checkout), but imprecise twice. (1) "from outside DIR" also describes `git -C devcontainer-config commit` run from the repo top, which *is* checked: Probe P row `P4-git-C-subdir ... exit=2 | names_file=yes`, pinned by `test/hooks/live-verify-gate.bats:674` ("not a gap: a commit made from a subdirectory ... is seen"). The real condition is "from outside DIR's checkout (worktree)". (2) "goes unchecked" omits the other outcome the tests pin: from another repository with a gated file staged there, an unrelated commit is *refused* (`test/hooks/live-verify-gate.bats:649` "... is blocked (exit 2 today; the header promises 0)"; Probe P row `P6-false-refusal-from-other-repo ... exit=2`). Since the guide's advice is "write the trailer yourself", the imprecision errs safe, and it points at the header for the forms. Tighter: "a commit made in another checkout (`git -C DIR commit`, `cd DIR && git commit`) is not checked against DIR's files: the hook judges its own directory's index, or none".

**Evidence:** `guides/cc-isolated-usage.md:974-977`, `test/hooks/live-verify-gate.bats:649-690`, `$S/probe-output.txt`

---

## Claim 13: "the hook's header ("WHICH COMMITS IT SEES") lists the forms"

**Location:** `guides/cc-isolated-usage.md:977`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the named paragraph exists and lists seen/unseen forms; accuracy of those lists is Claims 17-21.
**Legibility-target:** for-orchestrator-synthesis

`hooks/live-verify-gate.sh:53`: "# WHICH COMMITS IT SEES. It lists the commit's files from the index of the" followed by "Seen: ..." and "Not seen: ..." (:54-57).

**Evidence:** `hooks/live-verify-gate.sh:53-67`

---

## Claim 14: "It reads the index of the directory it runs in, so a `git -C DIR commit` or `cd DIR && git commit` made from outside DIR goes unchecked"

**Location:** `guides/devcontainer-setup.md:266-268`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 12 (same sentence shape); does not establish submodule behaviour.
**Legibility-target:** for-author

Same two imprecisions as Claim 12: "from outside DIR" literally covers the checked subdirectory case (Probe P `P4-git-C-subdir`/`P4b-cd-subdir`, exit 2), and "goes unchecked" omits the pinned false refusal from another repository (`test/hooks/live-verify-gate.bats:649`; Probe P `P6`, exit 2). The mechanism clause ("reads the index of the directory it runs in") is correct (Claim 11). Same tightening as Claim 12 applies.

**Evidence:** `guides/devcontainer-setup.md:266-270`, `test/hooks/live-verify-gate.bats:649-690`, `$S/probe-output.txt`

---

## Claim 15: "and that is how build loops and the dev cycle commit; the hook's header ("WHICH COMMITS IT SEES") lists the forms it sees and those it does not."

**Location:** `guides/devcontainer-setup.md:268-269`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dev-cycle skill's prescribed git form and shell location, and the header's existence; does not establish every build loop's actual commit commands.
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:86`: "The orchestrator's git (worktrees, staging, its commits, ...) is plain `git -C PATH …`"; `:32-33`: "the shell sits where the last successful `cd` took it ... and every build loop's and subagent's Bash call runs there too". The 2026-11-25 research doc's Answer: "Build loops and the orchestrator commit this way" (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:19`), with a real-harness observation in its section 3 (`:66-75`). Header paragraph: Claim 13.

**Evidence:** `skills/dev-cycle/SKILL.md:28-35,84-93,1126`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:19,66-75`

---

## Claim 16: "read relative to the hook's cwd (the project directory)" (pre-existing) — consistency with the new paragraph that follows it

**Location:** `hooks/live-verify-gate.sh:49-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the `-F` reader is cwd-relative and that the new paragraph does not contradict it; does not establish that Claude Code always starts the hook in the project directory (the 2026-11-25 doc's section 3 calls that likely, not observed).
**Legibility-target:** for-orchestrator-synthesis

```bash
# hooks/live-verify-gate.sh:185-189
while read -r f; do
  [ -n "$f" ] || continue
  f="${f%\"}"; f="${f#\"}"; f="${f%\'}"; f="${f#\'}"
  if [ -r "$f" ]; then msg="$msg"$'\n'"$(cat "$f")"; fi
done < <(printf '%s' "$cmd" | grep -Eo -- '(-F|--file)(=|[[:space:]]+)[^[:space:]]+' | sed -E 's/^(-F|--file)(=|[[:space:]]+)//')
```
The path is opened as given, i.e. relative to the hook's cwd. The new paragraph says the index is read from "the directory it runs in" (:53-54), the same directory; both are consistent. The parenthetical "(the project directory)" and the new "when the hook runs outside DIR" do not conflict: the project directory is exactly what DIR (a loop worktree) is outside of.

**Evidence:** `hooks/live-verify-gate.sh:49-54,185-189`

---

## Claim 17: "It lists the commit's files from the index of the directory it runs in, never from the directory the command names."

**Location:** `hooks/live-verify-gate.sh:53-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `files` (:89, :93) and the comment-only diff reads (:127, :129); does not cover the `-F` reader (Claim 16).
**Legibility-target:** for-orchestrator-synthesis

See Claim 11's quote of `hooks/live-verify-gate.sh:89`; `:93` and `:127`/`:129` likewise run `git diff` with no `-C`. Probe P: a staged gated change in DIR is invisible from outside (`P3-git-C-worktree-under-repo ... exit=0`), and another repo's index is used (`P6 ... exit=2 | names_file=yes`).

**Evidence:** `hooks/live-verify-gate.sh:89,93,127,129`, `$S/probe-output.txt`

---

## Claim 18: "Seen: `git commit`, `git -C SUBDIR commit` and `cd SUBDIR && git commit`, with SUBDIR in the repository the hook runs in. Not seen: `git -C DIR commit` and `cd DIR && git commit` when the hook runs outside DIR"

**Location:** `hooks/live-verify-gate.sh:54-57`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the subdirectory, nested-linked-worktree, hook-in-a-subdirectory and other-checkout cases in a fixture; does not establish submodules or `GIT_DIR`/`GIT_WORK_TREE` overrides.
**Legibility-target:** for-author

The listed forms are right for the tested fixtures (subdirectory seen: `test/hooks/live-verify-gate.bats:674-690`; Probe P `P4-git-C-subdir`/`P4b-cd-subdir` exit 2), but the stated conditions are imprecise, and wrong for this repository's own layout:

- **"in the repository" is the wrong unit; it is the worktree (index).** A linked worktree nested under the hook's directory is "in the repository" by any natural reading, and the hook does not see it. Probe P, gated change staged only in `repo/.wt/w1` (a `git worktree add` of the same repository), hook in `repo`: `P3-git-C-worktree-under-repo | cmd=git -C .wt/w1 commit -m x | exit=0` and `P3b-cd-worktree-under-repo | ... exit=0`, while the control from inside the worktree gives `exit=2`. That is exactly the build-loop layout here (`/workspace/.worktrees/wt-*` under `/workspace`), so the "Seen" condition read literally classifies loop commits as seen, in tension with the next sentence ("Build loops and the dev cycle commit this way", :59-60).
- **"when the hook runs outside DIR" overlaps "Seen".** The tested SUBDIR case has the hook at the repo top, i.e. outside SUBDIR, yet it is seen. Conversely the hook inside a subdirectory of the repo sees a commit naming the repo top (Probe P `P5-hook-in-subdir-names-top ... exit=2`, `P5b ... exit=2`), although DIR is not a subdirectory of the hook's directory.

The mechanism sentence (:53-54) is correct, so the conclusion follows from it; only the condition summary misleads. Precise version: "Seen: any of these forms when DIR is in the same worktree as the directory the hook runs in (same index). Not seen: DIR in another checkout — another repository, or another worktree of this one, even one nested below the hook's directory."

**Evidence:** `hooks/live-verify-gate.sh:53-60,89`, `test/hooks/live-verify-gate.bats:674-690`, `$S/probe.sh`, `$S/probe-output.txt`

---

## Claim 19: "from a directory that is no repository it exits 0, and from another repository it judges that repository's index instead (test/hooks/live-verify-gate.bats, the KNOWN GAP cases)"

**Location:** `hooks/live-verify-gate.sh:57-59`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both outcomes and that the KNOWN GAP cases pin them; does not establish behaviour when the hook's directory is a bare repository or a submodule.
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/hooks/live-verify-gate.bats:563-568
unseen_today() {  # the gap: exit 0 and no output, where the header promises exit 2
  [ "$status" -eq 0 ] && [ -z "$output" ] && return 0
  ...
}
```
(excerpt elides :565-567, the failure message — read.) Used by the four "not seen" KNOWN GAP cases (`:580-610`), two from `NOREPO`. The wrong-index case asserts exit 2 naming OTHER's file: `[ "$status" -eq 2 ] && [[ "$output" == *"devcontainer-config/egress/base.txt"* ]]` (`:662`), file staged only in OTHER (`:655-656`). Mechanism: `files="$(git diff --cached ...)" || exit 0` (`hooks/live-verify-gate.sh:89`). Bats run (Claim 6) passed all of these; Probe P rows `P7-norepo` exit 0 and `P6` exit 2 reproduce them.

**Evidence:** `test/hooks/live-verify-gate.bats:563-568,580-610,649-672`, `hooks/live-verify-gate.sh:89`, `$S/bats-output.txt`, `$S/probe-output.txt`

---

## Claim 20: "Build loops and the dev cycle commit this way."

**Location:** `hooks/live-verify-gate.sh:59-60`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the prescribed forms and shell location in `skills/dev-cycle/SKILL.md` and the 2026-11-25 research doc's Answer and section 3; does not establish what every individual loop typed.
**Legibility-target:** for-orchestrator-synthesis

See Claim 15's quotes (`skills/dev-cycle/SKILL.md:32-33,86`; `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:19`). The orchestrator's land step is `git -C WT -c commit.gpgSign=false commit -q --no-verify -F` (`skills/dev-cycle/SKILL.md:1126`), which is also unseen for the separate `-c` reason (Claim 21).

**Evidence:** `skills/dev-cycle/SKILL.md:28-35,84-93,1126`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:19,66-75`

---

## Claim 21: "Also unseen, even from the right directory (probed, not tested): files the same command stages (`git add F && git commit`) and spellings the pattern below does not match, such as `git -c KEY=VALUE commit` (docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md, section 5)."

**Location:** `hooks/live-verify-gate.sh:60-64`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both named forms with the hook inside the repo, the section-5 citation, and that no hook test pins them; does not establish the other section-5 forms.
**Legibility-target:** for-orchestrator-synthesis

```bash
# hooks/live-verify-gate.sh:81
printf '%s' "$cmd" | grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-[A-Za-z][^[:space:]]*|[[:space:]]+-C[[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)' || exit 0
```
`-c` matches the single-dash alternative with no value, so `KEY=VALUE` blocks reaching `commit`. Probe P, hook in the repo: `P2-add-and-commit-unstaged | git add devcontainer-config/egress/base.txt && git commit -m x | exit=0`; `P1-dash-c-kv | git -c commit.gpgsign=false commit -m x | exit=0` against control `P0-plain-staged | git commit -m x | exit=2`. Section 5 lists both (`...outside-repo-test.md:92,95`). "Not tested": `rg 'git add [^"]*&& git commit|git -c [^ ]+ commit'` in the hook suite matches only fixture setup commits (`test/hooks/live-verify-gate.bats:240,367,454,490`), never a hook payload.

**Evidence:** `hooks/live-verify-gate.sh:81`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-102`, `$S/probe-output.txt`

---

## Claim 22: "the pattern below"

**Location:** `hooks/live-verify-gate.sh:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the commit-detection pattern follows the paragraph in the file; does not establish anything about its correctness.
**Legibility-target:** for-orchestrator-synthesis

The paragraph ends at :67; the pattern is at `hooks/live-verify-gate.sh:81` (quoted in Claim 21), introduced by "# Only `git commit` ..." (:79).

**Evidence:** `hooks/live-verify-gate.sh:62,79-81`

---

## Claim 23: "The owner chose to leave it so (Q-379 [1])."

**Location:** `hooks/live-verify-gate.sh:64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the archived entry's status and recorded answer; does not establish anything beyond option [1]'s text.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/questions-archive.md:10859-10860`: "**Status:** ANSWERED" / "Q-379: [1]"; option [1] is "**[1] Leave it, say so, watch** | The hook's header and the two guides that describe it say which commits it sees" (`:10876`); recorded "(owner, in session: "Q-379: [1]"): leave the hook as it is, say which commits it sees, and watch" (`:10884`).

**Evidence:** `docs/working/questions-archive.md:10858-10884`

---

## Claim 24: "After the fact, scripts/live-verify-trailer-scan.sh lists commits on main that change a gated file with no trailer of its kind; the dev cycle's watch Q-387 (docs/working/watching.md) runs it."

**Location:** `hooks/live-verify-gate.sh:64-67`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script header's statement of what it lists and the watch's Check line; does not establish the script's correctness (its own suite) or that "main" is the default branch on every clone (the script scans "the default branch", which is main here).
**Legibility-target:** for-orchestrator-synthesis

Script header: "list the commits on the default branch, after a cursor, that change a file hooks/live-verify-gate.sh gates and whose message lacks that file's trailer" (`scripts/live-verify-trailer-scan.sh:2-4`). Watch: "### Q-387 · live-verify-trailer-gap" ... "**Check:** from a checkout of main, `bash scripts/live-verify-trailer-scan.sh CURSOR`" (`docs/working/watching.md:187,194`), with dated readings through 2026-12-02-0626 (`:199-206`).

**Evidence:** `scripts/live-verify-trailer-scan.sh:2-13`, `docs/working/watching.md:187-206`

---

## Claim 25: "Only `git commit` (possibly after other commands in a chain, possibly with -C/-c options between `git` and `commit`)." (pre-existing, adjacent; not in the diff)

**Location:** `hooks/live-verify-gate.sh:79-80`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `-c KEY=VALUE` as git spells it; does not cover `-C DIR`, which the pattern does accept (Probe P `P4-git-C-subdir`).
**Legibility-target:** for-author

The pattern (quoted in Claim 21, `hooks/live-verify-gate.sh:81`) takes `-c` as a valueless option, so a command with `-c KEY=VALUE` before `commit` is not recognised (Probe P `P1-dash-c-kv ... exit=0`). The new paragraph two blocks above now says so correctly (:62-63), so the file contradicts itself. Pre-existing, outside this diff's lines; reported because claim set item 6 asks whether the new paragraph conflicts with pre-existing header text and this is the one place it does. Precise version: "possibly with -C DIR or valueless single-dash options; `-c KEY=VALUE` is not matched (see WHICH COMMITS IT SEES)". Editing it would change a comment line only.

**Evidence:** `hooks/live-verify-gate.sh:62-63,79-81`, `$S/probe-output.txt`

---

## Claim 26a: "Comment lines only in the hook (git diff -U0 shows only # lines)"

**Location:** commit 127bf0c1 message, body line 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the committed hook diff a54d6b0e..127bf0c1; does not cover the guides (not comments, and not claimed to be).
**Legibility-target:** for-orchestrator-synthesis

See Claim 4: the range diff of `hooks/` has no non-`#` added or removed lines (exit 1 from the filtering `rg`, 2026-12-02T06:50:27Z).

**Evidence:** `$S/comment-only-check.txt`, `hooks/live-verify-gate.sh:52-67`

---

## Claim 26b: "so no trailer is needed by its own rule."

**Location:** commit 127bf0c1 message, body line 1
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers whether the hook's comment-only rule is what exempts this commit; does not dispute that no trailer is needed. Medium confidence because "its own rule" can be read as "the hook's rule overall" (under which the sentence is true); the "so" and the research doc's explicit "(the Q-009 narrowing)" make the comment-only reading the natural one.
**Legibility-target:** for-author

Same defect as Claim 5b: `hooks/live-verify-gate.sh` matches neither `enforcement` nor `host_tools` (both `^devcontainer-config/`, `hooks/live-verify-gate.sh:99,107`), so the hook asks no trailer for any change to itself, comment-only or not; the narrowing at `:120-173` never runs for it (`[ -n "$touched" ] || exit 0`, `:111`). Gated-path check: `$S/gated-grep.txt` (grep exit 1). Low stakes for a commit message already written; it matters only if copied into later records. Precise version: "the hook gates only `devcontainer-config/` paths, so no trailer is needed".

**Evidence:** `hooks/live-verify-gate.sh:99,107,111`, `$S/gated-grep.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5b** (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`): treats the hook as a gated file exempted by the Q-009 comment-only narrowing; the hook gates only `devcontainer-config/` paths, so it is never gated. Reword to "no changed file is one the hook gates".
- **Claim 8** (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:35`): "results in the review rubric's pass notes below": there is nothing below. Add the results or name the rubric file.
- **Claim 25** (`hooks/live-verify-gate.sh:79-80`, pre-existing, adjacent): "possibly with -C/-c options" — `-c KEY=VALUE` is not matched; now contradicts the new paragraph at :62-63. Comment-only fix.
- **Claim 26b** (commit 127bf0c1 message): same mistaken reason as 5b ("by its own rule"); conclusion holds. Fix only if the wording is reused elsewhere.

### Stale
- (none)

### Mostly Accurate
- **Claim 12** (`guides/cc-isolated-usage.md:975-976`) and **Claim 14** (`guides/devcontainer-setup.md:266-268`): "from outside DIR goes unchecked" — "outside DIR" also covers the checked subdirectory case, and "unchecked" omits the pinned false refusal from another repository. Say "a commit made in another checkout is not checked against DIR's files: the hook judges its own directory's index, or none".
- **Claim 18** (`hooks/live-verify-gate.sh:54-57`): the seen/not-seen conditions use "repository" and "outside DIR"; the real unit is the worktree's index. A linked worktree nested under the hook's directory (this repo's `/workspace/.worktrees/wt-*` layout) is "in the repository" yet unseen (probed: exit 0), and "outside DIR" also covers the seen SUBDIR case. Say "DIR in the same worktree as the hook's directory" / "DIR in another checkout, including another worktree of this repository nested below it".

### Unverifiable
- (none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a fact-check report saved to docs/reviews/code-fact-check-report-live-verify-hook-says-pass1.md in that worktree, in the code-fact-check schema, with `**Replication:** k=1 (loop pass, decision 031)` and `Commit: <HEAD short sha>` in the header.
- Answered: all eight claim groups in the brief. (1) Header seen/not-seen: forms right, conditions imprecise ("repository" should be worktree; nested-worktree probe shows the build-loop layout is unseen while the text reads as seen) — Claim 18; non-repo exit 0 and wrong-index pinned — Claim 19; "build loops and the dev cycle commit this way" supported — Claim 20. (2) `git add F && git commit` and `git -c K=V commit` unseen, probed not tested, pattern is below — Claims 21-22. (3) Scan script and Q-387 — Claim 24. (4) Q-379 [1] — Claim 23. (5) Guides: "goes unchecked" is imprecise (false refusal omitted; subdirectory overlap) but errs safe — Claims 12, 14. (6) No contradiction with "read relative to the hook's cwd (the project directory)" — Claim 16; the one pre-existing contradiction is the `-c` comment at :79-80 — Claim 25. (7) Research doc: 89 ok, lint, confine probe, failure grep, CLAUDE.md quote, cc-verify note all verified; "the guides are not gated" verified, but the doc's premise that the hook itself is gated is wrong (5b), and "results ... below" points at nothing (8). (8) Commit message: comment-only verified (26a); its reason "by its own rule" mistaken (26b).
- Out of scope: hook behaviour changes and fix design (owner chose Q-379 [1]); the other section-5 bypass forms; submodule / `GIT_DIR` cases; full `run-tests.sh` and `health-check.sh` gates (a full bats run not started by this reviewer was running in the same worktree during this pass).
- Escalate: none. All findings are comment/prose-level fixes the author can make on the branch; none needs the owner.
