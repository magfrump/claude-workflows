# Code Fact-Check Report

**Commit:** bc2daee9
**Replication:** k=1 (loop pass, decision 031)
**Repository:** claude-workflows (worktree .worktrees/wt-2026-12-02-live-verify-hook-wording-fixes)
**Scope:** `git diff 97935398..bc2daee9` on docs/live-verify-hook-wording-fixes: every changed sentence in `hooks/live-verify-gate.sh`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md`, the new `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md`, and the commit message of bc2daee9
**Checked:** 2026-12-02
**Total claims checked:** 23 (20 claims, three of them split into a/b atoms)
**Summary:** 19 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim here matches a logged pattern.

Executed probes ran in `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-02-live-verify-hook-wording-fixes/fc1/` (called SCRATCH below; a throwaway repo `SCRATCH/r` for git behaviour) and in the worktree root for the digest, bats, lint and confine runs. Captured output: `SCRATCH/probes.txt` (regex, git and digest probes, started 2026-12-02T09:57:11Z, wrapper exit 0), `SCRATCH/bats.txt` (2026-12-02T09:57:19Z), `SCRATCH/lint.txt`, `SCRATCH/confine.txt`. These are scratch files outside the repo (the brief allowed edits to this report only), so they do not survive a scratchpad cleanup; every command is restated in its claim.

---

## Claim 1: "an edit to the hook turns it red unless it touches only comment lines, blank lines or the two pattern values (`enforcement=` and `host_tools=`), which the digest ignores"

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which hook lines the scan suite's digest drops or blanks; does not establish that every code-line edit changes the hash in a way a reader would call "an edit" (an edit to a trailing comment on a code line, or to a code line's indentation, also turns it red, which is consistent with "only comment lines"), nor that a pattern-value edit containing a `'` would still be blanked (the sed's `[^']*` would then not match).

The test drops comment and blank lines and blanks the two pattern values, then hashes the rest:

```bash
# test/scripts/live-verify-trailer-scan.bats:295-296
now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin)"
[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || { echo "the hook's code changed: its digest is now $now"; return 1; }
```

The test's own comment says the same about end-of-line comments: "a comment at the end of a code line is part of that line, so editing one moves the digest too" (`test/scripts/live-verify-trailer-scan.bats:290-291`). A comment line here is any line whose first non-blank character is `#`. Executed: the same pipeline over the hook at 97935398 and at bc2daee9 both print `77c07e9eabdc0e010ebea89b7886bddd9b08fe61`. This commit edited only comment lines, so the hash did not move.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`; command `grep -vE … hooks/live-verify-gate.sh | sed -E … | git hash-object --stdin` (and the same over `git show 97935398:hooks/live-verify-gate.sh`), cwd worktree root, exit 0, 2026-12-02T09:57:11Z, output in SCRATCH/probes.txt ("== digest")
**Legibility-target:** for-author

---

## Claim 2: "header section "WHICH COMMITS IT SEES" (lines 53 to 75 at 97935398) and the comment above the commit pattern (lines 87 to 90). The code reads `git diff --cached --name-only`, and adds `git diff --name-only` (unstaged changes to tracked files) when the command matches `(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)` (lines 99 to 104)."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:8`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers at 97935398 and the two diff commands; does not establish the full regex (the doc quotes its middle alternation only; the delimiters `(^|[[:space:]])…([[:space:]]|$)` are left out) nor what else the regex matches (see Claim 16b).

At 97935398, `git show 97935398:hooks/live-verify-gate.sh` line 53 is `# WHICH COMMITS IT SEES. It lists the commit's files from the index of the` and line 75 is `# (docs/working/watching.md) runs it.`. Line 86 is blank, and lines 87-90 are the four comment lines starting `# Only \`git commit\``. Lines 99-104 run from `files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0` to `fi`, with the `-a` branch in between:

```bash
# hooks/live-verify-gate.sh:105-108 at bc2daee9 (99-104 at 97935398 is the same block, from :103)
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
  files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"
fi
```

**Evidence:** `git show 97935398:hooks/live-verify-gate.sh` lines 53, 75, 86-90, 99-104; `hooks/live-verify-gate.sh:103-108`
**Legibility-target:** for-author

---

## Claim 3: "`guides/devcontainer-setup.md` (around line 266) and `guides/cc-isolated-usage.md` (around line 976): one sentence each saying the hook "reads only the index of the worktree it runs in"."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the location of the sentence at 97935398; does not establish anything about the rest of either guide.

`git show 97935398:guides/devcontainer-setup.md | grep -n 'reads only the index'` gives `266:The hook checks a commit as the command runs, and it misses some. It reads only the index`. The same grep on `guides/cc-isolated-usage.md` gives `976:changes a gated file: it reads only the index of the worktree it runs in, so a commit made in`. In devcontainer-setup.md the sentence wraps, and "of the worktree it runs in" is on line 267.

**Evidence:** `guides/devcontainer-setup.md:266-267` (at 97935398), `guides/cc-isolated-usage.md:976` (at 97935398)
**Legibility-target:** for-author

---

## Claim 4: "the KNOWN GAP cases run the hook from a directory that is no repository (lines 580, 596) and from a second clean repository (lines 588, 604, 649). No case runs it from a linked worktree; … section 3 and its plan step 1 (line 244) record the linked-worktree case as probed by hand."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:10`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five KNOWN GAP cases, their fixtures and the absence of any worktree case in the suite; does not establish that the 2026-11-25 probes still hold today (they are records, not re-run here).

The fixtures are `norepo_dir` ("NOREPO, a directory in no repository", `test/hooks/live-verify-gate.bats:531`) and `other_repo` ("OTHER, a second repository with nothing staged", `:541`). Cases at `:580` and `:596` call `norepo_dir`. Cases at `:588`, `:604` and `:649` call `other_repo`. `grep -n -i worktree test/hooks/live-verify-gate.bats` returns nothing. In the 2026-11-25 doc, section 3 ("The same thing in the real harness", `:66-75`) commits in the author's worktree with the hook running from `/workspace`. Plan step 1 at `:244` reads "Reproduce by hand in a scratch directory: the four forms, the wrong-index case, a linked worktree (same result as a second repository)."

**Evidence:** `test/hooks/live-verify-gate.bats:498-672`; `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:66-75,244`
**Legibility-target:** for-author

---

## Claim 5: "`test/scripts/live-verify-trailer-scan.bats` line 296: digest of the hook with comment and blank lines dropped and the `enforcement=` / `host_tools=` values blanked."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line reference and the description of the pipeline; does not establish anything beyond Claim 1.

The digest is computed on line 295 (`now="$(grep -vE '^[[:space:]]*(#|$)' … | sed -E … | git hash-object --stdin)"`, `test/scripts/live-verify-trailer-scan.bats:295`). Line 296 holds the pinned value it is compared against (`[ "$now" = 77c07e9e… ]`). The description of what the digest covers is correct. The precise reference is "lines 295-296" (or the test at :288).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`
**Legibility-target:** for-author

---

## Claim 6: "A7 …: now "section 5 and the bypass-family table ("Bypass families a plan must cover") of" that doc. The table's own heading is quoted"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading text and the new header wording; does not establish the completeness claim (Claim 18).

The table opens with the bold lead-in `**Bypass families a plan must cover.**` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:180`). The quoted heading is a bold lead-in inside the "For the dev cycle" section, not a Markdown heading, so a reader searching the table of contents will not find it, but a text search does. The header at `hooks/live-verify-gate.sh:72-73` carries the wording as claimed.

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:156,180-196`; `hooks/live-verify-gate.sh:72-74`
**Legibility-target:** for-author

---

## Claim 7: "A8 …: the earlier wording "with `-a`" becomes "when the command carries `-a` or `--all`", because the code keys on the command text and accepts both spellings (and option clusters such as `-am`); "unstaged changes to tracked files" is what `git diff --name-only` lists."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex's keying on command text, its acceptance of `-a`, `--all` and `-am`, and what `git diff --name-only` lists; does not establish that the regex fires only on those (it also fires on `-ma`, `ls -la` and a quoted `--all` in a message, see Claim 16b; the doc says "such as", so this is not a contradiction).

Regex at `hooks/live-verify-gate.sh:105` (quoted in Claim 2) is applied to `$cmd`, the whole command text. Executed against the regex: `git commit -a -m x`, `git commit --all -m x` and `git commit -am x` match (grep exit 0). `git commit -m x` and `git add -A && git commit -m x` do not (exit 1). In a scratch repo with a modified tracked file `f`, an intent-to-add file `ita`, an untracked file and a staged file, `git diff --name-only --no-renames` printed `f` and `ita` only. That is the worktree-vs-index difference of files the index knows, so untracked and already-staged files are not listed.

**Evidence:** `hooks/live-verify-gate.sh:103-108`; probes in SCRATCH (cwd SCRATCH and SCRATCH/r), wrapper exit 0, 2026-12-02T09:57:11Z, output SCRATCH/probes.txt ("== -a regex", "== git acceptance")
**Legibility-target:** for-author

---

## Claim 8: "A9 …: The other-worktree case is probed (2026-11-25 doc, section 3 and plan step 1), not tested: checked by grepping the suite."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the absence of a worktree case in `test/hooks/live-verify-gate.bats`; does not establish that no other suite exercises the hook from a linked worktree (the claim and the header both name this suite only).

Same evidence as Claim 4: no line of the suite contains "worktree" (paraphrased — no quote available because the claim covers absence of code: `grep -n -i worktree test/hooks/live-verify-gate.bats` returns no matches), and the five KNOWN GAP cases use only `norepo_dir` and `other_repo`.

**Evidence:** `test/hooks/live-verify-gate.bats:531-546,580-672`
**Legibility-target:** for-author

---

## Claim 9: "A10 (`-cKEY=VALUE`): replaced by `-p` alone, which already stood next to it. Probed: `git -cuser.name=x status` prints `unknown option: -cuser.name=x`; `git -p log` runs."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's handling of the two spellings and the edit; does not establish behaviour for other git versions than the one installed in this sandbox.

The base comment read "such as `-p` or `-cKEY=VALUE`" (diff of `hooks/live-verify-gate.sh`, removed line at old :88). It now reads "such as `-p`" (`hooks/live-verify-gate.sh:92`). Executed in SCRATCH/r: `git -cuser.name=x status` printed `unknown option: -cuser.name=x` and git's usage text, with exit 129. `git -p log --oneline -1` printed `756cac0 f`, so it ran.

**Evidence:** `hooks/live-verify-gate.sh:91-95`; command `timeout 20 git -cuser.name=x status` / `timeout 20 git -p log --oneline -1`, cwd SCRATCH/r, exits 129 / 0 (output shown), 2026-12-02T09:57:11Z, output SCRATCH/probes.txt
**Legibility-target:** for-author

---

## Claim 10: "A11 …: reworded to name comment lines, blank lines and the two pattern values as what the digest ignores (matches the test's `grep -vE '^[[:space:]]*(#|$)'` and its `sed` over the two pattern lines)."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:21`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match between the reworded Gotchas line and the test's pipeline; does not re-establish Claim 1's residue.

The quoted `grep -vE '^[[:space:]]*(#|$)'` and the `sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/"` are verbatim at `test/scripts/live-verify-trailer-scan.bats:295`.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:295`; `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
**Legibility-target:** for-author

---

## Claim 11: Gotchas: "Failure-pattern grep: no matches found (…)", "the branch has no fix(...) commits", "The hook is not one of the files it gates (its patterns cover only `devcontainer-config/` paths), so a comment-only change needs no trailer."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:25-27`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep result, the branch's commit list and the two gate patterns; does not establish that other hooks (if any) gate `hooks/`.

Executed `grep -inE 'live-verify|trailer|comment-only|wording' docs/failure-patterns.md` in the worktree root: no output, exit 1. `git log --format='%h %s' 97935398..bc2daee9` lists one commit, `bc2daee9 docs: live-verify hook header and guides, five wording fixes (rubric A7-A11)`. Both patterns are anchored on `devcontainer-config/`:

```bash
# hooks/live-verify-gate.sh:113,121
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
```

"so a comment-only change needs no trailer" is true but narrower than the facts: because the hook is ungated, any change to it needs no trailer.

**Evidence:** `hooks/live-verify-gate.sh:113,121-125`; the grep and git log commands, cwd worktree root, exits 1 / 0, run 2026-12-02 ~09:58Z (output shown inline; not separately captured)
**Legibility-target:** for-author

---

## Claim 12: Verification: comment-only check "prints nothing"; "`bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats`: exit 0, no `not ok`"; "`scripts/hermeticity-lint --root .`: exit 0"; "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"; "as the brief says"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:31-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four commands re-run at bc2daee9 in this sandbox; does not establish results under `scripts/run-tests.sh` or the health check, which were not re-run.

Re-ran each in the worktree root:
- `git diff -U0 97935398 bc2daee9 -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'`: no output, last rg exit 1. (The doc's form `git diff -U0 97935398 -- hooks/` compares against the working tree, which was clean, so it gives the same result.)
- `timeout 300 bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats`: exit 0, `1..66`, 66 `ok`, no `not ok`, including `ok 66 the hook's code is the code the scan was written against`.
- `timeout 120 scripts/hermeticity-lint --root .`: exit 0.
- `timeout 60 scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

The brief's criterion 5 names the two bats suites and the lint (`docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md:27`).

**Evidence:** SCRATCH/probes.txt ("== comment-only check"), SCRATCH/bats.txt (2026-12-02T09:57:19Z, exit 0), SCRATCH/lint.txt (exit 0), SCRATCH/confine.txt (exit 3); cwd worktree root; `docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md:27`
**Legibility-target:** for-author

---

## Claim 13: "All five follow-up wordings from rubric rows A7 to A11 are applied; no open wording item remains on the hook's header from that review."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rubric rows A7-A11 against the diff; does not establish that the new wordings are themselves exact (see Claims 16b, 14b, 15b).

The rubric's rows A7-A11 (`docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md:29-33`) name: the "full list is section 5" phrase, "reads only the index" in the header and both guides, "pin the first two", the `-cKEY=VALUE` example, and the Gotchas line. Each has a matching hunk in `git diff 97935398..bc2daee9`: `hooks/live-verify-gate.sh:72-73`, `:54-56` plus both guides, `:66-67`, `:92`, and `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md:29-33`; `git diff 97935398..bc2daee9`
**Legibility-target:** for-author

---

## Claim 14a: "(plus, … that worktree's unstaged changes to tracked files)"

**Location:** `guides/cc-isolated-usage.md:976-977`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the `-a` branch adds to the file list; does not establish the trigger (14b).

Same mechanism and probe as Claim 7: `git diff --name-only --no-renames` (`hooks/live-verify-gate.sh:107`) listed only the modified tracked file and the intent-to-add file in the scratch repo.

**Evidence:** `hooks/live-verify-gate.sh:103-108`; SCRATCH/probes.txt ("-- git diff --name-only:")
**Legibility-target:** guide reader deciding whether to write the trailer

---

## Claim 14b: "when the command carries `-a` or `--all`"

**Location:** `guides/cc-isolated-usage.md:976-977`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trigger regex; does not establish any harm from the over-match (it widens the file list, which can only add gating).

Identical sentence and evidence to Claim 16b. The trigger also covers clusters such as `-am`, and over-matches anything in the command text. The precise version would add "(or any single-dash letter cluster with an `a`, such as `-am`, anywhere in the command)".

**Evidence:** `hooks/live-verify-gate.sh:105`; SCRATCH/probes.txt ("== -a regex")
**Legibility-target:** guide reader deciding whether to write the trailer

---

## Claim 15a: "(plus, … that worktree's unstaged changes to tracked files)"

**Location:** `guides/devcontainer-setup.md:266-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 14a.

Same as Claim 14a (paraphrased — no quote available because the sentence and its evidence are identical to Claim 14a's, quoted there and in Claim 2).

**Evidence:** `hooks/live-verify-gate.sh:103-108`; SCRATCH/probes.txt
**Legibility-target:** guide reader deciding whether to write the trailer

---

## Claim 15b: "when the command carries `-a` or `--all`"

**Location:** `guides/devcontainer-setup.md:267`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 14b.

Same as Claim 16b (paraphrased — no quote available because the sentence and its evidence are identical to Claim 16b's, quoted there).

**Evidence:** `hooks/live-verify-gate.sh:105`; SCRATCH/probes.txt ("== -a regex")
**Legibility-target:** guide reader deciding whether to write the trailer

---

## Claim 16a: "It lists the commit's files from the index of the worktree it runs in (plus, … that worktree's unstaged changes to tracked files)"

**Location:** `hooks/live-verify-gate.sh:53-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `files` list (`:103-108`) and the matching widening inside `comment_only_diff` (`:141-144`); does not establish behaviour of the "never from the directory the command names" clause (unchanged text, pinned by the KNOWN GAP cases).

Both `git diff` calls run with no `-C`, so they read the hook's own cwd. The file list is the index (`git diff --cached --name-only`, `:103`), plus `git diff --name-only` (`:107`) when `commit_all=1`. `comment_only_diff` reads the same two diffs: `git diff --cached -U0 …` at `:141`, and, `if [ "$commit_all" = "1" ]`, `git diff -U0 …` at `:142-144`. The function's whole body (`:134-187`) was read. Its remaining lines classify diff lines and do not change which files are read. The probe for "unstaged changes to tracked files" is the one in Claim 7.

**Evidence:** `hooks/live-verify-gate.sh:103-108,134-187`; SCRATCH/probes.txt
**Legibility-target:** maintainer reading the hook header

---

## Claim 16b: "when the command carries `-a` or `--all`"

**Location:** `hooks/live-verify-gate.sh:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex at `:105` over the whole command text; does not establish that any real commit was misjudged by the over-match (the extra files can only add gating, never remove it).

```bash
# hooks/live-verify-gate.sh:105
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
```

The mechanism is right: the hook keys on the command text, and `-a` and `--all` both trigger it. The trigger is wider than those two spellings, though. Executed against the regex, these all match (exit 0):
- `git commit -am x`, the usual form, which the sentence does not name;
- `git commit -ma x`, where git reads `a` as the message and does not commit all;
- `ls -la && git commit -m x`, an option of another command in the chain;
- `git commit -m "x --all y"`, with `--all` inside the message.

`git commit --amend -m x` and `git add -A && …` do not match. A reader told "`-a` or `--all`" could miss that `-am` widens the list, which is the commonest case. The precise version: "when the command text holds `-a`, `--all`, or any single-dash cluster of letters containing `a` (such as `-am`)". The 2026-12-02 research doc's A8 note already says "and option clusters such as `-am`".

**Evidence:** `hooks/live-verify-gate.sh:105`; regex probe, cwd SCRATCH, exit 0 wrapper, 2026-12-02T09:57:11Z, SCRATCH/probes.txt ("== -a regex")
**Legibility-target:** maintainer reading the hook header

---

## Claim 17: "(test/hooks/live-verify-gate.bats, the KNOWN GAP cases, pin the no-repository and other-repository cases; the other-worktree case is probed, not tested)"

**Location:** `hooks/live-verify-gate.sh:65-67`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the KNOWN GAP cases' fixtures and the absence of a worktree case; does not establish where the probe is recorded (the header does not say; the record is the 2026-11-25 doc's section 3 and plan step 1, Claim 4).

The KNOWN GAP cases use only `norepo_dir` (`test/hooks/live-verify-gate.bats:580,596`) and `other_repo` (`:588,604,649`). For example:

```bash
# test/hooks/live-verify-gate.bats:588-594
@test "KNOWN GAP: git -C REPO commit, hook run from a second clean repository: not seen (exit 0 today; the header promises 2)" {
  other_repo
  stage_enforcement
  blocked_in_repo "git -C $REPO commit -m \"feat: widen egress\""
  hook_from "$OTHER" "git -C $REPO commit -m \"feat: widen egress\""
  unseen_today
}
```

The suite has no worktree case (paraphrased — no quote available because the claim covers absence of code: `grep -n -i worktree` on the suite returns nothing). The 2026-11-25 doc's plan step 1 records the linked-worktree probe ("a linked worktree (same result as a second repository)", `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:244`).

**Evidence:** `test/hooks/live-verify-gate.bats:498-672`; `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:66-75,244`
**Legibility-target:** maintainer reading the hook header

---

## Claim 18: "the full list is section 5 and the bypass-family table ("Bypass families a plan must cover") of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md"

**Location:** `hooks/live-verify-gate.sh:72-74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the table exists under that lead-in, and that the A7 items (`GIT_INDEX_FILE=`, `git rm F && git commit`, `-i/-o PATH`, merges) are in it; does not establish that no unlisted bypass exists ("full" here means the doc's whole enumeration, which itself marks family F's alias form "not run").

Section 5 is `## 5. Other forms the hook does not see (probed, not tested here)` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86`). The table follows `**Bypass families a plan must cover.**` (`:180`) and has rows A to Q. The A7 items are in it: `GIT_INDEX_FILE=` (row C), `git rm` (row D), `-o`, `-i` (row E), `git merge` (row G). Medium confidence because "full" is a completeness claim that can only be checked against the doc's own enumeration.

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-103,180-196`
**Legibility-target:** maintainer reading the hook header

---

## Claim 19: "single-dash options written as one word, such as `-p`, between `git` and `commit`; `-c KEY=VALUE` as two words is not matched"

**Location:** `hooks/live-verify-gate.sh:91-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex on `:95` for `git -p commit` and `git -c k=v commit`, and git's acceptance of `-p` before `commit`; does not establish the regex's behaviour on other spellings (family F of the 2026-11-25 table).

```bash
# hooks/live-verify-gate.sh:95
printf '%s' "$cmd" | grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-[A-Za-z][^[:space:]]*|[[:space:]]+-C[[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)' || exit 0
```

Executed: `git -p commit -m x` matches (exit 0) and `git -c k=v commit -m x` does not (exit 1). In the scratch repo, `git -p -c user.name=t -c user.email=t@t commit --dry-run -m x` exited 0, so git accepts `-p` between `git` and `commit`. The regex also still matches `git -cuser.name=x commit -m x` (exit 0), but git rejects that spelling (Claim 9). The comment no longer offers it as an example.

**Evidence:** `hooks/live-verify-gate.sh:91-95`; probes cwd SCRATCH and SCRATCH/r, 2026-12-02T09:57:11Z, SCRATCH/probes.txt ("== commit pattern", "git -p commit --dry-run exit=0")
**Legibility-target:** maintainer reading the hook header

---

## Claim 20: Commit message of bc2daee9: "Comment and prose lines only; the hook's code digest is unchanged." / "worded as the 2026-12-01 research doc's For the dev cycle section; the -a note says -a or --all." / subject "five wording fixes (rubric A7-A11)"

**Location:** `bc2daee9` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the digest, the comment-only hook diff and the match to the suggested wordings; does not establish that the "-a or --all" wording is exact (Claim 16b).

The digest is identical at base and head (Claim 1). Every changed hook line starts with `#` (Claim 12), and the other four files are Markdown prose. The suggested wordings (`docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:53-57`) map onto the diff. The departures are the ones the message and the new doc name: "with `-a`" became "when the command carries `-a` or `--all`", and the table heading is quoted.

**Evidence:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:52-57`; `git log -1 bc2daee9`; SCRATCH/probes.txt ("== digest", "== comment-only check")
**Legibility-target:** for-author

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`): "line 296" holds the pinned value; the digest is computed on line 295. Say "lines 295-296".
- **Claim 14b** (`guides/cc-isolated-usage.md:976-977`): the `-a` trigger is any single-dash letter cluster with an `a` (e.g. `-am`) or `--all` anywhere in the command text, not just `-a`/`--all`.
- **Claim 15b** (`guides/devcontainer-setup.md:267`): same as 14b.
- **Claim 16b** (`hooks/live-verify-gate.sh:54`): same as 14b. It also over-matches (`-ma`, `ls -la`, `--all` inside a message). The precise wording is "when the command text holds `-a`, `--all` or a single-dash cluster with `a`, such as `-am`".

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a fact-check report saved to /workspace/.worktrees/wt-2026-12-02-live-verify-hook-wording-fixes/docs/reviews/code-fact-check-report-live-verify-wording-pass1.md, structured per the code-fact-check skill, with every changed sentence verdicted.
- Answered: yes. Every changed sentence in the five files and the commit message has a verdict: 19 Verified, 4 Mostly accurate, none Incorrect or Stale.
- Out of scope: unchanged sentences around the edits. For example, `hooks/live-verify-gate.sh:63-64` "it judges that checkout's index" and the 2026-11-25 doc's stale "line 65"/"line 176" references inside its table were not verdicted. The over-match of the `-a` regex as behaviour (a code question, not a wording one).
- Escalate: none. The four Mostly accurate items are wording only. The `-a` one (16b/14b/15b) is the same imprecision the A8 row addressed, narrowed but not closed, so the author decides whether to name `-am` in the header and guides.
- Questions/Decisions: executed-probe outputs live in the session scratchpad, not `docs/reviews/execution-logs/`, because the brief limited edits to this report.
