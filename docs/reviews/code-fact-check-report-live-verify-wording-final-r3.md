Commit: 33521bc3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-02-live-verify-hook-wording-fixes`)
**Scope:** branch diff `git diff 97935398..33521bc3` (docs/live-verify-hook-wording-fixes), final confirming pass, replicate r3. The pass1/pass2 fact-check and security reports under `docs/reviews/` are records and are not verdicted; only the rubric's "Fixed" statements are.
**Checked:** 2026-12-02
**Total claims checked:** 31
**Summary:** 30 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim on this branch matches a logged pattern.

Each claim carries a `Legibility-target:` tag naming the reader the sentence is written for.

## Execution provenance (shared by the executed claims)

All runs from cwd shown, timestamps UTC, raw output captured in the scratch dir (this pass may write no file but this report, so logs are not under `docs/reviews/execution-logs/`).

- **P1, `-a` delimiter probe.** Scratch repo built as `make_repo` does (`devcontainer-config/egress/base.txt` committed, then a line appended and left unstaged; `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`). Each command fed as `jq -nc --arg c "$c" '{tool_input:{command:$c}}' | timeout 10 bash hooks/live-verify-gate.sh`. cwd `.../scratchpad/2026-12-02-live-verify-hook-wording-fixes/fcf3/repo.W31c`, 2026-12-02T10:12:31Z, loop exit 0. Log: `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-02-live-verify-hook-wording-fixes/fcf3/probe-20261202T101231Z.log`. Results (hook exit): `git commit -m x` 0; `git commit -a -m x` 2; `git commit --all -m x` 2; `git commit -am x` 2; `git commit -ma x` 2; `git commit -m x -a` 2; `-a git commit -m x` 2; tab-separated `-a` 2; `git commit -am"msg"` **0**; `git commit "-a" -m x` **0**; `git commit -m x -a;` **0**; `git commit -m x -a; echo` **0**; `git commit --all&& echo` **0**; `git commit -m x<newline>-a` 2; `git commit -m "x<newline>-a<newline>body"` 2; `ls -la && git commit -m x` 2; `git commit -m 'note -a here'` 2; `git -p commit -a -m x` 2; `git -cuser.name=x commit -a -m x` 2; `git -c user.name=x commit -a -m x` 0. File still unstaged afterwards.
- **P2, gates.** cwd worktree root, 2026-12-02T10:13:15Z. `git diff -U0 97935398 33521bc3 -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` printed nothing (rg exit 1); `timeout 300 bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats` exit 0, `1..66`, no `not ok`, `ok 66 the hook's code is the code the scan was written against`; `timeout 120 scripts/hermeticity-lint --root .` exit 0; `timeout 60 scripts/confine-tests.sh --probe` exit 3, `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` Log: `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-02-live-verify-hook-wording-fixes/fcf3/gates-20261202T101315Z.log`.
- **P3, digest mutation probe.** The test's digest pipeline (`grep -vE '^[[:space:]]*(#|$)' | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin`) over the HEAD hook and four mutated copies, cwd scratch dir, 2026-12-02T10:14:33Z, exit 0. Original `77c07e9e…`; added comment + whitespace-only line `77c07e9e…`; changed `enforcement=` value `77c07e9e…`; changed `host_tools=` value `77c07e9e…`; trailing comment on a code line `179ca671…`; code edit `commit_all=0`→`1` `fdddb78b…`. Log: `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/2026-12-02-live-verify-hook-wording-fixes/fcf3/digest-20261202T101433Z.log`.
- **P4, per-commit digest and diff shape** (inline, cwd worktree root, 2026-12-02T10:13Z, exit 0; output reproduced here because it is four lines): digest of `hooks/live-verify-gate.sh` at 97935398, bc2daee9, e0b1a01a, 33521bc3 = `77c07e9eabdc0e010ebea89b7886bddd9b08fe61` all four; non-`#` added/removed hook lines per commit range = 0, 0, 0. `git -cuser.name=x status` → `unknown option: -cuser.name=x`; `timeout 5 git -p log -1 --oneline` exit 0.

---

## Claim 1: Rubric A1 "Fixed: wording says "stands as its own word"; the header's miss list names `-am"msg"` and `-a;`; "the full list is" became "more are in". The pattern itself is out of scope (code), listed in the research doc's For the dev cycle"

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the A1 fix as committed in e0b1a01a and its survival at HEAD; does not establish that "stands as its own word" is the current wording (A4, same table, records its replacement).
**Legibility-target:** reviewer reading the rubric to decide merge.

At e0b1a01a the header read `# when \`-a\`, \`--all\` or a cluster such as \`-am\` stands as its own word anywhere` (`git show e0b1a01a:hooks/live-verify-gate.sh`, line 55). At HEAD the miss list names both spellings: `# or punctuation touches the \`-a\` option or its cluster (\`git commit -am"msg"\`,` / `# \`git commit "-a"\`, \`git commit -a;\`); more are in section 5 and the` (`hooks/live-verify-gate.sh:74-75`). The "For the dev cycle" bullet carries the pattern follow-up: `**A possible code follow-up, not done here (the brief allows comment lines only):** the hook's \`-a\` detection` (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`). The "own word" phrase is gone at HEAD, as row A4 (`:24`) says ("Fixed: the wording states the delimiter").

**Evidence:** `hooks/live-verify-gate.sh:73-77`, e0b1a01a `hooks/live-verify-gate.sh:53-57`, `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`, rubric `:24`

---

## Claim 2: Rubric A2 "carries `-a` or `--all`" omitted the `-am` cluster … "Fixed with A1"

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the bc2daee9 wording lacked the cluster and every location now names it; does not establish the source attribution beyond pass 1's claim headings 14b/15b/16b.
**Legibility-target:** reviewer reading the rubric.

bc2daee9: `# worktree it runs in (plus, when the command carries \`-a\` or \`--all\`, that` (`git show bc2daee9:hooks/live-verify-gate.sh`, line 54). HEAD: `# when \`-a\`, \`--all\` or a cluster such as \`-am\` appears anywhere in the command` (`hooks/live-verify-gate.sh:55`); both guides: `when \`-a\`, \`--all\` or a cluster such as \`-am\` has a blank` (`guides/devcontainer-setup.md:267`, `guides/cc-isolated-usage.md:976-977`). Pass 1's Mostly accurate claims are headed `## Claim 14b/15b/16b: "when the command carries \`-a\` or \`--all\`"` (pass-1 report, awk over `**Verdict:**`).

**Evidence:** `hooks/live-verify-gate.sh:54-56`, `guides/devcontainer-setup.md:266-268`, `guides/cc-isolated-usage.md:976-977`, `docs/reviews/code-fact-check-report-live-verify-wording-pass1.md`

---

## Claim 3: Rubric A3 "Research doc cited the digest at line 296; computed on 295, pinned on 296 … Fixed: "lines 295-296""

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two line numbers and the research doc's current text; does not establish line numbers after future edits to the bats file.
**Legibility-target:** reviewer reading the rubric.

`test/scripts/live-verify-trailer-scan.bats:295` is `now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E … | git hash-object --stdin)"` and `:296` is `[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || …`. The research doc reads `` `test/scripts/live-verify-trailer-scan.bats` lines 295-296: digest of the hook `` (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`, `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`

---

## Claim 4: Rubric A4 "Fixed: the wording states the delimiter ("a blank, or the start or end, on each side"); the miss list names `"-a"` and says "a quote or punctuation touches""

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:24`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the presence of the new wording in the header and both guides and that the named spellings are missed (P1); does not establish the source attribution beyond pass 2's 6b/7b/8b headings (the row cites "6b, 6c, 8b"; pass 2's third Mostly accurate atom is 7b, not 6c).
**Legibility-target:** reviewer reading the rubric.

Header: `# text with a blank, or the text's start or end, on each side), never from the` (`hooks/live-verify-gate.sh:56`); miss list `# match, such as \`git -c KEY=VALUE commit\`, and unstaged changes when a quote` / `# or punctuation touches the \`-a\` option or its cluster (\`git commit -am"msg"\`,` / `# \`git commit "-a"\`, \`git commit -a;\`); more are in …` (`:73-75`). P1: `git commit "-a" -m x` exit 0 with the gated file unstaged. Pass 2's Mostly accurate atoms are `## Claim 6b`, `## Claim 7b`, `## Claim 8b` (pass-2 report); there is no "6c" with that verdict (paraphrased — no quote available because the claim is about absence: the awk listing of non-Verified claims in the pass-2 report shows only 6b, 7b, 8b). The mis-cited atom is in the Source column, not the Fixed statement verdicted here.

**Evidence:** `hooks/live-verify-gate.sh:54-56,72-75`, `guides/devcontainer-setup.md:267-268`, `guides/cc-isolated-usage.md:976-977`, `docs/reviews/code-fact-check-report-live-verify-wording-pass2.md`, P1 log

---

## Claim 5: Rubric A5 "Research doc glossed Q-379 [1] as "write the trailer on every gated commit"; its text is "leave it, say so, watch"; and cited the repo rule for the pre-mortem … Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 33521bc3 change to the research doc's For-the-dev-cycle bullet and the Q-379 option text; does not establish the adequacy of the new pre-mortem citation (see Claim 23).
**Legibility-target:** reviewer reading the rubric.

Q-379's option: `| **[1] Leave it, say so, watch** |` (`docs/working/questions-archive.md`, Q-379 table). The 33521bc3 diff replaces the bullet; HEAD reads `the owner's standing answer Q-379 [1] (leave the hook's gaps as they are, say so, and watch with the after-the-fact scan) may already cover it` and `(research-plan-implement's security-boundary trigger)` (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`). The pass-2 wording quoted in pass-2 claim 5 was `(leave the hook's gaps, write the trailer on every gated commit, rely on the after-the-fact scan)` and `needs the pre-mortem the repo rules ask for`.

**Evidence:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`, `docs/working/questions-archive.md:10864-10890`, `git diff e0b1a01a 33521bc3 -- docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md`

---

## Claim 6: "The scan suite pins a digest of the hook's code lines, so an edit to the hook turns it red unless it touches only comment lines, blank lines or the two pattern values (`enforcement=` and `host_tools=`), which the digest ignores."

**Location:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers comment-line, whitespace-only-line and both pattern-value edits (digest unchanged) and code edits including a trailing comment on a code line (digest changes); does not establish behaviour when a pattern assignment line gains a trailing comment or a second quote (the `sed` then no longer blanks it, so the digest moves — consistent with "comment lines" but not stated).
**Legibility-target:** maintainer editing the hook.

```bash
# test/scripts/live-verify-trailer-scan.bats:295-296
now="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_ROOT/hooks/live-verify-gate.sh" | sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/" | git hash-object --stdin)"
[ "$now" = 77c07e9eabdc0e010ebea89b7886bddd9b08fe61 ] || { echo "the hook's code changed: its digest is now $now"; return 1; }
```
(excerpt ends :296; enclosing `@test` continues to :297 — read). P3: comment/blank and both pattern-value mutations keep `77c07e9e…`; trailing-comment and code edits change it.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:288-297`, P3 log

---

## Claim 7: "`hooks/live-verify-gate.sh`: header section "WHICH COMMITS IT SEES" (lines 53 to 75 at 97935398) and the comment above the commit pattern (lines 87 to 90). The code reads `git diff --cached --name-only`, and adds `git diff --name-only` … when the command matches `(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)` (lines 99 to 104)."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:8`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three line ranges at 97935398 and the two diff commands; does not establish the full regex (the delimiters are given at line 18, Claim 13).
**Legibility-target:** next agent picking up the research doc.

At 97935398: line 53 `# WHICH COMMITS IT SEES. It lists…`, line 75 `# (docs/working/watching.md) runs it.`; lines 87-90 the `# Only \`git commit\` …` comment; lines 99-104 `files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0` … `if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then` … `files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"` … `fi` (`git show 97935398:hooks/live-verify-gate.sh`).

**Evidence:** 97935398 `hooks/live-verify-gate.sh:53-104`

---

## Claim 8: "`guides/devcontainer-setup.md` (around line 266) and `guides/cc-isolated-usage.md` (around line 976): one sentence each saying the hook "reads only the index of the worktree it runs in"."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two locations; does not establish other guide sentences about the hook.
**Legibility-target:** next agent.

`grep -n 'reads only the index' guides/*.md` → `guides/devcontainer-setup.md:266:… It reads only the index` and `guides/cc-isolated-usage.md:976:changes a gated file: it reads only the index of the worktree it runs in (plus, when \`-a\`,`.

**Evidence:** `guides/devcontainer-setup.md:266`, `guides/cc-isolated-usage.md:976`

---

## Claim 9: "the KNOWN GAP cases run the hook from a directory that is no repository (lines 580, 596) and from a second clean repository (lines 588, 604, 649). No case runs it from a linked worktree; … section 3 and its plan step 1 (line 244) record the linked-worktree case as probed by hand."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:10`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five line numbers, the absence of any worktree case, and the 2026-11-25 doc's section 3 and line 244; the imprecision is the word "clean" for line 649.
**Legibility-target:** next agent.

Lines 580/596 are `KNOWN GAP: … hook run from a directory that is no repository`, 588/604 `… hook run from a second clean repository`, and 649 `KNOWN GAP: the hook judges the index of the repository it runs in, so a commit of no gated file elsewhere is blocked` (`test/hooks/live-verify-gate.bats`). Case 649 does run from the second repository (`hook_from "$OTHER" "$c"`, `:662`), but first stages a gated file there: `echo widened >> "$OTHER/devcontainer-config/egress/base.txt"` / `git -C "$OTHER" add devcontainer-config/egress/base.txt` (`:656-657`), so that repository is not clean when the hook runs. `grep -c worktree test/hooks/live-verify-gate.bats` → `0`. The 2026-11-25 doc's line 244: `1. Reproduce by hand in a scratch directory: the four forms, the wrong-index case, a linked worktree (same result as a second repository).` Precise version: "from a second repository (lines 588 and 604 clean; line 649 with a gated file staged there)".

**Evidence:** `test/hooks/live-verify-gate.bats:580-672`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:66-75,244`

---

## Claim 10: "`test/scripts/live-verify-trailer-scan.bats` lines 295-296: digest of the hook with comment and blank lines dropped and the `enforcement=` / `host_tools=` values blanked."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:11`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers and the pipeline's three steps; does not cover the digest's edge cases (Claim 6 scope).
**Legibility-target:** next agent.

Quoted under Claim 6 (`test/scripts/live-verify-trailer-scan.bats:295-296`).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:295-296`

---

## Claim 11: "No choice here has 3 or more viable options; each fix is worded as the earlier research doc's "For the dev cycle" section words it"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that each fix addresses the rubric row it names; "worded as" is read loosely, since the A7/A8 wordings were later refined by passes 1 and 2 as lines 17-18 themselves say; does not cover the design judgment "no 3 options".
**Legibility-target:** next agent.

The 2026-12-01 rubric rows A7-A11 say each is "listed as follow-up item in the research doc's "For the dev cycle"" (`docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md:29-33`), and each of the five branch edits maps to one row (Claims 12-17). The "3 or more options" part is a design judgment, not checked.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md:29-33`

---

## Claim 12: A7 "now "more are in section 5 and the bypass-family table ("Bypass families a plan must cover") of" that doc … review pass 1 found an `-a` spelling the table does not list"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the HEAD header text, the table's bold lead-in, and the table's lack of an attached-`-a` row; does not establish that section 5 plus the table is otherwise exhaustive (the sentence does not claim it).
**Legibility-target:** next agent.

Header: `# \`git commit "-a"\`, \`git commit -a;\`); more are in section 5 and the` / `# bypass-family table ("Bypass families a plan must cover") of` (`hooks/live-verify-gate.sh:75-76`). The 2026-11-25 doc: `**Bypass families a plan must cover.** "Probed" means I ran it` (`:180`); its row D lists `an edit followed by \`commit -a\`` (`:187`), a staging-in-the-command cause, and section 5's only `-a` row is `git commit -am x\` (unstaged) | | exit 2 | seen, as intended` (`:99`). No row lists `-am"msg"` or `-a;` (paraphrased — no quote available because the claim is absence of a row; read the whole table `:182-198`).

**Evidence:** `hooks/live-verify-gate.sh:73-77`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86-100,180-198`

---

## Claim 13: A8 "The code keys on the command text with `(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)`, so the option needs a blank (or the start or end of the text) on each side. … Review pass 1's security critic ran the hook and found `git commit -am"msg"`, `git commit -a;` and `--all&&` let through … with the quoted `"-a"` pass 2 probed. … "Unstaged changes to tracked files" is what `git diff --name-only` lists."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:18`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex as quoted, the delimiter reading (P1), the attributions to pass 1 security and pass 2, and the `git diff --name-only` meaning; does not establish behaviour at a newline inside the command, where grep's per-line `^`/`$` also delimit (P1: `git commit -m x<newline>-a` exit 2) — an over-match, the safe direction.
**Legibility-target:** next agent / maintainer weighing the code follow-up.

```bash
# hooks/live-verify-gate.sh:106-111
files="$(git diff --cached --name-only --no-renames 2>/dev/null)" || exit 0
commit_all=0
if printf '%s' "$cmd" | grep -Eq -- '(^|[[:space:]])(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)'; then
  commit_all=1
  files="$files"$'\n'"$(git diff --name-only --no-renames 2>/dev/null)"
fi
```
P1: blank-delimited forms exit 2; `-am"msg"`, `"-a"`, `-a;`, `--all&&` exit 0. Pass 1 security's table row: `| 1 | \`-a\`/\`--all\` parenthetical overclaims; \`-am"msg"\`, \`-a;\`, \`--all&&\` unseen | Medium |` with `**Confidence:** High (mechanism executed)` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:40,115`). Pass 2 fact-check: `` `git commit "-a" -m x` exits 0 with the gated change unstaged `` (`docs/reviews/code-fact-check-report-live-verify-wording-pass2.md:156`). `git diff --name-only` without `--cached` compares worktree to index and does not list untracked files (paraphrased — no quote available because this is git's documented behaviour, not repo code; P1's unstaged tracked file is the one picked up).

**Evidence:** `hooks/live-verify-gate.sh:103-111`, P1 log, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:36-60,115`, `docs/reviews/code-fact-check-report-live-verify-wording-pass2.md:156`

---

## Claim 14: A9 "The other-worktree case is probed (2026-11-25 doc, section 3 and plan step 1), not tested: checked by grepping the suite."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the grep result and the two cited places; does not establish what Claude Code passed as the hook's cwd in section 3's probe (that doc itself marks it inferred).
**Legibility-target:** next agent.

`grep -c worktree test/hooks/live-verify-gate.bats` → `0`. Section 3: `1. In my worktree I appended a line to \`devcontainer-config/egress/base.txt\` and staged it.` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:70`); plan step 1 quoted under Claim 9 (`:244`).

**Evidence:** `test/hooks/live-verify-gate.bats`, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:66-75,244`

---

## Claim 15: A10 "replaced by `-p` alone … Probed: `git -cuser.name=x status` prints `unknown option: -cuser.name=x`; `git -p log` runs."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment change and both git probes (P4); does not establish git versions other than the sandbox's.
**Legibility-target:** next agent.

P4: `unknown option: -cuser.name=x` then the usage line; `git -p log -1 --oneline` exit 0. HEAD comment: `# or single-dash options written as one word, such as \`-p\`, between \`git\` and` (`hooks/live-verify-gate.sh:95`).

**Evidence:** `hooks/live-verify-gate.sh:94-97`, P4

---

## Claim 16: A11 "reworded to name comment lines, blank lines and the two pattern values as what the digest ignores (matches the test's `grep -vE '^[[:space:]]*(#|$)'` and its `sed` over the two pattern lines)."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:21`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 6.
**Legibility-target:** next agent.

See Claim 6 (quote of `test/scripts/live-verify-trailer-scan.bats:295`, P3).

**Evidence:** `docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md:27`, `test/scripts/live-verify-trailer-scan.bats:295`, P3 log

---

## Claim 17: Gotchas "Failure-pattern grep: no matches found (`grep -inE 'live-verify|trailer|comment-only|wording' docs/failure-patterns.md`)"; "the branch has no fix(...) commits"; "The hook is not one of the files it gates (its patterns cover only `devcontainer-config/` paths), so a comment-only change needs no trailer."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:25-27`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep (exit 1, no output), the subject lines of the three commits, and the two patterns' prefixes; does not establish anything about other gating hooks.
**Legibility-target:** next agent.

`grep -inE … docs/failure-patterns.md` exit 1, no output (inline run, worktree root, 2026-12-02T10:13Z). `git log --format=%s 97935398..33521bc3 | grep -c '^fix'` → `0`. Patterns: `enforcement='^devcontainer-config/(…)'` (`hooks/live-verify-gate.sh:116`), `host_tools='^devcontainer-config/(…)'` (`:124`).

**Evidence:** `hooks/live-verify-gate.sh:116,124`, `docs/failure-patterns.md`

---

## Claim 18: Verification "Comment-only check: … prints nothing"; "`bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats`: exit 0, no `not ok` (the scan suite's digest case … passes)"; "`scripts/hermeticity-lint --root .`: exit 0"; "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:31-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four commands re-run at HEAD on 2026-12-02 (P2); does not establish that `scripts/run-tests.sh` (named at :34 as the fallback) was run in this pass.
**Legibility-target:** reviewer / next agent.

P2 reproduces each result exactly: rg exit 1 with no output, bats `1..66` exit 0 with `ok 66 the hook's code is the code the scan was written against`, lint exit 0, confine-tests exit 3 with the quoted line.

**Evidence:** P2 log

---

## Claim 19: Review record, iteration 1 "one fact-check run (23 claims: 19 Verified, 4 Mostly accurate) and the security critic … Security found one Medium … Fixed by qualifying the wording in all four places and naming the case in the header's miss list; the fact-check's two Mostly accurate items (the `-am` cluster, the digest line number) fixed with it."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts, severity and the files changed in e0b1a01a; "two Mostly accurate items" counts root causes (14b/15b/16b share one) not atoms.
**Legibility-target:** reviewer.

Pass 1 report: `**Total claims checked:** 23 (20 claims, three of them split into a/b atoms)` / `**Summary:** 19 verified, 4 mostly accurate, …` (`docs/reviews/code-fact-check-report-live-verify-wording-pass1.md:8-9`); its non-Verified claims are 5 (digest line) and 14b/15b/16b (cluster). Security pass 1: `**Severity:** Medium` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:36`). `git diff --name-only bc2daee9..e0b1a01a` lists the hook, both guides and the research doc plus review records (P4-era inline run).

**Evidence:** `docs/reviews/code-fact-check-report-live-verify-wording-pass1.md:8-9`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md:36,115`

---

## Claim 20: Review record, iteration 2 "fact-check k=1 (14 claim atoms: 11 Verified, 3 Mostly accurate) and the security critic (one Low). One root for all four … a quoted `"-a"` (probed: not seen) … Fixed by stating the delimiter itself and naming `"-a"` in the header's miss list; the dev-cycle note's gloss of Q-379 [1] and its pre-mortem citation corrected."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers counts, severity and the 33521bc3 edits; does not re-verdict the pass-2 report's contents.
**Legibility-target:** reviewer.

Pass 2: `**Total claims checked:** 14 (11 claims, three of them split into a/b atoms)` / `**Summary:** 11 verified, 3 mostly accurate, …` (`docs/reviews/code-fact-check-report-live-verify-wording-pass2.md:8-9`); security pass 2 `**Severity:** Low` (`docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md:42`). Edits: Claims 4 and 5.

**Evidence:** `docs/reviews/code-fact-check-report-live-verify-wording-pass2.md:8-9`, `docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md:42,109`

---

## Claim 21: "All five follow-up wordings from rubric rows A7 to A11 are applied; no open wording item remains on the hook's header from that review."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows A1-A11 and C1-C7 of the 2026-12-01 rubric; does not cover C3 (block message, a code change, recorded "Not acted on") which is not a header-wording item.
**Legibility-target:** dev-cycle orchestrator.

2026-12-01 rubric: A1-A6 and C1, C2, C4-C7 are `Fixed`; A7-A11 `Acknowledged`; `| C3 | The block message does not point at the header | … | Not acted on: a message change is a code change` (`docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md:23-45`). Each of A7-A11 has its edit on this branch (Claims 12-16).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md:21-45`

---

## Claim 22: "the hook's `-a` detection (`hooks/live-verify-gate.sh`, the `commit_all=1` branch) needs the option to be followed by a blank or the end of the command, so `git commit -am"msg"` and `git commit -a;` commit unstaged gated changes with no refusal (probed by review pass 1's security critic …). The header now names it as unchecked."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trailing-delimiter requirement and the two spellings (P1); does not state the leading-delimiter requirement, which is why `"-a"` is also missed (the header covers it, Claim 27).
**Legibility-target:** dev-cycle orchestrator.

Regex quoted under Claim 13 (`hooks/live-verify-gate.sh:108`). P1: both spellings exit 0, file unstaged afterwards. Header: `hooks/live-verify-gate.sh:73-75` (quoted under Claim 4).

**Evidence:** `hooks/live-verify-gate.sh:106-111`, P1 log

---

## Claim 23: "Widening the pattern changes a gate's code, so a plan for it needs a pre-mortem (research-plan-implement's security-boundary trigger); the owner's standing answer Q-379 [1] (leave the hook's gaps as they are, say so, and watch with the after-the-fact scan) may already cover it."

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the RPI text and the Q-379 option/recording; medium because applying "security/auth boundary" to this hook is an interpretation (the hook parses agent command text; the enforcement-file rule at RPI :235 does not name the hook itself).
**Legibility-target:** dev-cycle orchestrator.

RPI: `**When to escalate to \`/pre-mortem\`:** If the plan is high-stakes — *irreversible operation, >500 LOC, security/auth boundary, or public API contract* — invoke \`/pre-mortem\`` (`workflows/research-plan-implement.md:233`); also `(b) the plan touches a trust boundary (auth, input handling, …)` (`:230`). Q-379: `| **[1] Leave it, say so, watch** | The hook's header and the two guides … say which commits it sees, and a watch reopens this if a gated commit lands with no trailer. The watch needs a small tested script first` and `Recorded 2026-11-25 … leave the hook as it is, say which commits it sees, and watch.` (`docs/working/questions-archive.md`, Q-379). The gloss matches; "may already cover it" is hedged.

**Evidence:** `workflows/research-plan-implement.md:230-235`, `docs/working/questions-archive.md:10864-10890`

---

## Claim 24: "(plus, when `-a`, `--all` or a cluster such as `-am` has a blank (or the start or end of the command) on each side, that worktree's unstaged changes to tracked files)"

**Location:** `guides/cc-isolated-usage.md:976-977`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the delimiter rule for blank-, start- and end-delimited forms and the attached/quoted misses (P1); does not establish newline-delimited forms (also counted, safe direction) and does not say the option may sit anywhere in the command text (e.g. `ls -la && git commit` also triggers, safe direction).
**Legibility-target:** operator reading the guide.

Regex quoted under Claim 13; P1 as listed. "That worktree's unstaged changes to tracked files" matches `git diff --name-only` run in the hook's cwd (`hooks/live-verify-gate.sh:110`), and `comment_only_diff` also reads that unstaged diff when `commit_all=1`: `diff_text="$diff_text"$'\n'"$(git diff -U0 --no-color --no-textconv --no-ext-diff -- "${touched_files[@]}" 2>/dev/null)"` (`:146`).

**Evidence:** `hooks/live-verify-gate.sh:106-111,137-190`, P1 log

---

## Claim 25: "(plus, when `-a`, `--all` or a cluster such as `-am` has a blank (or the start or end of the command) on each side, that worktree's unstaged changes to tracked files)"

**Location:** `guides/devcontainer-setup.md:266-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 24 (identical wording).
**Legibility-target:** operator reading the guide.

Identical text and evidence to Claim 24.

**Evidence:** `hooks/live-verify-gate.sh:106-111,137-190`, P1 log

---

## Claim 26: "It lists the commit's files from the index of the worktree it runs in (plus that worktree's unstaged changes to tracked files when `-a`, `--all` or a cluster such as `-am` appears anywhere in the command text with a blank, or the text's start or end, on each side), never from the directory the command names."

**Location:** `hooks/live-verify-gate.sh:53-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "anywhere in the command text" (`ls -la && git commit`, `-m 'note -a here'`, leading `-a` all exit 2), blank/tab/start/end delimiters, the `-ma` cluster, and the attached/quoted misses (P1); does not establish newline-delimited forms, which also trigger because grep's `^`/`$` match at each line (P1 exit 2, over-match, safe direction).
**Legibility-target:** maintainer reading the hook header.

Code quoted under Claim 13 (`hooks/live-verify-gate.sh:106-111`, read through `comment_only_diff` `:137-190` and its callers `:195-196`). P1 results as listed in Execution provenance.

**Evidence:** `hooks/live-verify-gate.sh:103-111,137-196`, P1 log

---

## Claim 27: "(test/hooks/live-verify-gate.bats, the KNOWN GAP cases, pin the no-repository and other-repository cases; the other-worktree case is probed, not tested)"

**Location:** `hooks/live-verify-gate.sh:66-68`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five KNOWN GAP cases and the absence of a worktree case; does not establish the probe's details (Claim 14).
**Legibility-target:** maintainer.

KNOWN GAP names at `test/hooks/live-verify-gate.bats:580,588,596,604,649` (quoted under Claim 9); `grep -c worktree` → `0`; P2's bats run passes all of them.

**Evidence:** `test/hooks/live-verify-gate.bats:580-672`, P2 log

---

## Claim 28: "and unstaged changes when a quote or punctuation touches the `-a` option or its cluster (`git commit -am"msg"`, `git commit "-a"`, `git commit -a;`); more are in section 5 and the bypass-family table ("Bypass families a plan must cover") of docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md"

**Location:** `hooks/live-verify-gate.sh:73-77`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named spellings (P1, exit 0, file unstaged) and the two cited places; does not name `--all&&` (also missed, P1), which the positive statement at `:55-56` implies by its delimiter rule; "(probed, not tested)" holds since the suite's `-a` cases all use `-am "x"` with a blank (`test/hooks/live-verify-gate.bats:137,264,268,429,474,480`).
**Legibility-target:** maintainer.

P1: `git commit -am"msg"` 0, `git commit "-a" -m x` 0, `git commit -m x -a;` 0. Section 5 heading `## 5. Other forms the hook does not see (probed, not tested here)` (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86`); table lead-in quoted under Claim 12 (`:180`).

**Evidence:** `hooks/live-verify-gate.sh:106-111`, P1 log, `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:86,180`

---

## Claim 29: "Only `git commit` (possibly … with -C DIR or single-dash options written as one word, such as `-p`, between `git` and `commit`; `-c KEY=VALUE` as two words is not matched …)"

**Location:** `hooks/live-verify-gate.sh:94-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `-p` and `-c KEY=VALUE` against the regex (P1) and git's own acceptance of `-p` (P4); does not establish long options (`--no-pager`, not matched, per the 2026-11-25 doc's section 5).
**Legibility-target:** maintainer.

```bash
# hooks/live-verify-gate.sh:98
printf '%s' "$cmd" | grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-[A-Za-z][^[:space:]]*|[[:space:]]+-C[[:space:]]+[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)' || exit 0
```
P1: `git -p commit -a -m x` exit 2 (recognised); `git -c user.name=x commit -a -m x` exit 0 (not recognised).

**Evidence:** `hooks/live-verify-gate.sh:94-98`, P1 log, P4

---

## Claim 30: Commit bc2daee9 "Comment and prose lines only; the hook's code digest is unchanged." / "Notes: … the -a note says -a or --all."

**Location:** commit `bc2daee9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers digest and non-`#` hook lines for 97935398..bc2daee9 and the bc2daee9 `-a` wording; does not cover the later refinement of that wording.
**Legibility-target:** git-log reader.

P4: digest `77c07e9e…` at 97935398 and bc2daee9; zero non-`#` hook lines changed; other files are Markdown. bc2daee9 wording: `# worktree it runs in (plus, when the command carries \`-a\` or \`--all\`, that`.

**Evidence:** P4, `git show bc2daee9`

---

## Claim 31: Commits e0b1a01a and 33521bc3: "the pattern needs the option as its own word, so -am"msg" and -a; are not seen. Wording qualified in the header and both guides; header miss list names the case." / "Header and guides now state the delimiter; the miss list names "-a". Research doc's Q-379 gloss and pre-mortem cite corrected." / both "Size: 0 code lines (comments and docs only)" and 33521bc3 "hook digest unchanged".

**Location:** commits `e0b1a01a`, `33521bc3`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers digest, non-`#` hook-line count and touched files per commit (P4), the miss-list text and the research-doc diff; "own word" in e0b1a01a's body is read as blank-delimited, the meaning P1 confirms; does not establish anything about review-record files beyond their being Markdown.
**Legibility-target:** git-log reader.

P4: digest unchanged at e0b1a01a and 33521bc3; 0 non-`#` hook lines in each range; touched non-hook files are `.md` only. Miss list and research-doc diff: Claims 4, 5, 28.

**Evidence:** P4, P1 log, `git diff e0b1a01a 33521bc3`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:10`): line 649's second repository has a gated file staged, so "second clean repository" fits only lines 588 and 604.

### Unverifiable
None.

Nits recorded in Scope fields only (not verdict-bearing): rubric A4's Source cites pass-2 atom "6c" where the third Mostly accurate atom is 7b (Claim 4); the hook header and guides do not mention that a newline also delimits `-a` (over-match, safe direction; Claims 24-26).

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "a fact-check report saved to the output path below, structured per the code-fact-check skill, with every changed sentence on the branch verdicted."
- **Answered:** every changed sentence in the hook header and pattern comment, both guides, the 2026-12-01 Gotchas line, the 2026-12-02 research doc, the rubric's Fixed statements and the three commit messages is verdicted (31 claims; 30 Verified, 1 Mostly accurate). All nine "particularly need checking" items are covered: 1 → Claim 26; 2 → Claims 12, 28; 3 → Claim 27; 4 → Claim 29; 5 → Claims 24-25; 6 → Claim 6; 7 → Claims 7-23; 8 → Claims 1-5; 9 → Claims 30-31. The hook was run (P1) and the gates re-run (P2).
- **Out of scope:** the pass-1/pass-2 report and security-review bodies (records); the regex's under-matching itself (a code change, already routed in the research doc's For the dev cycle); `scripts/run-tests.sh` was not run.
- **Escalate:** nothing. No Incorrect or Stale claim; the one Mostly accurate item is a word in a working doc.
- **Decisions:** newline-delimited `-a` treated as residue in Scope rather than a Mostly accurate verdict, because the wording under-states triggers in the gating (safe) direction and "blank" reads naturally as whitespace. Execution logs kept in the scratch dir because this pass may edit no file but the report.
