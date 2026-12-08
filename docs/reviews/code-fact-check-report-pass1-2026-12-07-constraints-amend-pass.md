Commit: 4b3512c0

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass`)
**Scope:** branch diff `git diff main...HEAD` (merge base e9e38cce): the one new file `docs/working/research-2026-12-07-constraints-amend-pass.md`, plus the commit message of 4b3512c0
**Checked:** 2026-12-07
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 40
**Summary:** 32 verified, 5 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim below matches a logged pattern (this diff is a citation-heavy prose doc, not code naming symbols). Legibility-target names who reads the claim: `owner` (the question and the copy-ready block), `cycle` (the dev cycle acting on "For the dev cycle"), `reviewer` (evidence sections).

Executed-claim provenance: commands ran in `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass` at about 2026-12-08T00:40Z (2026-12-07 local); captured output is in the scratch dir `/tmp/claude-1000/s/138577515640/scratchpad/2026-12-07-constraints-amend-pass/fc1/` (`parse.txt`, `diff.txt`, `rg-ids.txt`, `fp-grep.txt`), not under `docs/reviews/execution-logs/`, because this pass may write only this report.

---

## Claim 1: "The baseline is `docs/constraints.md` at e9e38cce, revision 3, committed by the owner in 2620b419 on 2026-10-19 with no agent co-author. It parses: `constraints ok 4-hard 10-soft: docs/constraints.md (draft)`"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:6`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the commit, date, author, absence of a trailer, that no later commit touched the file, and the parser's output; does not establish what "revision 3" was built from (Claim 2).

`git log -- docs/constraints.md` lists only `2620b419a magfrump 2026-10-19 Project constraints doc` and `83b653d21 ... 2026-10-15`; `git show -s --format=%B 2620b419` prints only `Project constraints doc` (no `Co-Authored-By`). `docs/working/constraints-draft-2026-10-19.md:5` says "This draft is revision 3". Command `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/constraints.md` printed `constraints ok 4-hard 10-soft: docs/constraints.md (draft)`, exit 0.

**Evidence:** `docs/working/constraints-draft-2026-10-19.md:5`; `git log -- docs/constraints.md`; `git show -s 2620b419`

---

## Claim 2: "Revision 3 was built from decision records, log rows 1-73, DD docs, answers files up to 2026-10-16, the questions archive to its line 3459 and three loop research docs ... the owner answered its four calls keep-as-is (Q-281 to Q-284, [1] each, 2026-11-13)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the cited draft lines and the four archive entries; does not establish the draft's own count of answers files (it says 16; 15 `answers-*` files existed at 2620b419, a pre-existing discrepancy outside this diff).

`constraints-draft-2026-10-19.md:5`: "That revision came from decision records, log rows 1–72 and DD docs ... This run reads those, plus log row 73 and how the three build loops since 10-17 used the doc"; `:9`: "`docs/working/questions-archive.md`, lines 1–1702 and 1703–3459"; `:12` spot-checks `answers-10-16-26.txt`, and `git ls-tree 2620b419 docs/human-author/` shows no answers file after 10-16. Each of Q-281..Q-284 in the archive carries `**Answered:** [1] (owner, in session 2026-11-13: "Q-281: [1], Q-282: [1], Q-283: [1], Q-284: [1]")`.

**Evidence:** `docs/working/constraints-draft-2026-10-19.md:5-12`; `docs/working/questions-archive.md` entries Q-281..Q-284

---

## Claim 3: "`answers-12-7-26.txt` (blame: ead0dfff, by the owner, no co-author trailer)"; ":3-4 ('Q-424: [2]' / 'I may want to adjust the constraint to prioritize re-using code more often')"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:12`, `:56`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers lines 1-4 of the answers file and commit ead0dfff's body; does not establish who typed the commit beyond its author field and missing trailer (the same author name appears on agent commits, which carry a trailer).

`git blame` attributes lines 1-8 to `ead0dfff (magfrump 2026-12-07 16:12:21 -0800)`; the commit body is the single word `answers` with no `Co-Authored-By`. The file reads `1 Q-422: [3]` / `3 Q-424: [2]` / `4 I may want to adjust the constraint to prioritize re-using code more often.`

**Evidence:** `docs/human-author/answers-12-7-26.txt:1-4`; `git show -s ead0dfff`

---

## Claim 4: "The proposed block adds one sentence (about 45 words) to the S3 line"; option [2] "about 12 words per prompt"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:13`, `:179-180`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers `wc -w` of the two sentences as written; does not establish token counts.

`wc -w` on the added S3 sentence ("Where reuse and the S8 line pull apart, ... easier to revert.") gives 39, and on option [2]'s "It outranks the S8 line where the two pull apart." gives 10. Precise version: about 40 words and about 10 words. The direction (one sentence, small cost) is right.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:36`, `:180`; command `echo "<sentence>" | wc -w` (output 39 and 10, run inline)

---

## Claim 5: "Failure-pattern grep: no matches found ... (only the file's own 'reuse a category' guidance matched)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:15-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers both greps as quoted, run on the branch; does not establish that no failure pattern is relevant under other keywords.

The first `rg` printed nothing; the second matched only `docs/failure-patterns.md:34` "Reuse an existing category when it fits..." and `:52` "reuse one rather than coining a new". Command cwd as above, exit 0; output in `fp-grep.txt`.

**Evidence:** `docs/failure-patterns.md:34`, `:52`; `/tmp/claude-1000/s/138577515640/scratchpad/2026-12-07-constraints-amend-pass/fc1/fp-grep.txt`

---

## Claim 6: "The copy-ready block below is the whole file as this pass proposes it"; "One changed line; the block above is the file with it applied" (and the ```diff fence)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:3`, `:20-43`, `:47-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers byte equality of lines 20-43 with `git show e9e38cce:docs/constraints.md` except line 17 (S3), and equality of the `+S3` fence line with block line 36 (`cmp`); does not establish anything about the trailing-newline difference beyond noting it (main's file has none; harmless for a paste).

`diff main-constraints.md block.txt` reports `17c17` (the S3 line, old vs new) and `24c24` only for `\ No newline at end of file`. The fence's `-S3:` line equals main's line 17, and `cmp` of the `+S3:` line (sans `+`) with block line 36 printed `plus-matches`. Exit codes: diff 1 (differences found, as expected), cmp 0. Output in `diff.txt`.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:36`, `:50-51`; `/tmp/claude-1000/s/138577515640/scratchpad/2026-12-07-constraints-amend-pass/fc1/diff.txt`

---

## Claim 7: the git exec-state design "picked C1, a new library, over C2, reuse of `devcontainer-config/cc-exit-scan.sh`, on the S8 line as tiebreaker (`...git-hooks-config-writes-design.md:188`, 'Tiebreaker: S8, a small dependency-free unit ...'); C1 then reached the review cap with three reds, all in its walk of submodule and worktree git dirs, which the reused scan already covers (Q-424's entry, `docs/working/questions.md:78-114`, option [2] ...)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:56`, `:101`, `:175`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the design doc's C1/C2 section (`:175-188`, read through `:195`) and the Q-424 entry in full (`:78-114`); does not establish whether C2 would actually have avoided the three reds (that is the C2 loop's work).

`git-hooks-config-writes-design.md:188`: "**Tentative pick: C1**, by Path C. Tiebreaker: S8, a small dependency-free unit that one `git revert` undoes and that leaves the image build and the host tools alone." `:181`: "**C2, reuse `cc-exit-scan.sh`'s `git_exec_snapshot` and `git_exit_scan`**". `questions.md:90`: "| **[2] abandon C1 for C2** | Drop the new library and reuse `cc-exit-scan.sh`, which already walks submodules and worktrees |". The reds at `:105-107` are R5 "the scan of submodule git dirs ...", R6 "when the worktrees/ or modules/ dir sits under a dir that cannot be searched", R7 "... ignore different worktree records". "Three reds" and "review cap" match `:85` "stopped there with three red findings open".

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:175-195`; `docs/working/questions.md:78-114`

---

## Claim 8: "`constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`, exit 0. The ID-like line starts ... are the block's fourteen lines and one `-S3:` line inside the diff fence"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:60-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the installed parser's output and exit status on this exact file at 4b3512c0, and the `rg` line list; does not establish how the parser skips the fence (not read).

Command `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/working/research-2026-12-07-constraints-amend-pass.md`, cwd the worktree, 2026-12-08T00:40:22Z: output `constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`, exit 0. The quoted `rg` matched lines 22, 25, 28, 31, 34-43 (fourteen) and `50:-S3:`; the `+S3:` line does not match because `+` is outside `[-*> ]`.

**Evidence:** `/tmp/claude-1000/s/138577515640/scratchpad/2026-12-07-constraints-amend-pass/fc1/parse.txt`, `/tmp/claude-1000/s/138577515640/scratchpad/2026-12-07-constraints-amend-pass/fc1/rg-ids.txt`

---

## Claim 9: "step 4 of `skills/dev-cycle/SKILL.md`: 'a soft constraint that pruned an option, and a constraint not in the file that decided the pick'"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:66`, `:197`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the quote and its step; does not establish how often the check runs.

`skills/dev-cycle/SKILL.md:688-689`: "Two things are findings: a soft constraint that pruned an option, and a constraint not in the file that decided the pick." The paragraph (`:685-691`) sits under `### 4. Claim spot-check` (`:659`).

**Evidence:** `skills/dev-cycle/SKILL.md:659`, `:685-691`

---

## Claim 10: f6d555d8 row: "option B pruned on 'nothing writes outside the health checkout', a rule in no constraint line ... its source is the brief"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:70`, `:118`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the cited line, its constraint list at `:28`, the brief's existence and that merge f6d555d8 added the record; does not re-derive the "decision-local" judgment.

`research-2026-11-20-health-checkout-prep.md:38`: "**B is out**: it fails the brief's \"nothing writes outside the health checkout\""; `:28` lists it as "the brief's own". `docs/working/briefs/closed/2026-11-20-health-checkout-prep.md` exists; `git diff f6d555d8^1 f6d555d8` includes the record.

**Evidence:** `docs/working/research-2026-11-20-health-checkout-prep.md:28-41`; roadmap at e9e38cce `:198-202`

---

## Claim 11: 58efb632 row: option [3] "puts skill behaviour in the harness (S3)"; "Q-332 was answered 'drop' once the regeneration ran in the sandbox"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:71`, `:119`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the cited table and the Q-332 archive entry; does not establish that [3] would have lost without S3 beyond the record's own "Same 23-report cost".

`report-findings-f8-f12.md:30`: "(Q-332 keeps the full fact-check regeneration for the host)"; `:31`: "Same 23-report cost (runner hash), and puts skill behaviour in the harness (S3)"; `:33` "[1] dominates (Path A)". Archive Q-332: `Q-332: drop`, and its update: "the regeneration loop (merged 4f1e4150) ran fact-check's 23 fixtures in the sandbox ... so the host is not needed".

**Evidence:** `docs/working/research-2026-11-20-report-findings-f8-f12.md:25-33`; `docs/working/questions-archive.md` entry Q-332

---

## Claim 12: 7df8055c row: option D fails "the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit" — "false alarm: the brief's goal pruned it"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:72`, `:101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the quote and the Path A reasoning at `:26`; does not establish the brief's wording itself.

`research-2026-11-23-board-split.md:24`: "| D. collection in python3, JSON out | rewrite the reader | the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit |"; `:26`: "D is a rewrite."

**Evidence:** `docs/working/research-2026-11-23-board-split.md:19-28`

---

## Claim 13: 42e61464 row: "[6] pruned on the S1 line alone ('would ask for a trailer on all of them or stop them'); [8] on the S3 and S8 lines"; [8] is "a second mechanism that still has to find the directory"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:73`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the "Pruned" paragraph and its constraint list (`:110-124`); does not establish the label-only judgment beyond the record's own reason.

`live-verify-gate-outside-repo-test.md:122`: "[6]: every build-loop commit names another directory, so it would ask for a trailer on all of them or stop them (S1). ... [8]: a second mechanism that still has to find the directory (S3, S8)."

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:110-124`

---

## Claim 14: 044545c3 row: "[10] 'fails its C1 and C3, and repo S10'" — false alarm, two brief hard lines

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the quote; does not establish that the carried C1 and C3 were hard lines in the earlier unit (the record says "carried from the earlier unit's design choice 1" without restating their hardness).

`guides-paste-check-test.md:167`: "[10]: [carried from the earlier unit's design choice 1: fails its C1 and C3, and repo S10]."

**Evidence:** `docs/working/research-2026-11-25-guides-paste-check-test.md:165-167`

---

## Claim 15: 8a9f9a84 row: design choice 3 "[10] 'pruned: S8', [8] partly S2; design choice 1: [13] on a brief line and S10 ... in choice 3, [7] is ✓ in every column (`:343`) ... [13] also fails brief line C5"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers both match-and-prune tables in full (`:86-100`, `:335-346`) and the section headings; does not establish that C5 came from the brief (the record marks it only "(hard)").

`:343`: "| 7 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | survives |"; `:344`: "pruned: a dispatch per brief (S2), and an estimate is a judgment"; `:346`: "| 10 | ... | pruned: S8 |"; `:100`: "| 13 | ✓ | ✓ | ✓ | ✓ | ⚠ | ✗ | ✓ | ~ | ⚠ | ... | pruned: C5 and S10 |". `:48` heads design choice 1 and `:304` design choice 3.

**Evidence:** `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:48`, `:76`, `:86-100`, `:304`, `:335-346`

---

## Claim 16: f0726391 row: "label only: (9) is the pick (4) plus 26 noisy lines (`:56-61`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:76`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers D1's candidate list and table (`:51-66`); does not establish the label-only judgment's alternative reading.

`:51` defines (9) as "git's block, with the looser matches printed as a second class of line", not (4) with extra lines; its table row `:61` is "| (9) two classes of line | 0 and 26 | pruned: 26 lines nobody acts on (S10) |", and (4) at `:58` gives "0 | kept". The output equivalence (0 lines in the main class, as (4)) holds; the mechanism is git's trailer block plus a looser second class. Precise version: "(9) gives the pick's zero lines plus 26 second-class lines". The table at `:55-64` spans past the cited `:56-61`.

**Evidence:** `docs/working/research-2026-11-26-live-verify-trailer-scan.md:51-66`

---

## Claim 17: e4977f85 row: "option 4 pruned on the S10 line, option 5 on the S2 line" (`:44, 54`); "option 4 leaves the owner's choice 'never acted on' (`:52`), option 5 'the loop cannot answer it anyway'"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:77`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers both design choices in "Design choices" (`:33-54`) and the roadmap record at e9e38cce `:238`; does not re-judge either prune.

The two options come from two different design choices. `:44` (choice "A loop's tentative-pick question"): "Pruned: 4 makes a finished merge wait on the user ... (S10); 5 spends a dispatch per question (S2) and the loop cannot answer it anyway." `:54` (choice "What [4] does"): "Pruned: ... 4 (S10), 5 (the owner's words)", with `:52` "4. Leave [4] `unrecognized` ...: the owner's choice is never acted on (S10)." So option 5 pruned on S2 is choice A's option 5 while the quoted "never acted on" option 4 is choice B's. The roadmap record (`:238`) puts both under "What [4] does", where option 5 was pruned on the owner's words; the amend doc carries that mix. The label-only verdict holds for each option read in its own choice. Precise version: name the choice for each option.

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:33-54`; `docs/roadmap.md:238` at e9e38cce

---

## Claim 18: "(Q-424) ... not a drift-check flag: the S8 line tiebroke C1 over C2 against the S3 line — changed the pick, and the owner then overruled it (Q-424 [2])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:78`, `:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the tiebreak text, C1's "against S3" note and the owner's answer; does not establish that the roadmap Idea omits it (not a drift flag) beyond its absence from `docs/roadmap.md:178-239`.

`git-hooks-config-writes-design.md:179`: "It is a second implementation of what `git_exec_snapshot` does on the host, against S3."; `:188` (Claim 7); `answers-12-7-26.txt:3` "Q-424: [2]". The roadmap block `:178-239` names no git-hooks design record.

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:177-188`; `docs/human-author/answers-12-7-26.txt:3`

---

## Claim 19: "Of the eight flagged records, none had its outcome changed by a soft line. Six are label only and two false alarms, the same split the 2026-11-11 audit found in six earlier records. One record (f6d555d8) was decided by a rule outside the file"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:82`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the count against the doc's own table (`:70-77`) and the 2026-11-11 audit's case verdicts; does not challenge the "none changed an outcome" half, which holds.

The doc's own table gives: unwritten rule decided, f6d555d8 (`:70`); label only, 58efb632, 42e61464, 8a9f9a84, f0726391, e4977f85 (`:71`, `:73`, `:75-77`), five; false alarm, 7df8055c and 044545c3 (`:72`, `:74`), two. 6 + 2 + 1 = 9 records against the eight it counts. Correct: five label only, two false alarms, one unwritten rule. The "same split" is also not the audit's: `research-2026-11-11-constraint-drift-audit.md:66-70` reads "One real drift: an unwritten rule decided a pick (case 1)" and "Four 'pruned on a soft line' flags were wording", with false alarms in cases 4, 5 and 6 (`:52`, `:57`, `:62`). Both runs share the same shape (one unwritten rule, the rest wording, no changed pick), but not the same counts.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:70-77`; `docs/working/research-2026-11-11-constraint-drift-audit.md:27-70`

---

## Claim 20: "The S8 line is the usual tiebreaker in Path C picks: it also broke ties in `...sandbox-return-research.md:76` ('tiebreaker: S8, one helper versus a multi-unit rewrite') and `...approval-carries-to-unchanged-tip.md:109` ('the tiebreaker is S8 and S5'), neither against reuse"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers both quotes and what each tie was between; does not establish "usual" across all Path C records (two plus Q-424 are cited).

`sandbox-return-research.md:76`: "**Path C (tentative pick: 1C′; tiebreaker: S8, one helper versus a multi-unit rewrite).**" (1C′ vs 1B′, separate clones; no reuse option). `approval-carries...md:109`: "No stated preference settles this, so the tiebreaker is S8 and S5 (smaller units first; value in real use)" (candidate 7 now vs 6 later).

**Evidence:** `docs/working/research-2026-11-12-sandbox-return-research.md:70-78`; `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:104-109`

---

## Claim 21: "its step 3 says 'Discard anything with ⚠ on a hard constraint or mostly ✗ across the board' (`workflows/divergent-design.md:172`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:84`, `:189`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle
**Scope:** Covers the quote and its step (`### 3. Match and prune`, `:158`) read through `:180`; does not establish how loops apply it.

`workflows/divergent-design.md:172`: "... Discard anything with ⚠ on a hard constraint or mostly ✗ across the board."

**Evidence:** `workflows/divergent-design.md:158-180`

---

## Claim 22: the prohibition-shaped clauses: "S10 owner-wait clause (e4977f85, as in 546788f2 on 2026-11-11), the S1 ... clause (42e61464) and the S2 dispatch clause (e4977f85, 8a9f9a84) ... The owner kept the S10 and S8 clauses as they are on 2026-11-13 (Q-282 [1], Q-283 [1])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:85`, `:122`, `:166`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the cited records and archive entries; does not establish that no other record used these clauses as prohibitions.

e4977f85 (`one-decision-entries.md:44`, S10 and S2), 8a9f9a84 (`owner-facing-fixes.md:344`, S2), 42e61464 (`:122`, S1). The 11-11 audit case 4 (546788f2): "The S10 clause 'no merge or loop that waits on the user's manual action ...' is worded as a prohibition" (`drift-audit.md:53`). Archive Q-282 is "Call B ... the 500-plus-line files" clause of S8 and Q-283 the S10 clause; both `**Answered:** [1]` 2026-11-13.

**Evidence:** `docs/working/research-2026-11-11-constraint-drift-audit.md:48-53`, `:121-133`; `docs/working/questions-archive.md` entries Q-282, Q-283

---

## Claim 23: "no S1 wording for other authors (Q-422 [3], `docs/human-author/answers-12-7-26.txt:1`)"; "the owner chose [3], never in this repo"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:91`, `:120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the answer line and option [3]'s text; does not establish when the cycle records the answer in the entry (still `Status: OPEN` at HEAD).

`answers-12-7-26.txt:1`: "Q-422: [3]"; `questions.md` Q-422: "| **[3] Never in this repo** | Each repo's own `docs/constraints.md` carries it |".

**Evidence:** `docs/human-author/answers-12-7-26.txt:1`; `docs/working/questions.md` entry Q-422

---

## Claim 24: "'remove every restriction without a specific, in-scope threat' ... log rows 79-83, `docs/decisions/log.md:102-106` (owner 2026-11-01, transcribed)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the line-to-row mapping and row 79's quote; does not establish that rows 80-83 each cite the same owner words (they are related amendments).

`log.md:102` is row 79, ending "| The owner, 2026-11-01: remove every restriction without a specific, in-scope threat; S1 puts a hostile same-uid writer out of scope."; `:106` is row 83.

**Evidence:** `docs/decisions/log.md:102-106`

---

## Claim 25: "the review tier is not cut for small units ... log row 90, `docs/decisions/log.md:113` (Q-384 [1])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:124`, `:160`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers row 90's text; does not verify the "enforced by the gate's rubric line" half.

`log.md:113`, row 90: "Build loops review every pass with the code-review skill ... The one-reviewer pass ... is not the rule, for small units either." Rationale: "Owner, in session 2026-11-26, answering Q-384: \"[1] and run full review-fix-loops ...\"".

**Evidence:** `docs/decisions/log.md:113`

---

## Claim 26: "convention changes ship with migrations | practice, enforced by `scripts/lib/migrations.sh` | `docs/human-author/feedback-10-29-26.txt:3`; log row 78"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:125`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the feedback line, the script's existence and that row 78 ships a migration; does not establish that migrations.sh enforces the rule for every convention change.

`feedback-10-29-26.txt:3`: "When conventions change, especially questions.md or roadmap.md formatting, we also need migration instructions". Row 78 (`log.md:101`) is one instance: "Other repos migrate with `mig failure-patterns-out-of-thoughts`". `scripts/lib/migrations.sh` exists.

**Evidence:** `docs/human-author/feedback-10-29-26.txt:3`; `docs/decisions/log.md:101`

---

## Claim 27: "act now when cheap and measure in parallel | narrows the S7 line once; one decision | `answers-11-11-26.txt:16`; log row 89"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:128`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the answer line and row 89; does not judge whether it "narrows S7".

`answers-11-11-26.txt:15-16`: "Q-270:" / "[2] seems low cost to do now, but agreed that [4] is warranted as well." Row 89 (`log.md:112`): "The owner answered Q-270 [2] on 2026-11-11 ... Q-270's [4], the token count, ran too".

**Evidence:** `docs/human-author/answers-11-11-26.txt:15-16`; `docs/decisions/log.md:112`

---

## Claim 28: "The H2 line has an owner-granted exception it does not state ... (Q-272 [1] 'to start'; log row 87, `docs/decisions/log.md:110`, 'It is not written into `docs/constraints.md`') ... Its return question, Q-278, was withdrawn on 2026-11-18 to be rewritten, so no wording is proposed here: writing the exception in would settle what that rewrite is meant to ask"; and "goes with the rewrite of Q-278"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:132`, `:190`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle
**Scope:** Covers row 87, the Q-278 and Q-300 archive entries and watch Q-301; does not establish whether the watch's condition has fired.

Row 87 (`log.md:110`) matches: "a provisional exception to hard constraint H2 ... granted by the owner as Q-272 [1] \"to start\". It is not written into `docs/constraints.md`." But the rewrite is done, not pending. Archive Q-278: "**Not answered: to be rewritten (owner, 2026-11-18).** ... **Rewritten 2026-11-18 as fyi Q-300 (withdrawn: no answer changes anything today) and watch Q-301**". Q-300 is answered `seen`, and `watching.md:85` holds `### Q-301 · test-confinement-fallback-reachable`, **Status:** OPEN: "Bring the test-confinement script's run-or-refuse question ... back to the owner once an answer could change what the script does." Precise version: the exception waits on watch Q-301 (the rewrite's outcome), not on a rewrite still to come.

**Evidence:** `docs/decisions/log.md:110`; `docs/working/questions-archive.md` entries Q-278, Q-300 (`:7544`); `docs/working/watching.md:85-91`

---

## Claim 29: S2's budget misread: "`...one-decision-entries.md:77`, 'S2's 30-line budget is for always-loaded context, and the skill loads only when the dev cycle runs'; `...owner-facing-fixes.md:728`"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers both quotes; does not count how many loops misapply it.

`one-decision-entries.md:77` ends with the exact quoted sentence. `owner-facing-fixes.md:728`: "(The matrix column is headed S2 for short: repo S2 itself is about agent dispatches and always-loaded context, which a skill's text is not ...)".

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:75-77`; `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:722-732`

---

## Claim 30: "the quarterly threat-model walkthrough (Q-340 [1], `docs/human-author/answers-11-20-26-2.txt:1`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:134`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the answer and entry title; does not establish the walkthrough's cadence beyond the entry's "quarterly".

`answers-11-20-26-2.txt:1`: "Q-340: [1]"; archive `### Q-340 · threat-model-walkthrough-after-t12`: "Should a quarterly threat-model walk-through ... come back".

**Evidence:** `docs/human-author/answers-11-20-26-2.txt:1`; `docs/working/questions-archive.md` entry Q-340

---

## Claim 31: "`docs/human-author/answers-11-20-26.txt:124-236` is an agent's audit report pasted into an author path"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the block boundaries; does not establish who pasted it.

`:124-126`: "Q-302:" / "```" / "Agent \"Audit mid-Sept to Oct rubrics\" finished · 9m 19s"; the fence closes at `:236`.

**Evidence:** `docs/human-author/answers-11-20-26.txt:124-236`

---

## Claim 32: Reader B's tally table and "The H3 and S11 lines decided nothing and pruned nothing in sixteen docs; the H3 line was cited as agreement ten times"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:140-155`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers that all sixteen listed docs exist and a keyword grep; does not establish any per-line count (the doc itself says "the reader's tally, not re-counted").

All sixteen docs listed at `:196` exist. `rg -c '\bH3\b'` finds H3 in 11 of the 16 (e.g. `code-review-every-pass.md:195` "D4 (hard, repo H3): hermetic tests", agreement-shaped). `\bS11\b` appears only in seed lists ("H1-H4, S1-S11", e.g. `board-feedback-research.md:65`) or `area-b-ask-habituation.md:103` "Seeded with ... S10 and S11", none of which decides a pick (paraphrased — no quote available because the claim is an absence across sixteen documents, read by grep only). Verifying "decided 7 / pruned 3" etc. needs a full re-read of sixteen design-choice sections.

**Evidence:** `docs/working/research-2026-11-26-code-review-every-pass.md:195`; `docs/working/research-2026-11-19-area-b-ask-habituation.md:103`; `docs/working/research-2026-11-20-board-feedback-research.md:65`

---

## Claim 33a: "reuse won twice (`...area-b-ask-habituation.md`, choice B2, growing `scripts/questions.sh` over a second parser; `...approval-carries-to-unchanged-tip.md`, no separate library)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:154`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the two cited cases; does not establish that S8 was explicitly weighed in the approval-carries case (it cites S3 only there).

`area-b-ask-habituation.md:156`: "[b] A `counts` subcommand in `scripts/questions.sh`. It reuses `parse_entries` ... (S3 ...) ... it grows a large file"; `:158`: "[d] A new `scripts/ask-counter.sh`. It is small and isolated (S8). But it holds a second parser"; `:163` "[d] duplicates the parser". `approval-carries...md:127`: "a separate `scripts/lib/` file would split the approval rule across two files (S3)."

**Evidence:** `docs/working/research-2026-11-19-area-b-ask-habituation.md:156-164`; `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:127`

---

## Claim 33b: "The S3 and S8 lines pulled apart three times ... So option [1] ... writes down what loops already do in most cases"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:154`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers nothing beyond the three named cases (Claims 7, 33a); does not establish that no other S3-vs-S8 conflict exists in the sixteen docs or outside them.

The total "three" is the reader's count over sixteen docs; confirming it needs the full re-read named in Claim 32 (paraphrased — no quote available because the claim is a count over documents not re-read in this pass).

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:140`, `:196`

---

## Claim 34: "'a loop's own report about itself is never a gate input' (... `...fact-check-policy-practice.md:181`) ... that record notes the H4 line does not name self-reports (`:345`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:157`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers both lines; does not verify "5 decisions".

`:181`: "C2, hard (repo H4 ...; this doc's reading is that a line a loop writes about its own review is not re-checkable in that sense)"; `:345`: "| A13 | Constraint H4 was paraphrased as covering self-reports, which it does not name |".

**Evidence:** `docs/working/research-2026-11-25-fact-check-policy-practice.md:178-183`, `:342-347`

---

## Claim 35: "'a new check never changes what existing artifacts mean' (4 decisions, e.g. `...code-review-every-pass.md:193`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:162`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the cited example; does not verify "4 decisions".

`:193`: "D2 (hard, brief criterion 5 and repo H4): no verdict changes, and a rubric from before the change reads as missing, not as an error."

**Evidence:** `docs/working/research-2026-11-26-code-review-every-pass.md:190-195`

---

## Claim 36: "`...approval-carries-to-unchanged-tip.md:170`, 'not one of the files S8 freezes, but it grows'"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:166`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the quote; does not verify "five docs argue" this.

`:170`: "`scripts/build-loop.sh` is not one of the files S8 freezes, but it grows; unit B should not grow it past the carry itself."

**Evidence:** `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:170`

---

## Claim 37: "The gate's git calls ran a repository's filter drivers, an H1 gap the git exec-state design recorded (`...:199-207`); it was fixed by the merge of `fix/gate-pin-filter-drivers` (999a9f3e), so nothing remains for this doc"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:167`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle
**Scope:** Covers the design doc's residual section (`:197-209`), merge 999a9f3e and the fix's research doc residuals; does not re-test the pins.

The gap is as recorded: `:199` "`HARDEN` pins no filter driver ... runs in five of the gate's git calls", `:207` "gate logic sourced from agent-writable config, which H1 forbids". 999a9f3e is "Merge branch 'fix/gate-pin-filter-drivers' (build-loop approved merge)", an ancestor of e9e38cce, and `scripts/build-loop.sh:1084` builds `GIT_CONFIG_KEY_$c=filter.${k#x}...` pins. But the fix pinned the read-only calls only, by design, and states residuals: `research-2026-12-03-gate-pin-filter-drivers.md` "## Residuals (stated, not closed)" includes "A filter still runs in the three write calls: land's `checkout-index` and `merge --ff-only` ... and the `worktree add`" and "Relocated submodule work tree ... is not pinned". Precise version: fixed for every gate verdict, with stated residuals; nothing for the constraints doc either way.

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:197-209`; `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:29-49`; `scripts/build-loop.sh:1044-1084`; `git show -s 999a9f3e`

---

## Claim 38: "Interim: [4]; `docs/constraints.md` is unchanged until you commit it, and the C2 build loop (brief `docs/working/briefs/2026-12-07-git-exec-state-c2.md`) already follows your Q-424 answer"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:184`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the brief's text and that the branch leaves `docs/constraints.md` untouched; does not establish the C2 loop's progress.

`briefs/2026-12-07-git-exec-state-c2.md:12`: "The owner answered Q-424 [2] (\"abandon C1 for C2\"), in `docs/human-author/answers-12-7-26.txt` line 3". `git diff --stat main...HEAD` lists only the research doc.

**Evidence:** `docs/working/briefs/2026-12-07-git-exec-state-c2.md:12`; `git diff --stat main...HEAD`

---

## Claim 39: commit 4b3512c0 message: "Constraints-builder amend mode over the drift findings since 2026-11-20, the owner's Q-424 note and two read-only readers. Proposes one changed line (S3 ranks above S8) for the owner to ratify; docs/constraints.md is not touched. Confidence: medium / Notes: tentative pick [1] by Path C; the owner ratifies."

**Location:** `git show -s 4b3512c0`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers every factual clause against the diff and the doc; does not judge the confidence level.

`git diff --stat main...HEAD`: "1 file changed, 208 insertions(+)", only the research doc, so `docs/constraints.md` is untouched; the doc's `:47` "One changed line" and `:103` "Path C ..., tentative pick 1". The trailers end with `Co-Authored-By` and `Claude-Session` lines.

**Evidence:** `git show -s 4b3512c0`; `docs/working/research-2026-12-07-constraints-amend-pass.md:47`, `:103`

---

## Claims Requiring Attention

### Incorrect
- **Claim 19** (`docs/working/research-2026-12-07-constraints-amend-pass.md:82`): "Six are label only and two false alarms" plus f6d555d8 counts nine of eight; the doc's own table gives five label only, two false alarms, one unwritten rule decided. Its "same split" as the 2026-11-11 audit is the same shape, not the same counts.

### Mostly Accurate
- **Claim 4** (`:13`, `:179-180`): the added sentence is 39 words, not about 45; option [2]'s is 10, not about 12.
- **Claim 16** (`:76`): option (9) is git's trailer block plus a looser second class, not pick (4) plus lines; only its output (0 plus 26) matches.
- **Claim 17** (`:77`): option 4 (S10, "never acted on", `:52`/`:54`) and option 5 (S2, `:44`) come from two different design choices; say which.
- **Claim 28** (`:132`, `:190`): Q-278's rewrite already happened on 2026-11-18 (fyi Q-300, watch Q-301, still open); the exception waits on watch Q-301, not on a rewrite to come.
- **Claim 37** (`:167`): 999a9f3e fixed the filter-driver gap for gate verdicts, with stated residuals (filters still run in three write calls; relocated submodule work trees).

### Unverifiable
- **Claim 32** (`:140-155`): the reader-B per-line tally and the H3/S11 "decided nothing" claim need a full re-read of sixteen design-choice sections; a grep found H3 in 11 of them and S11 only in seed lists.
- **Claim 33b** (`:154`): "pulled apart three times" is a count over the same sixteen docs; the two cited reuse wins check out (Claim 33a).

## Goal-Alignment Note

The PR's goal is a docs-only amend pass: propose one S3 change for the owner, sort the other candidates, draft one owner question, and leave `docs/constraints.md` unchanged. The checked claims support that. The copy-ready block and the diff fence match main exactly except the one S3 line, the block parses with the installed reader, `docs/constraints.md` is untouched, and the owner-answer provenance (ead0dfff, no co-author) holds. The one Incorrect finding (Claim 19) is an arithmetic slip in the evidence summary. It does not move the proposal, because "none changed an outcome" still holds. Claim 28 matters most to the cycle: "goes with the rewrite of Q-278" (`:190`) points at work that is already done. The live vehicle is watch Q-301. Neither finding touches the copy-ready block or the owner question's options.
