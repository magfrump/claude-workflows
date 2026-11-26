# Research: a tested script that lists gated commits on main with no trailer

- **Goal**: Add `scripts/live-verify-trailer-scan.sh`, a small read-only script that lists every commit on main after a cursor that changes a file `hooks/live-verify-gate.sh` gates and carries no trailer of that file's kind, so the dev cycle can watch for what the hook does not see.
- **Problem framing**: The hook does not check commits made by build loops or the dev cycle (they commit from another directory), the owner chose to leave it and watch (Q-379 [1], the archived entry on that gap), and the watch has no check until a tested script exists. Considered and discarded: "the check belongs at the merge gate, where it could refuse" (that was the earlier question's option [2], which the owner did not pick).
- **Project state**: the script, its bats suite and one guide paragraph · step (b) of roadmap Next item 2, "The live-verify hook: say which commits it sees, and watch the gap" · not blocked (cite: docs/working/briefs/2026-11-26-live-verify-trailer-scan.md)
- **Task status**: complete (script, suite, guide paragraph and this record; three review passes, the cap; one follow-up for the dev cycle)

Words used here. The **hook** is `hooks/live-verify-gate.sh`, which Claude Code runs before every Bash command. It refuses a `git commit` that changes a **gated file** unless the message carries a trailer: `Live-verified:` for the sandbox's enforcement files under `devcontainer-config/`, `Host-tool-tested:` for the host-only tools there. The **earlier research** is `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md`, which found the gap and listed what this script must do. The **range** is `d5fa26c1..07f29623`: from the commit that listed `cc-verify.sh` as a host tool (2026-10-20) to main's tip when this was measured, 2,073 commits, 700 of them merges. Constraint IDs (H1, S3 and so on) are lines of `docs/constraints.md`.

## 1. What I found that the brief did not expect

**Git's own trailer reader misses most of this repo's trailers.** A draft of the earlier research proposed "git's own trailer parsing" (commit 6e1f05f0; its final text asks only that the trailer be read from the commit's message), and the brief asks that the trailer be "read from the commit's own message as a trailer, not from any line that merely starts with the word". Git reads trailers only from the last paragraph of a message. Loops here write `Live-verified:` beside `Confidence:` and `Notes:`, then a blank line, then the `Co-Authored-By:` block, so the last paragraph is the `Co-Authored-By:` block and the trailer sits above it.

Measured over the range [observed: a scratch script that classified each message; it is not part of this change]: 28 commits with one parent change a gated file, and each asks for one trailer. All 28 messages have a line that starts with the trailer's name. Where that line sits:

| Where the trailer line sits | Commits |
|---|---|
| In the last paragraph, where git's reader finds it | 2 |
| Above it, in a paragraph whose every line has the shape `Token: value` | 12 |
| Above it, in a paragraph that starts with such lines and later holds a wrapped line with no indent | 9 |
| Above it, after a wrapped line with no indent | 5 |

A scan that used git's reader would list 26 of the 28 as missing their trailer. Section 4 (choice D1) has the decision: the script counts a line of the message below the subject that starts with the trailer's name. That is looser than the brief's sentence, and it is the only reading under which the watch says anything.

## 2. What exists

- `hooks/live-verify-gate.sh` [observed]. Two single-quoted assignments hold the patterns: `enforcement='^devcontainer-config/(…)'` and `host_tools='^devcontainer-config/(…)'`. The hook applies them with `grep -E` to the names `git diff --cached --name-only --no-renames` prints, asks each set for its own trailer, lets a set through when its diff changes only comment and blank lines (`comment_only_diff`), and takes the trailer's name for the trailer wherever it follows a line start, a blank or a quote in the command text or in a `-F` message file (`has_trailer`).
- `test/hooks/live-verify-gate.bats` [observed]. Three cases pin the patterns to `enforcement_files()` and `host_tool_files()` in `devcontainer-config/cc-isolated.sh`: "every manifest-hashed file is in the enforcement set", "every host_tool_files entry is gated by the host-tool trailer, none by Live-verified", and "the hook's host_tools regex names exactly host_tool_files, no more". The last one greps the hook for the line starting `host_tools='`, so the assignment's form is already something a test depends on.
- `scripts/lib/dev-cycle-read.sh` [observed]. `git_harden` exports the settings that keep a script's git reads its own: no user or system config, no replace refs, no hooks or fsmonitor, UTF-8 log output, no transport. `nul_list NAME CMD…` fills an array from a command's NUL-separated output and fails unless the command exited 0. `resolve_main` finds the default branch (`origin/HEAD`'s branch, `main` or `master`) and sets `MAIN`, `MAIN_SHA` and `MAIN_BY_NAME`. `answers_index` in the same file already reads `git log -z --name-only` with a `%x01` header per commit.
- `scripts/board.sh` [observed] sources that lib from its own directory and calls its `git_harden` after dropping inherited `GIT_DIR` and the like with `unset $(git rev-parse --local-env-vars)`. `scripts/d6.sh` uses `git_harden` too, from the image's copy of the lib at a fixed path.
- `test/lib/build-loop-fixtures.bash` [observed]. `bl_setup` builds a throwaway repository with a `main` branch under `$BATS_TEST_TMPDIR`, with no global or system git config and a fixed identity; `commit_all` stages and commits.
- `guides/devcontainer-setup.md` [observed] describes the hook under "Changing the boundary — the verification loop", in the bullet "Repo half — the trailer".
- The whole `scripts/` directory is in the image (`/opt/claude-workflows/scripts`, which `~/.claude/scripts` links to) [observed], so the script reaches the root-owned copy at the next release with no installer change.

## 3. Invariants

- No hook, enforcement file, gate code or lib changes: the diff outside `docs/` is the three paths on the brief's `Paths:` line.
- The patterns have one source, the hook on main (S3). The script holds no copy of them.
- The script writes nothing and starts no network tool. `git_harden` sets `GIT_ALLOW_PROTOCOL=none`.
- It is a detector, not a gate: nothing blocks on it, so it is not added to `GATE_CODE` in the lib (H1's success line asks that for gates and reviewers; the lib is also off this brief's paths). H2 still shapes it: every way it can fail to scan is a refusal with a message and a bats case.
- H3: every behaviour has a hermetic bats case; H4: no model call anywhere.

## 4. Design choices

Two choices had three or more workable options and went through divergent design. Both ended with one option clearly ahead (Path A), so neither is a question for the owner. Prior pruning grep: `grep -B1 -A20 "Pruned candidates" docs/decisions/*.md | rg -i "trailer|merge commit|combined|live-verif"` matched text in decisions 035, 036 and 037 that mentions the hook; none of it prunes a way of reading trailers or merges, so nothing is carried forward.

Constraints that bear on both: the brief's goal, a check the watch can use (hard; success: over the range the script prints no line, as the earlier hand count found none); the brief's cases (hard; success: each has a bats case); "writes nothing" (hard; success: the bats case that compares the repository before and after); H2, fail loudly (hard; success: each refusal has a bats case with its message); S3, one source per grammar (soft); S8, small (soft; under 400 changed lines); S10, the owner's attention (soft: a watch that fires on compliant commits spends it).

### D1. What counts as the commit's trailer

Candidates: (1) git's trailer block through `%(trailers)` in the log pass, the brief's wording; (2) `%(trailers:key=…)`, the same block matched without regard to case; (3) `git interpret-trailers --parse` per commit; (4) a line of the message below the subject that starts with the name and a colon; (5) any line of the message that starts with it, the subject included; (6) the name anywhere in the message, as the hook reads its command; (7) a paragraph anywhere below the subject whose every line is trailer-shaped; (8) a line that opens its paragraph or follows only trailer-shaped lines; (9) git's block, with the looser matches printed as a second class of line; (10) git's block, after changing the commit format so loops write the trailer in the last paragraph; (11) no trailer reading: list every gated commit and let the reader look; (12) if effort were free, git's reader taught this repo's layout.

| Option | Lines over the range for the 28 trailered commits | Verdict |
|---|---|---|
| (1) (2) (3) git's block | 26 | pruned: fails the goal; the watch would fire on nearly every gated commit |
| (7) trailer-shaped paragraph | 14 | pruned: same, half as often |
| (8) opens its paragraph | 5 | pruned: same; a wrapped `Notes:` line above the trailer is enough |
| (4) line below the subject | 0 | kept |
| (5) any line, subject included | 0 | pruned: counts a subject that starts with the name, which the brief's case forbids |
| (6) name anywhere | 0 | pruned: counts `docs: explain the Live-verified: rule`, the brief's case |
| (9) two classes of line | 0 and 26 | pruned: 26 lines nobody acts on (S10) |
| (10) change the commit format | not measured | out of scope: the format is in the owner's global instructions, off this brief's paths |
| (11) list everything | 28 | pruned: no check at all |
| (12) | none | git's `trailer.*` settings cannot express "any paragraph" |

Decision (Path A): **(4)**. A trailer is a line below the subject paragraph that starts with `Live-verified:` or `Host-tool-tested:`, in that case, at column 0. The script reads the body with `%b` in the same log pass, so no `trailer.*` setting bears on it. What the choice gives up: a body line that starts with the name inside a sentence counts as the trailer, and no mechanical rule separates that from `Live-verified: no — <reason>`, whose value is free text. What it keeps from the brief's sentence: the message is the commit's own, the subject does not count, and a mention mid-line, an indented line, another case or a missing colon does not count.

Stress tests. Boring alternative: (4) is the boring one. Invert the thesis: argue for (1). It would be right if the repo's messages were git-shaped; 26 of 28 are not, and making them so is (10), a change to how every loop commits. Revealed preference: the hook itself is looser than (4), and the earlier hand count read "at the start of a line".

### D2. Whether and how to read merge commits

Candidates: (1) skip merges and say so; (2) each merge's diff against its first parent; (3) its diff against each parent; (4) the combined diff (`--diff-merges=combined`), which names only files the result holds unlike every parent; (5) the dense combined diff; (6) `--remerge-diff`, the result against an automatic re-merge; (7) walk only main's first-parent chain and ask each landing merge for the trailers; (8) list every merge that touches a gated file, with no trailer check; (9) if effort were free, attribute each merged line to the commit that wrote it; (10) plain `git log`, which shows merges no files, without saying so.

| Option | Lines over the range's 700 merges | Verdict |
|---|---|---|
| (1) (10) skip | 0 | pruned: a change made in the merge itself (a conflict resolved by hand, an edit added before the merge commit) is never seen |
| (2) first parent | 12 | pruned: lists every landing of a trailered branch, since merge messages carry no trailer |
| (3) each parent | 24 | pruned: the same, twice |
| (7) first-parent chain | not counted | pruned: like (2) it asks landing merges for trailers they do not carry, and it stops reading a branch's own commits |
| (4) combined | 0 | kept |
| (5) dense combined | same names as (4) | no gain for a list of names |
| (6) remerge-diff | not counted | pruned: it must write; with `.git/objects` read-only it stops with "unable to create temporary object directory" [observed] |
| (8) | every such merge | pruned: no check |
| (9) | none | not buildable in a small script |

Decision (Path A): **(4)**. The script reads merges. It walks every commit the tip has and the cursor lacks, so a merged branch's commits are each judged on their own message, and a merge commit is judged only on the gated files its result holds unlike every parent. In the range two merges have such files (e0c5b5e4 and 536678c0), and both carry the trailer [observed]. What the choice gives up: a clean merge of two sides' changes to one gated file is "unlike every parent" too, so it is listed unless the merge message carries the trailer; and a merge that takes one parent's version whole is not listed, which leaves that version to the commits that wrote it.

### Smaller choices, one line each

- Comment-only changes are not narrowed: the brief says the script lists some, and the hook's `comment_only_diff` could be reused only by running the hook's code or keeping a second copy (S3). None occurred without a trailer in the range.
- Hardened git: the lib is sourced from the script's own directory and its `git_harden` is called after `unset $(git rev-parse --local-env-vars)`, both as `board.sh` does. On top of it the log call passes `-z`, `--no-renames`, `--no-relative`, `--no-ext-diff`, `--no-textconv` and `-c log.showRoot=true`.
- The patterns are read from the hook's text (`git cat-file blob`, which `git show` would also print). The hook is never sourced or run: repo text is data. The reader follows that text only as far as it can check. Outside comment lines each of the two names may appear on exactly two lines: the one that sets it, `NAME='PATTERN'` at column 0, and the one that applies it, written whole as the hook writes it today (`VAR="$(printf '%s\n' "$files" | grep -E "$NAME" | sort -u)"`). Any other line that names it stops the scan with the line's number, and so does a missing or second line of either kind. This took all three review passes, and each found the reader accepting something the hook would act on. As first written it counted lines starting `NAME=`, so a second assignment (`+=`, indented, `export`) passed unseen. Pass 1's fix counted every line holding `NAME=` or `NAME+=`, which missed `read`, `printf -v`, an array index and a wider `grep`. Pass 2's fix allowed the name only on its pattern line and inside the text `grep -E "$NAME"`, which still let text placed after that `grep` pass (`-v`, `-e X`, a second string). The reader now compares the whole applying line, so nothing can sit beside it. What it cannot see: whether those two lines run (a set line in a branch never taken, an applying line in a function never called), which variable an applying line feeds (two of them swapped), and any change that names neither variable (a name built at run time or reached through `eval`, a nameref or a sourced file, a new line that gates files some other way). The script does not close that residue. The suite does, from the other side: its last case pins a digest of the hook's code (its text without comment lines and blank lines and with the two pattern values blanked), so any change to that code fails this suite in the change's own test run, and whoever makes it has to look at the scan before updating the digest.
- The patterns are read at both ends of the range, the tip and the cursor (since pass 1). Where they differ the script judges a file that either end's pattern gates and prints a fourth note. Before, a commit that narrowed a pattern hid every earlier commit in the same range that changed the file it dropped. The two patterns are matched one after the other, each as it was compiled; pass 1's fix joined them into one expression, which could change the meaning of a pattern holding a back-reference, and pass 2 undid that. A pattern widened and narrowed again inside one range is still not seen. A cursor whose commit has no hook the reader follows is refused, and the refusal says it will repeat.
- The patterns are applied with bash's `=~` to each whole name as git stores it. The hook applies them to the names `git diff --cached --name-only` prints, and git prints a name quoted when it holds a non-ASCII byte (under git's default `core.quotePath`), a tab, a newline, a quote or a backslash. A quoted name starts with `"`, so the hook's pattern cannot match it. The script therefore lists gated files the hook never asks about. That is the hook's second gap, already part of the roadmap Idea "live-verify-gate: commits it does not see".
- One non-zero status, 2, for every refusal, bad usage included, as `board.sh` does. The watch needs only "0 and a `scanned` line" against "anything else".
- The default branch is the lib's `resolve_main`, accepted only when found by name.
- Output order is `git log`'s (newest first); paths are printed with `printf %q` under `LC_ALL=C`, so the output is printable ASCII and one path is one shell word.
- The one-pass output mixes headers and names, so a name that starts with byte 001 could pass for a header. The script checks each header's shape and compares its header count with `git rev-list --count`; either mismatch is a refusal (H2: unmodelled input refuses).
- A shallow repository is refused: commits in the range may be absent there.
- Bash, like the scripts beside it. The plan is folded into this doc (section 6), as the earlier research did: one session researches and builds.

## 5. Prior art and gotchas

Prior art: `answers_index` in the lib (the same `-z --name-only` reading); `scripts/dev-cycle.sh` and `scripts/build-loop.sh` for printing `--help` from the header (`sed -n '2,/^[^#]/{/^#/p}'`); `board.sh` for the exit status and the environment clean-up.

Gotchas:

Failure-pattern grep: FP-010, FP-038, FP-101, FP-174, FP-188 (see Prior failures)

Failure-pattern skip: the fix(...) commits repair defects in code this branch itself adds, found by its own review before anything ran it; the one reusable shape (a reader that models one line form must refuse the others) is in the ready marker for the dev cycle to file.

- The grep was `grep -inE 'trailer|live-verify|cursor|ancestor|git-log|name-only|quotepath|quoted-path|diff-merges|combined|nul-|-z\b|last-paragraph|scan-' docs/failure-patterns.md`.
- `git log -z --name-only` output is irregular [observed with `od -c`]: a commit's names follow its header after `NUL` and a newline; a merge's follow after two `NUL`s and no newline; a commit with no names is followed directly by the next header.
- `git log -p` runs an external diff driver only with `--ext-diff`, and `--name-only` reads no file content at all, so no driver or textconv can run in the script's pass [observed: the suite's control needs `--ext-diff` to make the driver run]. The two `--no-…` flags state the intent; they change nothing today.
- `log.showRoot=false` hides a root commit's files. A range can hold a root (a merged unrelated history), so the script pins the setting.
- bats' `run` (1.8.2 here) sets a variable named `i` in its caller's scope when it is given a flag such as `--separate-stderr`. A loop over cases with `for i` then reads the wrong expectation after the first `scan`; the suite's loop uses another name.
- The shell here is zsh, where `$TIP:hooks/…` applies the `:h` modifier. The script is bash; the note is for whoever probes by hand.

### Prior failures

- FP-101 (a NUL delimiter thrown away before parsing): the script keeps the NULs and splits on them with the lib's `nul_list`.
- FP-188 (a hardened `git log` still honoured a repo-local setting): each repo-local setting that could change this script's list is pinned by flag, and the suite sets them to show it.
- FP-010 (one exit status with two meanings): status 2 means only "no scan"; a scan that finds commits exits 0.
- FP-038 and FP-174 matched on the words "name-only" and "ancestor" alone and do not bear on this.

## 6. Plan

Approach: tests first on fixture repositories that hold the real hook, then the script, then the guide paragraph, then one run on this repo. One `git log` pass with the lib's hardening; everything printed only after the pass has succeeded.

Steps, each one commit:

1. This doc.
2. `test/scripts/live-verify-trailer-scan.bats` (about 220 lines): the cases in the table below. All fail, the script being absent.
3. `scripts/live-verify-trailer-scan.sh` (about 135 lines, 50 of them the header). The suite passes.
4. `guides/devcontainer-setup.md`: one paragraph under "Repo half — the trailer".
5. Run the script on this repo from d5fa26c1; put the output in section 7; write "For the dev cycle".
6. Review-fix loop (pr-prep), then the brief's status line.

Implementation order: `1 → 2 → 3 → [4, 5] → 6`. Size: about 360 changed lines outside `docs/`, under the 400 cap. (That was the plan, and the count was 370 when the review began. The fix rounds took it to 503, inside the 800 the review loop allows after entry.) Estimated context cost: research 150k, implementation 60k, review as section 8 states. Actual context cost (post-implementation): in section 9, once the review has run.

Test specification. The brief's criterion 5 lists the cases, so the test-strategy skill was not run; the table is the specification. Every case builds its own repository; when one of the suite's helpers (`found`, `summary`, `refused`) fails, it prints the status, both output streams and the fixture's log.

| Case | Expected |
|---|---|
| Trailer present: in the usual place above `Co-Authored-By:`, in git's own block, after a wrapped line; an ungated commit with none | nothing listed; the three notes; the summary line exact |
| No trailer; a commit changing both kinds and an ungated file | listed newest first, kinds joined by a comma, only gated paths |
| The other kind's trailer, in each direction and with both kinds changed | listed for the kind that is missing, with that kind's paths only |
| The name in the subject, on the subject paragraph's second line, mid-line, indented, lower-cased, without a colon | listed |
| Comment-only change | listed, and the note says so |
| A name git would quote, and one with a blank | listed, each one shell word; a control shows git quoting it |
| A merged branch: a trailered commit, an untrailered one, a clean merge | only the untrailered commit listed |
| A merge that adds to a gated file, without and with the trailer; a clean merge of two sides' changes to one gated file | `missing-merge` for the first and the last |
| A conflict resolved by taking one parent's file whole (added after pass 1) | not listed; controls show the conflict and that the merge changes main's file |
| Cursor not an ancestor, unresolvable, a tree, option-shaped, absent, two arguments | status 2, nothing on stdout, the reason on stderr |
| Hook on main absent; no hook at the cursor; no `enforcement=` line; two; a second assignment written `+=`, indented, with `printf -v`, with `read` or as an array index; `export`; a trailing comment; double-quoted; empty; the applying line with more inside the `grep`'s quotes, an option after them, a string beside them, another shape, text after the line, written twice or absent; not a regular expression; no `host_tools=` line | status 2, each naming the count, the line or the pattern; the cursor's refusal says it will repeat |
| A hook holding the four modelled lines, with the names in comment lines too (added after pass 2) | read without a refusal |
| A pattern narrowed inside the range, with an untrailered commit to the dropped file before it; then widened again (added after passes 1 and 2) | the commit is listed and the fourth note prints; from the narrowed hook on, neither; after the widening, both again |
| Empty range | 0 commits, the cursor handed back |
| Another hook in the checkout, committed on a branch and uncommitted | main's patterns used |
| A commit lands on main after the tip is fixed (a pass-through `git` on `PATH` lands it) | not scanned; the next cursor is the old tip; the next run lists it |
| `diff.relative`, `log.showRoot=false` and `diff.external` set; a rename out of the gated set; run from a subdirectory; `GIT_DIR` naming another repository | the same list; controls show, each with only its own setting changed, the driver running when git is asked to use it, `log.showRoot=false` hiding a root's files and `diff.relative` dropping names, and with no setting at all git's default rename detection naming only the new path |
| Shallow repository; no `main`; no repository; script copied without its lib | status 2, each with its reason |
| A path that mimics a header exactly; two paths starting with byte 001 | status 2 (count mismatch; unreadable header) |
| `--help` | the header's text, status 0 |
| The hook's code against a pinned digest (added in the final pass) | equal; a failure prints the new digest and the comment above it says what to check |
| Writes nothing | the repository's listing is the same before and after |

Failure modes considered. `/pre-mortem`: not triggered (no enforcement file, hook or gate changes; about 360 lines; nothing blocks on the script). `/architecture-review`: not triggered (one new leaf script, its suite and one guide paragraph; no existing interface changes).

| Failure | Guard |
|---|---|
| The scan reports a range it did not fully read (git died mid-output) | `nul_list` fails unless git exited 0; the header count must equal `rev-list --count`; nothing prints before both hold |
| The hook's pattern lines change form and the scan quietly gates nothing, or less | outside comment lines a name may appear only on its one `NAME='PATTERN'` line and on the one line that applies it, compared whole, or the scan refuses; the suite copies the real hook, so a change of either line's form turns it red. A change to what the hook gates that names neither variable is not seen by the script; the suite's digest of the hook's code fails on it |
| A commit in the range narrows a pattern and hides earlier commits | the patterns at the cursor are read too; the narrowed-pattern case |
| A repo setting hides names (`diff.relative` from a subdirectory, quoting, renames, root commits) | flags on the log call; the config case with its controls |
| The cursor moves past commits that were never scanned | the tip is fixed once; the next cursor is that tip; the landing-meanwhile case |
| A trailer in the wrong place satisfies the scan | the subject, mid-line, indent, case and colon case; the other-kind case |

Risks: the trailer rule is looser than the brief's sentence (section 1; the ready marker says so); a clean two-sided merge of one gated file is listed and needs a look when it happens; the patterns judge old commits by the hook at the range's two ends, so a file gated only since some date is asked for a trailer on commits older than that if the cursor is set before it; and a cursor older than the hook's two pattern lines in their present form is refused. The reader is tied to the hook's text on purpose: an honest rewrite of how the hook holds or applies its patterns makes the scan refuse until the script follows, and this suite, which copies the real hook, fails in that change's own test run.

## 7. The run on this repo

Command, from this branch's worktree, with main's tip at 088bc6fa: `bash scripts/live-verify-trailer-scan.sh d5fa26c1`. It exited 0 and printed four lines:

```
note: a commit that changes only comments or blank lines in a gated file is listed too; the hook asks those for no trailer
note: a merge is listed only for gated files its result holds unlike every parent; a clean merge of two sides' changes to one file is such a result
note: a trailer is a line below the subject that starts with its name and a colon; its place and its value are not judged
scanned d5fa26c153f2cd902644ab62505b8fc3f14a73c3..088bc6fa55eb9d291251d1d22045cddc60f8aaf0 commits=2083 missing=0 next-cursor=088bc6fa55eb9d291251d1d22045cddc60f8aaf0
```

It takes about 0.7 seconds here and depends on the machine's load: my runs took 0.60 to 0.78 seconds, and the reviewers' runs of the same command took between 0.63 and 1.02.

This is the script as it stands after the third review pass's fact-check. The run was made four times as main moved: before the review at 07f29623 (`commits=2073`), after pass 1 at 4aaaed18 (`commits=2075`), after pass 2 at f14d5682 (`commits=2077`) and now. Each printed the same three notes and `missing=0`. The ten commits main gained in between change no gated file.

**The script agrees with the hand count.** The earlier research found no gated commit lacking its trailer from d5fa26c1 up to 33237cf9. That commit is an ancestor of the tip scanned here, so this range holds that one, and the script lists no commit in it.

Each line it printed:

- The three `note:` lines are fixed text, printed on every successful scan. They say how to read a `missing` line, and there was none. The fourth note did not print: the hook's two patterns are the same at d5fa26c1 and at the tip.
- `scanned …` is the summary: the range as two full commit ids, `commits=2083` (every commit the tip has and d5fa26c1 lacks, 705 merges among them), `missing=0`, and the tip again as the cursor for the next run.

**Check that the suite can fail.** One-line changes to the script, one at a time, each turned at least one case red. Twenty were run before the review: dropping `--no-relative`, `--no-renames` or the `log.showRoot` pin; reading merges not at all or against the first parent; reading the subject with the body; resolving main again for the log call; reading the hook from the checkout; keeping an inherited `GIT_DIR`; dropping the shallow, ancestor, header-shape or header-count check; swapping the two trailers; letting either trailer serve host tools; printing paths unquoted; accepting the current branch for main; accepting several pattern lines; accepting the name anywhere in the body; and printing a line before the scan has finished. After each fix round the set was run again on the changed script, with more added for what the round changed. It is now thirty-two: those twenty, and judging by the tip's patterns alone, dropping the fourth note, counting only `missing` lines in the summary, letting any mention of a pattern's name pass, reading comment lines, refusing the hook's own applying line, accepting any number of applying lines, accepting text after the applying line, accepting the `grep` anywhere on a line, dropping the compile check, dropping the cursor's hint and dropping the tip's hint. All thirty-two fail the suite. One did not at first (text after the applying line), and the suite gained a hook variant for it.

## 8. pr-prep record

Step 0 (environment scan): clean tree; 4 files, 578 added lines, 370 of them outside `docs/` (the 400 cap is counted there); no `fix(...)` commit on the branch at that point.

Pre-mortem fallback (pr-prep step 1c): the step's own command does not fire, because it finds a `docs/working/pre-mortem-*.md` that belongs to another branch. Judged by hand instead: no pre-mortem for this branch exists, and the diff is over 500 lines only with this doc counted. `/pre-mortem` was not run: the change adds a read-only script that nothing blocks on, and section 6's table names its failures with their guards.

**Review plan and token estimate, written before the first pass.** Each pass is a `/code-review` run. Pass 1 is a loop pass over the whole branch: one fact-check run, then the security, performance and API-consistency critics (4 agents). The last pass runs without `--loop-pass`: three fact-check runs, the same three critics and, if a critic routes endorsement claims, one more fact-check on those (7 agents). If pass 1's fixes are large, a loop pass over the fix commits sits between them (4 agents). Estimate: about 1.3 million tokens for two passes and 1.8 million for three. The basis is the earlier loop on this hook's tests, which used about 1.7 million over 13 agent runs.

## 9. Review record

The rubric is `docs/reviews/code-review-rubric-2026-11-26-live-verify-trailer-scan.md`; it holds every finding and what was done with it.

- **Iteration 1 of 3** (a loop pass, the whole branch at b134acce): one fact-check run, then the security, performance and API-consistency critics. 52 claims checked: 38 verified, 10 mostly accurate, 4 incorrect (all four about docs or a test comment). Critics: 2 Medium (both security: the pattern reader let a second assignment pass unseen, and a pattern narrowed inside the range hid earlier commits), 1 Low, 3 Minor, 7 Informational. No red. Fixed in da56d38e, which changes the script's behaviour in those two places; the fix-drift check over it found nothing. About 578k tokens.
- da56d38e's commit message says "Size: 423 code lines against main". The count at that commit is 422: it was taken before a last rewrap of two header paragraphs.
- **Iteration 2 of 3** (a loop pass over the fix commits, b134acce..3570f9eb): one fact-check run and the same three critics. 44 claims checked: 32 verified, 6 mostly accurate, 4 incorrect (two about the reader's rule as the comment and the doc worded it, two about counts in commit messages), 2 unverifiable. Critics: 2 Medium (both security), 2 Minor, 5 Informational. No red. One finding came back: the pattern reader, fixed in pass 1, still let other spellings of an assignment and a wider `grep` pass. The loop's rule for a finding that returns after a fix is to stop patching the same place and read deeper, and the deeper fix is the reader described in section 4, which lists what a line may say and refuses the rest. The other Medium was new in pass 1's fix: the two ends' patterns joined into one expression could fail to compile, or change meaning, where each compiled alone; they are now matched separately. About 518k tokens (518,252 by the agents' own totals; the four rounded parts add to 519k).
- 3570f9eb's commit message says "three advisory rows are declined". Four were (C5, C6, C8, C9).
- Iteration 2's fixes are in 824fe633. The fix-drift check over it raised one "unverified claim" note, on the line above; `git log -1 --format=%B 3570f9eb` holds the quoted words, so nothing changed.

- **Iteration 3 of 3** (the final pass, the whole branch, no `--loop-pass`): three fact-check runs on one brief at 31e7b616, then the three critics, then one check of submitted claims. All three fact-check runs found, by running it, that the reader let text after the quoted pattern pass on the line that applies it. That is a red, the third finding on the reader, and it was fixed first (a17f96df) so that the critics reviewed the reader that would merge; the rubric records that departure from the skill's one-commit rule. The critics at a17f96df found nothing at Low or above in security (the critic tried eight edits of the real hook against the fixed reader), one Minor and five Informational in all; fixed in d28be69f, which also adds the suite case that pins a digest of the hook's code. The submitted-claims check at d28be69f covered the critics' 12 routed endorsements and 11 statements added after the fact-check runs: 28 entries, 18 verified, 9 mostly accurate, 1 incorrect (a comment's list of what the reader cannot see); fixed in f5ebd885, comments, one message string and docs. About 1,138k tokens.
- **At the cap.** No fourth pass. The reader drew a finding in every pass, and the deeper read is that reading the hook's lines cannot be complete. Decision: `split`. This unit compares both of each pattern's lines whole, says in the header what it cannot see, and pins the hook's code in the suite. The script-side form of that pin is the follow-up in "For the dev cycle". f5ebd885 came after the last review stage; the suite and the fix-drift check (no finding over the pass's three fix commits) are what checked it.
- **Cost against the estimate.** Section 8 estimated 1.8 million tokens for three passes. The loop used about 2.23 million over 18 agent runs: the estimate took about 130k tokens an agent run from the earlier loop, and the final pass's seven runs averaged about 160k. Actual context cost for the whole task: research and implementation as estimated in section 6, review about 2.2 million in sub-agents.
- **Size after each round**: 370 when the review began, 422 after pass 1's fixes, 463 after pass 2's, 486, 498 and 503 after the final pass's three fix commits. The limit after entry is 800.

## For the dev cycle

**The watch's check.** Run from any directory of the main checkout:

```
bash scripts/live-verify-trailer-scan.sh 088bc6fa55eb9d291251d1d22045cddc60f8aaf0
```

- **Cursor to start from: 088bc6fa55eb9d291251d1d22045cddc60f8aaf0.** Section 7's run scanned everything up to that commit and listed nothing. Keep the cursor in the watch's entry; after each run that exits 0, replace it with the `next-cursor=` value of the last line.
- **Exit 0 and `missing=0`**: nothing landed without its trailer. Store the new cursor. `missing=` counts the `missing` and the `missing-merge` lines together.
- **Exit 0 and one or more `missing` or `missing-merge` lines**: look at each commit before reopening the Idea "live-verify-gate: commits it does not see". Three kinds of line are not the gap: a change of comments or blank lines only (the hook asks no trailer for it), a clean merge of two sides' changes to one gated file, and a commit older than the day its file was first gated. Any other line is a gated change that landed with the question unasked; that includes a gated file whose name git prints quoted, which the hook cannot match (the same Idea names that gap). Store the new cursor either way, or the same lines print again.
- **A fourth `note:` line** means a commit in the range changed one of the hook's two patterns. The scan then judged files that either the old or the new pattern gates. Read the hook's change as well as the list.
- **Any exit status but 0**: the scan did not run, and the watch was not checked. Status 2 is the script's own refusal, with the reason on stderr; another status (127, say, for a path that does not exist) is the shell's. Keep the old cursor and say so in the cycle's record. The cause to expect is a change to how the hook holds or applies its two patterns: outside comment lines the script lets each name appear only on the line that sets it and the line that applies it, both in the hook's present form, and refuses anything else with the line's number or the count. A refusal that names main's tip clears when the hook or the script is fixed, and its message says so and says to keep the old cursor. A refusal of the cursor's hook (the message says so) repeats on every run from that cursor, since the cursor's own hook is what the script cannot read: start again from a later commit whose hook it reads, and look by hand at the commits in between.
- **Which copy runs.** The command above runs the main checkout's copy, which exists from this merge on and which any later change on main can edit. `/opt/claude-workflows/scripts/live-verify-trailer-scan.sh` is the image's root-owned copy and exists from the next release; it gives the same answer for as long as both copies are the same version. The dev cycle's rule that scripts run through `d6.sh` from the image names three scripts (`build-loop.sh`, `dev-cycle.sh`, `questions.sh`), and `d6.sh` runs no other. This script is a detector that nothing blocks on, so the rule does not bind it as written; which copy the watch names is the cycle's choice when it files the watch, and the image copy is the one a loop's commits cannot change.

**For the cycle to carry into any brief that changes the hook's code.** The script trusts that the hook gates by its two patterns and nothing else. It refuses when either pattern is set or applied in a form it does not model. It cannot see a change that names neither variable (a third set of files gated by a new line, say), nor one that keeps both lines but stops running them or swaps which variable they feed. All three review passes found something in this corner. The last case of `test/scripts/live-verify-trailer-scan.bats` now pins a digest of the hook's code, so such a change fails that suite in its own test run. A brief that changes `hooks/live-verify-gate.sh` beyond its comment lines therefore needs `scripts/live-verify-trailer-scan.sh` and `test/scripts/live-verify-trailer-scan.bats` on its `Paths:` line, and its loop has to check the scan's model before it updates the digest. A change to comment lines only does not move the digest; a comment at the end of a code line is part of that line, so editing one does.

**A follow-up I did not build, for the roadmap if the cycle wants it.** The same digest could live in the script too, as a list of the hook versions it models, so that the scan itself refuses at a hook it has not been checked against. That would also cover a hook changed outside a tested branch. Cost: one more thing to update with every change to the hook's code.

**One thing the owner may want to know, not a question.** The script counts any line below the subject that starts with the trailer's name, because git's own trailer block holds only 2 of the 28 trailers in the range (section 1). If strict git trailers are wanted one day, the commit format the loops follow has to change first; that would be a roadmap Idea, and nothing here waits on it.

**Seen, not acted on** (outside this brief's paths):

- bats' `run`, given a flag such as `--separate-stderr`, overwrites a caller's variable named `i`. A suite that loops with `for i` around such a `run` and indexes an expectation by `$i` afterwards checks the wrong one. I did not look for such loops in other suites.
- `test/lib/build-loop-fixtures.bash` defines helpers this suite does not use (`settings`, `brief`, `work`, `tip`); loading it is still the shortest way to the same hermetic fixture the build-loop suites use.
- `hooks/live-verify-gate.sh` is not gated by its own patterns, so a commit that narrows what the hook gates needs no trailer. The scan now reads the patterns at both ends of its range for that reason; whether the hook should gate itself is a question for the roadmap Idea, not for this brief.

## Rollback

Revert this branch's merge commit on main. Nothing else needs undoing: the change adds one script, one suite, one guide paragraph and two records (this one and the review rubric); no hook or config changes, and nothing calls the script until the dev cycle files its watch. The image picks the script up at the next release and drops it at the release after a revert; an image copy left in between is inert, since nothing calls it. If the watch exists by then, close it in `docs/working/watching.md` in the same change.

## Files read

Last verified: 2026-11-26
docs/working/briefs/2026-11-26-live-verify-trailer-scan.md
hooks/live-verify-gate.sh
test/hooks/live-verify-gate.bats
test/hooks/hermetic-git.bash
test/lib/build-loop-fixtures.bash
test/lib/hermetic-env.bash
test/scripts/build-loop-free.bats
test/scripts/fixture-git-env.bats
docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md
docs/reviews/code-review-rubric-2026-11-25-live-verify-gate-outside-repo-test.md
docs/constraints.md
docs/roadmap.md
docs/failure-patterns.md
docs/decisions/log.md
docs/decisions/035-install-sh-gating.md
scripts/lib/dev-cycle-read.sh
scripts/board.sh
scripts/d6.sh
scripts/dev-cycle.sh
scripts/build-loop.sh
scripts/run-tests.sh
scripts/health-check.sh
scripts/confine-tests.sh
guides/devcontainer-setup.md
devcontainer-config/link-claude-home.sh
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md
workflows/review-fix-loop.md
