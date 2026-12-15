Commit: 3797b4fa

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule`, branch `feat/git-exec-state-accept-rule`)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (13 files), plus the commit messages of c0072034 and 3797b4fa
**Checked:** 2026-12-10
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 36
**Summary:** 22 verified, 13 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable (sub-claims 22a/22b, 23a/23b and 28a/28b each count once in the verdict tally; 39 verdicts in all)

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`). Two claims below match a logged class: "a specific measured value quoted from a checked-in artifact set that does not contain it" (Claim 15) and the test-tally entries (Claim 35). The log was not appended to, because this pass may write only this report.

Execution provenance. Every executed probe ran from cwd `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/fc`. Each built its repositories in a fresh `mktemp -d` under that directory, with `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1` and a private `HOME`, as the bats setup does. Each removed them on exit.

- `timeout 600 bats test/scripts/git-exec-state.bats` (cwd: the worktree), 2026-12-10T08:44:28Z, exit 0, 12/12 ok. Log: `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/fc/bats-git-exec-state.log`
- `timeout 900 bash ./probe.sh "$S"`, 2026-12-10T08:45:16Z, exit 0. Script: `.../fc/probe.sh`; log: `.../fc/probe.log` (cases P1 to P9).
- `timeout 600 bash ./probe2.sh "$S"`, 2026-12-10T08:47:08Z, exit 0. Script: `.../fc/probe2.sh`; log: `.../fc/probe2.log` (the A19 shapes the bats file does not list).
- `timeout 300 bash ./probe3.sh "$S"`, 2026-12-10T08:47:45Z, exit 0. Script: `.../fc/probe3.sh`; log: `.../fc/probe3.log` (main's scan against the branch's, launcher mode).
- Count commands (numstat sums, the failure-pattern grep, `git merge-file` replays) were run inline in the worktree. Their outputs are quoted in the claims that use them.

No probe process was left running: `ps` after the last probe showed none.

---

## Claim 1: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it) ... Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:180-193`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the callers of `git_exec_snapshot` in `devcontainer-config/` and `scripts/`, and byte-identical launcher-mode output of main's scan against the branch's on one repo that has two linked worktrees, an include, a bare local remote, an insteadOf rule and an embedded repo. Does not establish identity on the host's bash and git, or on repo shapes outside that probe. The host check named in the research doc is still to run.

The launcher calls it with two arguments: `if ! git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"; then` (`devcontainer-config/cc-isolated.sh:938`). The only `tags` caller is the lib: `git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" ...` (`scripts/lib/git-exec-state.sh:63`). With the flag off, `_snap_tag` stays `-`, so `_snap_once` keys every resource once: `local _snap_tagon="" _snap_tag=- _snap_q` (`cc-exit-scan.sh:1001`). probe3 ran main's `cc-exit-scan.sh` and the branch's on the same repo and printed `old rc=0 lines=48`, `new rc=0 lines=48`, `launcher-mode snapshots identical`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:180-205`, `:999-1003`, `devcontainer-config/cc-isolated.sh:938`, `scripts/lib/git-exec-state.sh:63`, `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/fc/probe3.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "the upper part alone was about 430 at 09aa2e88 and about 556 at 82c52102"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:47`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 556 figure at 82c52102, read as everything except `cc-exit-scan.sh` and its tag-mode test. Does not re-check the 430 at 09aa2e88.

`git diff --numstat e9e38cce 82c52102 -- . ':!docs'` sums to 699 added plus removed lines. `cc-exit-scan.sh` is `93 39` of that, and the tag-mode test is the 11-line `@test "tag mode only adds fields..."` at `test/scripts/git-exec-state.bats:179` of 82c52102. 699 − 132 − 11 = 556.

**Evidence:** numstat output (inline run), `test/scripts/git-exec-state.bats:174-184`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Superseded by section 8 ...", pre-mortem 7's "Gone with section 8: the added-lines rule reads its own three words and shares no answer reader", and Residuals' "The accept rule's residuals are section 8's (the shape classes the dispatch-4 rule missed are listed there)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:31`, `:115`, `:129`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lib's independence from `OPTION_AWK`, `ANSWER_AWK` and `LABEL_AWK`, and that section 8 lists the missed shapes. Does not re-verify the historical dispatch 2 to 4 text that section 6 keeps as record.

The only reference to `ANSWER_AWK` in the lib is a comment saying its heading rule was copied: `# Entry ID's body (after FENCE_AWK; the heading rule copied from ANSWER_AWK)` (`scripts/lib/git-exec-state.sh:120`). Its own word test is `return l == "seen" || l == "[1]" || l == "keep"` (`:116`). `grep -rn 'LABEL_AWK\|GES_SEEN\|ges_objection' scripts test skills` returns nothing. The missed shapes are listed in section 8's rule 2 (`research-2026-12-07...md:176`: "nor `1. **Answer:** [2]`, `#### Answer: [2]`, `**Reply:** [2]`, a bare `No, revert this.`, a table row, or `Q‑001: [2]`"), not in section 8's Residuals list. "Listed there" (section 8) holds.

**Evidence:** `scripts/lib/git-exec-state.sh:114-131`, `docs/working/research-2026-12-07-git-exec-state-c2.md:167-212`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "the C2 paths came over from 82c52102 in one commit (c0072034; the six paths main had changed since the branch point took the branch's own diff, applied cleanly)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:169` (same claim in commit c0072034's message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six-path set, the clean three-way replay, and blob identity of the other 57 paths. Does not establish that `git apply -3` itself (rather than an equivalent merge) was the command used.

The paths 82c52102 changes against merge base e9e38cce (63), intersected with those c0072034's parent 4d7dacc0 changed since that base, are exactly `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`, `test/cc-isolated-functions.bats`, `test/scripts/build-loop-orchestrator.bats` and `test/scripts/dev-cycle.bats`. `git merge-file -p <parent> <e9e38cce> <82c52102>` on each gave `conflicts=0` and output byte-identical to c0072034's blob (`same` for all six). The other 57 paths' blobs at c0072034 equal 82c52102's (`checked 57`, no `DIFF`).

**Evidence:** inline `comm`/`merge-file` run, `git show --stat c0072034`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: Rule 2: "At least one line was added ... every non-blank added line reads ok: after blanks, an optional `- ` and an optional `ID:` (any case), what is left is `seen`, `[1]` or `keep` ... Added means the multiset difference ... The Needs line's `**Status:** ANSWERED` reads as `OPEN` on both sides ... Fenced lines count"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:176` (residual at `:204`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the entry-side rule as `GES_OK_AWK` plus `GES_ADDED_AWK` implement it: every listed decline example, the accepted forms, blank-only additions, and multiset counting. Does not establish the filing-commit lookup it depends on (Claim 9).

The comparison is a count per line: `FNR == NR { c[k]++; next }` / `c[k] > 0 { c[k]--; next }` / `t ~ /^[ \t]*$/ { next }` / `!ges_ok(t) { print $2; bad = 1; exit }` (`scripts/lib/git-exec-state.sh:139-142`). Fenced lines get L records: `{ o[++n] = "L\t" NR "\t" $0 }` has no fence guard (`:129`). The bats case "only lines added after filing..." passed, and every A19 entry shape it does not list declined in probe2 with `declined: Q-001's answer at docs/working/questions.md:8, ...`. Probe P2 (only blank lines added) printed `declined: no line added to Q-001's entry after it was filed reads seen, [1] or keep`, matching "at least one" non-blank line.

**Evidence:** `scripts/lib/git-exec-state.sh:114-144`, `test/scripts/git-exec-state.bats:124-151`, `.../fc/bats-git-exec-state.log`, `.../fc/probe.log` (P2), `.../fc/probe2.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: Rule 3: "Every answers-file line on main naming the ID (any case, a Unicode hyphen or minus folded to `-`)" (residual: "An ID that differs only in its digits' script (full-width digits) is not folded")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:177`, `:206`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which code points `ges_ids` folds. Does not establish anything about the entry side, which uses no folding: there any non-ok line declines whatever its hyphen.

The fold is a fixed list: `gsub(/\342\200[\220-\225]|\342\210\222|\357\271[\230\243]|\357\274\215/, "-", l)` (`scripts/lib/git-exec-state.sh:117`). That is U+2010 to U+2015 (hyphen, non-breaking hyphen, figure dash, en and em dash, horizontal bar), U+2212 minus, U+FE58, U+FE63 and U+FF0D. Other hyphens and minus signs are not folded: U+00AD soft hyphen, U+058A, U+2E17, U+207B, U+208B and U+02D7 among them. Probe P3: an answers file holding `Q<U+00AD>001: [2] revert it` under an entry answered `seen` printed `baseline written: ...`. The same line with U+2011 printed `declined: Q-001 is named in the owner's answers files at docs/human-author/answers-12-9-26.txt:1`. Precise version: "the common Unicode hyphens, dashes and minus signs (U+2010 to U+2015, U+2212, U+FE58, U+FE63, U+FF0D)". The full-width-digit residual is correct: no digit folding exists.

**Evidence:** `scripts/lib/git-exec-state.sh:117-118`, `.../fc/probe.log` (P3)
**Legibility-target:** for-author

---

## Claim 7: Rule 4: "The entry's one unfenced hash line is the current hash (unchanged)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:178` (same wording in the `ges_baseline` comment, Claim 28b)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how many hash lines the entry may carry. Does not establish anything about fenced hash lines, which are correctly ignored (`!f && match(...)`, `scripts/lib/git-exec-state.sh:130`).

The check deduplicates first: `hs="$(sed -n 's/^H\t//p' <<<"$a" | sort -u)"` and then `[[ "$hs" != *$'\n'* ]] || { ges_refuse "$1 carries more than one hash"; return; }` (`scripts/lib/git-exec-state.sh:227-229`). So several identical hash lines pass. Probe P5 (two identical `Git exec state hash:` lines, answered `seen`) printed `baseline written: ...`. Precise version: "the entry's unfenced hash lines all carry one hash, the current one".

**Evidence:** `scripts/lib/git-exec-state.sh:227-232`, `.../fc/probe.log` (P5)
**Legibility-target:** for-author

---

## Claim 8: "`git log -S"### ID"` lists the commits that change how many lines hold the heading; the newest one that holds the entry while none of its parents does is the filing"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:186` (same wording in the `ges_filed` comment, Claim 26, and the 3797b4fa message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what pickaxe selects and how `ges_filed` picks from that list. Does not establish behaviour on histories with clock skew, where git log's default date order is not topological.

Pickaxe selects commits that change the count of the substring `### Q-001`, not of entry headings. The substring also occurs in `#### Q-001 ...` and `### Q-0010 ...`. So a commit that adds the entry's heading while removing another line holding that substring is not listed, even though it is a filing commit by the doc's definition. Probe P7: a commit replacing `#### Q-001 note` with `### Q-001 · x` is absent from `git log -S'### Q-001'`, which listed only `pre`. Pickaxe also does not diff merge commits by default, so a filing made only in a merge's own content would be missed. Within the listed commits, the selection is as stated (paraphrased — no quote available because the logic spans the two nested loops of `ges_filed` at `scripts/lib/git-exec-state.sh:169-178`): the first listed commit that holds the entry, all of whose parents lack it, is returned. Precise version: "the newest commit among those `git log -S` lists (commits that change how many times `### ID` occurs, merges not diffed) that holds the entry while none of its parents does". Both gaps need contrived histories.

**Evidence:** `scripts/lib/git-exec-state.sh:166-178`, `.../fc/probe.log` (P7)
**Legibility-target:** for-author

---

## Claim 9: "A has prior art in `build-loop.sh`'s `cleared()` (a file against its as-committed blob)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:191`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of the referenced function. Does not establish that it shares code with `ges_filed` (it does not, and the doc does not say it does).

`function cleared(id,   n, i, j, ln, x, e, slug, r, met, p, q) {` (`scripts/build-loop.sh:2721`) is an awk function inside `QDIFF_AWK`, called as `} else if (cleared(id)) {` (`:2751`). The architecture review that proposed option C cites the same function (`docs/reviews/architecture-review-2026-12-09-git-exec-state-c2-d4.md:67`).

**Evidence:** `scripts/build-loop.sh:2721`, `:2751`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "`LABEL_AWK` ... is reverted ... main's `ANSWER_AWK` stays as it was. `GES_SEEN_OPT`, `GES_SEEN_AWK` and `ges_objection` are gone" (and 3797b4fa: "main's ANSWER_AWK is restored")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:197`; commit 3797b4fa message
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `scripts/lib/dev-cycle-read.sh` against main and the named symbols across `scripts/`, `test/` and `skills/`. Does not cover docs, where the names survive as history.

`git diff 4d7dacc0 HEAD -- scripts/lib/dev-cycle-read.sh` changes 5 lines, all in the GATE_CODE comment and regex (`scripts/lib/dev-cycle-read.sh:1059-1064`). `grep -rn 'LABEL_AWK\|GES_SEEN\|ges_objection' scripts test skills` returns nothing.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1055-1064`, `:1185-1195`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Status line: normalised on both sides, so an entry filed already ANSWERED reports "no line added" rather than naming the Needs line."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Status word ANSWERED at the end of a Needs line. Does not cover any other Status word or edit to that line, which counts as an added line (tested: the route word, `test/scripts/git-exec-state.bats:146-147`).

`if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k)` runs before both the filed-side count and the current-side lookup (`scripts/lib/git-exec-state.sh:138`). The bats lines 139-142 (filed already ANSWERED, expecting `declined: no line added`) passed.

**Evidence:** `scripts/lib/git-exec-state.sh:136-144`, `test/scripts/git-exec-state.bats:139-142`, `.../fc/bats-git-exec-state.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "An odd questions file at the filing commit (a fence never closed, a CR) refuses, as main's does: the remedy is a new entry."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:199`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an unclosed fence and CR bytes in the filing commit's questions file as read by `ges_entry`. Does not establish behaviour for other odd shapes (NUL, BOM, an open comment), which `FENCE_AWK`'s `refuse()` also covers.

`GES_ENTRY_AWK` strips a trailing CR before the fence test: `{ sub(/\r$/, ""); f = fence($0) }` (`scripts/lib/git-exec-state.sh:125`). `FENCE_AWK` refuses only a CR still present: `if (index(l, "\r")) { refuse("cr"); return 1 }` (`scripts/lib/dev-cycle-read.sh:306`). So a CRLF file does not refuse. Probe P1 (questions.md at the filing commit with CRLF line ends, LF on main and answered `seen`) printed `baseline written: ...`. A CR inside a line still refuses, and an unclosed fence prints `unbalanced N`, which `ges_entry` turns into a refusal (`:161`). "As main's does" holds: main's `ANSWER_AWK` also begins `{ sub(/\r$/, "") }` (`scripts/lib/dev-cycle-read.sh:1191`). Precise version: "(a fence never closed, a CR inside a line)".

**Evidence:** `scripts/lib/git-exec-state.sh:124-131`, `:156-162`, `scripts/lib/dev-cycle-read.sh:288-316`, `:1191`, `.../fc/probe.log` (P1)
**Legibility-target:** for-author

---

## Claim 13: "694 code lines against main (`git diff --numstat refs/heads/main -- . ':!docs'`), under the ~800 limit; 699 at 82c52102."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:212` (and 3797b4fa's "Size: 694 code lines against main")
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated command, summed as added plus removed lines, at HEAD 3797b4fa with `refs/heads/main` at 4d7dacc0 (also the merge base, so `main...HEAD` gives the same). Does not establish when the 694 was taken.

`git diff --numstat refs/heads/main HEAD -- . ':!docs'` sums to 636 added and 61 removed, so 697. The 699 at 82c52102 (`git diff --numstat e9e38cce 82c52102 -- . ':!docs'`: 629 + 70) and 699 at c0072034 both check out. The 3-line gap matches the step-9 rider (`skills/dev-cycle/SKILL.md`: one line out, two in), plausibly added after the count (paraphrased — no quote available because the claim is about the order of edits, which the single commit does not record). The conclusion, under ~800, holds. Precise figure: 697.

**Evidence:** inline numstat runs; `git show --stat 3797b4fa`
**Legibility-target:** for-author

---

## Claim 14: "Dispatched at: 0eff7593"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the commit exists and is an ancestor of HEAD. Does not establish dispatch timing.

`git log -1 0eff7593` gives `0eff7593 Merge branch 'chore/dev-cycle-2026-12-10-0649'`, and `git merge-base --is-ancestor 0eff7593 HEAD` succeeds.

**Evidence:** inline git run
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'denylist|allowlist|free.?text|prose|shape|answer|default.?allow|parse'` matched 26 lines"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated command's line count on `docs/failure-patterns.md` at the worktree, 4d7dacc0, 0eff7593 (the stated dispatch base), 82c52102 and e9e38cce. Does not dispute the FP-033 and FP-197 characterisations, which are correct.

The command as written prints 33 lines at the worktree, HEAD, 4d7dacc0 and 0eff7593, and 32 at e9e38cce and 82c52102 (ripgrep 13.0.0). None of these is 26. FP-033 reads `symptom:substring-denylist-misses-pathlib-pickle-getattr cause:guard-misses-subject fix:structural-parse` (`docs/failure-patterns.md:175`). FP-197 reads `symptom:answers-file-parser-passed-over-any-line-whose-last-column-was-slug-shaped... fix:rekey-the-guard` (`:339`). Both match the doc's description. Matches the logged pattern class "a specific measured value quoted from a checked-in artifact set that does not contain it" (first seen 2026-08-19).

**Evidence:** `docs/failure-patterns.md:175`, `:339`; inline `rg` runs at the five commits
**Legibility-target:** for-author

---

## Claim 16: "This dispatch changes neither `devcontainer-config/install.sh` nor `cc-exit-scan.sh` beyond the copy from 82c52102 (commit c0072034, both trailers)"; "Rider: added (brief criterion 9), two changed lines in step 9"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:11`, `:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files 3797b4fa touches, c0072034's trailers and the rider diff. Does not establish the trailers' content beyond their presence and values.

`git show --stat 3797b4fa` lists six files, none of them `install.sh` or `cc-exit-scan.sh`. c0072034's message carries `Live-verified: no — ...` and `Host-tool-tested: no — ...`. In step 9 the rider replaces `all day):` with two lines (`skills/dev-cycle/SKILL.md:1268-1269`).

**Evidence:** `git show --stat` of both commits, `skills/dev-cycle/SKILL.md:1262-1269`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: Pre-mortem items 1 to 5, each "(tested)": "the A19 examples, a table row, `seen, but revert it`"; "an objection committed by another route"; "a rewritten filed line"; "the filing commit misidentified ... a read fault refuses; a re-filing with an answer already in it adds nothing and declines (tested)"; "an objection in an answers file ... (tested)"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:17-21`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `test/scripts/git-exec-state.bats` contains for each item. Does not establish that the untested parts misbehave: probe2 executed them and they decline.

Items 2, 3 and 5 are tested: `echo 'Hold on: [2]' >> ...; git commit -q -am obj  # by any route: an earlier commit` (`test/scripts/git-exec-state.bats:143`), `sed -i 's/fyi/judgment/' ... # a filed line rewritten` (`:146`), and the answers-file cases at `:159-166`. The re-filing in item 4 is tested (`:139-142`). Two parts are not.

- Item 1's "the A19 examples": the test lists 5 of the 12 in-entry A19 shapes (`'1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.'` and the table row, `:127-128`). The other seven (`- [ ] Answer: [2]`, `**Answer** [2]`, `Answered on 12-9: [2]`, `**Answers:** [2]`, `**Owner answer:** [2]`, `~~Answer: [2]~~`, `- **Answering "x" (date):** [2]`) are not in the test. Each declined when executed (probe2).
- Item 4's "a read fault refuses": no test drives a read fault in `ges_filed` or `ges_at`. The only refusal test is an answers file's unclosed fence (`:170-172`).

Precise version: "(tested: five of the A19 entry shapes, both A19 answers-file shapes, ...)" and drop "a read fault refuses" from item 4's tested set.

**Evidence:** `test/scripts/git-exec-state.bats:124-173`, `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:36` (the A19 list), `.../fc/probe2.log`
**Legibility-target:** for-author

---

## Claim 18: "--git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY"." / "1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN)" / "... and --git-exec-baseline need a default branch"

**Location:** `scripts/dev-cycle.sh:91-93`, `:111-113`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome lines and exit codes over probe cases P1 to P9 and the bats suite, and the usage check. Does not cover a run with no default branch, which was read statically only (`main_by_name` then `exit 1`, `scripts/dev-cycle.sh:230-232`).

The usage check: `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`scripts/dev-cycle.sh:146`). P6 (`Q-1 Q-2` and `1`) printed `--git-exec-baseline needs one Q-NNN`, exit 1, both times. Every other probe printed exactly one `baseline written:`, `declined:` or `refuse baseline:` line, exit 0. `ges_run`'s death line keeps the `refuse baseline:` prefix: `w="refuse baseline: the state was NOT checked:"` (`scripts/lib/git-exec-state.sh:238`). "Its only write" agrees with the bats check that the mode leaves `.git` and `$HOME` unchanged but for its file (`test/scripts/git-exec-state.bats:203-207`, passed).

**Evidence:** `scripts/dev-cycle.sh:88-93`, `:145-146`, `:228-239`, `scripts/lib/git-exec-state.sh:198-240`, `.../fc/probe.log`, `.../fc/bats-git-exec-state.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree (cc-exit-scan.sh's snapshot)."

**Location:** `scripts/dev-cycle.sh:109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `ges_run`'s temp dir lifecycle, `ges_section`'s writes (all under `$2`, the temp dir) and the scan's whole-tree find. Does not establish that a SIGKILL mid-section removes the temp dir.

`d="$(mktemp -d)" || ...; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`scripts/lib/git-exec-state.sh:239`). `ges_section` writes only `$D/now`, `$D/empty`, `$D/cm` and the like (`:82-104`). The scan lists the whole working tree: `_snap_find "$list" "$_snap_ws" -mindepth 2 -name .git` (`devcontainer-config/cc-exit-scan.sh:1044`).

**Evidence:** `scripts/lib/git-exec-state.sh:58-106`, `:237-240`, `devcontainer-config/cc-exit-scan.sh:1035-1045`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh)" (with the GATE_CODE regex and build-loop.sh's header copy)

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`; `scripts/build-loop.sh:576-577`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers who sources the two files and that the regex and the header name the same two paths. Does not re-run the orchestrator test that pins the SKILL.md copy (it is in the bats diff and was not run in this pass).

The lib sources the scan: `source "$GES_SCAN" && declare -F git_exec_snapshot scan_diff scan_vis` (`scripts/lib/git-exec-state.sh:19`). The scan sources the helper: `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"` (`devcontainer-config/cc-exit-scan.sh:12`). The regex adds `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` (`scripts/lib/dev-cycle-read.sh:1064`). The build-loop.sh header adds "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1055-1064`, `scripts/build-loop.sh:573-578`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "Caller: dev-cycle.sh after git_harden; uses check_answer, answers_index (ANS_BAD, ANS_WHY), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:8-9`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every function and global from `dev-cycle-read.sh` the lib body references, against the list. Does not cover the awk-level names (`fence()`, `odd`, `oddwhy`, `infence`, `fline`) that come in with `FENCE_AWK`, which is listed. Also does not cover `ROOT_REAL`, read by `rawfile`.

Each listed name is used: `check_answer` (`:202`), `answers_index`, `ANS_WHY`, `ANS_BAD` (`:182-183`), `nul_list` (`:184`), `isanswers` (`:186`), `main_file`, `FILE_WHY`, `FILE_OUT` (`:187-188`), `main_entry` (`:211`), `FENCE_AWK` (`:160`), `rawfile` (`:108`), `MAIN_SHA` (`:170`, `:184`, `:212`). A word-match of every function and upper-case global defined in `dev-cycle-read.sh` against the lib body finds no other shell-level use. `oddwhy` matched, but only as the awk variable. The order holds: `git_harden` at `scripts/dev-cycle.sh:157`, and the lib sourced via `ges_ok` from `:235`.

**Evidence:** `scripts/lib/git-exec-state.sh:1-240`, `scripts/dev-cycle.sh:157`, `:233-238`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22a: "a line reads ok (ges_ok) when, after blanks, an optional "- " and an optional "ID:" (any case), all that is left is seen, [1] or keep (any case); anything else, "seen, but revert it" or a bare "No." included, does not."

**Location:** `scripts/lib/git-exec-state.sh:109-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ges_ok` over the bats accept and decline lists. Does not cover `ID :` with a space, which does not strip and so declines (fail-closed, consistent with the comment's `ID:`).

`sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)` then `gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep"` (`scripts/lib/git-exec-state.sh:115-116`). The bats accept list (`'[1]' 'Seen' keep 'Q-001: [1]' '- q-001: keep' '  seen  '`) and decline list both passed.

**Evidence:** `scripts/lib/git-exec-state.sh:114-116`, `test/scripts/git-exec-state.bats:127-136`, `.../fc/bats-git-exec-state.log`
**Legibility-target:** for-orchestrator-synthesis

## Claim 22b: "ges_names: the line names ID, in any case, a Unicode hyphen or minus read as "-"."

**Location:** `scripts/lib/git-exec-state.sh:111-112`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 6: covers the fold list. Does not cover the entry side.

`gsub(/\342\200[\220-\225]|\342\210\222|\357\271[\230\243]|\357\274\215/, "-", l)` (`scripts/lib/git-exec-state.sh:117`) folds U+2010 to U+2015, U+2212, U+FE58, U+FE63 and U+FF0D only. P3: an objection keyed `Q<U+00AD>001` was not read, and the baseline was written. Tighten to "a common Unicode hyphen, dash or minus (the listed code points)".

**Evidence:** `scripts/lib/git-exec-state.sh:117-118`, `.../fc/probe.log` (P3)
**Legibility-target:** for-author

---

## Claim 23a: "Entry ID's body (after FENCE_AWK; the heading rule copied from ANSWER_AWK): "L<TAB>NR<TAB>LINE" per line, fenced ones too, and "H<TAB>HASH" per unfenced hash line, after an "E" line; or ... "dup" (two entries)"

**Location:** `scripts/lib/git-exec-state.sh:120-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading match, the L/H records and dup. Does not cover a hash line holding more than 64 hex digits, which `length(v) == 64` silently skips. That only narrows what counts as a hash line.

The heading test `inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1)` (`:126`) is `ANSWER_AWK`'s `return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1` (`scripts/lib/dev-cycle-read.sh:1189`). L records have no fence guard (`:129`). H requires `!f` (`:130`). `else if (heads > 1) print "dup"` (`:131`).

**Evidence:** `scripts/lib/git-exec-state.sh:124-131`, `scripts/lib/dev-cycle-read.sh:1185-1195`
**Legibility-target:** for-orchestrator-synthesis

## Claim 23b: "or "odd ...", "unbalanced N" ...; nothing when FILE holds no entry ID."

**Location:** `scripts/lib/git-exec-state.sh:121-122`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the END block's precedence. Does not establish which caller hits the case first on main's files: there `check_answer` refuses an odd file before `ges_entry` runs.

`END { if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline; else if (heads > 1) print "dup"; else if (heads) {...} }` (`:131`). An odd or unbalanced file prints its fault whether or not it holds the entry, so "nothing" holds only for a readable file. That precedence makes `ges_at` refuse at a historical commit where the other questions file was odd even though it lacked the entry. Probe P4 (an archive with an unclosed fence and no Q-001) printed `refuse baseline: the code fence opened at line 3 of docs/working/questions-archive.md is never closed`, here from `check_answer`. Precise version: "nothing when FILE is readable and holds no entry ID".

**Evidence:** `scripts/lib/git-exec-state.sh:131`, `:156-165`, `.../fc/probe.log` (P4)
**Legibility-target:** for-author

---

## Claim 24a: "A Needs line's Status ANSWERED reads as OPEN on both sides, so marking the entry answered adds no line."

**Location:** `scripts/lib/git-exec-state.sh:134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 11.

`k = t; if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k)` runs on every L record before `FNR == NR` splits the two files (`:138-139`).

**Evidence:** `scripts/lib/git-exec-state.sh:136-144`, `.../fc/bats-git-exec-state.log`
**Legibility-target:** for-orchestrator-synthesis

## Claim 24b: ""ok" when a line was added (beyond the filed copies of it) and every added line that is not blank reads ok; the first that does not, as its line number; nothing when none was added."

**Location:** `scripts/lib/git-exec-state.sh:132-134`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the program's three outputs. Does not cover how `ges_baseline` words them (both empty cases give the same `declined: no line added ...`).

`ok` is set only on a non-blank added line that reads ok: `t ~ /^[ \t]*$/ { next }` / `!ges_ok(t) { ... exit }` / `{ ok = 1 }` / `END { if (!bad && ok) print "ok" }` (`:141-144`). A change that adds only blank lines therefore prints nothing, although by the comment's wording a line was added and every non-blank one (none) reads ok. Probe P2 confirms the empty output: `declined: no line added to Q-001's entry ... reads seen, [1] or keep`. The behaviour matches the research doc's "at least one ... non-blank". Only the comment's condition is loose. Precise version: "ok when a non-blank line was added ...; nothing when none was".

**Evidence:** `scripts/lib/git-exec-state.sh:136-144`, `.../fc/probe.log` (P2)
**Legibility-target:** for-author

---

## Claim 25: "One answers file: the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none."

**Location:** `scripts/lib/git-exec-state.sh:145-146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the continuation rule, fenced lines and the line-number output. Does not cover naming with an unfolded hyphen (Claim 22b).

`pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }` / `ges_names($0) { pend = 1 }` / `pend && !bad && !ges_ok($0) { bad = NR }` (`:150-152`). `fence($0)`'s result is not used as a filter (`:149`), so fenced lines are read. "Starting with a question ID" is tested after leading blanks and `- ` are stripped (`t`, `:149`). Probe P8 (`Q-001: seen` then `**Q-002:** yes`) declined at line 2: a bold ID does not start a line with an ID, consistent with the comment. The bats cases at `:159-169` passed (another question's line ends the continuation; a fenced line is read).

**Evidence:** `scripts/lib/git-exec-state.sh:148-153`, `test/scripts/git-exec-state.bats:152-173`, `.../fc/probe.log` (P8)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "ges_entry COMMIT FILE: entry GES_ID's records ... into GES_OUT (none for an absent file); 1 with GES_WHY when it cannot be read." / "ges_at COMMIT: ... empty when neither holds it."

**Location:** `scripts/lib/git-exec-state.sh:154-155`, `:163`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both functions to their last lines. Does not cover a questions file that is a directory or a symlink at COMMIT, which is refused as "not a regular file" (consistent).

`[[ -n "$m" ]] || return 0` for an absent path (`:158`). A non-100644/100755 entry, a failed read, or odd/unbalanced/dup output each set `GES_WHY` and return 1 (`:159-161`). The pipeline's failure is seen because `dev-cycle.sh` runs under `set -euo pipefail`, which the `ges_run` subshell inherits. In `ges_at` the loop ends on `[[ -z "$GES_OUT" ]] || return 0`. When neither file holds the entry, the last status is that true test, so it returns 0 with `GES_OUT` empty (`:164-165`).

**Evidence:** `scripts/lib/git-exec-state.sh:156-165`, `scripts/dev-cycle.sh:115`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "ges_filed: the entry as filed ... as the newest commit on the default branch that holds it while none of its parents does holds it (git log -S lists the commits that change how many lines hold "### ID"). 1 with GES_WHY when no commit files it or a read fails. So an entry re-filed, or moved in two commits, counts from its newest filing."

**Location:** `scripts/lib/git-exec-state.sh:166-168`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** As Claim 8 for the selection. Covers the failure exits and the newest-filing consequence. Does not cover clock-skewed histories.

The failure exits are as stated: `GES_WHY="the default branch's history of the questions files could not be read"`, `"the parents of ${c:0:12} could not be listed"`, and `GES_WHY="no commit on the default branch files $GES_ID"; return 1` (`:171-177`). Re-filing counting from the newest filing is tested at `test/scripts/git-exec-state.bats:139-142` (passed), and the one-commit archive move at `:148-150` (passed). The "lines hold" parenthetical is pickaxe's occurrence count of a substring that `#### ID` and `### ID0...` headings also contain, with merges not diffed (probe P7). The newest filing is therefore the newest among the commits pickaxe lists.

**Evidence:** `scripts/lib/git-exec-state.sh:169-178`, `.../fc/probe.log` (P7), `.../fc/bats-git-exec-state.log`
**Legibility-target:** for-author

---

## Claim 28a: "ges_files ID: the first answers-file line on main GES_FILE_AWK flags, as "PATH:LINE" (exit 0); exit 1 when none does; exit 2, printing why, when a file cannot be read. Every answers file, with no Opened: window: a line can only decline." / ges_baseline: "check_answer's conflict rows (17 to 19: two sources reading different options) go on to that reading."

**Location:** `scripts/lib/git-exec-state.sh:179-180`, `:195-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three exits of `ges_files`, and that the two `case` patterns admit exactly the skip lines of rows 17 to 19. Does not establish that a future rewording of those rows keeps matching (it would then refuse, the safe side).

Exit 2 paths: `answers_index || { echo "$ANS_WHY"; return 2; }`, any `ANS_BAD` (`:182-183`), a failed listing (`:184`) and a failed `main_file` (`:187`). Exit 0 prints `printf '%s:%s\n' "$p" "$FILE_OUT"` (`:188`). There is no date filter. `check_answer`'s table gives row 17 `skip ID: SRC reads R1 but P:L reads R`, row 18 `skip ID: its entry in W reads H but P:L, a bare ID: line, has HINT on its next line` and row 19 `skip ID: its entry in W reads H but SRC reads R1` (`scripts/lib/dev-cycle-read.sh:1360-1362`). These match `"skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*` and `"skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*` (`scripts/lib/git-exec-state.sh:206-207`). Row 20's "records" does not match. The bats case `obj 'Q-001: [2]' 1  # an option against the entry's seen declines, not refuses` passed.

**Evidence:** `scripts/lib/git-exec-state.sh:181-191`, `:200-209`, `scripts/lib/dev-cycle-read.sh:1360-1362` (check_answer's table rows 17-19), `test/scripts/git-exec-state.bats:159`
**Legibility-target:** for-orchestrator-synthesis

## Claim 28b: "write the baseline only when entry ID is ANSWERED ..., a line was added ..., and its one hash line is the current hash"

**Location:** `scripts/lib/git-exec-state.sh:192-195`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hash-line count. The other conditions in this sentence are Claims 24 to 28a.

`hs="$(sed -n 's/^H\t//p' <<<"$a" | sort -u)"` (`:227`) deduplicates. Two identical hash lines were accepted in probe P5 (`baseline written: ...`). Precise version: "its hash lines carry one hash, the current one".

**Evidence:** `scripts/lib/git-exec-state.sh:227-232`, `.../fc/probe.log` (P5)
**Legibility-target:** for-author

---

## Claim 29: "ges_run FUNCTION ARG: ... both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:237`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set -u death path. Does not claim set -e acts there: the subshell is the left side of `||`, so errexit is inert inside it, and the comment names only set -u.

The bats case "a local's declaration renamed: the scan dies under set -u" printed `NOT checked** — the check stopped before it finished` and passed (`test/scripts/git-exec-state.bats:228-230`). Every `ges_baseline` and `ges_section` exit is a `return` after an `echo`, so status 0.

**Evidence:** `scripts/lib/git-exec-state.sh:237-240`, `test/scripts/git-exec-state.bats:228-230`, `.../fc/bats-git-exec-state.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: "The baseline mode accepts only when every non-blank line added to the entry since the commit that filed it reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`), and so does every answers-file line naming the ID: record the answer as one such line, change no filed line but the Status, and file a rewrite as a new entry"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence against `GES_ADDED_AWK`, `GES_FILE_AWK` and `ges_baseline`. Does not check the surrounding when-to-run and when-to-file instructions, which are procedure, not code claims.

The entry half matches (Claims 5, 11, 24). The answers-file half omits continuation lines. `GES_FILE_AWK` also declines on any non-blank line that follows a line naming the ID, up to a blank line or a line starting with a question ID (`scripts/lib/git-exec-state.sh:150-152`). Probe P8 (`Q-001: seen` followed by `**Q-002:** yes`) declined at line 2. "Only when" also leaves out the requirement of at least one added line (`declined: no line added ...`), though "record the answer as one such line" covers it in practice. Precise version: "... and so does every answers-file line naming the ID or continuing one (the lines below it up to a blank line or another question's ID)".

**Evidence:** `skills/dev-cycle/SKILL.md:445-448`, `scripts/lib/git-exec-state.sh:145-153`, `.../fc/probe.log` (P8)
**Legibility-target:** for-author

---

## Claim 31: "So a day's file holds iterations past UTC midnight, because the file takes the local date and the branch name UTC: find a block by its local date, not its branch's"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the claim under this deployment's zone and the sign of the effect in general. Does not cover the other steps that read records by date.

The mechanism is stated two lines up: `(`date +%F`, local time; the branch name's DATE-HHMM is UTC)` (`skills/dev-cycle/SKILL.md:1263`). The container's zone is `TZ=America/Los_Angeles` (PST −0800), and main's `docs/working/cycles/cycle-2026-12-09.md` holds `Branch: chore/dev-cycle-2026-12-10-0445`, `-0543`, `-0647` and `-0649`, so the claim holds here. The direction depends on the zone: in a zone ahead of UTC, a local day's file holds iterations from before UTC midnight (branches dated the previous UTC day), not past it. In UTC it holds neither. The instruction that follows ("find a block by its local date") is right in every zone. Precise version: "a day's file can hold iterations whose branch carries another UTC date (past UTC midnight here, west of UTC)".

**Evidence:** `skills/dev-cycle/SKILL.md:1262-1269`, main's `docs/working/cycles/cycle-2026-12-09.md` (Branch lines 901-1038)
**Legibility-target:** for-author

---

## Claim 32: "Copies every path that feat/git-exec-state-c2 at 82c52102... changes against the default branch, as they stand there ... For the six paths the default branch changed since the branch point (...) the branch's own diff from the merge base e9e38cce was applied instead (git apply -3, all clean), keeping main's later changes."

**Location:** commit c0072034 message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 4.

The 57 copied blobs are identical to 82c52102's. The six three-way replays have no conflicts and match c0072034 byte for byte (inline `git merge-file` run).

**Evidence:** inline run (Claim 4)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 33: "The filing commit is the newest commit on the default branch that holds the entry while none of its parents does (git log -S on the heading). Answers-file lines naming the ID (Unicode hyphens folded) or continuing one decline unless they read the same."

**Location:** commit 3797b4fa message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claims 8 and 6: selection among pickaxe's list, and a fixed fold list.

Same qualifiers as Claims 8 and 22b. Pickaxe counts substring occurrences and skips merges (P7). Only the listed hyphen code points fold; a U+00AD-keyed objection was not read (P3).

**Evidence:** `scripts/lib/git-exec-state.sh:117`, `:166-178`, `.../fc/probe.log` (P3, P7)
**Legibility-target:** for-author

---

## Claim 34: "ges_objection, GES_SEEN_OPT/GES_SEEN_AWK and the LABEL_AWK refactor of ANSWER_AWK go; main's ANSWER_AWK is restored."

**Location:** commit 3797b4fa message
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** As Claim 10.

`scripts/lib/dev-cycle-read.sh` differs from main only in the GATE_CODE comment and regex, and the four names do not occur in code.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1055-1064`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 35: "Tests: every A19 example, "seen, but revert it", an earlier-commit objection, a rewritten filed line, archive moves."

**Location:** commit 3797b4fa message
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which A19 examples (rubric `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:36`) appear in `test/scripts/git-exec-state.bats`. Does not dispute the other listed tests, which exist and pass. Does not establish a behaviour gap: the untested shapes decline when run.

A19 lists twelve in-entry shapes and two answers-file shapes. The test's loop holds five of the entry shapes: `'1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.'` and `'| Answer | [2] |'` (`test/scripts/git-exec-state.bats:127-128`). It also holds both answers-file shapes (`:164-165`). Missing: `- [ ] Answer: [2]`, `**Answer** [2]`, `Answered on 12-9: [2]`, `**Answers:** [2]`, `**Owner answer:** [2]`, `~~Answer: [2]~~`, `- **Answering "x" (date):** [2]`. probe2 ran all seven against the branch, and each printed `declined: Q-001's answer at docs/working/questions.md:8, ...`, so the rule handles them by construction (any non-ok added line declines). The test file's own comment is accurate: "The A19 shapes ..., F2's "seen, but", and others" (`:126`). Matches the logged test-tally class ("All 85 tests ...", "mode1-equiv 33"): a coverage statement taken as complete without counting.

**Evidence:** `test/scripts/git-exec-state.bats:124-166`, `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:36`, `.../fc/probe2.log`
**Legibility-target:** for-author

---

## Claim 36: "Size: 694 code lines against main"

**Location:** commit 3797b4fa message
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 13.

The stated command gives 697 at 3797b4fa: 636 added and 61 removed, with `refs/heads/main` at 4d7dacc0, the branch's base.

**Evidence:** inline numstat run (Claim 13)
**Legibility-target:** for-author

---

## Claims Requiring Attention

### Incorrect
- **Claim 15** (`docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7`): the failure-pattern grep matches 33 lines (32 at 82c52102 and e9e38cce), not 26. Correct the count.
- **Claim 35** (commit 3797b4fa message): "Tests: every A19 example". The bats file holds 5 of A19's 12 in-entry shapes. The 7 missing ones decline when executed, but they are not tested. Add them to the loop at `test/scripts/git-exec-state.bats:127-128`, or say "five A19 entry shapes".

### Stale
- None.

### Mostly Accurate
- **Claim 6 / 22b / 33** (`research-2026-12-07...md:177`, `scripts/lib/git-exec-state.sh:111-112`, 3797b4fa): "a Unicode hyphen or minus" folds only U+2010 to U+2015, U+2212, U+FE58, U+FE63 and U+FF0D. A U+00AD-keyed objection is not read (baseline written, probe P3).
- **Claim 7 / 28b** (`research-2026-12-07...md:178`, `scripts/lib/git-exec-state.sh:194-195`): "one hash line". Identical duplicate hash lines are accepted (`sort -u`), so say "its hash lines carry one hash".
- **Claim 8 / 27 / 33** (`research-2026-12-07...md:186`, `scripts/lib/git-exec-state.sh:166-168`): pickaxe counts substring occurrences (`#### ID` and `### ID0` count too) and skips merges. The "newest filing" is the newest among the commits it lists.
- **Claim 12** (`research-2026-12-07...md:199`): "a CR refuses". A CRLF filing file does not refuse (trailing CR stripped first, as main's reader does). Only a CR inside a line refuses.
- **Claim 13 / 36** (`research-2026-12-07...md:212`, 3797b4fa): size is 697 by the stated command, not 694. The conclusion (under ~800) holds.
- **Claim 17** (`research-2026-12-09...md:17`, `:20`): "(tested: the A19 examples ...)" covers five entry shapes. "A read fault refuses" in the filing lookup has no test.
- **Claim 23b** (`scripts/lib/git-exec-state.sh:122`): "nothing when FILE holds no entry ID" holds only for a readable file. Odd or unbalanced is printed regardless.
- **Claim 24b** (`scripts/lib/git-exec-state.sh:132-134`): "ok when a line was added" should be "a non-blank line". Blank-only additions print nothing.
- **Claim 30** (`skills/dev-cycle/SKILL.md:447`): the 7c accept sentence omits answers-file continuation lines, which also decline unless they read ok.
- **Claim 31** (`skills/dev-cycle/SKILL.md:1268`): "past UTC midnight" holds only for zones behind UTC (true here, America/Los_Angeles). East of UTC it is before UTC midnight.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at docs/reviews/code-fact-check-report.md in that worktree (first line "Commit: <HEAD short sha>", header field "**Replication:** k=1 (loop pass, decision 031)"), structured per the skill, with a Goal-Alignment Note.
- Answered: yes. All six claim groups in the brief were checked, most of them executed: the bats suite (12/12), nine scratch-repo probes, an A19-shape probe and an old-against-new scan comparison.
- Out of scope: `docs/reviews/` (the predecessor's copied records). The research doc's unedited C2-era prose (sections 1 to 5, the two pre-mortems, "For the dev cycle") was spot-checked only (its failure-pattern grep count of 7 holds at e9e38cce). The host checks the research doc names (container `stat` of the staged files, a `cc-isolated` launch) need the host. The orchestrator test pinning SKILL.md's GATE_CODE copy was not re-run.
- Escalate: the hallucination-pattern log was not appended to, because this pass may write only this report. Claim 15 (a measured count absent from its artifact) and Claim 35 (a coverage statement taken as complete) fit the log's existing classes, so the orchestrator may want to append them.
- Decisions I made: I graded the CR and size mismatches Mostly accurate rather than Incorrect, because their practical conclusions hold and a reader acting on them is not harmed. I graded "Tests: every A19 example" Incorrect, because a reviewer would skip the untested shapes on its word.
