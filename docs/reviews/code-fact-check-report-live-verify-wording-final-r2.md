Commit: 33521bc3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree .worktrees/wt-2026-12-02-live-verify-hook-wording-fixes)
**Scope:** `git diff 97935398..33521bc3` on docs/live-verify-hook-wording-fixes (final confirming pass, replicate r2): every changed sentence in `hooks/live-verify-gate.sh`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`, `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md`, the rubric's statements of what was fixed, and the commit messages of bc2daee9, e0b1a01a, 33521bc3. The pass-1/pass-2 fact-check and security reports are records and are not verdicted.
**Checked:** 2026-12-02
**Total claims checked:** 35 (30 claims, five of them split into a/b atoms)
**Summary:** 30 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log `docs/reviews/hallucination-patterns.md` read; no claim on this branch matches a logged pattern (no hook, regex or git-option pattern is logged).

Execution provenance (all runs in this pass; cwd for the probe is the scratch dir, for the rest the worktree root `/workspace/.worktrees/wt-2026-12-02-live-verify-hook-wording-fixes`; scratch dir `S=/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-02-live-verify-hook-wording-fixes/fcf2`):

- **P1 hook probe** — `timeout 120 bash $S/probe.sh <worktree>/hooks/live-verify-gate.sh`, cwd `$S`, exit 0, 2026-12-02T10:12:40Z. Builds a scratch repo as the bats `make_repo` does (hermetic git config), appends a line to `devcontainer-config/egress/base.txt` unstaged, feeds `{"tool_input":{"command":…}}` to the hook (each under `timeout 20`), then stages the file for the pattern-comment cases. Output: `$S/probe-out.txt`.
- **P2 bats** — `timeout 300 bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats`, exit 0, 66 `ok`, 0 `not ok`, 2026-12-02T10:13:08Z. Output: `$S/bats-out.txt`.
- **P3 lint** — `timeout 120 scripts/hermeticity-lint --root .`, exit 0, 2026-12-02T10:14:59Z. Output: `$S/lint-out.txt`.
- **P4 confine probe** — `timeout 60 scripts/confine-tests.sh --probe`, exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, 2026-12-02T10:14:59Z. Output: `$S/confine-out.txt`.
- **P5 digest and comment-only check** — for each of 97935398, bc2daee9, e0b1a01a, 33521bc3: `git show "${r}:hooks/live-verify-gate.sh" | grep -vE '^[[:space:]]*(#|$)' | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin`; then `git diff -U0 97935398..33521bc3 -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'`. All four digests `77c07e9eabdc0e010ebea89b7886bddd9b08fe61`; the last rg exit 1 (no line), 2026-12-02T10:14:59Z. Output: `$S/digest-out.txt`.

P1 results (exit status, command), quoted from `$S/probe-out.txt`:

```
== unstaged gated change
0	git commit -m x
2	git commit -a -m x
2	git commit --all -m x
2	git commit -am x
2	git commit -ma x
2	git commit -m x -a
2	git commit -m x --all
2	$'git commit\t-a\t-m x'
2	ls -a && git commit -m x
0	git commit -am"msg"
0	git commit "-a" -m x
0	git commit '-a' -m x
0	git commit -m x -a;
0	git commit -m x --all&&true
2	$'git commit -m "subject\n-a body line"'
0	$'git commit -m "subject\n\nsee -a"'
== staged gated change, pattern comment
2	git -p commit -m x
2	git -cuser.name=x commit -m x
0	git -c user.name=x commit -m x
git -cuser.name=x status exit 129 : unknown option: -cuser.name=x
git -p log exit 0
```

(Escaping in the file is `printf %q`; shown here unescaped for single-line cases.)

The hook code the claims below rest on (whole file read, `hooks/live-verify-gate.sh:1-250`):

```bash
# hooks/live-verify-gate.sh:106-111
files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0
commit_all=0
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
  files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"
fi
```

`$cmd` is the whole `.tool_input.command` string (`hooks/live-verify-gate.sh:91`), and `grep` matches line by line, so `^` and `$` also match at each embedded newline. `commit_all` flows to `comment_only_diff` (`:145-147`), which adds the unstaged `git diff -U0` text when it is 1, and `files` flows to the gated-set greps at `:125-126`.

---

## Claim 1: Rubric A1 "Fixed: wording says "stands as its own word"; the header's miss list names `-am"msg"` and `-a;`; "the full list is" became "more are in". The pattern itself is out of scope (code), listed in the research doc's For the dev cycle"

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fix as made in e0b1a01a and the parts still true at 33521bc3; does not establish that the header still says "stands as its own word" at HEAD (it does not — row A4 records that wording replaced).

At e0b1a01a the header carried "stands as its own word" (pass-2 report quotes it, record). At HEAD the miss list names both spellings: `` # or punctuation touches the `-a` option or its cluster (`git commit -am"msg"`, `` / `` # `git commit "-a"`, `git commit -a;`); more are in section 5 and the `` (`hooks/live-verify-gate.sh:74-75`). The dev-cycle item: `**A possible code follow-up, not done here …** the hook's `-a` detection (… the `commit_all=1` branch)` (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`).

**Evidence:** `hooks/live-verify-gate.sh:73-77`, `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`, `docs/reviews/code-fact-check-report-live-verify-wording-pass2.md:220`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: Rubric A2 "`carries -a or --all` omitted the `-am` cluster … fact-check claims 14b, 15b, 16b (Mostly accurate) … Fixed with A1"

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited claim numbers/verdicts and that all three locations now name the cluster; does not establish the delimiter wording (Claims 21b, 22b, 23b).

Pass 1 has `## Claim 14b`, `15b`, `16b`, each `**Verdict:** Mostly accurate` (`docs/reviews/code-fact-check-report-live-verify-wording-pass1.md:271-275,303-307,335-339`). HEAD: "`-a`, `--all` or a cluster such as `-am`" in the header (`hooks/live-verify-gate.sh:55`) and both guides (`guides/cc-isolated-usage.md:976-977`, `guides/devcontainer-setup.md:267`).

**Evidence:** as quoted
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: Rubric A3 "Research doc cited the digest at line 296; computed on 295, pinned on 296 … Fixed: "lines 295-296""

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers and the fixed text; nothing beyond.

`now="$(grep -vE '^[[:space:]]*(#|$)' … | git hash-object --stdin)"` (`test/scripts/live-verify-trailer-scan.bats:295`); `[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || …` (`:296`). Research doc: "`test/scripts/live-verify-trailer-scan.bats` lines 295-296" (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4a: Rubric A4 Fixed "the wording states the delimiter ("a blank, or the start or end, on each side"); the miss list names `"-a"` and says "a quote or punctuation touches""

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:24`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the text was changed as stated and that the named misses are real misses (P1); does not establish that the stated delimiter is exact (see Claims 21b-23b: an embedded newline also delimits).

Header: `` # when `-a`, `--all` or a cluster such as `-am` appears anywhere in the command `` / `# text with a blank, or the text's start or end, on each side), never from the` (`hooks/live-verify-gate.sh:55-56`); miss list `:73-75` as quoted in Claim 1. P1: `git commit "-a" -m x` exit 0, `git commit -am"msg"` exit 0, `git commit -m x -a;` exit 0, all with the gated file unstaged.

**Evidence:** `hooks/live-verify-gate.sh:53-57,73-75`, `$S/probe-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4b: Rubric A4 source "fact-check pass 2 claims 6b, 6c, 8b (Mostly accurate)"

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:24`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the claim-number citation only; does not affect the finding or its fix.

The pass-2 report has no Claim 6c; its three Mostly accurate atoms are `## Claim 6b`, `## Claim 7b`, `## Claim 8b` (`docs/reviews/code-fact-check-report-live-verify-wording-pass2.md:146-150,178-182,220-224`). Precise version: "claims 6b, 7b, 8b".

**Evidence:** `docs/reviews/code-fact-check-report-live-verify-wording-pass2.md:130-224`
**Legibility-target:** for-author

---

## Claim 5: Rubric A5 "Research doc glossed Q-379 [1] as "write the trailer on every gated commit"; its text is "leave it, say so, watch"; and cited the repo rule for the pre-mortem … fact-check pass 2 claim (Verified, medium, with caveats) … Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source verdict and the before/after text of research line 44; does not re-establish the RPI rule beyond Claim 20.

Pass 2 Claim 5: `**Verdict:** Verified`, `**Confidence:** Medium`, with a Scope naming both caveats (`docs/reviews/code-fact-check-report-live-verify-wording-pass2.md:118-121`). 33521bc3 replaced "(leave the hook's gaps, write the trailer on every gated commit, rely on the after-the-fact scan)" and "needs the pre-mortem the repo rules ask for" with "(leave the hook's gaps as they are, say so, and watch with the after-the-fact scan)" and "(research-plan-implement's security-boundary trigger)" (`git show 33521bc3 -- docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md`). Q-379's record: "leave the hook as it is, say which commits it sees, and watch" (`docs/working/questions-archive.md:10890`).

**Evidence:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`, `docs/working/questions-archive.md:10864-10890`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "The scan suite pins a digest of the hook's code lines, so an edit to the hook turns it red unless it touches only comment lines, blank lines or the two pattern values (`enforcement=` and `host_tools=`), which the digest ignores."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which edits move the digest (full-line comments, blank lines, the value inside `enforcement='…'`/`host_tools='…'`); does not establish that a trailing comment on a code line is ignored (it is not — the test's own comment says so, and the doc's "comment lines" does not claim it).

```bash
# test/scripts/live-verify-trailer-scan.bats:295-296
now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin)"
[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || { echo "the hook's code changed: its digest is now $now"; return 1; }
```

P5: the digest is the pinned value at base and at all three branch commits although each commit edits only comment lines; P2: the digest test (`ok 66 the hook's code is the code the scan was written against`) passes.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`, `$S/digest-out.txt`, `$S/bats-out.txt`
**Legibility-target:** for-author

---

## Claim 7: "header section "WHICH COMMITS IT SEES" (lines 53 to 75 at 97935398) and the comment above the commit pattern (lines 87 to 90). The code reads `git diff --cached --name-only`, and adds `git diff --name-only` … when the command matches `(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)` (lines 99 to 104)."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:8`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line ranges at 97935398 and the two git calls; does not establish the delimiters (stated at line 18, Claim 12a).

`git show 97935398:hooks/live-verify-gate.sh`: line 53 `# WHICH COMMITS IT SEES. …`, line 75 `# (docs/working/watching.md) runs it.`; lines 87-90 the `# Only \`git commit\` …` comment; line 99 `files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0` through line 104 `fi`, with the regex at 101.

**Evidence:** `97935398:hooks/live-verify-gate.sh:53-104`
**Legibility-target:** for-author

---

## Claim 8: "`guides/devcontainer-setup.md` (around line 266) and `guides/cc-isolated-usage.md` (around line 976): one sentence each saying the hook "reads only the index of the worktree it runs in"."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the base-commit locations; nothing beyond.

At 97935398: `The hook checks a commit as the command runs, and it misses some. It reads only the index` / `of the worktree it runs in, so …` (`guides/devcontainer-setup.md:266-267`); `changes a gated file: it reads only the index of the worktree it runs in, so a commit made in` (`guides/cc-isolated-usage.md:976`).

**Evidence:** `git diff 97935398..33521bc3 -- guides` hunks `@@ -264` and `@@ -973`
**Legibility-target:** for-author

---

## Claim 9: "the KNOWN GAP cases run the hook from a directory that is no repository (lines 580, 596) and from a second clean repository (lines 588, 604, 649). No case runs it from a linked worktree; … section 3 and its plan step 1 (line 244) record the linked-worktree case as probed by hand."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers, the absence of a worktree case in the suite and the 2026-11-25 record; does not establish the hand probe's result beyond what that doc records.

`@test "KNOWN GAP: git -C REPO commit, hook run from a directory that is no repository …"` (`test/hooks/live-verify-gate.bats:580`), `… from a second clean repository …` (`:588`), the `cd REPO` pair (`:596`, `:604`), and the wrong-index case using `other_repo` / `hook_from "$OTHER"` (`:649-672`). `rg -n worktree test/hooks/live-verify-gate.bats` returns nothing (paraphrased — no quote available because the claim is an absence of grep hits). Plan step 1: "a linked worktree (same result as a second repository)" (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:244`); section 3 ran from `/workspace` against the author's separate worktree (`:66-75`).

**Evidence:** `test/hooks/live-verify-gate.bats:580-672`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:66-75,244`
**Legibility-target:** for-author

---

## Claim 10: "`test/scripts/live-verify-trailer-scan.bats` lines 295-296: digest of the hook with comment and blank lines dropped and the `enforcement=` / `host_tools=` values blanked."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 6's pipeline; nothing beyond.

See the quote in Claim 6 (`test/scripts/live-verify-trailer-scan.bats:295-296`).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:295-296`
**Legibility-target:** for-author

---

## Claim 11: "A7 …: now "more are in section 5 and the bypass-family table ("Bypass families a plan must cover") of" that doc. The table's bold lead-in is quoted … review pass 1 found an `-a` spelling the table does not list (A8 below), so the doc's list is not complete."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header text, the lead-in and the table's contents for `-a` spellings; nothing beyond.

Header `:75-77` quoted in Claim 26. Lead-in: `**Bypass families a plan must cover.** "Probed" means …` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:180`). The table's only `-a` entry is family D, "an edit followed by `commit -a`" (`:187`); no row names `-am"msg"`, `"-a"` or `-a;` (paraphrased — no quote available because the claim is an absence across rows `:184-200`). Section 5's table lists `git commit -am x` only as seen (`:100`).

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-200`
**Legibility-target:** for-author

---

## Claim 12a: "The code keys on the command text with `(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)`, so the option needs a blank (or the start or end of the text) on each side."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex quote (exact) and the delimiter rule for single-line commands; does not hold for multi-line commands, where the start or end of any line also delimits.

The regex is quoted exactly (`hooks/live-verify-gate.sh:108`). `grep -Eq` matches per line, so `^`/`$` anchor at every embedded newline, not only at the text's start and end. P1: `$'git commit -m "subject\n-a body line"'` exits 2 (unstaged file added and gated) although `-a` has neither a blank nor the text's start before it; `$'git commit -m "subject\n\nsee -a"'` exits 0 because the quote touches `-a`. Precise version: "a blank, or the start or end of a line, on each side". The difference over-matches (more commits widened to unstaged files), the safe direction.

**Evidence:** `hooks/live-verify-gate.sh:91,106-111`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 12b: "Review pass 2 found the first fix's "stands as its own word" read as a shell word, under which a quoted `"-a"` or `-a;` would count … Review pass 1's security critic ran the hook and found `git commit -am"msg"`, `git commit -a;` and `--all&&` let through with a gated change unstaged, so the header's "Unchecked even in the right worktree" list now names that case, with the quoted `"-a"` pass 2 probed. Fixing the pattern is a code change and out of this brief's scope … "Unstaged changes to tracked files" is what `git diff --name-only` lists."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:18`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the review history, the three spellings (re-run), the header naming them, and `git diff --name-only` with no revision listing tracked index-vs-worktree differences; does not establish what the guides say about misses (they point to the header).

Security pass 1 table: `| \`git commit -a;\` | 0 | **no** |`, `| \`git commit -m x --all&&true\` | 0 | **no** |` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:72-74`); pass 2: "`git commit "-a" -m x`, `git commit '-a' -m x` … all rc=0" (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md:64`). P1 reproduces all (exit 0). The header names them at `hooks/live-verify-gate.sh:73-75`. `git diff --name-only` with no revision lists tracked files differing between index and worktree (paraphrased — no quote available because this is git's documented behaviour, not repo code); P1's `git commit -m x` exit 0 vs `-a` exit 2 shows the unstaged tracked file appears only through it.

**Evidence:** `hooks/live-verify-gate.sh:73-75,108-111`, security pass 1/2 reports as cited, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 13: "A9 ("pin the first two"): as worded. The other-worktree case is probed (2026-11-25 doc, section 3 and plan step 1), not tested: checked by grepping the suite."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claim 9; nothing beyond.

See Claim 9 (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:244`; no `worktree` hit in `test/hooks/live-verify-gate.bats`).

**Evidence:** as in Claim 9
**Legibility-target:** for-author

---

## Claim 14: "A10 (`-cKEY=VALUE`): replaced by `-p` alone, which already stood next to it. Probed: `git -cuser.name=x status` prints `unknown option: -cuser.name=x`; `git -p log` runs."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment change and the two git behaviours on this host's git; does not establish other git versions.

Base comment: "such as `-p` or `-cKEY=VALUE`" (`97935398:hooks/live-verify-gate.sh:88`); HEAD: "such as `-p`, between `git` and" (`hooks/live-verify-gate.sh:95`). P1: `git -cuser.name=x status exit 129 : unknown option: -cuser.name=x`; `git -p log exit 0`.

**Evidence:** `hooks/live-verify-gate.sh:94-97`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 15: "A11 …: reworded to name comment lines, blank lines and the two pattern values as what the digest ignores (matches the test's `grep -vE '^[[:space:]]*(#|$)'` and its `sed` over the two pattern lines)."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** As Claim 6.

See the quote in Claim 6 (`test/scripts/live-verify-trailer-scan.bats:295`).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:295`
**Legibility-target:** for-author

---

## Claim 16: Gotchas: "Failure-pattern grep: no matches found (`grep -inE 'live-verify|trailer|comment-only|wording' docs/failure-patterns.md`)", "the branch has no fix(...) commits", "The hook is not one of the files it gates (its patterns cover only `devcontainer-config/` paths), so a comment-only change needs no trailer."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:25-27`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep at HEAD, the three commit subjects and the two gate patterns; nothing beyond.

The grep exits 1 with no output (run this pass in the worktree root). Subjects begin `docs:` (`git log --format=%s 97935398..33521bc3`). Patterns: `enforcement='^devcontainer-config/(…)'` (`hooks/live-verify-gate.sh:116`), `host_tools='^devcontainer-config/(…)'` (`:124`).

**Evidence:** `hooks/live-verify-gate.sh:116,124`
**Legibility-target:** for-author

---

## Claim 17: Verification: comment-only check "prints nothing"; bats "exit 0, no `not ok`"; "`scripts/hermeticity-lint --root .`: exit 0"; "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:31-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four commands re-run at 33521bc3 on this host; does not establish results under confinement (none available) or the full suite.

P5 comment-only check: rg exit 1, no line. P2: exit 0, 66 ok, 0 not ok. P3: exit 0. P4: exit 3 with the quoted first line.

**Evidence:** `$S/digest-out.txt`, `$S/bats-out.txt`, `$S/lint-out.txt`, `$S/confine-out.txt`
**Legibility-target:** for-author

---

## Claim 18: Review record: "Iteration 1 … (23 claims: 19 Verified, 4 Mostly accurate) and the security critic … Security found one Medium …"; "Iteration 2 … fact-check k=1 (14 claim atoms: 11 Verified, 3 Mostly accurate) and the security critic (one Low) … a quoted `"-a"` (probed: not seen)"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:38-39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and severities against the reports; does not re-verdict those reports.

`**Summary:** 19 verified, 4 mostly accurate, …` with `**Total claims checked:** 23` (`docs/reviews/code-fact-check-report-live-verify-wording-pass1.md:8-9`); `**Summary:** 11 verified, 3 mostly accurate, …`, total 14 (`…-pass2.md:8-9`); `**Severity:** Medium` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:36`); `**Severity:** Low` (`…-pass2.md:42`).

**Evidence:** as quoted
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "All five follow-up wordings from rubric rows A7 to A11 are applied; no open wording item remains on the hook's header from that review."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows A7-A11 of the 2026-12-01 rubric against HEAD; does not establish rows outside A7-A11.

A7 "the full list is section 5" → `more are in section 5 and the` (`hooks/live-verify-gate.sh:75`); A8 "reads only the index" → parenthetical `:54-56` and both guides; A9 "pin the first two" → `:67-68`; A10 `-cKEY=VALUE` → `:95`; A11 → `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27` (rows quoted from `docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md:29-33`).

**Evidence:** as quoted
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "the hook's `-a` detection (… the `commit_all=1` branch) needs the option to be followed by a blank or the end of the command, so `git commit -am"msg"` and `git commit -a;` commit unstaged gated changes with no refusal … Widening the pattern changes a gate's code, so a plan for it needs a pre-mortem (research-plan-implement's security-boundary trigger); the owner's standing answer Q-379 [1] (leave the hook's gaps as they are, say so, and watch with the after-the-fact scan) may already cover it."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trailing-delimiter condition as a necessary condition, the two spellings (re-run), the RPI trigger and Q-379's text; does not claim the trailing side is the only condition (the leading side is stated elsewhere).

Regex `:108` requires `([[:space:]]|$)` after the token; P1: both spellings exit 0 with the gated file unstaged. RPI: "If the plan is high-stakes — *irreversible operation, >500 LOC, security/auth boundary, or public API contract* — invoke `/pre-mortem`" (`workflows/research-plan-implement.md:233`). Q-379: "leave the hook as it is, say which commits it sees, and watch" (`docs/working/questions-archive.md:10890`).

**Evidence:** `hooks/live-verify-gate.sh:106-111`, `workflows/research-plan-implement.md:230-235`, `docs/working/questions-archive.md:10864-10890`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 21a: "it reads only the index of the worktree it runs in (plus, … that worktree's unstaged changes to tracked files)"

**Location:** `guides/cc-isolated-usage.md:976-977`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the files the hook lists and that comment_only_diff reads the same widened diff; does not establish the delimiter condition (21b).

`files="$(git diff --cached …)"`, plus `git diff --name-only` when `commit_all=1` (`hooks/live-verify-gate.sh:106-111`); `comment_only_diff` adds `git diff -U0 …` under the same flag (`:145-147`). P1: `git commit -m x` exit 0, `git commit -a -m x` exit 2 with only an unstaged change.

**Evidence:** `hooks/live-verify-gate.sh:106-111,137-190`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 21b: "when `-a`, `--all` or a cluster such as `-am` has a blank (or the start or end of the command) on each side"

**Location:** `guides/cc-isolated-usage.md:976-977`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the delimiter rule for single-line commands (blank or tab, command start/end; quote, `;`, `&` excluded — P1); does not hold for multi-line commands, where the start or end of any line also delimits.

Same mechanism as Claim 12a: `grep -Eq -- '(^|[[:space:]])(…)([[:space:]]|$)'` (`hooks/live-verify-gate.sh:108`) runs per line. P1: `$'git commit -m "subject\n-a body line"'` exits 2. Over-match only; the guide's reader is told no more coverage than exists. Precise version: "the start or end of a line of the command".

**Evidence:** `hooks/live-verify-gate.sh:108`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 22a: "It reads only the index of the worktree it runs in (plus, … that worktree's unstaged changes to tracked files)"

**Location:** `guides/devcontainer-setup.md:266-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 21a.

As Claim 21a (`hooks/live-verify-gate.sh:106-111,145-147`; P1).

**Evidence:** `hooks/live-verify-gate.sh:106-111`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 22b: "when `-a`, `--all` or a cluster such as `-am` has a blank (or the start or end of the command) on each side"

**Location:** `guides/devcontainer-setup.md:267-268`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 21b.

As Claim 21b (`hooks/live-verify-gate.sh:108`; P1 newline case exit 2).

**Evidence:** `hooks/live-verify-gate.sh:108`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 23a: "It lists the commit's files from the index of the worktree it runs in (plus that worktree's unstaged changes to tracked files …), never from the directory the command names."

**Location:** `hooks/live-verify-gate.sh:53-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file list and that no `-C`/`cd` directory is consulted; does not establish the delimiter condition (23b).

`:106-111` quoted above; neither git call takes a `-C` argument, and `-C DIR` appears only in the commit-recognition regex (`:98`). The KNOWN GAP cases pass (P2).

**Evidence:** `hooks/live-verify-gate.sh:98,106-111`, `$S/bats-out.txt`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 23b: "when `-a`, `--all` or a cluster such as `-am` appears anywhere in the command text with a blank, or the text's start or end, on each side"

**Location:** `hooks/live-verify-gate.sh:54-56`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "anywhere in the command text" (P1: `ls -a && git commit -m x` exits 2), tab as a blank (exit 2), the cluster (`-am`, `-ma` exit 2) and exclusion of quote/`;`/`&` neighbours (exit 0); does not hold for multi-line command text, where any line's start or end also delimits.

As Claim 12a: `:108` runs `grep` per line over `$cmd` (`:91`); P1 newline case exits 2. Precise version: "…with a blank, or the start or end of a line, on each side".

**Evidence:** `hooks/live-verify-gate.sh:91,108`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 24: "(test/hooks/live-verify-gate.bats, the KNOWN GAP cases, pin the no-repository and other-repository cases; the other-worktree case is probed, not tested)"

**Location:** `hooks/live-verify-gate.sh:66-68`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five KNOWN GAP cases and the absence of a worktree case; does not establish the other-worktree behaviour beyond the 2026-11-25 hand probe.

Evidence as Claim 9; P2: `ok` for all five `KNOWN GAP:` tests.

**Evidence:** `test/hooks/live-verify-gate.bats:580-672`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:244`, `$S/bats-out.txt`
**Legibility-target:** for-author

---

## Claim 25: "Unchecked even in the right worktree, among others (probed, not tested): … and unstaged changes when a quote or punctuation touches the `-a` option or its cluster (`git commit -am"msg"`, `git commit "-a"`, `git commit -a;`)"

**Location:** `hooks/live-verify-gate.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named spellings with an unstaged gated change and no trailer, run from inside the repo; does not establish that every punctuation case is missed in multi-line text (an embedded newline delimits, Claim 23b), nor `--all` neighbours (also missed: `--all&&true` exit 0, covered by "among others").

P1: `git commit -am"msg"` 0, `git commit "-a" -m x` 0, `git commit -m x -a;` 0 — each let through while `git commit -a -m x` is refused (2). No bats case covers these (paraphrased — no quote available because the claim is an absence of matching tests; `rg -n '"-a"|-a;|-am"' test/hooks/live-verify-gate.bats` has no hit), so "probed, not tested" holds.

**Evidence:** `hooks/live-verify-gate.sh:108`, `test/hooks/live-verify-gate.bats:133-139`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 26: "more are in section 5 and the bypass-family table ("Bypass families a plan must cover") of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md"

**Location:** `hooks/live-verify-gate.sh:75-77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both exist with that heading and hold further misses (e.g. `GIT_INDEX_FILE=`, `git rm`, `-i/-o`); does not claim completeness ("more are in").

`## 5. Other forms the hook does not see (probed, not tested here)` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86`); `**Bypass families a plan must cover.**` (`:180`); family C "`GIT_DIR=`, `GIT_WORK_TREE=`, `GIT_INDEX_FILE=`" (`:186`), E "`git commit PATH`, `-o`, `-i`" (`:188`).

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-200`
**Legibility-target:** for-author

---

## Claim 27: "Only `git commit` (… possibly with -C DIR or single-dash options written as one word, such as `-p`, between `git` and `commit`; `-c KEY=VALUE` as two words is not matched …)"

**Location:** `hooks/live-verify-gate.sh:94-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `-p` and `-c KEY=VALUE` against the regex; does not establish that every one-word option the regex accepts is one git accepts (`-cKEY=VALUE` is matched by the regex but rejected by git — the reason it was dropped as an example).

`git([[:space:]]+-[A-Za-z][^[:space:]]*|[[:space:]]+-C[[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)` (`hooks/live-verify-gate.sh:98`). P1 with the file staged: `git -p commit -m x` 2; `git -c user.name=x commit -m x` 0; `git -cuser.name=x commit -m x` 2 (matched; git itself exits 129 on that spelling).

**Evidence:** `hooks/live-verify-gate.sh:98`, `$S/probe-out.txt`
**Legibility-target:** for-author

---

## Claim 28: Commit bc2daee9: "Comment and prose lines only; the hook's code digest is unchanged." / "worded as the 2026-12-01 research doc's For the dev cycle section; the -a note says -a or --all." / subject "five wording fixes (rubric A7-A11)"

**Location:** commit `bc2daee9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit's own diff and digest; does not re-verdict the wording it introduced (later revised).

P5: digest at bc2daee9 `77c07e9e…` (= base); `git show -U0 bc2daee9 -- hooks/` has no added/removed line not starting `#`; other files changed are `.md`. Guides at bc2daee9: "(plus, when the command carries `-a` or `--all`, that worktree's" (`git show bc2daee9 -- guides`).

**Evidence:** `git show --stat bc2daee9`, `$S/digest-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: Commit e0b1a01a: "Security critic found the new -a/--all parenthetical overclaimed: the pattern needs the option as its own word, so -am"msg" and -a; are not seen. Wording qualified in the header and both guides; header miss list names the case. Comment and prose only. Size: 0 code lines (comments and docs only)"

**Location:** commit `e0b1a01a`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the finding, the files touched and the zero code lines; "its own word" is read as the message's own examples define it (blank-delimited), the reading pass 2 later replaced in the docs.

`git show --stat e0b1a01a`: hook, both guides, research doc, review records; no non-`#` hook line changed; digest unchanged (P5). Security pass 1 Medium as Claim 18. Spellings re-run in P1 (exit 0).

**Evidence:** `git show --stat e0b1a01a`, `$S/digest-out.txt`, `$S/probe-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: Commit 33521bc3: "Header and guides now state the delimiter; the miss list names "-a". Research doc's Q-379 gloss and pre-mortem cite corrected. Size: 0 code lines (comments and docs only) … hook digest unchanged."

**Location:** commit `33521bc3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the commit changed and its zero code lines; the delimiter's exactness is Claims 21b-23b.

`git show --stat 33521bc3`: hook (14), both guides, research doc (5), rubric and pass-2 records; P5: no non-`#` hook line changed and digest unchanged; research-doc diff as quoted in Claim 5.

**Evidence:** `git show --stat 33521bc3`, `$S/digest-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 4b** (`docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:24`): A4 cites "fact-check pass 2 claims 6b, 6c, 8b"; there is no 6c — it is 7b.
- **Claim 12a** (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:18`), **Claim 21b** (`guides/cc-isolated-usage.md:976-977`), **Claim 22b** (`guides/devcontainer-setup.md:267-268`), **Claim 23b** (`hooks/live-verify-gate.sh:54-56`): one root. `grep` matches each line on its own, so the start or end of any line in a multi-line command also counts as a boundary, not only the start or end of the whole text (executed: `$'git commit -m "subject\n-a body line"'` → exit 2). This over-matches, which means more files get gated: the safe direction. To be exact, the wording would say "the start or end of a line". Optional; nothing a reader does differently would let a commit through.

### Unverifiable
None.

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "a fact-check report saved to the output path below, structured per the code-fact-check skill, with every changed sentence on the branch verdicted."
- **Answered:** Every changed sentence in the hook header and pattern comment, both guides, both research docs, the rubric's Fixed statements and the three commit messages is verdicted (35 atoms). Each of the nine named checks has a verdict: 1 → Claims 23a/23b (hook run), 2 → 25/26, 3 → 24, 4 → 27, 5 → 21/22, 6 → 6, 7 → 7-20, 8 → 1-5, 9 → 28-30. There are no Incorrect or Stale verdicts. The behaviour claims were re-executed: the hook probe, both bats suites (66/66), the lint, the confine probe, and the digest at all four commits.
- **Out of scope:** The pass-1/pass-2 fact-check and security reports, which are records. The `-a` regex itself, a code change the brief excludes. The wording of the 2026-11-25 research doc.
- **Escalate:** Nothing. The newline over-match is a wording refinement in the safe direction and the A4 claim number is a typo. Neither blocks the merge.
- **Questions/Decisions:** Decision: the four delimiter sentences are graded as one root at Mostly accurate, not Verified, because executing them showed a boundary the text does not name. They are not graded Incorrect because a reader is never promised coverage the hook lacks.
