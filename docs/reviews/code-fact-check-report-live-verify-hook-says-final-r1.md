# Code Fact-Check Report

Commit: 72bc6a96

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-01-live-verify-hook-says-what-it-sees`, branch `docs/live-verify-hook-says-what-it-sees`)
**Scope:** `git diff a54d6b0e..72bc6a96` excluding `docs/reviews/` (hooks/live-verify-gate.sh, guides/cc-isolated-usage.md, guides/devcontainer-setup.md, docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md) plus the commit messages of 9e59f2cf, d5070e26, caa4a100, 72bc6a96. Final confirming pass, replicate r1 of k=3.
**Checked:** 2026-12-01 (probes run 2026-12-02T07:32Z UTC)
**Total claims checked:** 28
**Summary:** 23 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Execution provenance (all commands run from the worktree root unless stated; captured output under the scratch dir `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-live-verify-hook-says-what-it-sees/fcF1/`, called SCR below):

- E1 fixture probe: `timeout 60 bash probe.sh "$S" "$HOOK"` (cwd SCR; `probe.sh` builds a repo as the suite's `make_repo` does, with `GIT_CEILING_DIRECTORIES`, `GIT_CONFIG_NOSYSTEM=1`, `HOME` inside SCR, and feeds the hook payloads from chosen directories), exit 0, 2026-12-02T07:32:07Z, output `SCR/probe-out.txt`, script `SCR/probe.sh`.
- E2 comment-only check (the research doc's exact pipeline), exit 1 (rg no match), 0 bytes, 2026-12-02T07:32:16Z, `SCR/commentonly.txt`.
- E3 failure-pattern grep (research doc's exact command), exit 1 (no match), `SCR/fpgrep.txt`.
- E4 `timeout 300 bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats test/hooks/hermetic-git.bats test/link-claude-home-wiring.bats`, exit 0, 89 `ok`, 0 `not ok`, finished by 2026-12-02T07:32:55Z, `SCR/bats.txt`.
- E5 `timeout 300 scripts/hermeticity-lint --root .`, exit 0, `SCR/lint.txt`.
- E6 `timeout 60 scripts/confine-tests.sh --probe`, exit 3, `SCR/confine.txt`.
- E7 per-commit comment-only check: `git show -U0 --format= <c> -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#' | wc -l` for 9e59f2cf and d5070e26: 0 and 0 (inline output, same session).

Probe processes: all ran in the foreground under `timeout` and exited; nothing left running.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 10 entries) compared: the nearest pattern is "a specific name asserted without running it" (`build-loop.sh --check-answer`). Every command and script name this branch asserts (`confine-tests.sh --probe`, `hermeticity-lint --root .`, the four bats suites, `live-verify-trailer-scan.sh`, `health-check.lock`) was run or grepped here; none matches the pattern.

---

## Claim 1: "Its section 2 and the tests pin: with the hook outside DIR, `git -C DIR commit` and `cd DIR && git commit` are not seen (exit 0 from a non-repository, the other repository's index judged from a second repository); `git -C SUBDIR commit` and `cd SUBDIR && git commit` inside the hook's repository are seen. Its section 5 probed ... `git add F && git commit`, `git -c K=V commit`, and others."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:11`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the dev-cycle reader of the research record
**Scope:** Covers that the 2026-11-25 record's section 2 and the bats KNOWN GAP / "not a gap" cases pin exactly these outcomes, and that section 5 lists the two named probed forms; does not establish the record's section 3 (real-harness) observation.

The suite pins both outside-the-repo outcomes and the subdirectory case:

```bash
# test/hooks/live-verify-gate.bats:506-507
#   - in a directory that is no repository, `git diff` fails and the hook exits 0;
#   - in another repository, the hook judges that repository's index instead.
```

```bash
# test/hooks/live-verify-gate.bats:684
  for c in "cd devcontainer-config && git commit -m \"feat: widen egress\"" "git -C devcontainer-config commit -m \"feat: widen egress\""; do
```

Section 5's table has the rows `git add devcontainer-config/egress/base.txt && git commit -m x` and `git -c commit.gpgsign=false commit -m x` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:92,95`). E4 ran the suite green (89 ok), and E1 reproduced each outcome (e.g. `rc=0 | dir=norepo | cmd=git -C …/wt commit -m x`).

**Evidence:** `test/hooks/live-verify-gate.bats:498-690`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:37-64,86-102`, `SCR/bats.txt`, `SCR/probe-out.txt`

---

## Claim 2: "Other suites naming the hook (`test/scripts/live-verify-trailer-scan.bats`, `test/hooks/hermetic-git.bats`, `test/link-claude-home-wiring.bats`) do not pin the forms."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:13`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the dev-cycle reader of the research record
**Scope:** Covers that each of the three suites names the hook and that no test under `test/` exercises the outside-directory, stage-and-commit, pathspec, `-c K=V` or trailer-name forms; does not establish that these three are the only other suites naming the hook.

`rg -ln 'live-verify-gate'` over the three files lists all three (paraphrased — no quote available because the claim covers presence of a name across files, not one snippet). `rg -n 'git add [^"]*&& git commit|git -c [a-z]|commit -m [^ ]+ devcontainer|Live-verified: rule' test/` returns no live-verify case (paraphrased — no quote available because the claim covers absence of code: no matching grep results).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`, `test/hooks/hermetic-git.bats`, `test/link-claude-home-wiring.bats`

---

## Claim 3: "`hooks/live-verify-gate.sh`: the header (lines 1 to 51) said what it enforces ... but not which commits it never sees"; devcontainer-setup "already said 'a commit made from another directory, for one'"; cc-isolated-usage "said nothing about it".

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:12-14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the dev-cycle reader of the research record
**Scope:** Covers the base-commit (a54d6b0e) text of the three files as shown by the branch diff; does not establish anything about later revisions.

The diff's first hook hunk opens at `@@ -49,6 +49,30 @@` with base lines 49-51 ending `# project directory). Disable with CC_LIVE_VERIFY_GATE_DISABLE=1.` and no earlier paragraph about which commits are seen. The devcontainer guide's removed line reads `-another directory, for one. \`scripts/live-verify-trailer-scan.sh CURSOR\` is the check`; the cc-isolated guide's removed line reads `-(\`cc-exit-scan.sh\`, \`cc-gitdir.sh\`, \`cc-push.sh\`) carry \`Host-tool-tested:\` instead. The full loop is in` with no mention of directories.

**Evidence:** `git diff a54d6b0e..72bc6a96 -- hooks guides`, `hooks/live-verify-gate.sh:49-51`

---

## Claim 4: "Failure-pattern grep: no matches found (`grep -inE 'live-verify|trailer|hook.*(cwd|directory)|git -C' docs/failure-patterns.md`)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the dev-cycle reader of the research record
**Scope:** Covers the exact command as written, run at 72bc6a96; does not establish that the pattern set is the right one to search.

E3: the command exited 1 with empty output (grep's "no match") at 2026-12-02T07:32Z, cwd the worktree root.

**Evidence:** `SCR/fpgrep.txt` (empty)

---

## Claim 5: "The scan suite pins a digest of the hook's code lines, so any non-comment edit to the hook turns it red."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a future editor of the hook
**Scope:** Covers which hook lines the digest test reads; does not establish behaviour of any other suite on such an edit.

The digest blanks the two pattern values before hashing:

```bash
# test/scripts/live-verify-trailer-scan.bats:295-296
    now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin)"
    [ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || { echo "the hook's code changed: its digest is now $now"; return 1; }
```

So an edit confined to the value of `enforcement=` or `host_tools=` (`hooks/live-verify-gate.sh:109,117`) does not move the digest; the scan suite covers those values by reading them, not by the digest. Precise version: "any non-comment edit to the hook other than to the two pattern values turns it red". The research doc's own Verification bullet (line 31) states the blanking correctly; only this Gotchas line drops it.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`, `hooks/live-verify-gate.sh:109,117`

---

## Claim 6: "Comment-only check: `git diff -U0 a54d6b0e -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` prints nothing ... No changed file is one the hook gates (its two patterns cover only `devcontainer-config/` paths ...) ... the edit cannot move ... digest (taken over its non-comment, non-blank lines, with the two pattern values blanked)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:31`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the reviewer deciding whether a trailer was needed
**Scope:** Covers the hook diff a54d6b0e..worktree (equal to 72bc6a96, worktree clean), the two gate regexes, and the digest's filter; does not establish anything about commits outside this range.

E2 printed nothing (0 bytes); without the last filter the pipeline yields 30 changed lines, all starting `#`. Both gate patterns are anchored on `devcontainer-config/`:

```bash
# hooks/live-verify-gate.sh:109
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
# hooks/live-verify-gate.sh:117
host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
```

The digest's filter `grep -vE '^[[:space:]]*(#|$)'` (`test/scripts/live-verify-trailer-scan.bats:295`) drops every column-0 `#` line, so the change cannot move it; E4's digest case passed.

**Evidence:** `SCR/commentonly.txt`, `SCR/bats.txt`, `hooks/live-verify-gate.sh:109,117`, `test/scripts/live-verify-trailer-scan.bats:295`

---

## Claim 7: "`bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats test/hooks/hermetic-git.bats test/link-claude-home-wiring.bats`: 89 ok, 0 failures" (and the Final test gate's two-suite run: exit 0, digest case passes)

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:32,42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the reviewer reading the gate record
**Scope:** Covers these four suites at 72bc6a96 (whose hook is byte-identical in code to d5070e26); does not establish the full suite.

E4: exit 0, `grep -c '^ok'` = 89, `grep -c '^not ok'` = 0, including `the hook's code is the code the scan was written against` (paraphrased — no quote available because the claim is about a test run's counts, captured in the log rather than in source).

**Evidence:** `SCR/bats.txt`

---

## Claim 8: "`scripts/hermeticity-lint --root .`: exit 0."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:33,43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the reviewer reading the gate record
**Scope:** Covers the lint at 72bc6a96; does not establish confinement (the lint is triage per CLAUDE.md).

E5 exited 0 (paraphrased — no quote available because the claim is an exit status, captured in the log).

**Evidence:** `SCR/lint.txt`

---

## Claim 9: "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the reviewer reading the gate record
**Scope:** Covers this sandbox at probe time; does not establish behaviour on a host with a confinement primitive.

E6: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (identical text).

**Evidence:** `SCR/confine.txt`

---

## Claim 10a: "Run at d5070e26 (after review pass 2; later commits change only this doc and review records)"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the reviewer reading the gate record
**Scope:** Covers the file set of commits after d5070e26; does not establish when the gate actually ran.

`git diff --stat d5070e26..72bc6a96` lists one file, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md | 9 +++++++++` (paraphrased — no quote available because the claim is about a diff's file list, not source text).

**Evidence:** `git diff --stat d5070e26..72bc6a96`

---

## Claim 10b: "`scripts/run-tests.sh --jobs 4`: exit 0, 3074 ok, 0 not ok ...; `scripts/health-check.sh`: exit 0, 'All checks passed.'. During the full test run, `test/scripts/health-check.bats` waited several minutes on the shared lock `/workspace/.git/health-check.lock` ..."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:41,44`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** the reviewer reading the gate record
**Scope:** Covers only that the lock path is where the script would put it; does not establish the 3074 count, the exits, or the wait (the full suite and health check were not re-run, per the brief).

The lock lives in the git common dir:

```bash
# scripts/health-check.sh:1153-1154
    d="$(git -C "$REPO_ROOT" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || return 0
    lk="$d/health-check.lock"
```

For a worktree of `/workspace` that is `/workspace/.git/health-check.lock`, consistent with the claim. Blocker for the rest: execution required (a full `run-tests.sh` and `health-check.sh` run), skipped by instruction.

**Evidence:** `scripts/health-check.sh:1148-1156`

---

## Claim 11: CLAUDE.md "Its sentence '`hooks/live-verify-gate.sh` refuses the commit otherwise' is true only for commits the hook sees, and build-loop commits are not among them."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:49`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner (suggested CLAUDE.md wording)
**Scope:** Covers the quote and the nested-worktree layout outcome; does not establish the suggested wording's adequacy (owner's call).

```
# CLAUDE.md:11
... `hooks/live-verify-gate.sh` refuses the commit otherwise (log rows 45, 61, 71).
```

E1, nested linked worktree with a gated file staged, hook at the main checkout: `rc=0 | dir=repo | cmd=git -C …/repo/.worktrees/wt commit -m x` and `rc=0 | dir=repo | cmd=cd …/repo/.worktrees/wt && git commit -m x`, while the same commit with the hook in the worktree gives `rc=2`.

**Evidence:** `CLAUDE.md:11`, `SCR/probe-out.txt`

---

## Claim 12: "`guides/cc-isolated-usage.md`'s sentence on host-only tools named three; the hook gates four, with `cc-verify.sh` (added 2026-10-20)."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:50`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the dev-cycle reader of the research record
**Scope:** Covers the hook's regex and the date cc-verify entered the hook; does not establish the other places that list host tools (e.g. the bats file header, which still names three at `test/hooks/live-verify-gate.bats:8`, outside this diff).

`host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:117`). `git log -S'cc-verify' -- hooks/live-verify-gate.sh` earliest: `d5fa26c15 2026-10-20 feat(cc-verify): unit 2 of 2, hardening, row-71 wiring and usage`.

**Evidence:** `hooks/live-verify-gate.sh:117`, commit d5fa26c15

---

## Claim 13: "the hook's comment above its commit pattern said it accepts `-c` options; `git -c KEY=VALUE commit` is not matched. Comment line only."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a future editor of the hook
**Scope:** Covers the old comment text and the pattern's behaviour on `-c K=V`; does not establish behaviour on other option spellings (see Claim 24).

Removed line: `-# Only \`git commit\` (possibly after other commands in a chain, possibly with -C/-c`. E1: `rc=0 | dir=repo | cmd=git -c commit.gpgsign=false commit -m x` with a gated file staged (vs `rc=2` for plain `git commit -m x`). E2 confirms only comment lines changed.

**Evidence:** `hooks/live-verify-gate.sh:87-91`, `SCR/probe-out.txt`, `SCR/commentonly.txt`

---

## Claim 14: "The host-only tools (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh`) carry `Host-tool-tested:` instead."

**Location:** `guides/cc-isolated-usage.md:973-975`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** an operator reading the cc-isolated guide
**Scope:** Covers the hook's host-tool regex; does not establish that `cc-isolated.sh`'s `host_tool_files()` agrees (pinned by the existing bats case at `test/hooks/live-verify-gate.bats:396`, which E4 ran green).

`host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'` (`hooks/live-verify-gate.sh:117`): exactly the four named.

**Evidence:** `hooks/live-verify-gate.sh:117`, `SCR/bats.txt`

---

## Claim 15: "it reads only the index of the worktree it runs in, so a commit made in another checkout (`git -C DIR commit`, `cd DIR && git commit`) goes unchecked (or is judged by the wrong index), and so do some commits from the right place; the [hook's header](../hooks/live-verify-gate.sh) ('WHICH COMMITS IT SEES') names the main ones."

**Location:** `guides/cc-isolated-usage.md:975-979`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** an operator reading the cc-isolated guide
**Scope:** Covers the checkout the hook reads, the unchecked/wrong-index outcomes, right-place misses, and the link target; does not establish the `-a` case's file source beyond the qualifier noted.

Mechanism and conclusion hold (E1: other checkout `rc=0`; wrong index `rc=2 | dir=repo/.worktrees/wt | cmd=git -C …/repo commit -m docs` naming the worktree's staged file; right-place misses `rc=0` for `git add … && git commit` and `git commit -m x PATH`). The link resolves: `guides/../hooks/live-verify-gate.sh` exists and holds `# WHICH COMMITS IT SEES.` at line 53. The one imprecision is "only the index": with `-a` the hook also reads that worktree's unstaged changes:

```bash
# hooks/live-verify-gate.sh:99-104
files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0
commit_all=0
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
  files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"
fi
```

Precise version: "it reads only the worktree it runs in (its index, plus its unstaged changes with `-a`)". The point the sentence makes (which checkout) is unaffected.

**Evidence:** `hooks/live-verify-gate.sh:53,99-104`, `SCR/probe-out.txt`

---

## Claim 16: "It reads only the index of the worktree it runs in, so a commit made in another checkout ... goes unchecked (or is judged by the wrong index), and that is how build loops and the dev cycle commit; some commits from the right place go unchecked too. The [hook's header](../hooks/live-verify-gate.sh) ... says what it checks and names the main misses"

**Location:** `guides/devcontainer-setup.md:266-271`
**Type:** Behavioral / Architectural / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** an operator reading the devcontainer guide
**Scope:** Covers the same mechanism as Claim 15 plus the build-loop/dev-cycle commit form and the link; does not establish where Claude Code starts the hook in every session (the 2026-11-25 record's section 3 observed it once, inferred).

Same "only the index" imprecision as Claim 15 (`hooks/live-verify-gate.sh:99-104`); everything else checks out. The dev cycle's prescribed commit is a `-C` form from another checkout:

```
# skills/dev-cycle/SKILL.md:1126
2. Commit the index as staged (after the Rules' identity check): `git -C WT -c commit.gpgSign=false commit -q --no-verify -F
```

and its shell "sits where the last successful `cd` took it ... and every build loop's and subagent's Bash call runs there too" (`skills/dev-cycle/SKILL.md:32-33`). (That form is also unmatched by the pattern because of its two-word `-c`, a second, independent reason; E1 `rc=0` for `git -C . -c commit.gpgSign=false commit -q --no-verify -F M`.) Link resolves as in Claim 15.

**Evidence:** `guides/devcontainer-setup.md:266-271`, `skills/dev-cycle/SKILL.md:28-35,1126-1127`, `hooks/live-verify-gate.sh:99-104`, `SCR/probe-out.txt`

---

## Claim 17: "It lists the commit's files from the index of the worktree it runs in, never from the directory the command names. So it checks a commit only when that commit's worktree is the hook's own: `git commit`, and `git -C SUBDIR commit` or `cd SUBDIR && git commit` with SUBDIR inside that same worktree, are checked ... A commit in any other checkout ... with DIR in another repository or another worktree (even one nested below the hook's directory), is not checked: from a directory that is no repository the hook exits 0, and from any other checkout (another repository, or another worktree of this one) it judges that checkout's index instead, which can also refuse an unrelated commit"

**Location:** `hooks/live-verify-gate.sh:53-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a maintainer reading the hook header
**Scope:** Covers every listed form, including the untested linked-worktree cases (nested worktree unseen; hook in a linked worktree judging its own index and refusing an unrelated commit in the main checkout); does not establish the `-a` addition of unstaged files (stated elsewhere in the header and at line 96), nor relative-SUBDIR resolution when the hook and shell start in different directories.

No code reads the command's directory; files come from `git diff --cached` in the hook's cwd (`hooks/live-verify-gate.sh:99`, quoted in Claim 15). E1 results:

```
rc=2 | dir=repo | cmd=cd devcontainer-config && git commit -m x
rc=2 | dir=repo | cmd=git -C devcontainer-config commit -m x
rc=0 | dir=repo | cmd=git -C …/repo/.worktrees/wt commit -m x
rc=0 | dir=repo | cmd=cd …/repo/.worktrees/wt && git commit -m x
rc=2 | dir=repo/.worktrees/wt | cmd=git -C …/repo commit -m docs | devcontainer-config/egress/base.txt
rc=0 | dir=norepo | cmd=git -C …/repo/.worktrees/wt commit -m x
```

**Evidence:** `hooks/live-verify-gate.sh:53-63,99`, `SCR/probe-out.txt`

---

## Claim 18: "(test/hooks/live-verify-gate.bats, the KNOWN GAP cases, pin the first two)"

**Location:** `hooks/live-verify-gate.sh:63-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** a maintainer reading the hook header
**Scope:** Covers the reading "the first two of: no repository, another repository, another worktree" (only that reading makes "first two" of a list); does not establish that any test pins the another-worktree case (none does: `grep -n worktree test/hooks/live-verify-gate.bats` returns nothing).

The KNOWN GAP cases use a plain directory (`norepo_dir`, `:531-539`) and a second repository built by `make_repo` (`other_repo`, `:541-547`), never a linked worktree; the wrong-index refusal is pinned for the second repository:

```bash
# test/hooks/live-verify-gate.bats:649
@test "KNOWN GAP: the hook judges the index of the repository it runs in, so a commit of no gated file elsewhere is blocked (exit 2 today; the header promises 0)" {
```

So the tests pin exactly "no repository" and "another repository". Confidence medium only because "the first two" leaves its antecedent to the reader.

**Evidence:** `test/hooks/live-verify-gate.bats:531-547,580-672`

---

## Claim 19: "Build loops and the dev cycle commit this way."

**Location:** `hooks/live-verify-gate.sh:64`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** a maintainer reading the hook header
**Scope:** Covers the dev cycle's prescribed land-step form and the shared-shell rule; does not establish every build loop's actual commit command (loops are briefed, not scripted) or the hook's start directory in every session.

`skills/dev-cycle/SKILL.md:1126` prescribes `git -C WT -c commit.gpgSign=false commit …` (quoted in Claim 16), and `:31-34` says build loops' Bash calls run where the orchestrator's shell sits, so "every command names its checkout (`cd WT && …`)". The 2026-11-25 record's section 3 observed the hook not refusing such commits in the real harness (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:70-75`, marked inferred there). The orchestrator's form is additionally unmatched by the pattern (Claim 16), which the header covers under "spellings the pattern below does not match".

**Evidence:** `skills/dev-cycle/SKILL.md:28-35,1126`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:19,66-75`

---

## Claim 20: "Unchecked even in the right worktree, among others (probed, not tested): files the same command stages (`git add F && git commit`), paths named on the commit itself and not staged (`git commit -m x PATH`), a trailer's name anywhere in the command text (read as the trailer), and spellings the pattern below does not match, such as `git -c KEY=VALUE commit`"

**Location:** `hooks/live-verify-gate.sh:64-69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a maintainer reading the hook header
**Scope:** Covers each of the four forms with the hook in the committing worktree and "not tested" for the bats suites under `test/`; does not establish the forms' behaviour with `-a` (a tracked change committed with `-am` is seen: E1 `rc=2 … git commit -am x`).

E1, gated file changed and not staged: `rc=0 … git add devcontainer-config/egress/base.txt && git commit -m x`; `rc=0 … git commit -m x devcontainer-config/egress/base.txt` (and `rc=2` for the same pathspec once staged, so "and not staged" is the right qualifier). Gated file staged: `rc=0 … git commit -m "docs: the Live-verified: rule"` and `rc=0 … git -c commit.gpgsign=false commit -m x`. The trailer reader:

```bash
# hooks/live-verify-gate.sh:201-203
has_trailer() {  # $1 = trailer name
  grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"
}
```

No test under `test/` exercises these forms (grep in Claim 2).

**Evidence:** `hooks/live-verify-gate.sh:91,99,194-203`, `SCR/probe-out.txt`

---

## Claim 21: "the full list is section 5 of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md"

**Location:** `hooks/live-verify-gate.sh:69-70`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a maintainer reading the hook header
**Scope:** Covers that section 5 holds all four header-named forms and more; does not establish that section 5 is exhaustive of what the hook misses.

All four header items are in section 5 (`:92`, `:94`, `:95`, `:99`), plus others (quoted non-ASCII names, `--no-pager`/`--git-dir`, `/usr/bin/git`, `bash -c`, subshells). But section 5 is the list of what was probed, not of all misses: the same record names further unseen forms elsewhere, e.g. option [3]'s row "most static forms, never all (wrappers, scripts, `git merge`, `cherry-pick`)" (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:130`). Precise version: "the probed list is section 5".

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-102,126-130`

---

## Claim 22: "The owner chose to leave it so (Q-379 [1]): write the trailer on every commit that changes a gated file, and treat this hook as a backstop."

**Location:** `hooks/live-verify-gate.sh:70-72` (also `guides/cc-isolated-usage.md:975-976`, `guides/devcontainer-setup.md:270-271`)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a maintainer or operator deciding whether to write a trailer
**Scope:** Covers the Q-379 answer and that the unconditional rule does not conflict with the hook's code (a trailer is never refused, and the comment-only narrowing only removes a requirement); does not establish that the rule is the owner's preferred wording for comment-only commits, which the header's NARROWING paragraph says need no trailer.

`docs/working/questions-archive.md:10860` reads `Q-379: [1]`. The narrowing only drops a set from `need` (`hooks/live-verify-gate.sh:188-190`, `[ "${#need[@]}" -gt 0 ] || exit 0`), so a trailer on a comment-only commit is harmless; the rule is stricter than the hook, not contradicted by it. The scan the watch runs lists comment-only changes too (`test/scripts/live-verify-trailer-scan.bats:15`, the NOTES line), consistent with "write it on every commit".

**Evidence:** `docs/working/questions-archive.md:10858-10860`, `hooks/live-verify-gate.sh:29-38,188-190`, `test/scripts/live-verify-trailer-scan.bats:15`

---

## Claim 23: "After the fact, scripts/live-verify-trailer-scan.sh lists commits on main that change a gated file with no trailer of its kind; the dev cycle's watch Q-387 (docs/working/watching.md) runs it."

**Location:** `hooks/live-verify-gate.sh:72-75`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a maintainer reading the hook header
**Scope:** Covers the script's stated purpose and the watch's Check line; does not establish the script's accuracy (its own suite, run green in E4).

`scripts/live-verify-trailer-scan.sh:2` reads `# live-verify-trailer-scan.sh: list the commits on the default branch, after a`; `docs/working/watching.md:187` is `### Q-387 · live-verify-trailer-gap` and its Check line runs `bash scripts/live-verify-trailer-scan.sh CURSOR`. "main" vs "the default branch": the script says default branch, which is main here.

**Evidence:** `scripts/live-verify-trailer-scan.sh:1-30`, `docs/working/watching.md:187-200`

---

## Claim 24: "Only `git commit` (possibly after other commands in a chain, possibly with -C DIR or single-dash options written as one word, such as `-p` or `-cKEY=VALUE`, between `git` and `commit`; `-c KEY=VALUE` as two words is not matched, see WHICH COMMITS IT SEES above)."

**Location:** `hooks/live-verify-gate.sh:87-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a future editor of the commit pattern
**Scope:** Covers the listed spellings against the ERE; does not establish matching of double-dash options (not claimed, and unmatched: E1 `rc=0 … git --no-pager commit -m x`) or of `commit` appearing later in the command text.

```bash
# hooks/live-verify-gate.sh:91
printf '%s' "$cmd" | grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-[A-Za-z][^[:space:]]*|[[:space:]]+-C[[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)' || exit 0
```

The first alternative takes one word `-<letter>…`; the second takes `-C` plus one word (uppercase only). `-c` followed by a separate `KEY=VALUE` leaves a non-option word before `commit`, so no match. E1: `-p` → `rc=2`, `-ccommit.gpgsign=false` → `rc=2`, `-C .` → `rc=2`, `-c commit.gpgsign=false` → `rc=0`.

**Evidence:** `hooks/live-verify-gate.sh:91`, `SCR/probe-out.txt`

---

## Claim 25: 9e59f2cf message: "Header: checked per worktree, nested worktrees named; open-ended list of misses from the right worktree; the pre-existing -c comment corrected. Guides: the rule stated with no condition, the hook as a backstop, linked header; cc-verify.sh added to the host tools. Research doc: the correct reason no trailer is needed (no changed file is gated). Comment lines only in the hook."

**Location:** commit `9e59f2cf`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reader of `git log`
**Scope:** Covers the commit's file set and that its hook hunk is comment-only; does not re-check the wording each item had at that commit beyond its presence in the final text.

E7: 0 non-`#` changed lines in `hooks/` for 9e59f2cf; `git show --stat` lists the hook, both guides, the research doc and review records. The items are present in the final text (Claims 12, 14, 17, 20, 22, 24; research doc line 31).

**Evidence:** `git show --stat 9e59f2cf`, E7

---

## Claim 26: d5070e26 message: "address review pass 2 (other worktrees judge the wrong index, one-word options, unstaged pathspec) ... Comment lines only in the hook. Guides say the header names the main misses. Research doc: the digest sentence."

**Location:** commit `d5070e26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reader of `git log`
**Scope:** Covers file set, comment-only hook change, and the presence of the named guide and research-doc edits; does not re-check pass 2's findings.

E7: 0 non-`#` hook lines. Its research-doc hunk adds the line ending `(taken over its non-comment, non-blank lines, with the two pattern values blanked).`; its guide hunks add `names the main ones` / `names the main misses`.

**Evidence:** `git show -U0 d5070e26`, E7

---

## Claim 27: caa4a100 and 72bc6a96 messages: "docs(research): record the final test gate"

**Location:** commits `caa4a100`, `72bc6a96`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reader of `git log`
**Scope:** Covers that both commits touch only the research doc's Final test gate section; does not establish anything beyond the subject (both bodies are just `Confidence: high`).

caa4a100 adds 9 lines (the section); 72bc6a96 changes 1 line in it, replacing the health-check note `(the scratch copy of the hermetic-git suite waits on the shared health-check lock …)` with `During the full test run, \`test/scripts/health-check.bats\` waited several minutes on the shared lock …`. The repeated subject describes a correction as a fresh record, but the subject is still accurate about what is touched.

**Evidence:** `git show caa4a100`, `git show 72bc6a96`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`): "any non-comment edit ... turns it red" — the digest blanks the `enforcement`/`host_tools` values, so edits to those two values do not; add "other than to the two pattern values".
- **Claim 15** (`guides/cc-isolated-usage.md:976`): "reads only the index" — with `-a` it also reads that worktree's unstaged changes; the which-checkout point stands.
- **Claim 16** (`guides/devcontainer-setup.md:266-267`): same "only the index" qualifier as Claim 15.
- **Claim 21** (`hooks/live-verify-gate.sh:69`): "the full list is section 5" — section 5 is the probed list; the same record names more unseen forms (`git merge`, `cherry-pick`, wrappers, scripts) in section 6.

### Unverifiable
- **Claim 10b** (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:41,44`): full `run-tests.sh` (3074 ok) and `health-check.sh` results need a full re-run, not done per brief; the lock path is consistent with the code.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a fact-check report saved at the OUTPUT PATH above, in the code-fact-check schema, with `Commit: 72bc6a96` at the top."
- Answered: all seven claim groups of the brief. The header's WHICH COMMITS IT SEES paragraph, the four right-worktree misses, "probed, not tested", the pattern comment, the guides' host tools and mechanism, the links, the research doc's commands (comment-only check, failure grep, four touched suites, lint, confine probe) and the four commit messages check out by execution or reading. Nothing found is Incorrect. Four low-severity qualifiers (Claims 5, 15, 16, 21) and one unverifiable full-gate record (10b).
- Out of scope: the 127bf0c1 message's wrong no-trailer reason (already recorded, nothing new found); review records under `docs/reviews/`; the pre-existing three-tool list in `test/hooks/live-verify-gate.bats:8` (outside the diff, noted in Claim 12's scope only).
- Escalate: nothing. None of the findings blocks a documentation-only merge; Claim 21's "full list" wording is the only one a reader might act on (stopping at section 5), and it sits under "among others".
