Commit: ce133901

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass`, branch `docs/constraints-amend-pass`)
**Scope:** `git diff main...HEAD` at ce133901; under review: `docs/working/research-2026-12-07-constraints-amend-pass.md` (216 lines, read whole). `docs/reviews/*` in the diff were context only. The doc's citations say "at e9e38cce", which is the merge base (`git merge-base main HEAD` = e9e38cce), so every citation was checked with `git show e9e38cce:<path>`; `workflows/divergent-design.md` and `skills/dev-cycle/SKILL.md` are byte-identical between e9e38cce and HEAD (`git diff --quiet` exit 0).
**Checked:** 2026-12-07
**Total claims checked:** 47
**Summary:** 42 verified, 1 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; its seven entries are about test tallies, corpus sizes and script options, and none matches a claim here. The one Incorrect below is a misattribution, not a fabricated symbol, so no log entry is due (and this run writes nothing but this report).

Executed provenance (all runs: cwd `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass`, 2026-12-08T00:56Z UTC = 2026-12-07 local; captured output kept outside the repo, in the scratch dir `/tmp/tmp.gRv1VUESXu/`, per the brief's no-scratch-files rule, and the output is quoted in full in each claim):
- E1: `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/working/research-2026-12-07-constraints-amend-pass.md` → exit 0, output in `/tmp/tmp.gRv1VUESXu/parse.log`.
- E2: `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/constraints.md` → exit 0, `constraints ok 4-hard 10-soft: docs/constraints.md (draft)`.
- E3: block lines 20-43 of the doc written to `/tmp/tmp.gRv1VUESXu/blk.txt`; `git show main:docs/constraints.md > /tmp/tmp.gRv1VUESXu/main.txt`; `diff main.txt blk.txt` → exit 1, differences only at line 17 (S3) and line 24 (`\ No newline at end of file` on main's S11 line); `git show e9e38cce:docs/constraints.md | diff - main.txt` → exit 0.
- E4: `sed -n 36p` vs the `+` line (`sed -n 51p | cut -c2-`) → identical; `-` line vs main's `^S3:` line → identical; line 179 minus `> ` is a suffix of line 36 (bash `[[ "$L" == *"$Q" ]]` true); `wc -w` → 39 (the quoted sentence), 10 (`It outranks the S8 line where the two pull apart.`).
- E5: `rg -n '^[-*> ]*[*_]*[HS][0-9]' docs/working/research-2026-12-07-constraints-amend-pass.md` → lines 22, 25, 28, 31, 34-43 (14) and 50 (`-S3:`).
- E6: the two failure-pattern greps of line 16, run on `git show e9e38cce:docs/failure-patterns.md` → first none, second only `:34` and `:52` ("Reuse an existing category…").

---

## Claim 1: "Brief: `docs/working/briefs/2026-12-07-constraints-amend-pass.md` (roadmap In flight, "Constraints-builder amend pass", owner Q-350 R8 [2]) · branch `docs/constraints-amend-pass` · base e9e38cce."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's existence, the roadmap section and the Q-350 R8 [2] attribution and the merge base; does not establish the contents of the archived Q-350 entry.
**Legibility-target:** for-orchestrator-synthesis

The brief exists at e9e38cce and main; `briefs/2026-12-07-constraints-amend-pass.md:12`: "Roadmap Next 4, "Constraints-builder amend pass on this repo's `docs/constraints.md`" (owner, 2026-12-03, Q-350 R8 [2]…". The roadmap item sits under `## In flight` (`docs/roadmap.md:43` at e9e38cce), `:45`: "**Constraints-builder amend pass on this repo's `docs/constraints.md`** (owner, 2026-12-03, Q-350 R8 [2]; was Next 4, unheld by Q-422 [3] on 2026-12-07…". `git merge-base main HEAD` printed `e9e38cce`.

**Evidence:** `docs/working/briefs/2026-12-07-constraints-amend-pass.md:12`, `docs/roadmap.md:43-45`

---

## Claim 2: "The baseline is `docs/constraints.md` at e9e38cce, revision 3, committed by the owner in 2620b419 on 2026-10-19 with no agent co-author. It parses: `constraints ok 4-hard 10-soft: docs/constraints.md (draft)` (installed parser, exit 0)."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:6`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit author, date, absence of a co-author trailer, the revision-3 label and the parse result; does not establish who typed the text inside that commit.
**Legibility-target:** for-orchestrator-synthesis

`git log --format='%h %an %ad %s' e9e38cce -- docs/constraints.md`: "2620b419a magfrump Mon Oct 19 20:41:32 2026 -0700 Project constraints doc" then "83b653d21 magfrump … repo instructions and guiding constraints"; the 2620b419 body is "Project constraints doc" with no trailer. `docs/working/constraints-draft-2026-10-19.md:5`: "This draft is revision 3." E2 printed `constraints ok 4-hard 10-soft: docs/constraints.md (draft)`, exit 0.

**Evidence:** `docs/working/constraints-draft-2026-10-19.md:5`, E2 (output quoted above; command, cwd, time in the header)

---

## Claim 3: "Revision 3 was built from decision records, log rows 1-73, DD docs, answers files up to 2026-10-16, the questions archive to its line 3459 and three loop research docs (`constraints-draft-2026-10-19.md:5-10`) … the owner answered its four calls keep-as-is (Q-281 to Q-284, [1] each, 2026-11-13)."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited draft lines and the four archive answers; does not establish that rev 3 read every one of the 16 answers files the draft names.
**Legibility-target:** for-orchestrator-synthesis

`constraints-draft-2026-10-19.md:5`: "That revision came from decision records, log rows 1–72 and DD docs … This run reads those, plus log row 73"; `:9`: "`docs/working/questions-archive.md`, lines 1–1702 and 1703–3459"; `:11`: "the research docs on the three build-loop branches". The latest dated answers file before 10-19 is `answers-10-16-26.txt` (directory listing). Archive (e9e38cce) `:7015`, `:7038`, `:7061`, `:7084` each read: "**Answered:** [1] (owner, in session 2026-11-13: "Q-281: [1], Q-282: [1], Q-283: [1], Q-284: [1]")."

**Evidence:** `docs/working/constraints-draft-2026-10-19.md:5-11`, `docs/working/questions-archive.md:7013-7090`

---

## Claim 4: "eleven answers files (`answers-10-22-26.txt` to `answers-12-7-26.txt`), `feedback-10-20-26.txt`, `feedback-10-29-26.txt`, decisions 039 and 040, and log rows 74-93"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the named files exist and that the count is eleven; does not establish what reader A extracted from them.
**Legibility-target:** for-orchestrator-synthesis

Paraphrased — no quote available because the claim is about directory layout: `docs/human-author/` holds exactly 11 answers files dated 10-22 through 12-7 (10-22, 10-28, 11-3-2026, 11-7, 11-11, 11-19, 11-20, 11-20-2, 11-23, 11-24, 12-7), both feedback files, and `docs/decisions/039-pin-resolver-to-phase-a.md` and `040-questions-doc-owner-only.md`; `docs/decisions/log.md` ends at row 93 (`:116`).

**Evidence:** `docs/human-author/`, `docs/decisions/log.md:116`

---

## Claim 5: "the provenance of `answers-12-7-26.txt` (blame: ead0dfff, by the owner, no co-author trailer)"; lines 1-4: "Q-422: [3]" / "Q-424: [2]" / "I may want to adjust the constraint to prioritize re-using code more often"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:12` (also `:56`, `:91`, `:120`, `:202`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers blame, commit author and trailer absence, and lines 1-4's text; does not establish anything about how the owner produced the file outside git.
**Legibility-target:** for-orchestrator-synthesis

`git blame e9e38cce -- docs/human-author/answers-12-7-26.txt`: every line "ead0dffff (magfrump 2026-12-07 16:12:21 -0800 …)"; lines 1-4: "Q-422: [3]", "", "Q-424: [2]", "I may want to adjust the constraint to prioritize re-using code more often." `git show -s ead0dfff`: author "magfrump <magfrump@gmail.com>", body "answers", no `Co-Authored-By`.

**Evidence:** `docs/human-author/answers-12-7-26.txt:1-4`

---

## Claim 6: "The proposed block adds one sentence (39 words) to the S3 line and nothing else." / option [1] "(39 words)"; option [2] "10 words per prompt"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:13` (also `:177`, `:187`, `:188`)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word counts by `wc -w` and that the only content change is the S3 sentence; does not establish token counts.
**Legibility-target:** for-orchestrator-synthesis

E4: `wc -w` on the appended sentence → 39; on "It outranks the S8 line where the two pull apart." → 10. E3: the only content difference between main's file and the block is line 17 (S3).

**Evidence:** E3, E4 (`/tmp/tmp.gRv1VUESXu/blk.txt`, `/tmp/tmp.gRv1VUESXu/main.txt`)

---

## Claim 7: "Failure-pattern grep: no matches found … (only the file's own "reuse a category" guidance matched)."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:15-16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both greps on `docs/failure-patterns.md` at e9e38cce; does not establish relevance of entries the patterns do not match.
**Legibility-target:** for-orchestrator-synthesis

E6: the first grep printed nothing; the second printed `:34` "Reuse an existing category when it fits…" and `:52` "The categories below are **the** categories — reuse one rather than coining a new".

**Evidence:** `docs/failure-patterns.md:34`, `:52`; E6

---

## Claim 8: "The copy-ready block below is the whole file as this pass proposes it" (equals `git show main:docs/constraints.md` except the S3 line)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:3`, `:20-43`, `:47`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte equality of every line but S3 between main (= e9e38cce for this file) and doc lines 20-43; does not establish trailing-newline equality: main's file has no final newline, so a paste of the block adds one (E3's line-24 marker), a whitespace-only difference.
**Legibility-target:** for-orchestrator-synthesis

E3 `diff main.txt blk.txt`: "17c17 < S3: Reuse … never restated. --- > S3: Reuse … never restated. Where reuse and the S8 line pull apart, reuse ranks higher: … easier to revert." and "24c24 … \ No newline at end of file"; nothing else. `git show e9e38cce:docs/constraints.md | diff - main.txt` exit 0.

**Evidence:** E3 (`/tmp/tmp.gRv1VUESXu/main.txt`, `/tmp/tmp.gRv1VUESXu/blk.txt`)

---

## Claim 9: the diff fence (`-`/`+` S3 lines) and the quoted sentence in the owner question equal the new S3 text

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:50-51`, `:179`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte identity of the `-` line with main's S3, the `+` line with block line 36, and line 179's sentence with the tail of line 36; does not establish the option [2]/[3] texts' fit to the file beyond their wording.
**Legibility-target:** for-orchestrator-synthesis

E4: `sed -n 36p | diff - plus.txt` → identical ("plus-eq"); `-` line vs `rg '^S3:' main.txt` → identical ("minus-eq"); line 179 without `> ` is a suffix of line 36 ("quote-suffix-ok"). Option [3]'s removed clause ", and a change one `git revert` undoes" matches main's S8 line ending ("…and a change one `git revert` undoes.", block `:41`).

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:36`, `:41`, `:50-51`, `:179`; E4

---

## Claim 10: the `+` line's evidence: design doc `:188` "Tiebreaker: S8, a small dependency-free unit that one `git revert` undoes and that leaves the image build and the host tools alone"; C1 "reached the review cap with three reds, all in its walk of submodule and worktree git dirs"; Q-424 `questions.md:78-114` option [2] "reuse `cc-exit-scan.sh`, which already walks submodules and worktrees"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:56`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three quotes, the three-reds summary and the scan's submodule/worktree coverage as its header states it; does not establish that the scan's walk is free of the R5-R7 fault class itself.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-12-03-git-hooks-config-writes-design.md:188`: "**Tentative pick: C1**, by Path C. Tiebreaker: S8, a small dependency-free unit that one `git revert` undoes and that leaves the image build and the host tools alone." `questions.md:78` "### Q-424 · blocked-2026-12-03-git-exec-state-digest-1"; `:90`: "**[2] abandon C1 for C2** | Drop the new library and reuse `cc-exit-scan.sh`, which already walks submodules and worktrees"; `:105-107`: R5 "the scan of submodule git dirs skips…", R6 "when the worktrees/ or modules/ dir sits under a dir that cannot be searched…", R7 "the hash and the printed diff ignore different worktree records…"; `:109`: "All three reds are one fault class". `devcontainer-config/cc-exit-scan.sh:48-49`: "for every git dir reached (… every git dir nested in one at modules/** or worktrees/*, found by its HEAD…".

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:177-188`, `docs/working/questions.md:78-114`, `devcontainer-config/cc-exit-scan.sh:46-55`

---

## Claim 11: "`constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`, exit 0. The ID-like line starts (`rg -n '^[-*> ]*[*_]*[HS][0-9]'`) are the block's fourteen lines and one `-S3:` line inside the diff fence, which the reader skips."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:60-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parser's output and exit code on the doc at ce133901 and the grep count; does not establish the parser's fence-skipping rule beyond its 4/10 count being unchanged by the `-S3:` line.
**Legibility-target:** for-automated-gate

E1 (exit 0): "constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)". E5: 14 matches at `:22, 25, 28, 31, 34-43` plus `:50` (`-S3: Reuse…`); the `+S3` line does not match the pattern. A 10-soft count with an S3 inside the fence means the fence line was not counted.

**Evidence:** `/tmp/tmp.gRv1VUESXu/parse.log`; E1, E5

---

## Claim 12: drift check is "step 4 of `skills/dev-cycle/SKILL.md`: "a soft constraint that pruned an option, and a constraint not in the file that decided the pick""; verdict terms are "that audit's words, **label only** …, **unwritten rule decided** and **false alarm** … (the audit's nearest term was "acted as hard")"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:66` (also `:205`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, its step, and the audit's verdict vocabulary; does not establish how often the drift check runs.
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:659` "### 4. Claim spot-check"; `:685-689`: "**Drift check** (D2). … Two things are findings: a soft constraint that pruned an option, and a constraint not in the file that decided the pick." (quote wraps at `:688-689`; paragraph ends `:691` — read). `research-2026-11-11-constraint-drift-audit.md:27`: "Verdicts: **acted as hard** (…), **label only** (the record says "pruned" but the option lost on the ranking soft lines are for, or on a hard or brief line too), **unwritten rule decided**, **false alarm**."

**Evidence:** `skills/dev-cycle/SKILL.md:659`, `:685-691`; `docs/working/research-2026-11-11-constraint-drift-audit.md:27`

---

## Claim 13: f6d555d8: "option B pruned on "nothing writes outside the health checkout", a rule in no constraint line | unwritten rule decided; its source is the brief"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the record line, the brief source and absence from `docs/constraints.md`; does not establish whether other briefs repeat the rule.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-20-health-checkout-prep.md:38`: "**B is out**: it fails the brief's "nothing writes outside the health checkout"". `briefs/closed/2026-11-20-health-checkout-prep.md:20`: "…and nothing writes outside the health checkout." Roadmap `:200`: "which no H or S line in `docs/constraints.md` states".

**Evidence:** `docs/working/research-2026-11-20-health-checkout-prep.md:30-41`, `docs/working/briefs/closed/2026-11-20-health-checkout-prep.md:20`, `docs/roadmap.md:198-202`

---

## Claim 14: 58efb632: option [3] "puts skill behaviour in the harness (S3)"; pick turned on Q-332; "label only for the S3 line; the Q-332 rule is superseded (Q-332 was answered "drop" once the regeneration ran in the sandbox)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:71` (also `:119`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the record row, the Q-332 answer and its reason; does not establish what option [3] would have cost apart from the stated 23 reports.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-20-report-findings-f8-f12.md:31`: "[3] Runner prompt asks for the header | Same 23-report cost (runner hash), and puts skill behaviour in the harness (S3)"; `:30` names Q-332; `:33`: "[1] dominates (Path A)." Archive `:10099-10101`: "### Q-332 · regenerate-fact-check-reports-host … Q-332: drop"; its iteration-2338 bullet: "ran fact-check's 23 fixtures in the sandbox with the new grant … so the host is not needed for the reports … answer `Q-332: drop`".

**Evidence:** `docs/working/research-2026-11-20-report-findings-f8-f12.md:25-33`, `docs/working/questions-archive.md:10099-10120`

---

## Claim 15: 7df8055c: option D fails "the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit" | "false alarm: the brief's goal pruned it"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:72`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the record cell and that no-behaviour-change is the brief's goal; does not establish D's standing under other columns.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-23-board-split.md:24`: "D. collection in python3, JSON out | rewrite the reader | the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit"; `:26`: "D is a rewrite." Brief title, `briefs/closed/2026-11-23-board-split.md:1`: "…under the S8 line cap, no behaviour change".

**Evidence:** `docs/working/research-2026-11-23-board-split.md:19-26`, `docs/working/briefs/closed/2026-11-23-board-split.md:1`, `:21`

---

## Claim 16: 42e61464: "[6] pruned on the S1 line alone ("would ask for a trailer on all of them or stop them"); [8] on the S3 and S8 lines | label only: … [8] is "a second mechanism that still has to find the directory""

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:73`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes at `:122`; the "no pick could accept" reading of [6] is the pass's judgment and is not independently established.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-25-live-verify-gate-outside-repo-test.md:122`: "**Pruned.** [6]: every build-loop commit names another directory, so it would ask for a trailer on all of them or stop them (S1). … [8]: a second mechanism that still has to find the directory (S3, S8)."

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:108-124`

---

## Claim 17: 044545c3: "[10] "fails its C1 and C3, and repo S10"" | "false alarm: two brief hard lines pruned it"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and that C1/C3 are hard brief lines; the scope does not establish which brief, which is the earlier unit's ("its" = the earlier unit), not this record's own.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-25-guides-paste-check-test.md:167`: "[10]: [carried from the earlier unit's design choice 1: fails its C1 and C3, and repo S10]"; `:75`: "fails that unit's hard constraints and repo S10". The earlier unit `research-2026-11-25-guides-pasted-examples.md:62`: "- C1 hard (brief criterion 2)…", `:64`: "- C3 hard (brief Goal…)".

**Evidence:** `docs/working/research-2026-11-25-guides-paste-check-test.md:75`, `:167`; `docs/working/research-2026-11-25-guides-pasted-examples.md:62-66`

---

## Claim 18: 8a9f9a84 (`:346, 344, 100`): "[10] "pruned: S8", [8] partly S2; design choice 1: [13] on a brief line and S10 | label only: in choice 3, [7] is ✓ in every column (`:343`) … [13] also fails brief line C5"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four cited matrix rows and C5's hardness; does not establish the record's final pick in choice 3.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-25-dev-cycle-owner-facing-fixes.md:346`: "| 10 | ~ | ✓ | ✓ | ✓ | ⚠ | ✗ | ✓ | pruned: S8 |"; `:344`: "| 8 | … | pruned: a dispatch per brief (S2), and an estimate is a judgment |"; `:343`: "| 7 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | survives |"; `:100`: "| 13 | … | pruned: C5 and S10 |"; `:76`: "- **C5 (hard).** The cycle can write and land the list."

**Evidence:** `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:76`, `:92-100`, `:325-346`

---

## Claim 19: f0726391: "(9) "pruned: 26 lines nobody acts on (S10)"" | "label only: (9) prints the pick's zero lines plus a second class of 26 lines nobody acts on (`:51`, `:55-64`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the D1 table rows; does not establish the 26-line measurement itself.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-26-live-verify-trailer-scan.md:61`: "| (9) two classes of line | 0 and 26 | pruned: 26 lines nobody acts on (S10) |"; `:58`: "| (4) line below the subject | 0 | kept |"; `:66`: "Decision (Path A): **(4)**."

**Evidence:** `docs/working/research-2026-11-26-live-verify-trailer-scan.md:51-66`

---

## Claim 20: e4977f85: "option 4 pruned on the S10 line in two design choices, option 5 on the S2 line in the first (`:44`) | label only: in the first, option 5 "the loop cannot answer it anyway" (`:44`); in "What [4] does", option 4 leaves the owner's choice "never acted on" (`:52`). The roadmap record (`docs/roadmap.md:238`) puts both under one choice"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:77`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers every quote and the roadmap observation; does not establish the "label only" verdict for the first choice's option 4 (hold the merge), which was pruned on S10 alone and which the verdict cell does not address.
**Legibility-target:** for-author

All quotes hold. `research-2026-11-26-dev-cycle-one-decision-entries.md:44`: "Pruned: 4 makes a finished merge wait on the user when a fail-closed alternative exists (S10); 5 spends a dispatch per question (S2) and the loop cannot answer it anyway. 1 fails the goal."; `:52`: "4. Leave [4] `unrecognized` …: the owner's choice is never acted on (S10)."; `:54`: "Pruned: … 4 (S10) …". Roadmap `:238`: "e4977f85's research doc (…, "What [4] does") pruned option 4 on S10 and option 5 on S2". The cell justifies option 5 (first choice) and option 4 (second choice), but not option 4 of the first choice, whose only stated reason is the S10 clause. Precise version: add why hold-the-merge would not have won without S10 (or call that one prune unresolved); the conclusion "no outcome changed" (`:82`, `:85`) rests on it.

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:37-54`, `docs/roadmap.md:238`

---

## Claim 21: "(Q-424) | `research-2026-12-03-git-hooks-config-writes-design.md:177-188` | not a drift-check flag: the S8 line tiebroke C1 over C2 against the S3 line | **changed the pick**, and the owner then overruled it (Q-424 [2])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:78`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tiebreak, the S3 cost named in it and the owner's [2]; "not a drift-check flag" is established only as absence from the roadmap's drift-finding list at `:178-239`.
**Legibility-target:** for-orchestrator-synthesis

Design `:179`: "It is a second implementation of what `git_exec_snapshot` does on the host, against S3."; `:188`: "Tiebreaker: S8 … The cost is S3's second code path". `answers-12-7-26.txt:3`: "Q-424: [2]"; `questions.md:90` [2] = "abandon C1 for C2".

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:175-188`, `docs/human-author/answers-12-7-26.txt:3`

---

## Claim 22: "Of the eight flagged records, none had its outcome changed by a soft line: five are label only, two false alarms, and one (f6d555d8) was decided by a rule outside the file … The 2026-11-11 audit's six records had the same shape (one unwritten rule, the rest wording or false alarms, no changed pick)" (and `:209` "on 2026-11-11, five of six, the sixth also an unwritten rule")

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:82`, `:209`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tally of the table's own verdicts (5/2/1 over 8) and the 11-11 audit's shape; the "none changed" premise inherits Claim 20's gap for one prune.
**Legibility-target:** for-orchestrator-synthesis

Paraphrased — no quote available because the tally spans the nine table rows at `:70-78`: label only = 58efb632, 42e61464, 8a9f9a84, f0726391, e4977f85 (5); false alarm = 7df8055c, 044545c3 (2); unwritten rule = f6d555d8 (1). The roadmap's drift findings since 2026-11-20 at `docs/roadmap.md:198-238` name exactly those eight merges. Audit `:68`: "One real drift: an unwritten rule decided a pick (case 1)."; `:70`: "Four "pruned on a soft line" flags were wording."; cases 4-6 carry the false alarms (`:52`, `:57`, `:63`); no case is "acted as hard".

**Evidence:** `docs/roadmap.md:198-238`, `docs/working/research-2026-11-11-constraint-drift-audit.md:25-72`

---

## Claim 23: S8 "also broke ties in `research-2026-11-12-sandbox-return-research.md:76` ("tiebreaker: S8, one helper versus a multi-unit rewrite") and `research-2026-12-02-approval-carries-to-unchanged-tip.md:109` ("the tiebreaker is S8 and S5"), neither against reuse"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both quotes; "the usual tiebreaker" is not counted across all Path C records.
**Legibility-target:** for-orchestrator-synthesis

`sandbox-return-research.md:76`: "**Path C (tentative pick: 1C′; tiebreaker: S8, one helper versus a multi-unit rewrite).**"; `approval-carries-to-unchanged-tip.md:109`: "No stated preference settles this, so the tiebreaker is S8 and S5 (smaller units first; value in real use)".

**Evidence:** `docs/working/research-2026-11-12-sandbox-return-research.md:76`, `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:109`

---

## Claim 24: divergent-design step 3 says "Discard anything with ⚠ on a hard constraint or mostly ✗ across the board" (`workflows/divergent-design.md:172`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:84` (also `:197`, `:205`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and its step; does not establish that this sentence is the cause of the loops' wording.
**Legibility-target:** for-orchestrator-synthesis

`workflows/divergent-design.md:158` "### 3. Match and prune"; `:172`: "… Discard anything with ⚠ on a hard constraint or mostly ✗ across the board." Section `:158-178` read.

**Evidence:** `workflows/divergent-design.md:158-178`

---

## Claim 25: "the S10 owner-wait clause (e4977f85, as in 546788f2 on 2026-11-11), the S1 … clause (42e61464) and the S2 dispatch clause (e4977f85, 8a9f9a84) … The owner kept the S10 and S8 clauses as they are on 2026-11-13 (Q-282 [1], Q-283 [1])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the clause/record mapping and that Q-282 kept the S8 no-growth clause and Q-283 the S10 owner-wait clause; does not extend to S1 or S2 (see Claim 28b).
**Legibility-target:** for-orchestrator-synthesis

Audit `:53`: "The S10 clause "no merge or loop that waits on the user's manual action when a fail-closed alternative exists" is worded as a prohibition" (case 4, 546788f2). Archive `:7036` "### Q-282 · constraint-s8-no-growth-clause", `:7059` "### Q-283 · constraint-s10-owner-wait-clause", both "[1]". Records: Claims 16, 18, 20.

**Evidence:** `docs/working/research-2026-11-11-constraint-drift-audit.md:48-53`, `docs/working/questions-archive.md:7036-7080`

---

## Claim 26: "no S1 wording for other authors (Q-422 [3], `docs/human-author/answers-12-7-26.txt:1`)" / "the owner chose [3], never in this repo"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:91`, `:120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the answer and option [3]'s meaning; does not establish anything about other repos' docs.
**Legibility-target:** for-orchestrator-synthesis

`answers-12-7-26.txt:1`: "Q-422: [3]"; `questions.md:62`: "When should `docs/constraints.md` S1 say how the gates treat a teammate and a stranger?"; `:72`: "**[3] Never in this repo** | Each repo's own `docs/constraints.md` carries it".

**Evidence:** `docs/human-author/answers-12-7-26.txt:1`, `docs/working/questions.md:58-76`

---

## Claim 27: ""remove every restriction without a specific, in-scope threat" … log rows 79-83, `docs/decisions/log.md:102-106` (owner 2026-11-01, transcribed)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rows' line numbers and the owner attribution as the log records it; does not establish the owner's original wording outside the log.
**Legibility-target:** for-orchestrator-synthesis

`log.md:102` (row 79) rationale: "The owner, 2026-11-01: remove every restriction without a specific, in-scope threat; S1 puts a hostile same-uid writer out of scope."; rows 80-82 (`:103-105`): "The owner, 2026-11-01: remove restrictions with no specific in-scope threat."; row 83 (`:106`) cites "The owner's 2026-11-01 restriction audit".

**Evidence:** `docs/decisions/log.md:102-106`

---

## Claim 28a: "promote the prohibition-shaped clauses of the … S10 line[] to hard lines | no outcome changed since the owner kept [it] (… Q-283, 2026-11-13)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the S10 clause only: Q-283 offered promotion to hard (H5) and the owner kept it soft; does not cover S1 or S2 (Claim 28b).
**Legibility-target:** for-orchestrator-synthesis

Archive Q-283: "Should the S10 clause "no merge or loop that waits on the user's manual action when a fail-closed alternative exists" stay soft, become a new hard constraint (H5), or go?" with "**[2] Promote to hard (H5), trim S10**" and "**Answered:** [1]".

**Evidence:** `docs/working/questions-archive.md:7059-7080`

---

## Claim 28b: "promote the prohibition-shaped clauses of the S1, S2 … lines to hard lines | no outcome changed since the owner kept them (Q-282, Q-283, 2026-11-13); re-asking spends attention for no new evidence"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:122`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what Q-281..Q-284 asked; does not establish whether an S1/S2 promotion would be worth asking.
**Legibility-target:** for-author

The owner was never asked about the S1 or S2 clauses. Q-282 is about the S8 line, not S1 or S2: archive `:7036` "### Q-282 · constraint-s8-no-growth-clause", with "**[3] Promote to hard** | split into its own hard line with a line-count (`numstat`) check". The other two of the four are `:7013` "Q-281 · constraint-s4-keep-promote-drop" and `:7082` "Q-284 · constraint-instrument-code-in-fork". So "the owner kept them" and "re-asking" are true of the S10 clause only. The doc's own line 85 attributes Q-282/Q-283 correctly ("kept the S10 and S8 clauses"); this row turns that into S1/S2/S10. A reader who acts on the row would think the owner already ruled on promoting the S1 and S2 clauses. Precise version: "the owner kept the S10 clause (Q-283 [1]); the S1 and S2 clauses changed no outcome, and were never asked".

**Evidence:** `docs/working/questions-archive.md:7013`, `:7036-7046`, `:7059`, `:7082`; `docs/working/research-2026-12-07-constraints-amend-pass.md:85`

---

## Claim 29: "the review tier is not cut for small units | … log row 90, `docs/decisions/log.md:113` (Q-384 [1])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:124` (also `:160`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row and its Q-384 [1] source; does not establish the "enforced by the gate's rubric line" mechanism.
**Legibility-target:** for-orchestrator-synthesis

`log.md:113` (row 90): "**Build loops review every pass with the code-review skill … The one-reviewer pass … is not the rule, for small units either.** | Owner, in session 2026-11-26, answering Q-384: "[1] and run full review-fix-loops…"".

**Evidence:** `docs/decisions/log.md:113`

---

## Claim 30: "convention changes ship with migrations | practice, enforced by `scripts/lib/migrations.sh` | `docs/human-author/feedback-10-29-26.txt:3`; log row 78"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:125`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the feedback line and that row 78 ships a migration; does not establish that `migrations.sh` enforces migrations for every convention change.
**Legibility-target:** for-orchestrator-synthesis

`feedback-10-29-26.txt:3`: "When conventions change, especially questions.md or roadmap.md formatting, we also need migration instructions…". `log.md:101` (row 78): "Other repos migrate with `mig failure-patterns-out-of-thoughts` (new convention `library`)". The owner-facing-fixes record shows the check in use: `:19` "success: `bash scripts/lib/migrations.sh check` passes with no new `mig` line".

**Evidence:** `docs/human-author/feedback-10-29-26.txt:3`, `docs/decisions/log.md:101`

---

## Claim 31: "act now when cheap and measure in parallel | narrows the S7 line once; one decision | `docs/human-author/answers-11-11-26.txt:16`; log row 89"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:128`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the cited line and row; the rule's phrasing is the reader's paraphrase of one answer.
**Legibility-target:** for-orchestrator-synthesis

`answers-11-11-26.txt:15-16`: "Q-270:" / "[2] seems low cost to do now, but agreed that [4] is warranted as well." `log.md:112` (row 89): "The owner answered Q-270 [2] on 2026-11-11 (in the answers file of that date…)".

**Evidence:** `docs/human-author/answers-11-11-26.txt:15-16`, `docs/decisions/log.md:112`

---

## Claim 32: H2's unstated exception: "Q-272 [1] "to start"; log row 87, `docs/decisions/log.md:110`, "It is not written into `docs/constraints.md`" … The H1 line records its own interim exception (Q-149 [2]) … Q-278 was rewritten on 2026-11-18 as an fyi (Q-300, answered `seen`) and a watch, Q-301 (`docs/working/watching.md:85`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:132` (also `:198`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 87, the H1 line's exception text, and the Q-278/Q-300/Q-301 history; does not establish the current behaviour of `scripts/confine-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis

`log.md:110`: "…a provisional exception to hard constraint H2 …, granted by the owner as Q-272 [1] "to start". It is not written into `docs/constraints.md`." Block `:22`: "Known interim exception (Q-149 [2])". Archive Q-300 (`:7555-7557`): "**Needs:** you: fyi · **Opened:** 2026-11-18 · **Status:** ANSWERED" / "Q-300: seen", "I am withdrawing my question … (Q-278)"; Q-278 (`:7572-7574`): "Q-278: withdrawn" / "**Not answered: to be rewritten (owner, 2026-11-18).**". `watching.md:85`: "### Q-301 · test-confinement-fallback-reachable", `:88`: "…back to the owner once an answer could change what the script does."

**Evidence:** `docs/decisions/log.md:110`, `docs/working/questions-archive.md:7555-7600`, `docs/working/watching.md:85-92`

---

## Claim 33: S2 budget misread: "(`research-2026-11-26-dev-cycle-one-decision-entries.md:77`, "S2's 30-line budget is for always-loaded context, and the skill loads only when the dev cycle runs"; `research-2026-11-25-dev-cycle-owner-facing-fixes.md:728`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both quotes; does not count how many loops misapply the budget.
**Legibility-target:** for-orchestrator-synthesis

`one-decision-entries.md:77` ends: "S2's 30-line budget is for always-loaded context, and the skill loads only when the dev cycle runs." `owner-facing-fixes.md:728`: "(The matrix column is headed S2 for short: repo S2 itself is about agent dispatches and always-loaded context, which a skill's text is not…)".

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`, `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:728`

---

## Claim 34: "the quarterly threat-model walkthrough (Q-340 [1], `docs/human-author/answers-11-20-26-2.txt:1`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:134`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the answer and the quarterly cadence; does not establish whether a walkthrough counts as a host chore (an interpretive claim).
**Legibility-target:** for-orchestrator-synthesis

`answers-11-20-26-2.txt:1`: "Q-340: [1]". Archive `:9007` "### Q-340 · threat-model-walkthrough-after-t12"; its option: "**[1] schedule it** | The cycle files one `you: walkthrough` each quarter".

**Evidence:** `docs/human-author/answers-11-20-26-2.txt:1`, `docs/working/questions-archive.md:9007-9015`

---

## Claim 35: "`docs/human-author/answers-11-20-26.txt:124-236` is an agent's audit report pasted into an author path"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the block's bounds and agent origin; line 124 itself is the owner's "Q-302:" label, the pasted text is `:125-236`.
**Legibility-target:** for-orchestrator-synthesis

`answers-11-20-26.txt:124-126`: "Q-302:" / "```" / "Agent "Audit mid-Sept to Oct rubrics" finished · 9m 19s"; `:236`: "```"; `:238`: "Q-327:" (owner text resumes). Blame at `:124`: author magfrump.

**Evidence:** `docs/human-author/answers-11-20-26.txt:120-247`

---

## Claim 36: Reader B tally table (decided / pruned alone / traded away per line, out of sixteen docs) "(the reader's tally, not re-counted)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:140-152`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only that the sixteen listed docs exist at e9e38cce; does not establish any count in the table.
**Legibility-target:** for-orchestrator-synthesis

Paraphrased — no quote available because the claim is a count over sixteen documents' design sections that the doc says it did not re-count: all sixteen paths in `:204` exist at e9e38cce (`git cat-file -e`). Re-counting needs a full read of each design-choice section with a fixed coding rule for "decided / pruned alone / traded away"; the doc labels the counts as the reader's, which is accurate disclosure.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:204`

---

## Claim 37: "The S3 and S8 lines pulled apart three times: reuse won twice (`research-2026-11-19-area-b-ask-habituation.md`, choice B2, growing `scripts/questions.sh` over a second parser; `research-2026-12-02-approval-carries-to-unchanged-tip.md`, no separate library) and the S8 line won once, the git exec-state C1 pick"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:154`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the three named cases (area B and C1 verified; approval-carries a placement choice decided on S3); does not establish "three times" as the full count over sixteen docs.
**Legibility-target:** for-orchestrator-synthesis

Area B: `:156` "[b] A `counts` subcommand in `scripts/questions.sh`. It reuses `parse_entries` and `ROUTES` … (S3: one source of truth). … `questions.sh` is 672 lines"; `:158` "[d] A new `scripts/ask-counter.sh`. It is small and isolated (S8). But it holds a second parser"; `:161` "S3 is the deciding constraint". Approval-carries `:127`: "next to `approval()` in `scripts/build-loop.sh` …; a separate `scripts/lib/` file would split the approval rule across two files (S3)", which names S3 but not S8 as the other side. C1: Claim 21. The completeness of "three" is the reader's count (Claim 36).

**Evidence:** `docs/working/research-2026-11-19-area-b-ask-habituation.md:156-161`, `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:127`, `:170`

---

## Claim 38: "The H3 and S11 lines decided nothing and pruned nothing in sixteen docs; the H3 line was cited as agreement ten times."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:155`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers that the "Fewer is better" quote exists in the skill; does not establish the zero/ten counts.
**Legibility-target:** for-orchestrator-synthesis

`skills/constraints-builder/SKILL.md:46` "## Why the doc matters, and what that implies"; `:60`: "- **Fewer is better.**". The counts are reader B's over sixteen docs (paraphrased — no quote available because a negative count over sixteen documents has no single line to quote); not re-run.

**Evidence:** `skills/constraints-builder/SKILL.md:46-60`

---

## Claim 39: ""a loop's own report about itself is never a gate input" (5 decisions, e.g. `research-2026-11-25-fact-check-policy-practice.md:181`) … that record notes the H4 line does not name self-reports (`:345`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:157`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both cited lines; does not establish the count of five decisions.
**Legibility-target:** for-orchestrator-synthesis

`:181`: "C2, hard (repo H4: … this doc's reading is that a line a loop writes about its own review is not re-checkable in that sense)…"; `:345`: "| A13 | Constraint H4 was paraphrased as covering self-reports, which it does not name | Mostly accurate | Fixed: reworded |".

**Evidence:** `docs/working/research-2026-11-25-fact-check-policy-practice.md:181`, `:345`

---

## Claim 40: ""an approval binds one exact tip": gate code and tests enforce it (`test/scripts/build-loop-merge.bats`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:158`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the existence of tip-binding cases in that suite; does not establish that the suite passes at HEAD (not run; docs-only diff).
**Legibility-target:** for-orchestrator-synthesis

`test/scripts/build-loop-merge.bats:335`: `refused "Q-001 approves no merge of this tip: its heading must read \"Q-001 · $S\"$from"`; `:350`: "# The approval binds the heading's prefix; --expect still binds the full tip (i2 security 3)."

**Evidence:** `test/scripts/build-loop-merge.bats:335-350`

---

## Claim 41: ""a new check never changes what existing artifacts mean" (4 decisions, e.g. `research-2026-11-26-code-review-every-pass.md:193`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:162`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the example line; does not establish the count of four.
**Legibility-target:** for-orchestrator-synthesis

`:193`: "- D2 (hard, brief criterion 5 and repo H4): no verdict changes, and a rubric from before the change reads as missing, not as an error."

**Evidence:** `docs/working/research-2026-11-26-code-review-every-pass.md:193`

---

## Claim 42: S8's file list read as closed or examples "(e.g. `research-2026-12-02-approval-carries-to-unchanged-tip.md:170`, "not one of the files S8 freezes, but it grows"). The owner kept this clause as it is on 2026-11-13 (Q-282 [1])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:166`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and Q-282's subject; does not establish "five docs argue" (reader count).
**Legibility-target:** for-orchestrator-synthesis

`:170`: "`scripts/build-loop.sh` is not one of the files S8 freezes, but it grows". Archive `:7036` "### Q-282 · constraint-s8-no-growth-clause", answered [1] (Claim 3).

**Evidence:** `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:170`, `docs/working/questions-archive.md:7036-7046`

---

## Claim 43: "The gate's git calls ran a repository's filter drivers, an H1 gap the git exec-state design recorded (`:199-207`); the merge of `fix/gate-pin-filter-drivers` (999a9f3e) pinned filter drivers for the gate's read calls, and its research doc (…, "Residuals") states eight residuals that are left, among them filters in the three write calls and relocated submodule work trees."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:167`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the design doc's residual section, the merge commit, option B's scope and the residual count; does not establish that the pins work at HEAD (no test run).
**Legibility-target:** for-orchestrator-synthesis

Design `:197` "### A residual this design does not close: the gate runs a repository's filter drivers"; `:207`: "reads this as gate logic sourced from agent-writable config, which H1 forbids". `git show -s 999a9f3e`: "Merge branch 'fix/gate-pin-filter-drivers' (build-loop approved merge)", ancestor of e9e38cce. Filter doc `:30`: "**B. Pin the four read-only calls …; leave the three writes … unpinned.**"; `:35` "Path A: B dominates." "## Residuals (stated, not closed)" (`:45`) holds eight bullets (`:47, 48, 49, 50, 51, 53, 54, 55`) before `:57` "## Failure patterns", including `:50` "Relocated submodule work tree" and `:53` "A filter still runs in the three write calls".

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:197-209`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:27-57`

---

## Claim 44: owner question context: "In the git exec-state design (Q-424), S8 broke the tie for a new small library over reusing `devcontainer-config/cc-exit-scan.sh`; the library then hit the review cap on submodule and worktree paths the reused scan already walks, and you chose reuse"; motive "cost a build loop three review passes"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:175` (also `:89`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claim 10; does not establish the passes' token cost.
**Legibility-target:** for-orchestrator-synthesis

`questions.md:85`: "The review-fix loop stops at three review passes (`workflows/review-fix-loop.md`, "Hard cap"). It stopped there with three red findings open"; `workflows/review-fix-loop.md:24` "## Hard cap (3 iterations)". Rest as Claim 10.

**Evidence:** `docs/working/questions.md:85-112`, `workflows/review-fix-loop.md:24-26`

---

## Claim 45: "an image-build change goes through `install.sh` or the Dockerfile, and a self-merged `install.sh` reaches your host at the next release (the known interim exception in hard constraint H1). Such a change carries a `Live-verified:` trailer (`Host-tool-tested:` for a host tool such as `cc-exit-scan.sh`), and the gate accepts "no" with a reason, so its live check can still be owed when it merges."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:181`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which files need which trailer and that a `no — <reason>` value passes; does not establish that a reason is required (the hook checks only the trailer name followed by a colon, so a bare value passes too), nor that the hook sees a build loop's commit (it judges only its own worktree's index, `:53-68`).
**Legibility-target:** for-author

`hooks/live-verify-gate.sh:116`: `enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'`; `:124`: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'`; `:195-196` add "Live-verified" / "Host-tool-tested" to `need`; `:208-210`: `has_trailer() { grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"; }`; `:18-19`: "`Live-verified: no — <why, and what will run it>`. The gate does not judge the answer". Design `:183`: "Either `install.sh`'s `CLAUDE_HOME_SRC` or a Dockerfile `COPY` would have to add `cc-exit-scan.sh`"; block `:22`: "a self-merged `install.sh` reaches the host at the next release". (Whole hook read, `:1-250`.)

**Evidence:** `hooks/live-verify-gate.sh:13-27`, `:53-68`, `:113-128`, `:194-214`; `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:183-185`

---

## Claim 46: "The reuse build of the git exec-state flag (brief `docs/working/briefs/2026-12-07-git-exec-state-c2.md`) already follows your Q-424 answer, so nothing waits on this."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:192`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's existence and its stated goal/motive; does not establish the build's progress.
**Legibility-target:** for-orchestrator-synthesis

Brief exists at e9e38cce and main; Goal: "Build the read-only "git exec state" section of the dev-cycle digest with sub-choice C2 of the design pass: reuse `devcontainer-config/cc-exit-scan.sh`'s reviewed snapshot"; Motive: "The owner answered Q-424 [2] ("abandon C1 for C2")". Status: open.

**Evidence:** `docs/working/briefs/2026-12-07-git-exec-state-c2.md:1-15`

---

## Claims Requiring Attention

### Incorrect
- **Claim 28b** (`docs/working/research-2026-12-07-constraints-amend-pass.md:122`): says the owner kept the S1 and S2 prohibition clauses (citing Q-282, Q-283); Q-282 is the S8 no-growth clause and no entry asked about S1 or S2. Fix: "the owner kept the S10 clause (Q-283 [1]); the S1 and S2 clauses changed no outcome and were never put to the owner."

### Mostly Accurate
- **Claim 20** (`docs/working/research-2026-12-07-constraints-amend-pass.md:77`): the e4977f85 "label only" cell justifies option 5 (first choice) and option 4 (second choice) but not option 4 of the first choice (hold the merge), pruned on S10 alone at `research-2026-11-26-dev-cycle-one-decision-entries.md:44`. Add why it would not have won, or mark it unresolved.

### Unverifiable
- **Claim 36** (`:140-152`): reader B's per-line counts; would need a coded re-read of sixteen design sections (the doc already labels them not re-counted).
- **Claim 37** (`:154`): "pulled apart three times" is the reader's count; two of the three cases check out, the approval-carries case names S3 only.
- **Claim 38** (`:155`): H3/S11 zero counts and "ten times" are the reader's; not re-run.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to the output path named at the end of this prompt, structured per the code-fact-check skill, with every checkable claim in the research doc verdicted.
- Answered: yes — 47 claims, including all eight priority items; 1 Incorrect, 1 Mostly accurate, 3 Unverifiable (reader counts).
- Out of scope: `docs/reviews/*` loop records (context only); quality of the S3 proposal itself; running bats (docs-only diff).
- Escalate: Claim 28b, a one-row wording fix at `:122` before self-merge.
- Decisions I made: kept executed-run output in a scratch dir outside the repo and quoted it inline, not under `docs/reviews/execution-logs/` (brief forbids extra repo files; the skill asks for a captured file); verified citations at e9e38cce (the doc's stated basis), not at main's current tip.
