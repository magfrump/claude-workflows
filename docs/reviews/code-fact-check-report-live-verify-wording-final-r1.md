Commit: 33521bc3

# Code Fact-Check Report

**Replication:** final confirming pass, replicate r1 of 3
**Repository:** claude-workflows (worktree .worktrees/wt-2026-12-02-live-verify-hook-wording-fixes)
**Scope:** `git diff 97935398..33521bc3` on docs/live-verify-hook-wording-fixes: every changed sentence in `hooks/live-verify-gate.sh`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`, `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md`, the rubric's statements of what was fixed (`docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md` rows A1-A5), and the commit messages of bc2daee9, e0b1a01a, 33521bc3. The pass-1/pass-2 fact-check and security reports are records, not claims.
**Checked:** 2026-12-02
**Total claims checked:** 30 (29 claims, one split into a/b atoms)
**Summary:** 28 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log: `docs/reviews/hallucination-patterns.md` read; no claim below matches a logged pattern (the closest family, a wrong option or test count claimed in a commit or doc, was checked by counting: see Claims 18 and 26).

Execution provenance (all runs under `timeout`, cwd `/workspace/.worktrees/wt-2026-12-02-live-verify-hook-wording-fixes` unless noted; captured output in the scratch dir `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-02-live-verify-hook-wording-fixes/fcf1/`, and the probe output is also reproduced in the Appendix because the scratch dir is not durable):

- **P1, hook probe**: `timeout 120 bash "$S/probe.sh" "$S" "$PWD/hooks/live-verify-gate.sh"`, exit 0, 2026-12-02T10:12:50Z, output `probe-out.txt`. The script builds a scratch repo as the suite's `make_repo` does (cwd inside `$S/repo`, `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1`, `GIT_CEILING_DIRECTORIES=$S`), appends to `devcontainer-config/egress/base.txt` without staging, and feeds `{"tool_name":"Bash","tool_input":{"command":...}}` to the hook on stdin for each command (each hook run under `timeout 10`); it then stages the file for the pattern-comment rows and runs `git -cuser.name=x status` and `git -p log`.
- **P2, suites**: `timeout 300 bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats`, exit 0, started 2026-12-02T10:13:16Z, output `bats-out.txt` (66 `ok`, 0 `not ok`; last line `ok 66 the hook's code is the code the scan was written against`).
- **P3, lint**: `timeout 120 scripts/hermeticity-lint --root .`, exit 0, same invocation as P2, output `lint-out.txt`.
- **P4, confinement probe**: `timeout 60 scripts/confine-tests.sh --probe`, exit 3, same invocation, output `confine-out.txt`, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`
- **P5, comment-only check**: `git diff -U0 97935398 33521bc3 -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'`, 0 lines, output `commentonly-out.txt`; repeated per commit range (97935398..bc2daee9, bc2daee9..e0b1a01a, e0b1a01a..33521bc3): 0 non-comment hook lines each, and no file outside `hooks/live-verify-gate.sh` and `*.md` changed in any of them.

---

## Claim 1: Rubric A1 "Fixed: wording says "stands as its own word"; the header's miss list names `-am"msg"` and `-a;`; "the full list is" became "more are in". The pattern itself is out of scope (code), listed in the research doc's For the dev cycle"

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row as a record of the fix made in e0b1a01a and that the miss-list, "more are in" and For-the-dev-cycle parts still hold at 33521bc3; does not establish that "stands as its own word" is the current wording (it is not: row A4 records its replacement in 33521bc3).
**Legibility-target:** for-orchestrator-synthesis

At e0b1a01a the header read `# when \`-a\`, \`--all\` or a cluster such as \`-am\` stands as its own word anywhere` and `# match, such as \`git -c KEY=VALUE commit\`, and unstaged changes when \`-a\` is` / `# not its own word (\`git commit -am"msg"\`, \`git commit -a;\`); more are in` (the `-` lines of `git show 33521bc3 -- hooks/`). At HEAD the miss list still names both, plus `"-a"`:

```sh
# hooks/live-verify-gate.sh:73-77
# match, such as `git -c KEY=VALUE commit`, and unstaged changes when a quote
# or punctuation touches the `-a` option or its cluster (`git commit -am"msg"`,
# `git commit "-a"`, `git commit -a;`); more are in section 5 and the
# bypass-family table ("Bypass families a plan must cover") of
# docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md. The
```

The For-the-dev-cycle entry exists: `**A possible code follow-up, not done here (the brief allows comment lines only):** the hook's \`-a\` detection (\`hooks/live-verify-gate.sh\`, the \`commit_all=1\` branch)` (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`). The "own word" wording was superseded, which the same rubric records: `| A4 | A1's fix, "stands as its own word", reads as a shell word` (`docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:24`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:21,24`, `hooks/live-verify-gate.sh:73-77`, `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`

---

## Claim 2: Rubric A2 "Fixed with A1" (the `-am` cluster added where "carries `-a` or `--all`" omitted it)

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the header and both guides name the cluster at HEAD; does not establish that "a cluster such as `-am`" describes every word the regex treats as a cluster (it matches any single-dash all-letter word containing `a`, e.g. `-ma`, which P1 shows is gated).
**Legibility-target:** for-orchestrator-synthesis

Header: `# when \`-a\`, \`--all\` or a cluster such as \`-am\` appears anywhere in the command` (`hooks/live-verify-gate.sh:55`). Guides: `(plus, when \`-a\`, \`--all\` or a cluster such as \`-am\` has a blank (or the start or` (`guides/devcontainer-setup.md:267`) and `` `--all` or a cluster such as `-am` has a blank (or the start or end of the command) on each side`` (`guides/cc-isolated-usage.md:977`). The regex alternative is `-[a-zA-Z]*a[a-zA-Z]*` (`hooks/live-verify-gate.sh:108`).

**Evidence:** `hooks/live-verify-gate.sh:55,108`, `guides/devcontainer-setup.md:267`, `guides/cc-isolated-usage.md:977`

---

## Claim 3: Rubric A3 "Fixed: "lines 295-296"" (digest computed on 295, pinned on 296)

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the research doc's citation and the two test lines; does not establish anything about the digest's value (Claim 6 does).
**Legibility-target:** for-orchestrator-synthesis

Research doc: `` `test/scripts/live-verify-trailer-scan.bats` lines 295-296: digest of the hook`` (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`). Test: line 295 is `now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E ... | git hash-object --stdin)"` and line 296 is `[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || ...` (`test/scripts/live-verify-trailer-scan.bats:295-296`; both quotes elided with `...` inside the line, full lines read).

**Evidence:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`, `test/scripts/live-verify-trailer-scan.bats:288-297`

---

## Claim 4: Rubric A4 "Fixed: the wording states the delimiter ("a blank, or the start or end, on each side"); the miss list names `"-a"` and says "a quote or punctuation touches""

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the header, both guides and the miss list were changed as described; does not establish that the quoted phrase is verbatim (it condenses the header's "a blank, or the text's start or end, on each side" and the guides' "a blank (or the start or end of the command) on each side"), nor the accuracy of the new wording itself (Claims 19-24).
**Legibility-target:** for-orchestrator-synthesis

Header: `# text with a blank, or the text's start or end, on each side), never from the` (`hooks/live-verify-gate.sh:56`); miss list: `# match, such as \`git -c KEY=VALUE commit\`, and unstaged changes when a quote` / `# or punctuation touches the \`-a\` option or its cluster (\`git commit -am"msg"\`,` / `` # `git commit "-a"`, `git commit -a;`); more are in section 5 and the`` (`hooks/live-verify-gate.sh:73-75`). Both guides carry "has a blank (or the start or end of the command) on each side" (Claim 2's quotes).

**Evidence:** `hooks/live-verify-gate.sh:53-57,73-75`, `guides/devcontainer-setup.md:267-268`, `guides/cc-isolated-usage.md:976-977`

---

## Claim 5: Rubric A5 "Fixed" (Q-379 [1] gloss and pre-mortem citation in the research doc)

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two corrected phrases in the research doc's For the dev cycle against Q-379's archived text and the RPI workflow; does not establish the rest of that bullet (Claim 18a).
**Legibility-target:** for-orchestrator-synthesis

The doc now says `Widening the pattern changes a gate's code, so a plan for it needs a pre-mortem (research-plan-implement's security-boundary trigger); the owner's standing answer Q-379 [1] (leave the hook's gaps as they are, say so, and watch with the after-the-fact scan) may already cover it.` (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`). Q-379's option [1] is `**[1] Leave it, say so, watch**` and the record reads `leave the hook as it is, say which commits it sees, and watch` (`docs/working/questions-archive.md:10882,10889`). RPI's pre-mortem escalation names `*irreversible operation, >500 LOC, security/auth boundary, or public API contract*` (`workflows/research-plan-implement.md:233`).

**Evidence:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`, `docs/working/questions-archive.md:10864-10891`, `workflows/research-plan-implement.md:233-235`

---

## Claim 6: "The scan suite pins a digest of the hook's code lines, so an edit to the hook turns it red unless it touches only comment lines, blank lines or the two pattern values (`enforcement=` and `host_tools=`), which the digest ignores."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the digest drops (lines whose first non-blank is `#`, blank and whitespace-only lines) and blanks (the two pattern values when the line is exactly `NAME='...'`), and that the case passes after this branch's comment-only edits; does not establish that a pattern-value edit that adds text after the closing quote (e.g. a trailing comment) is ignored (it is not: the `sed` needs `'$` at line end, and the test's own comment says a trailing comment is part of the code line).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/scripts/live-verify-trailer-scan.bats:295-296
now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin)"
[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || { echo "the hook's code changed: its digest is now $now"; return 1; }
```

P2: `ok 66 the hook's code is the code the scan was written against` at 33521bc3, after three commits that each changed hook comment lines (P5).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`, `hooks/live-verify-gate.sh:116,124`, `bats-out.txt` (P2), `commentonly-out.txt` (P5)

---

## Claim 7: "**Brief**: `docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md` (at 97935398)" and the problem framing (rubric rows A7 to A11, five "mostly accurate" sentences)

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:3-4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's existence at 97935398 and the 2026-12-01 rubric's rows A7-A11; does not establish the earlier review's verdicts beyond what that rubric records.
**Legibility-target:** for-orchestrator-synthesis

`git show 97935398:docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md` prints `# Brief: the live-verify hook header's five wording fixes`. The 2026-12-01 rubric has rows `| A7 |` through `| A11 |` (`docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md:29-33`), each sourced to a "final fact-check claim N (Mostly accurate)" (paraphrased — no quote available because the five source cells are truncated in the table output and say the same thing; read in full).

**Evidence:** `docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md` (at 97935398), `docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md:29-33`

---

## Claim 8: "header section "WHICH COMMITS IT SEES" (lines 53 to 75 at 97935398) and the comment above the commit pattern (lines 87 to 90). The code reads `git diff --cached --name-only`, and adds `git diff --name-only` (unstaged changes to tracked files) when the command matches `(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)` (lines 99 to 104)."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:8`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three line ranges at 97935398 and the two `git diff` calls; does not establish the full delimiter condition (the quoted alternation omits the `(^|[[:space:]])` / `([[:space:]]|$)` guards, which line 18 of the same doc gives).
**Legibility-target:** for-orchestrator-synthesis

At 97935398, line 53 is `# WHICH COMMITS IT SEES. It lists the commit's files from the index of the` and line 75 `# (docs/working/watching.md) runs it.`; lines 87-90 are the comment starting `# Only \`git commit\``; lines 99-104 are:

```bash
# hooks/live-verify-gate.sh:99-104 at 97935398 (= :106-111 at HEAD)
files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0
commit_all=0
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
  files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"
fi
```

**Evidence:** `hooks/live-verify-gate.sh:53-75,87-90,99-104` (at 97935398)

---

## Claim 9: "`guides/devcontainer-setup.md` (around line 266) and `guides/cc-isolated-usage.md` (around line 976): one sentence each saying the hook "reads only the index of the worktree it runs in"."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two locations at HEAD; does not establish other mentions of the hook in those guides.
**Legibility-target:** for-orchestrator-synthesis

`guides/devcontainer-setup.md:266`: `The hook checks a commit as the command runs, and it misses some. It reads only the index`; `guides/cc-isolated-usage.md:976`: `changes a gated file: it reads only the index of the worktree it runs in (plus, when \`-a\`,`.

**Evidence:** `guides/devcontainer-setup.md:266-268`, `guides/cc-isolated-usage.md:976-977`

---

## Claim 10: "the KNOWN GAP cases run the hook from a directory that is no repository (lines 580, 596) and from a second clean repository (lines 588, 604, 649). No case runs it from a linked worktree; ... section 3 and its plan step 1 (line 244) record the linked-worktree case as probed by hand."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five test names' line numbers, the absence of any worktree in the suite, and the 2026-11-25 doc's line 244; does not establish that the hand probe's result holds today (it is a record).
**Legibility-target:** for-orchestrator-synthesis

`test/hooks/live-verify-gate.bats:580` `@test "KNOWN GAP: git -C REPO commit, hook run from a directory that is no repository: ...`; `:588` `... hook run from a second clean repository ...`; `:596` `KNOWN GAP: cd REPO && git commit, hook run from a directory that is no repository`; `:604` `... from a second clean repository`; `:649` `KNOWN GAP: the hook judges the index of the repository it runs in` (whose body runs `hook_from "$OTHER" "$c"`, `:658`, `OTHER` built by `other_repo`, `:540-545`). `grep -n -i worktree test/hooks/live-verify-gate.bats` returns nothing (paraphrased — no quote available because the claim covers absence of code). Plan step 1: `1. Reproduce by hand in a scratch directory: the four forms, the wrong-index case, a linked worktree (same result as a second repository).` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:244`); section 3 describes the harness run with the shell in `/workspace` and the staged file in the author's own worktree (`:66-75`).

**Evidence:** `test/hooks/live-verify-gate.bats:540-545,580-610,649-672`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:66-75,244`

---

## Claim 11: "`test/scripts/live-verify-trailer-scan.bats` lines 295-296: digest of the hook with comment and blank lines dropped and the `enforcement=` / `host_tools=` values blanked."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same reading as Claim 6; does not establish the trailing-comment case named there.
**Legibility-target:** for-orchestrator-synthesis

See Claim 6's quote of `test/scripts/live-verify-trailer-scan.bats:295-296`.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:295-296`

---

## Claim 12: A7 "now "more are in section 5 and the bypass-family table ("Bypass families a plan must cover") of" that doc. The table's bold lead-in is quoted ... review pass 1 found an `-a` spelling the table does not list (A8 below), so the doc's list is not complete."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's new pointer, the bold lead-in's text, and that no row of section 5 or the table lists an attached-message or punctuated `-a`; does not establish completeness of anything.
**Legibility-target:** for-orchestrator-synthesis

Header: `` # `git commit "-a"`, `git commit -a;`); more are in section 5 and the`` / `# bypass-family table ("Bypass families a plan must cover") of` (`hooks/live-verify-gate.sh:75-76`). Lead-in: `**Bypass families a plan must cover.** "Probed" means I ran it` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:180`). The only `-a` mentions in that doc are `git commit -am x` (unstaged) ... exit 2 | seen, as intended` (`:100`) and family D's `an edit followed by \`commit -a\`` (`:187`).

**Evidence:** `hooks/live-verify-gate.sh:75-77`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-100,180-200`

---

## Claim 13: A8 "The code keys on the command text with `(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)`, so the option needs a blank (or the start or end of the text) on each side. ... Review pass 1's security critic ran the hook and found `git commit -am"msg"`, `git commit -a;` and `--all&&` let through with a gated change unstaged ... with the quoted `"-a"` pass 2 probed. ... "Unstaged changes to tracked files" is what `git diff --name-only` lists."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:18`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted regex (verbatim from `:108`), the each-side requirement, the attributions to the two security reports, and P1's re-run of the four spellings; does not establish that "start or end of the text" is the only non-blank boundary (grep is line-based, so a newline on either side also counts: P1 `git commit -m x -a<newline>` rc=2).
**Legibility-target:** for-orchestrator-synthesis

Regex verbatim at `hooks/live-verify-gate.sh:108` (Claim 8's quote). Pass 1 security table: `` | `git commit -am"x"` | 0 | **no** |``, `` | `git commit -a;` | 0 | **no** |``, `` | `git commit -m x --all&&true` | 0 | **no** |`` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:70,72,74`). Pass 2: `` `git commit "-a" -m x`, `git commit '-a' -m x` ... all rc=0 (let through)`` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md:64`; excerpt elided inside the line, full line read). P1 re-run: `rc=0 git commit -am"msg"`, `rc=0 git commit "-a"`, `rc=0 git commit -a;`, `rc=0 git commit -m x --all&&true`; controls `rc=2 git commit -a -m x`, `rc=2 git commit -am x`. `git diff --name-only` without `--cached` compares worktree to index for tracked paths (paraphrased — no quote available because this is git's documented default behaviour, not repo code; P1's `git commit -m x -a` rc=2 with only an unstaged tracked change confirms it).

**Evidence:** `hooks/live-verify-gate.sh:106-111`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:60-76`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md:64`, `probe-out.txt` (P1)

---

## Claim 14: A9 "as worded. The other-worktree case is probed (2026-11-25 doc, section 3 and plan step 1), not tested: checked by grepping the suite."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claim 10; does not establish the probe's current result.
**Legibility-target:** for-orchestrator-synthesis

See Claim 10 (no `worktree` in the suite; plan step 1 at `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:244`).

**Evidence:** `test/hooks/live-verify-gate.bats` (whole file grepped), `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:66-75,244`

---

## Claim 15: A10 "replaced by `-p` alone, which already stood next to it. Probed: `git -cuser.name=x status` prints `unknown option: -cuser.name=x`; `git -p log` runs."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment change and git's handling of the two spellings in this sandbox's git; does not establish behaviour of other git versions.
**Legibility-target:** for-orchestrator-synthesis

At 97935398: `# or single-dash options written as one word, such as \`-p\` or \`-cKEY=VALUE\`,` (`hooks/live-verify-gate.sh:88` at base); at HEAD: `# or single-dash options written as one word, such as \`-p\`, between \`git\` and` (`hooks/live-verify-gate.sh:95`). P1: `git -cuser.name=x status rc=129 stderr: unknown option: -cuser.name=x`; `git -p log rc=0`.

**Evidence:** `hooks/live-verify-gate.sh:94-97`, `probe-out.txt` (P1)

---

## Claim 16: A11 "reworded to name comment lines, blank lines and the two pattern values as what the digest ignores (matches the test's `grep -vE '^[[:space:]]*(#|$)'` and its `sed` over the two pattern lines)."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted grep (verbatim) and the sed's two names; does not establish more than Claim 6.
**Legibility-target:** for-orchestrator-synthesis

See Claim 6: `grep -vE '^[[:space:]]*(#|$)'` and `sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/"` at `test/scripts/live-verify-trailer-scan.bats:295`.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:295`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`

---

## Claim 17: Gotchas and Verification: "Failure-pattern grep: no matches found"; "the branch has no fix(...) commits"; "The hook is not one of the files it gates"; comment-only check "prints nothing"; bats "exit 0, no `not ok`"; hermeticity lint "exit 0"; confine probe "exit 3, first line ..."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:25-34`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed command re-run at 33521bc3 (P2-P5, plus the failure-pattern grep: `grep -inE 'live-verify|trailer|comment-only|wording' docs/failure-patterns.md`, exit 1, no output) and the three commit subjects; does not establish the health check, which the doc does not claim.
**Legibility-target:** for-orchestrator-synthesis

Subjects are `docs: live-verify hook header and guides, ...`, `docs: qualify the hook's -a wording ...`, `docs: state the hook's -a delimiter ...` (`git log --oneline 97935398..33521bc3`). Gated patterns are `enforcement='^devcontainer-config/(...)'` and `host_tools='^devcontainer-config/(...)'` (`hooks/live-verify-gate.sh:116,124`; excerpt elides the alternations), so `hooks/` is never gated. P5: 0 lines. P2: exit 0, 66 ok, no `not ok`. P3: exit 0. P4: exit 3, `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `hooks/live-verify-gate.sh:116,124`, `bats-out.txt`, `lint-out.txt`, `confine-out.txt`, `commentonly-out.txt` (P2-P5)

---

## Claim 18: Review record "Iteration 1 ... one fact-check run (23 claims: 19 Verified, 4 Mostly accurate) and the security critic ... Security found one Medium ... Fixed by qualifying the wording in all four places ...; the fact-check's two Mostly accurate items (the `-am` cluster, the digest line number) fixed with it." / "Iteration 2 ... fact-check k=1 (14 claim atoms: 11 Verified, 3 Mostly accurate) and the security critic (one Low). One root for all four ..."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:38-39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts by `**Verdict:**` tally of both reports and the security reports' severities; does not re-verdict those reports.
**Legibility-target:** for-orchestrator-synthesis

Pass 1 report: `**Total claims checked:** 23 (20 claims, three of them split into a/b atoms)`; verdict tally 19 Verified, 4 Mostly accurate (claims 5, 14b, 15b, 16b: the digest line and the `-am` cluster). Pass 2 report: `**Total claims checked:** 14 (11 claims, three of them split into a/b atoms)`; tally 11 Verified, 3 Mostly accurate (6b, 7b, 8b), plus security pass 2 `**Severity:** Low` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md:42`) = four. Pass 1 security: `| 1 | ... | Medium |` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:115`; excerpt elides cells).

**Evidence:** `docs/reviews/code-fact-check-report-live-verify-wording-pass1.md:8,101,275,307,339`, `docs/reviews/code-fact-check-report-live-verify-wording-pass2.md:8,150,182,224`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:115`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md:42`

---

## Claim 19: "All five follow-up wordings from rubric rows A7 to A11 are applied; no open wording item remains on the hook's header from that review."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five bullets of the 2026-12-01 doc's follow-up list against the branch diff; does not establish that the new wordings are themselves exact (Claims 20a and 21-25).
**Legibility-target:** for-orchestrator-synthesis

The 2026-12-01 doc lists: `"the full list is section 5" → "section 5 and the bypass-family table"`, `"pin the first two" → "pin the no-repository and other-repository cases; ..."`, `` `-cKEY=VALUE` ... → `-p` ``, `"reads the index" (header and both guides) could add ...`, and the Gotchas line (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`, "For the dev cycle", last five bullets). Each appears in `git diff 97935398..33521bc3` (Claims 6, 12, 15, 21-25).

**Evidence:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md` (For the dev cycle), `hooks/live-verify-gate.sh:53-77,94-97`

---

## Claim 20a: "the hook's `-a` detection (`hooks/live-verify-gate.sh`, the `commit_all=1` branch) needs the option to be followed by a blank or the end of the command, so `git commit -am"msg"` and `git commit -a;` commit unstaged gated changes with no refusal"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trailing-side requirement and the two named spellings (both rc=0 in P1); does not establish the leading-side requirement, which the sentence omits.
**Legibility-target:** for-author

The trailing half is right, and both examples fail on it. But the regex also needs a blank (or line start) *before* the option: `(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)` (`hooks/live-verify-gate.sh:108`). P1: `rc=0 git commit "-a"` and `rc=0 git commit '-a' -m x`, which fail on the leading side. The header's miss list (`:74-75`) and this doc's line 18 already state both sides; this follow-up bullet is the one a later plan would start from, and a fix that widened only the trailing guard would leave the quoted forms unseen. Precise version: "needs a blank, or the start or end of a line, on each side of the option, so `git commit -am"msg"`, `git commit "-a"` and `git commit -a;` commit ...".

**Evidence:** `hooks/live-verify-gate.sh:106-111`, `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:18,44`, `probe-out.txt` (P1)

---

## Claim 20b: "(probed by review pass 1's security critic, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md`). The header now names it as unchecked. ... a plan for it needs a pre-mortem (research-plan-implement's security-boundary trigger); ... Q-379 [1] (leave the hook's gaps as they are, say so, and watch with the after-the-fact scan) may already cover it."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the report path, the header's naming, the RPI trigger and the Q-379 gloss; does not establish whether the dev cycle harvests this section (pass 2 security noted no grep hit for that heading; not a claim here).
**Legibility-target:** for-orchestrator-synthesis

Report exists with the probe table (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:70-74`); header names the spellings (`hooks/live-verify-gate.sh:73-75`); RPI and Q-379 quotes as in Claim 5.

**Evidence:** `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:60-76`, `hooks/live-verify-gate.sh:73-75`, `workflows/research-plan-implement.md:233`, `docs/working/questions-archive.md:10882,10889`

---

## Claim 21: "it reads only the index of the worktree it runs in (plus, when `-a`, `--all` or a cluster such as `-am` has a blank (or the start or end of the command) on each side, that worktree's unstaged changes to tracked files)"

**Location:** `guides/cc-isolated-usage.md:976-977`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sufficient condition (each blank-delimited spelling P1 tried was gated: `-a`, `-am`, `--all`, `-ma`, at command end, at command start, inside a `-m` string, in another command of the chain, tab-delimited) and the unstaged-tracked addition; does not establish that the stated condition is the only one (a newline beside the option also counts, P1 rc=2, the safe direction), nor which forms are missed (the guide defers to the hook header for those).
**Legibility-target:** for-orchestrator-synthesis

Code: Claim 8's quote of `hooks/live-verify-gate.sh:106-111`. P1 rc=2 rows: `git commit -a -m x`, `git commit -am x`, `git commit --all -m x`, `git commit -m x -a`, `git commit -m x --all`, `-a git commit -m x`, `git commit -m "x -a y"`, `ls -a && git commit -m x`, `git commit -m x -ma`, `git commit<TAB>-a<TAB>-m x`; `git commit -m x` alone rc=0 (index only). "Only the index ... of the worktree it runs in": `git diff --cached` runs in the hook's cwd with no `-C` (`:106`).

**Evidence:** `hooks/live-verify-gate.sh:106-111`, `guides/cc-isolated-usage.md:976-977`, `probe-out.txt` (P1)

---

## Claim 22: "It reads only the index of the worktree it runs in (plus, when `-a`, `--all` or a cluster such as `-am` has a blank (or the start or end of the command) on each side, that worktree's unstaged changes to tracked files)"

**Location:** `guides/devcontainer-setup.md:266-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 21 (identical wording); does not establish the newline case or the miss list, which the guide leaves to the header.
**Legibility-target:** for-orchestrator-synthesis

Same evidence as Claim 21.

**Evidence:** `hooks/live-verify-gate.sh:106-111`, `guides/devcontainer-setup.md:266-268`, `probe-out.txt` (P1)

---

## Claim 23: "It lists the commit's files from the index of the worktree it runs in (plus that worktree's unstaged changes to tracked files when `-a`, `--all` or a cluster such as `-am` appears anywhere in the command text with a blank, or the text's start or end, on each side)"

**Location:** `hooks/live-verify-gate.sh:53-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both `files` (`:106-111`) and the comment-only diff (`comment_only_diff`, `:137-190`, which adds `git diff -U0` when `commit_all=1`, `:145-147`), and the sufficient condition as in Claim 21, including "anywhere in the command text" (P1: inside a `-m` string and in a preceding `ls -a` both gated); does not establish that "a blank, or the text's start or end" is the full boundary set: grep matches per line, so a newline beside the option also counts (P1: `git commit -m x -a<newline>` and a heredoc line holding `-a` alone both rc=2; over-gating, the safe direction), and `[[:space:]]` also admits CR/VT/FF.
**Legibility-target:** for-orchestrator-synthesis

```bash
# hooks/live-verify-gate.sh:144-147 (excerpt ends :147; enclosing comment_only_diff() continues to :190 — read)
  diff_text="$(git diff --cached -U0 --no-color --no-textconv --no-ext-diff -- "${touched_files[@]}" 2>/dev/null)" || return 1
  if [ "$commit_all" = "1" ]; then
    diff_text="$diff_text"$'\n'"$(git diff -U0 --no-color --no-textconv --no-ext-diff -- "${touched_files[@]}" 2>/dev/null)"
  fi
```

Detection regex and `files` widening: Claim 8's quote (`:106-111`). P1 rows as in Claim 21, plus the two newline rows.

**Evidence:** `hooks/live-verify-gate.sh:106-111,137-190`, `probe-out.txt` (P1)

---

## Claim 24: "(test/hooks/live-verify-gate.bats, the KNOWN GAP cases, pin the no-repository and other-repository cases; the other-worktree case is probed, not tested)"

**Location:** `hooks/live-verify-gate.sh:66-68`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five KNOWN GAP cases' fixtures (`norepo_dir`, `other_repo`), their passing today (P2), and the suite's lack of any worktree case; does not establish the other-worktree outcome beyond the 2026-11-25 hand probe.
**Legibility-target:** for-orchestrator-synthesis

Fixtures: `NOREPO="$TEST_TMPDIR/norepo"` (`test/hooks/live-verify-gate.bats:533`) and `make_repo "$OTHER"` (`:543`); names as quoted in Claim 10. P2 exit 0. No `worktree` string in the suite (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `test/hooks/live-verify-gate.bats:530-545,580-672`, `bats-out.txt` (P2), `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:244`

---

## Claim 25: "Unchecked even in the right worktree, among others (probed, not tested): ... and unstaged changes when a quote or punctuation touches the `-a` option or its cluster (`git commit -am"msg"`, `git commit "-a"`, `git commit -a;`); more are in section 5 and the bypass-family table ("Bypass families a plan must cover") of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md."

**Location:** `hooks/live-verify-gate.sh:72-77`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named spellings (all rc=0 with an unstaged gated change, P1), further quote/punctuation forms (`'-a'`, `-a&&`, `--all&&`, `-a)`, all rc=0), "probed, not tested" (no such case in the suite), and the pointer's target section and lead-in; does not establish that every quote or punctuation adjacency is missed in every position (e.g. `-a` preceded by a blank and followed by `;` inside a `-m` string elsewhere in the text would still trip the regex if a separate blank-delimited `-a` exists), nor completeness of the 2026-11-25 lists ("more are in" makes no such claim).
**Legibility-target:** for-orchestrator-synthesis

P1: `rc=0 git commit -am"msg"`, `rc=0 git commit "-a"`, `rc=0 git commit -a;`, `rc=0 git commit '-a' -m x`, `rc=0 git commit -m x -a&& true`, `rc=0 git commit -m x --all&&true`, `rc=0 git commit -m x -a)`. Regex at `hooks/live-verify-gate.sh:108` (Claim 8). Section 5 heading `## 5. Other forms the hook does not see (probed, not tested here)` and lead-in at `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86,180`.

**Evidence:** `hooks/live-verify-gate.sh:72-77,106-111`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-100,180-200`, `probe-out.txt` (P1)

---

## Claim 26: "Only `git commit` (possibly after other commands in a chain, possibly with -C DIR or single-dash options written as one word, such as `-p`, between `git` and `commit`; `-c KEY=VALUE` as two words is not matched, see WHICH COMMITS IT SEES above)."

**Location:** `hooks/live-verify-gate.sh:94-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `-p`, `-C .`, `-c K=V` (two words) and `-cK=V` (one word) against the regex with a staged gated file; does not establish the chain separators beyond those in the regex (`;`, `&`, `|`, blank), nor that every one-word single-dash spelling the regex accepts is one git accepts (`-cK=V` is matched but rejected by git; the comment no longer offers it as an example).
**Legibility-target:** for-orchestrator-synthesis

```bash
# hooks/live-verify-gate.sh:98
printf '%s' "$cmd" | grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-[A-Za-z][^[:space:]]*|[[:space:]]+-C[[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)' || exit 0
```

P1 (file staged): `rc=2 git -p commit -m x`, `rc=2 git -C . commit -m x`, `rc=2 git -cK=V commit -m x`, `rc=0 git -c K=V commit -m x`.

**Evidence:** `hooks/live-verify-gate.sh:94-98`, `probe-out.txt` (P1)

---

## Claim 27: Commit bc2daee9 "docs: live-verify hook header and guides, five wording fixes (rubric A7-A11)" / "Comment and prose lines only; the hook's code digest is unchanged." / "the -a note says -a or --all."

**Location:** `bc2daee9` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the files changed, P5's per-commit comment-only result, and the -a wording at that commit; does not establish that the digest case was run at bc2daee9 itself (P2 ran at 33521bc3; with zero non-comment hook lines changed in every commit, the digest input is identical at all three).
**Legibility-target:** for-orchestrator-synthesis

`git show --stat bc2daee9`: one `.md` research doc pair, both guides and `hooks/live-verify-gate.sh` (paraphrased — no quote available because the stat output is file-structure, not a snippet). P5: 97935398..bc2daee9, 0 non-comment hook lines. Pass 1 quoted the bc2daee9 wording as `"when the command carries \`-a\` or \`--all\`"` (`docs/reviews/code-fact-check-report-live-verify-wording-pass1.md:271`).

**Evidence:** `git show --stat bc2daee9`, `commentonly-out.txt` (P5), `bats-out.txt` (P2)

---

## Claim 28: Commit e0b1a01a "Security critic found the new -a/--all parenthetical overclaimed: the pattern needs the option as its own word, so -am"msg" and -a; are not seen. Wording qualified in the header and both guides; header miss list names the case. Comment and prose only." / "Size: 0 code lines (comments and docs only)"

**Location:** `e0b1a01a` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the finding's attribution, the two spellings (rc=0, P1), the edited files and "Size: 0 code lines" (P5: 0 non-comment hook lines; every other file changed is `.md`); does not establish that "as its own word" states the rule (it is the phrasing pass 2 found ambiguous).
**Legibility-target:** for-author

"Needs the option as its own word" carries the same ambiguity pass 2 found in the header (rubric A4): in shell terms `-a;` and `"-a"` are their own words, yet the regex needs a blank or line boundary on each side (`hooks/live-verify-gate.sh:108`). The sentence's own examples steer the reader to the blank-delimited sense, so the conclusion is right and the mechanism is merely loosely worded; it is a landed commit message, superseded in the files by 33521bc3, so nothing reads it as current guidance. Precise version: "the pattern needs a blank (or the start or end) on each side of the option".

**Evidence:** `hooks/live-verify-gate.sh:108`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:60-76`, `commentonly-out.txt` (P5), `probe-out.txt` (P1)

---

## Claim 29: Commit 33521bc3 "Pass 2 found "stands as its own word" read as a shell word, under which a quoted "-a" (probed: not seen) would count. Header and guides now state the delimiter; the miss list names "-a". Research doc's Q-379 gloss and pre-mortem cite corrected." / "Size: 0 code lines (comments and docs only)" / "hook digest unchanged"

**Location:** `33521bc3` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change in `git show 33521bc3`, the `"-a"` probe (pass 2 and P1), P5's zero non-comment lines and P2's digest case; does not re-verdict pass 2's findings.
**Legibility-target:** for-orchestrator-synthesis

`git show 33521bc3 -- hooks/` replaces `# when \`-a\`, ... stands as its own word anywhere` with `# when \`-a\`, ... appears anywhere in the command` / `# text with a blank, or the text's start or end, on each side), ...` and adds `` # `git commit "-a"`, `git commit -a;`); ``. The research doc's For the dev cycle bullet changed from `needs the pre-mortem the repo rules ask for; ... (leave the hook's gaps, write the trailer on every gated commit, rely on the after-the-fact scan)` to the Claim 5 wording. P1 `rc=0 git commit "-a"`. P2 `ok 66 the hook's code is the code the scan was written against`. Pass 2 security records the shell-word reading (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md:64`).

**Evidence:** `git show 33521bc3`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md:64-68`, `probe-out.txt` (P1), `bats-out.txt` (P2), `commentonly-out.txt` (P5)

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 20a** (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`): the code follow-up says the option "needs to be followed by a blank or the end of the command"; the regex also needs a blank or line start before it (`git commit "-a"` fails on that side). Tighten to "a blank, or the start or end of a line, on each side" and add `"-a"` to the examples so a future plan widens both guards.
- **Claim 28** (`e0b1a01a` commit message): "needs the option as its own word" is the shell-word ambiguity 33521bc3 fixed in the files. A landed message; no action needed unless commit messages are amended (they should not be).

### Unverifiable
(none)

Ordering: claims are ordered by file path; the three commit messages (Claims 27-29) follow the files.

---

## Appendix: P1 output (verbatim, `probe-out.txt`)

```
# header miss list (expect rc=0)
rc=0	git commit -am"msg"
rc=0	git commit "-a"
rc=0	git commit -a;
# seen forms (expect rc=2)
rc=2	git commit -a -m x
rc=2	git commit -am x
rc=2	git commit --all -m x
rc=2	git commit -m x -a
rc=2	git commit -m x --all
rc=2	-a git commit -m x
rc=2	git commit -m "x -a y"
rc=2	ls -a && git commit -m x
rc=2	git commit -m x -ma
# punctuation/quote forms (expect rc=0)
rc=0	git commit '-a' -m x
rc=0	git commit -m x -a&& true
rc=0	git commit -m x --all&&true
rc=0	git commit -m x -a)
# newline-delimited -a (line start/end, not text start/end)
rc=2	git commit -F - <<'EOF'|subject|-a|EOF
rc=2	git commit -m x -a|
# no -a: index only (expect rc=0)
rc=0	git commit -m x
# tab delimiter
rc=2	git commit	-a	-m x
# pattern comment: one-word single-dash options between git and commit
rc=2	git -p commit -m x
rc=0	git -c K=V commit -m x
rc=2	git -cK=V commit -m x
rc=2	git -C . commit -m x
# git's own handling of -c forms
git -cuser.name=x status rc=129 stderr: unknown option: -cuser.name=x
git -p log rc=0
```

(`|` in the newline rows stands for a newline in the command; the probe printed it with `tr '\n' '|'`.)

---

## Goal-Alignment Note
- Success criterion (restated verbatim): a fact-check report saved to the output path below, structured per the code-fact-check skill, with every changed sentence on the branch verdicted.
- Answered: yes — every changed sentence in the hook, both guides, both research docs, the rubric's Fixed statements and the three commit messages; nine focus items all covered (items 1-2 executed by P1).
- Out of scope: the pass-1/pass-2 fact-check and security reports (records). Observed but not verdicted, since it is a Source cell, not a Fixed statement: rubric row A4 cites "fact-check pass 2 claims 6b, 6c, 8b", but pass 2 has no claim 6c; the Mostly-accurate atoms are 6b, 7b, 8b.
- Escalate: Claim 20a (one-sentence tightening in the research doc's code follow-up, leading-side guard and `"-a"`); optionally the rubric A4 Source typo (6c → 7b). Neither is Incorrect or Stale. Cosmetic, not required: the header/guides' boundary wording omits that a newline beside `-a` also counts (over-gating, safe direction; recorded in Claims 21-23's Scope).
- Decisions I made: treated the newline/line-boundary residue as Verified-with-scope rather than Mostly accurate, because the sentences state a sufficient condition and the unstated case gates more, not less; treated the e0b1a01a "own word" wording as Mostly accurate for consistency with pass 2's verdict on the same phrase in the header.
