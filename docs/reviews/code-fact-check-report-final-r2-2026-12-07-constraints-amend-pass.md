Commit: ce133901

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass`, branch `docs/constraints-amend-pass`)
**Scope:** `git diff main...HEAD` at ce133901; under review: `docs/working/research-2026-12-07-constraints-amend-pass.md` (read whole, 216 lines). Files under `docs/reviews/` in the diff are the review loop's own records, read as context only. Citations are checked at e9e38cce (the doc's stated base, also `git merge-base main HEAD`); `git diff --stat e9e38cce HEAD` over `docs/working docs/roadmap.md docs/decisions docs/human-author workflows skills hooks` shows only the research doc itself changed, so HEAD and e9e38cce agree for every cited file.
**Checked:** 2026-12-07
**Total claims checked:** 41
**Summary:** 37 verified, 2 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Legibility-target follows the code-review default mapping: Verified and Unverifiable → `for-orchestrator-synthesis`; Mostly accurate → `for-author`.

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read: its entries are all "specific measured value quoted from an artifact set that does not contain it". Every count in this doc (39 and 10 words, eight records, 5/2/1 tally, eleven answers files, sixteen docs, fourteen ID lines, eight residuals) was recomputed against that pattern; only the "eight residuals" count (Claim 37) comes close to it, and there the eight items do exist, one of them a nil finding.

Execution provenance: the brief forbids writing anything but this report, so raw output of every executed command is captured in the "Execution log" appendix at the end of this file, and executed claims reference it as their captured-output file. `$TMPDIR` is unset in this session; no scratch file was written.

---

## Claim 1: "Brief: `docs/working/briefs/2026-12-07-constraints-amend-pass.md` (roadmap In flight, "Constraints-builder amend pass", owner Q-350 R8 [2]) · branch `docs/constraints-amend-pass` · base e9e38cce."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's existence, its Q-350 R8 [2] attribution, the roadmap section and the merge base; does not establish anything about Q-350's archived text itself.
**Legibility-target:** for-orchestrator-synthesis

The brief says at `docs/working/briefs/2026-12-07-constraints-amend-pass.md:12`: "Roadmap Next 4, "Constraints-builder amend pass on this repo's `docs/constraints.md`" (owner, 2026-12-03, Q-350 R8 [2] ...". At e9e38cce, `docs/roadmap.md:45` (under `## In flight` at `:43`) reads "**Constraints-builder amend pass on this repo's `docs/constraints.md`** (owner, 2026-12-03, Q-350 R8 [2]; was Next 4, unheld by Q-422 [3] on 2026-12-07 ...". `git merge-base main HEAD` prints `e9e38cce`.

**Evidence:** `docs/working/briefs/2026-12-07-constraints-amend-pass.md:12`, `docs/roadmap.md:43-45` (at e9e38cce)

---

## Claim 2: "The baseline is `docs/constraints.md` at e9e38cce, revision 3, committed by the owner in 2620b419 on 2026-10-19 with no agent co-author. It parses: `constraints ok 4-hard 10-soft: docs/constraints.md (draft)` (installed parser, exit 0)."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:6`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers authorship, date, trailer absence of 2620b419, the revision number, and the parser's output on the file; does not establish that no later commit touched the file other than via `git log` (checked: 2620b419 is the newest).

`git show -s --format='%an %ae%n%B' 2620b419` prints `magfrump magfrump@gmail.com` / `Project constraints doc` with no trailer; `git log -- docs/constraints.md` lists `2620b419a magfrump 2026-10-19 Project constraints doc` as newest. `docs/working/constraints-draft-2026-10-19.md:5` ends "This draft is revision 3." `git show e9e38cce:docs/constraints.md | diff - <(git show main:docs/constraints.md)` is empty. Command `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/constraints.md`, cwd the worktree, 2026-12-08T00:56:11Z, exit 0, output `constraints ok 4-hard 10-soft: docs/constraints.md (draft)`.

**Evidence:** `docs/working/constraints-draft-2026-10-19.md:5`; Execution log E1 (this file)

---

## Claim 3: "Revision 3 was built from decision records, log rows 1-73, DD docs, answers files up to 2026-10-16, the questions archive to its line 3459 and three loop research docs (`docs/working/constraints-draft-2026-10-19.md:5-10`)."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the cited lines name these source sets; does not establish the "up to 2026-10-16" date, which the cited lines do not state (it is consistent with the file names).

`docs/working/constraints-draft-2026-10-19.md:5`: "That revision came from decision records, log rows 1–72 and DD docs ... This run reads those, plus log row 73 and how the three build loops since 10-17 used the doc." `:7`: "`docs/human-author/` (16 answers files, ..." `:8`: "`docs/working/questions-archive.md`, lines 1–1702 and 1703–3459". `:10`: "the research docs on the three build-loop branches". The date bound is inferred: `ls docs/human-author/` shows no answers file dated between 10-16 and 10-22 (paraphrased — no quote available because the claim is about a directory listing).

**Evidence:** `docs/working/constraints-draft-2026-10-19.md:5-10`

---

## Claim 4: "The 2026-11-11 small drift audit ... read six more loop records; the owner answered its four calls keep-as-is (Q-281 to Q-284, [1] each, 2026-11-13)."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six-record count and the four answers; does not establish the wording of each call.

`docs/working/research-2026-11-11-constraint-drift-audit.md:12`: "they resolve to six research docs". Each of Q-281..Q-284 in `docs/working/questions-archive.md` (`:7004`, `:7027`, `:7050`, `:7073`) carries "**Answered:** [1] (owner, in session 2026-11-13: "Q-281: [1], Q-282: [1], Q-283: [1], Q-284: [1]"). Matches the interim; `docs/constraints.md` is unchanged."

**Evidence:** `docs/working/research-2026-11-11-constraint-drift-audit.md:12-21`, `docs/working/questions-archive.md:7004-7007,7027-7030,7050-7053,7073-7076`

---

## Claim 5: "the eight research docs behind the drift findings recorded under the roadmap Idea "The next deep audit's sample" (`docs/roadmap.md:178-239` at e9e38cce) since 2026-11-20"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Idea's span and the count of drift-finding records dated 2026-11-20 or later; does not cover step-4b firings that were not drift findings.

At e9e38cce, `docs/roadmap.md:178` opens "- **The next deep audit's sample.**" and `:240` starts the next Idea. Drift findings in that span name exactly eight merges: f6d555d8 (`:198`), 58efb632 (`:215`), 7df8055c (`:223`), 42e61464 and 044545c3 (`:227-231`), 8a9f9a84 (`:234`), f0726391 (`:235`), e4977f85 (`:238`; `:239` resamples the same record: "its drift finding is the one recorded at 0944").

**Evidence:** `docs/roadmap.md:178-240` (at e9e38cce)

---

## Claim 6: "eleven answers files (`answers-10-22-26.txt` to `answers-12-7-26.txt`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and the list at `:203`; does not establish that reader A read each file.

`ls docs/human-author/ | rg answers` lists, from 10-22 on: 10-22, 10-28, 11-3-2026, 11-7, 11-11, 11-19, 11-20, 11-20-2, 11-23, 11-24, 12-7 — eleven, matching `:203` (paraphrased — no quote available because the claim is about a directory listing).

**Evidence:** `docs/human-author/`

---

## Claim 7: "the provenance of `answers-12-7-26.txt` (blame: ead0dfff, by the owner, no co-author trailer)" (also `:56`, `:5` of the claims list: lines 1-4)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers author, commit and trailer of every line of the file; does not establish who typed the text beyond the git author field.

`git blame` attributes all 13 lines to `ead0dffff (magfrump 2026-12-07 16:12:21 -0800 ...)`; `git show -s ead0dfff` prints author `magfrump <magfrump@gmail.com>` and the body `answers` with no `Co-Authored-By` trailer. It is the only commit touching the file.

**Evidence:** `docs/human-author/answers-12-7-26.txt:1-13`

---

## Claim 8: "The proposed block adds one sentence (39 words) to the S3 line and nothing else." (also `:177`, `:187`, and "10 words" at `:188`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `wc -w` of the appended sentence and of option [2]'s sentence; does not establish token counts.

The appended sentence (the S3 line at `:36` after "never restated. ") gives `wc -w` = 39; "It outranks the S8 line where the two pull apart." gives 10. Command and output in Execution log E2.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:36,177,187-188`; Execution log E2

---

## Claim 9: "Failure-pattern grep: no matches found ... (only the file's own "reuse a category" guidance matched)."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:15-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both greps as written, rerun at HEAD; does not judge whether the grep terms were well chosen.

First grep: exit 1, no output. Second grep: two lines, `docs/failure-patterns.md:34` "Reuse an existing category when it fits..." and `:52` "The categories below are **the** categories — reuse one rather than coining a new". Execution log E3.

**Evidence:** `docs/failure-patterns.md:34,52`; Execution log E3

---

## Claim 10: "The copy-ready block below is the whole file as this pass proposes it" / "One changed line; the block above is the file with it applied."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:3, 20-43, 47`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte comparison of `:20-43` with `git show main:docs/constraints.md`; does not establish anything about trailing whitespace beyond the newline noted.

`diff <(git show main:docs/constraints.md) <(sed -n '20,43p' doc)` reports one changed line (17, the S3 line) plus line 24 differing only by `\ No newline at end of file` (the committed file has no final newline; a copied block necessarily ends in one). Execution log E2.

**Evidence:** `docs/constraints.md` (main), `docs/working/research-2026-12-07-constraints-amend-pass.md:20-43`; Execution log E2

---

## Claim 11: the diff fence (`-S3:` / `+S3:` lines) and the quoted sentence in the owner question are byte-identical to the new S3 text

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:50-51, 179`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte equality of `:50` with main's S3 line, `:51` with `+` plus `:36`, and `:179` with `> ` plus the appended sentence; does not cover the 10-word option [2] text, which is not quoted elsewhere.

All three string comparisons printed their success markers (`diffminus-eq`, `diffplus-eq`, `quote-eq`). Execution log E2.

**Evidence:** Execution log E2

---

## Claim 12: "the owner's note on Q-424 [2], `docs/human-author/answers-12-7-26.txt:3-4` ("Q-424: [2]" / "I may want to adjust the constraint to prioritize re-using code more often"...)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:56`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted lines; provenance is Claim 7.

`docs/human-author/answers-12-7-26.txt:3-4`: "Q-424: [2]" / "I may want to adjust the constraint to prioritize re-using code more often."

**Evidence:** `docs/human-author/answers-12-7-26.txt:3-4`

---

## Claim 13: "the git exec-state design picked C1, a new library, over C2, reuse of `devcontainer-config/cc-exit-scan.sh`, on the S8 line as tiebreaker (`docs/working/research-2026-12-03-git-hooks-config-writes-design.md:188`, "Tiebreaker: S8, a small dependency-free unit that one `git revert` undoes and that leaves the image build and the host tools alone")" (also the table row at `:78`, citing `:177-188`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:56, 78`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, the C1/C2 definitions and that S3 was the traded line; does not establish that C1 would have lost without S8.

`docs/working/research-2026-12-03-git-hooks-config-writes-design.md:188`: "**Tentative pick: C1**, by Path C. Tiebreaker: S8, a small dependency-free unit that one `git revert` undoes and that leaves the image build and the host tools alone. ... The cost is S3's second code path". `:177`: "C1, a new library file in `scripts/lib/`"; `:179`: "It is a second implementation of what `git_exec_snapshot` does on the host, against S3"; `:181`: "C2, reuse `cc-exit-scan.sh`'s `git_exec_snapshot` and `git_exit_scan`".

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:175-188`

---

## Claim 14: "C1 then reached the review cap with three reds, all in its walk of submodule and worktree git dirs, which the reused scan already covers (Q-424's entry, `docs/working/questions.md:78-114`, option [2]: "reuse `cc-exit-scan.sh`, which already walks submodules and worktrees")"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:56`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the entry span, the option [2] quote and the three reds' subject; does not establish that cc-exit-scan.sh in fact handles R5-R7's cases (the entry asserts it; the scan was not read).

At e9e38cce, `docs/working/questions.md:78` is "### Q-424 · blocked-2026-12-03-git-exec-state-digest-1" and `:114` its last line. `:90`: "| **[2] abandon C1 for C2** | Drop the new library and reuse `cc-exit-scan.sh`, which already walks submodules and worktrees |". The reds: `:105` "R5: the scan of submodule git dirs skips ...", `:106` "R6: when the worktrees/ or modules/ dir sits under a dir that cannot be searched ...", `:107` "R7: the hash and the printed diff ignore different worktree records ...". R7 concerns worktree records in hashing rather than a walk strictly; "all in its walk of submodule and worktree git dirs" is a fair summary of `:109` "All three reds are one fault class, cannot-see read as absent".

**Evidence:** `docs/working/questions.md:78-114` (at e9e38cce)

---

## Claim 15: Parse — "`constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`, exit 0. The ID-like line starts (`rg -n '^[-*> ]*[*_]*[HS][0-9]'`) are the block's fourteen lines and one `-S3:` line inside the diff fence, which the reader skips."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:60-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parser's output and exit code on the doc at ce133901 and the rg match set; "the reader skips" is established only through the 4/10 count (a counted duplicate would show 11 soft), not by reading the parser's fence logic.

`timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/working/research-2026-12-07-constraints-amend-pass.md`, cwd the worktree, 2026-12-08T00:56:16Z, exit 0, output as claimed. The rg matches lines 22, 25, 28, 31, 34-43 (fourteen) and 50 (`-S3:`); the `+S3:` line at `:51` does not match the class. Execution log E1, E4.

**Evidence:** Execution log E1, E4

---

## Claim 16: "step 4 of `skills/dev-cycle/SKILL.md`: "a soft constraint that pruned an option, and a constraint not in the file that decided the pick"" (and `:205`, "`skills/dev-cycle/SKILL.md:685-691` (the drift check)")

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:66, 205`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, its step and the line span; does not cover the rest of step 4.

`skills/dev-cycle/SKILL.md:685` opens "**Drift check** (D2)." and `:688-689` read "Two things are findings: a soft / constraint that pruned an option, and a constraint not in the file that decided the pick." `:691` ends the paragraph; it sits under `### 4. Claim spot-check` (`:659`), before `### 4b.` (`:693`). The quote spans a line break, so a single-line grep does not find it.

**Evidence:** `skills/dev-cycle/SKILL.md:659,685-693`

---

## Claim 17: "Verdicts use that audit's words, **label only** (the option lost on ranking, or on a hard or brief line too), **unwritten rule decided** and **false alarm**, plus ... **changed the pick** (the audit's nearest term was "acted as hard")."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the vocabulary; does not establish that the audit applied "acted as hard" to any case (it did not; see Claim 25).

`docs/working/research-2026-11-11-constraint-drift-audit.md:27`: "Verdicts: **acted as hard** (a soft line removed an option that would otherwise have competed), **label only** (the record says "pruned" but the option lost on the ranking soft lines are for, or on a hard or brief line too), **unwritten rule decided**, **false alarm**."

**Evidence:** `docs/working/research-2026-11-11-constraint-drift-audit.md:27`

---

## Claim 18: f6d555d8 row — `research-2026-11-20-health-checkout-prep.md:38`, option B pruned on "nothing writes outside the health checkout"; source the brief `briefs/closed/2026-11-20-health-checkout-prep.md`

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:70` (also `:118`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citation and that the rule is the brief's; does not establish that no constraint line implies it (the roadmap at `:200` says none states it).

`docs/working/research-2026-11-20-health-checkout-prep.md:38`: "- **B is out**: it fails the brief's "nothing writes outside the health checkout", ...". The closed brief exists (`ls docs/working/briefs/closed/`). Roadmap `:199-201` (e9e38cce): "its brief's rule "nothing writes outside the health checkout", which no H or S line in `docs/constraints.md` states".

**Evidence:** `docs/working/research-2026-11-20-health-checkout-prep.md:38`, `docs/roadmap.md:198-202`

---

## Claim 19: 58efb632 row — `research-2026-11-20-report-findings-f8-f12.md:30-31`, option [3] "puts skill behaviour in the harness (S3)"; Q-332 answered "drop" once the regeneration ran in the sandbox (also `:119`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:71, 119`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citation, the Q-332 answer and its sandbox-run context; the "label only" judgment rests on `:33` "[1] dominates (Path A)" and is not separately re-derived.

`research-2026-11-20-report-findings-f8-f12.md:30`: "[2] ... (Q-332 keeps the full fact-check regeneration for the host)"; `:31`: "[3] Runner prompt asks for the header | Same 23-report cost (runner hash), and puts skill behaviour in the harness (S3)". `docs/working/questions-archive.md:10090`: "Q-332: drop"; `:10108` (iteration 2338 note): "the regeneration loop (merged 4f1e4150) ran fact-check's 23 fixtures in the sandbox with the new grant, and they produced real verdicts, so the host is not needed for the reports". The owner's line is `docs/human-author/answers-11-23-26.txt:1` "Q-332: drop".

**Evidence:** `docs/working/research-2026-11-20-report-findings-f8-f12.md:28-33`, `docs/working/questions-archive.md:10088-10108`, `docs/human-author/answers-11-23-26.txt:1`

---

## Claim 20: 7df8055c row — `research-2026-11-23-board-split.md:24`, option D fails "the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit"; false alarm, the brief's goal pruned it (also `:101`, candidate 3)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:72, 101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and that the brief's goal is listed beside S8; does not establish which reason weighed more.

`docs/working/research-2026-11-23-board-split.md:24`: "| D. collection in python3, JSON out | rewrite the reader | the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit |"; `:26`: "D is a rewrite."

**Evidence:** `docs/working/research-2026-11-23-board-split.md:20-26`

---

## Claim 21: 42e61464 row — `research-2026-11-25-live-verify-gate-outside-repo-test.md:122`, [6] pruned on S1 alone ("would ask for a trailer on all of them or stop them"); [8] on S3 and S8, "a second mechanism that still has to find the directory"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:73`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both quotes; the label-only judgment for [6] ("no pick could accept") is the doc's reading and is not re-derived.

`:122`: "**Pruned.** [6]: every build-loop commit names another directory, so it would ask for a trailer on all of them or stop them (S1). ... [8]: a second mechanism that still has to find the directory (S3, S8)."

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:110-122`

---

## Claim 22: 044545c3 row — `research-2026-11-25-guides-paste-check-test.md:167`, [10] "fails its C1 and C3, and repo S10"; false alarm, two brief hard lines pruned it

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and that C1 and C3 are hard; does not establish the earlier unit's C-lines match this doc's (the record says "carried from the earlier unit").

`:167`: "[10]: [carried from the earlier unit's design choice 1: fails its C1 and C3, and repo S10]." `:84`: "- C1 hard (brief criterion 2) ..."; `:86`: "- C3 hard (repo H2, brief criterion 3) ...".

**Evidence:** `docs/working/research-2026-11-25-guides-paste-check-test.md:84-86,167`

---

## Claim 23: 8a9f9a84 row — `research-2026-11-25-dev-cycle-owner-facing-fixes.md:346, 344, 100`; [10] "pruned: S8", [8] partly S2; [13] on a brief line and S10; [7] is ✓ in every column (`:343`); [13] also fails brief line C5

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited row and C5's hardness; does not re-derive the label-only judgment beyond [7]'s all-✓ row.

`:343`: "| 7 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | survives |"; `:344`: "| 8 | ... | pruned: a dispatch per brief (S2), and an estimate is a judgment |"; `:346`: "| 10 | ... | pruned: S8 |"; `:100`: "| 13 | ... | pruned: C5 and S10 |"; `:76`: "- **C5 (hard).** The cycle can write and land the list."

**Evidence:** `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:76,100,335-346`

---

## Claim 24: f0726391 row — `research-2026-11-26-live-verify-trailer-scan.md:61`, (9) "pruned: 26 lines nobody acts on (S10)"; (9) prints the pick's zero lines plus 26 (`:51`, `:55-64`); and e4977f85 row — `research-2026-11-26-dev-cycle-one-decision-entries.md:44, 54, 52`, roadmap `:238` puts both under one choice

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:76-77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited line and quote; does not re-derive the label-only judgments.

Trailer scan `:61`: "| (9) two classes of line | 0 and 26 | pruned: 26 lines nobody acts on (S10) |"; `:51` is the candidates paragraph and `:53-64` the table. One-decision entries `:44`: "Pruned: 4 makes a finished merge wait on the user when a fail-closed alternative exists (S10); 5 spends a dispatch per question (S2) and the loop cannot answer it anyway."; `:52`: "4. Leave [4] `unrecognized` ...: the owner's choice is never acted on (S10)."; `:54`: "Pruned: 2 (out of scope here), 3 (...), 4 (S10), 5 (the owner's words)." Roadmap `:238` (e9e38cce): "e4977f85's research doc (... "What [4] does") pruned option 4 on S10 and option 5 on S2".

**Evidence:** `docs/working/research-2026-11-26-live-verify-trailer-scan.md:49-64`, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:40-54`, `docs/roadmap.md:238`

---

## Claim 25: "Of the eight flagged records, none had its outcome changed by a soft line: five are label only, two false alarms, and one (f6d555d8) was decided by a rule outside the file ... The 2026-11-11 audit's six records had the same shape (one unwritten rule, the rest wording or false alarms, no changed pick)" (also `:209`, "seven of eight ... on 2026-11-11, five of six, the sixth also an unwritten rule")

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:82, 209`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic of the doc's own table and the audit's summary; the per-row judgments are covered by Claims 18-24 to the extent stated there.

Table `:70-77` verdicts: unwritten rule (f6d555d8); label only (58efb632, 42e61464, 8a9f9a84, f0726391, e4977f85) = 5; false alarm (7df8055c, 044545c3) = 2. Audit `:68`: "One real drift: an unwritten rule decided a pick (case 1)."; `:69`: the S10 clause "(case 4)" (a false alarm at `:52`); `:70`: "Four "pruned on a soft line" flags were wording." No case is verdicted "acted as hard" (the term appears only in the definition at `:27`).

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:70-77`, `docs/working/research-2026-11-11-constraint-drift-audit.md:27,52,66-70`

---

## Claim 26: "The S8 line is the usual tiebreaker in Path C picks: it also broke ties in `research-2026-11-12-sandbox-return-research.md:76` ("tiebreaker: S8, one helper versus a multi-unit rewrite") and `research-2026-12-02-approval-carries-to-unchanged-tip.md:109` ("the tiebreaker is S8 and S5"), neither against reuse."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both quotes; "usual" is not exhaustively counted (sandbox-return `:111` shows one Path C tiebroken by S1 instead).

Sandbox return `:76`: "**Path C (tentative pick: 1C′; tiebreaker: S8, one helper versus a multi-unit rewrite).**"; approval carries `:109`: "No stated preference settles this, so the tiebreaker is S8 and S5 (smaller units first; value in real use)".

**Evidence:** `docs/working/research-2026-11-12-sandbox-return-research.md:76,111`, `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:109`

---

## Claim 27: "its step 3 says "Discard anything with ⚠ on a hard constraint or mostly ✗ across the board" (`workflows/divergent-design.md:172`)" (also `:197`, `:205` `:158-178`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:84, 197, 205`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, its step and line; does not cover the workflow's later survivor-count rules beyond reading them.

`workflows/divergent-design.md:158` is "### 3. Match and prune"; `:172`: "For approaches that score well overall but have one fixable weakness, briefly sketch how to fix it (1-2 sentences). Discard anything with ⚠ on a hard constraint or mostly ✗ across the board." `:174-178` continue with "When fewer than 3 survive".

**Evidence:** `workflows/divergent-design.md:156-180`

---

## Claim 28: "The clauses loops treat as prohibitions are the same ones as before: the S10 owner-wait clause (e4977f85, as in 546788f2 on 2026-11-11), the S1 ... clause (42e61464) and the S2 dispatch clause (e4977f85, 8a9f9a84). ... The owner kept the S10 and S8 clauses as they are on 2026-11-13 (Q-282 [1], Q-283 [1])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:85` (also `:122`, `:166`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each attribution and the Q-282/Q-283 subjects; does not establish no other record used these clauses.

e4977f85 `:44` cites S10's "wait on the user when a fail-closed alternative exists" and S2's dispatch; 8a9f9a84 `:344` "a dispatch per brief (S2)"; 42e61464 `:122` "(S1)". Audit `:48-52` covers 546788f2's S10 citation. Archive `:7027` "### Q-282 · constraint-s8-no-growth-clause" and `:7050` "### Q-283 · constraint-s10-owner-wait-clause", both answered [1] on 2026-11-13 (Claim 4).

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:44`, `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:344`, `docs/working/questions-archive.md:7027-7053`

---

## Claim 29: "The brief's own: the owner ratifies; no S1 wording for other authors (Q-422 [3], `docs/human-author/answers-12-7-26.txt:1`)" (also `:120`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:91, 120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the answer and option [3]'s meaning; does not cover Q-422's research doc.

`answers-12-7-26.txt:1`: "Q-422: [3]". `docs/working/questions.md:72` (e9e38cce): "| **[3] Never in this repo** | Each repo's own `docs/constraints.md` carries it |".

**Evidence:** `docs/human-author/answers-12-7-26.txt:1`, `docs/working/questions.md:59-76` (at e9e38cce)

---

## Claim 30: Left-out table rows from the decision log and owner files — rows 79-83 at `log.md:102-106` (owner 2026-11-01); row 90 at `:113` (Q-384 [1]); `feedback-10-29-26.txt:3` and row 78 with `scripts/lib/migrations.sh`; decision 040 with `scripts/questions.sh check`; decision 039; `answers-11-11-26.txt:16` and row 89

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:121-128`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each cited line and its subject; row 78 is an instance (one convention change shipped with a migration), not a statement of the general rule, which row 82 states more directly; does not verify that `questions.sh check` refuses every non-owner route under every condition (legacy entries only warn).

`log.md:102` (row 79) source: "The owner, 2026-11-01: remove every restriction without a specific, in-scope threat". `:113` (row 90): "The one-reviewer pass ... is not the rule, for small units either." and "answering Q-384: "[1] ..."". `feedback-10-29-26.txt:3`: "When conventions change, ... we also need migration instructions"; `:101` (row 78): "Other repos migrate with `mig failure-patterns-out-of-thoughts`"; `scripts/lib/migrations.sh` exists. Decision 040 `:3`: "so `docs/working/questions.md` is the owner's single entry point"; `scripts/questions.sh:464`: "route '$route' is refused in questions.md; it belongs in $home" (`:462` only warns for entries opened before `$LEGACY_BEFORE`). Decision 039 `:3`: "without widening which names or addresses are reachable". `answers-11-11-26.txt:15-16`: "Q-270:" / "[2] seems low cost to do now, but agreed that [4] is warranted as well."; row 89 (`log.md:112`) records Q-270 [2].

**Evidence:** `docs/decisions/log.md:101-113`, `docs/human-author/feedback-10-29-26.txt:3`, `docs/decisions/040-questions-doc-owner-only.md:3`, `docs/decisions/039-pin-resolver-to-phase-a.md:3`, `scripts/questions.sh:459-464`, `docs/human-author/answers-11-11-26.txt:15-16`

---

## Claim 31: "The H2 line has an owner-granted exception it does not state: `scripts/confine-tests.sh` runs under `unshare` after a warning when `bwrap` is missing (Q-272 [1] "to start"; log row 87, `docs/decisions/log.md:110`, "It is not written into `docs/constraints.md`"). The H1 line records its own interim exception (Q-149 [2])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:132`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row quote, the owner answer and H1's text; does not read `scripts/confine-tests.sh`'s fallback code.

`log.md:110` (row 87): "The `unshare` fallback in `scripts/confine-tests.sh` runs after its warning for now: a provisional exception to hard constraint H2 ..., granted by the owner as Q-272 [1] "to start". It is not written into `docs/constraints.md`." `answers-11-11-26.txt:12-13`: "Q-272:" / "[1] to start, ...". `docs/constraints.md` H1: "Known interim exception (Q-149 [2]): ...".

**Evidence:** `docs/decisions/log.md:110`, `docs/human-author/answers-11-11-26.txt:12-13`, `docs/constraints.md:3`

---

## Claim 32: "Its return question, Q-278, was rewritten on 2026-11-18 as an fyi (Q-300, answered `seen`) and a watch, Q-301 (`docs/working/watching.md:85`), which brings the run-or-refuse question back once an answer could change what the script does." (also `:198`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:132, 198`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three entries and the watch's line; does not establish the watch's current trigger state.

Archive `:7563-7564`: "Q-278: withdrawn" / "**Not answered: to be rewritten (owner, 2026-11-18).**"; `:7544-7546`: "### Q-300 · test-confinement-question-withdrawn" / "**Needs:** you: fyi · **Opened:** 2026-11-18" / "Q-300: seen". `docs/working/watching.md:85`: "### Q-301 · test-confinement-fallback-reachable"; `:88`: "Bring the test-confinement script's run-or-refuse question ... back to the owner once an answer could change what the script does."

**Evidence:** `docs/working/questions-archive.md:7544-7568`, `docs/working/watching.md:85-90`

---

## Claim 33: "Two records say so themselves (`research-2026-11-26-dev-cycle-one-decision-entries.md:77`, "S2's 30-line budget is for always-loaded context, and the skill loads only when the dev cycle runs"; `research-2026-11-25-dev-cycle-owner-facing-fixes.md:728`)."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lines; does not count other records.

One-decision `:77` ends with the quoted sentence verbatim. Owner-facing `:728`: "repo S2 itself is about agent dispatches and always-loaded context, which a skill's text is not".

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`, `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:728`

---

## Claim 34: "the quarterly threat-model walkthrough (Q-340 [1], `docs/human-author/answers-11-20-26-2.txt:1`)" and "`docs/human-author/answers-11-20-26.txt:124-236` is an agent's audit report pasted into an author path"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:134-135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the Q-340 answer and the paste's opening and closing; the interior of lines 124-236 was sampled, not read line by line.

`answers-11-20-26-2.txt:1`: "Q-340: [1]"; archive `:8996` "### Q-340 · threat-model-walkthrough-after-t12", option [1] "The cycle files one `you: walkthrough` each quarter". `answers-11-20-26.txt:124-126`: "Q-302:" / "```" / "Agent "Audit mid-Sept to Oct rubrics" finished · 9m 19s"; the fenced block closes at `:236` ("```"), followed at `:238` by "Q-327:".

**Evidence:** `docs/human-author/answers-11-20-26-2.txt:1`, `docs/working/questions-archive.md:8996-9010`, `docs/human-author/answers-11-20-26.txt:120-240`

---

## Claim 35: Reader B's tally table (H2 6/6/0 ... the H3 and S11 lines 0/0/0), "the reader's tally, not re-counted"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:140-152`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond the doc's own disclosure that the counts were not re-counted; the per-line counts would need a full read of the design-choice sections of all sixteen docs. The "Pruned alone 0" cells for H3 and S11 are consistent with what was checked in Claim 39.

paraphrased — no quote available because the claim is an aggregate over sixteen documents' design sections that this pass did not fully read. All sixteen listed docs exist.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:140-152,204`

---

## Claim 36a: "reuse won twice (`research-2026-11-19-area-b-ask-habituation.md`, choice B2, growing `scripts/questions.sh` over a second parser; `research-2026-12-02-approval-carries-to-unchanged-tip.md`, no separate library) and the S8 line won once, the git exec-state C1 pick the owner reversed."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:154`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named instances; does not establish the count is exhaustive (Claim 36b).

Area B `:156`: "[b] A `counts` subcommand in `scripts/questions.sh`. It reuses `parse_entries` and `ROUTES` ... (S3: one source of truth)"; `:158`: "[d] A new `scripts/ask-counter.sh`. It is small and isolated (S8). But it holds a second parser for the entry grammar (S3)"; `:161`: "S3 is the deciding constraint". Approval carries `:127`: "a separate `scripts/lib/` file would split the approval rule across two files (S3)". C1: Claim 13.

**Evidence:** `docs/working/research-2026-11-19-area-b-ask-habituation.md:153-161`, `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:127`

---

## Claim 36b: "The S3 and S8 lines pulled apart three times" (in sixteen docs)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:154`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing about exhaustiveness; establishing "exactly three" needs a full read of all sixteen design sections.

paraphrased — no quote available because the claim is a count over sixteen documents not fully read here; the three instances themselves are Claim 36a.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:154,204`

---

## Claim 37: "The H3 and S11 lines decided nothing and pruned nothing in sixteen docs; the H3 line was cited as agreement ten times."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:155`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers prune citations of H3 and S11 found by grep in the sixteen docs; does not establish the "ten times" count (11 of the 16 docs mention H3) or the "decided" column.

Each line was cited in one shared prune, never alone. `research-2026-11-26-code-review-every-pass.md:161`: "[12]: transcripts are not committed objects (H1, H3)." `research-2026-11-19-area-b-ask-habituation.md:122`: "| [3] | no, as the sole form | Final messages and notifications are not kept ... (H2: loud, and naming what happened). The push tool is Claude-Code-only (S11). ...". The precise version: "never pruned alone" (which is what the table's "Pruned alone" column says). The conclusion drawn ("no removal is proposed") is unaffected.

**Evidence:** `docs/working/research-2026-11-26-code-review-every-pass.md:161`, `docs/working/research-2026-11-19-area-b-ask-habituation.md:116-124`

---

## Claim 38: "a loop's own report about itself is never a gate input" (`research-2026-11-25-fact-check-policy-practice.md:181`) ... "that record notes the H4 line does not name self-reports (`:345`)"; "a new check never changes what existing artifacts mean" (`research-2026-11-26-code-review-every-pass.md:193`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:157, 162`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three cited lines; does not verify the "5 decisions" / "4 decisions" counts.

`:181`: "C2, hard (repo H4: ...; this doc's reading is that a line a loop writes about its own review is not re-checkable in that sense)". `:345`: "| A13 | Constraint H4 was paraphrased as covering self-reports, which it does not name | Mostly accurate | Fixed: reworded |". Code review every pass `:193`: "D2 (hard, brief criterion 5 and repo H4): no verdict changes, and a rubric from before the change reads as missing, not as an error."

**Evidence:** `docs/working/research-2026-11-25-fact-check-policy-practice.md:181,345`, `docs/working/research-2026-11-26-code-review-every-pass.md:193`

---

## Claim 39: "five docs argue whether `scripts/build-loop.sh`, `scripts/questions.sh`, `hooks/guard-trusted-writes.py` or `scripts/lib/dev-cycle-read.sh` may grow (e.g. `research-2026-12-02-approval-carries-to-unchanged-tip.md:170`, "not one of the files S8 freezes, but it grows")"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:166`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the quoted example and a heuristic grep; does not establish the exact count of five.

`:170`: "`scripts/build-loop.sh` is not one of the files S8 freezes, but it grows". A grep for S8 within 120 characters of those file names or "grow/freez/over-cap" hits seven of the sixteen docs (paraphrased — no quote available because the support is a grep count over multiple files, not a single passage), consistent with "five docs argue".

**Evidence:** `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:170`

---

## Claim 40: "The gate's git calls ran a repository's filter drivers, an H1 gap the git exec-state design recorded (`...git-hooks-config-writes-design.md:199-207`); the merge of `fix/gate-pin-filter-drivers` (999a9f3e) pinned filter drivers for the gate's read calls, and its research doc (`...gate-pin-filter-drivers.md`, "Residuals") states eight residuals that are left, among them filters in the three write calls and relocated submodule work trees."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:167`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the design doc span, the merge commit and the Residuals section's items; does not verify in `scripts/build-loop.sh` which calls are pinned (only the Residuals' own statement).

Design `:199`: "A repository filter ... runs in five of the gate's git calls in `scripts/build-loop.sh`"; `:207`: "gate logic sourced from agent-writable config, which H1 forbids whatever the attacker." `git log -1 999a9f3e`: "Merge branch 'fix/gate-pin-filter-drivers' (build-loop approved merge)", an ancestor of e9e38cce. Residuals (`gate-pin-filter-drivers.md:45-56`) has eight bullets, including `:53` "A filter still runs in the three write calls: land's `checkout-index` and `merge --ff-only` ..., and the `worktree add` ... the W status that guards the fast-forward is pinned" and `:50` "Relocated submodule work tree". But the eighth bullet, `:55`, is a nil finding, not a residual: "Other config families (brief's out-of-scope note): none found that the gate's work-tree calls would run once hooks, fsmonitor and filters are pinned." The precise version: "states seven residuals (and one family checked and found clear)". Mechanism and conclusion ("gate work under H1 as written, so nothing remains for this doc") are unaffected.

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:197-209`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:45-56`

---

## Claim 41: Owner question security-cost sentence: "an image-build change goes through `install.sh` or the Dockerfile, and a self-merged `install.sh` reaches your host at the next release (the known interim exception in hard constraint H1). Such a change carries a `Live-verified:` trailer (`Host-tool-tested:` for a host tool such as `cc-exit-scan.sh`), and the gate accepts "no" with a reason, so its live check can still be owed when it merges." (with the surrounding question text at `:173-193`: Q-424 summary, option [3]'s clause text, interim and brief c2)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:175-192`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the image-build routes named in the design doc, H1's exception text, the hook's two trailer classes and its presence-only trailer check, option [3]'s quoted clause and the c2 brief; does not establish that the gate requires a reason after "no" (it checks only that the trailer name is present; a reason is suggested in its message, not enforced).

Design `:183`: "Either `install.sh`'s `CLAUDE_HOME_SRC` or a Dockerfile `COPY` would have to add `cc-exit-scan.sh` and `cc-gitdir.sh`. `install.sh` and the Dockerfile are enforcement files, so the change needs a `Live-verified:` trailer". H1 at `docs/constraints.md`: "a self-merged `install.sh` reaches the host at the next release". `hooks/live-verify-gate.sh:116`: `enforcement='^devcontainer-config/(Dockerfile|...|install\.sh$|egress/)'`; `:124`: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'`; `:208-210`: `has_trailer() { grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg" }`; `:16-18`: "The value is free text on purpose — ... or `Live-verified: no — <why, and what will run it>`". Option [3]'s clause ", and a change one `git revert` undoes" is the end of the S8 line verbatim. `docs/working/briefs/2026-12-07-git-exec-state-c2.md:12`: "The owner answered Q-424 [2] ("abandon C1 for C2")". Question summary matches Claims 12-14.

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:183`, `docs/constraints.md:3`, `hooks/live-verify-gate.sh:13-27,116-126,195-215`, `docs/working/briefs/2026-12-07-git-exec-state-c2.md:8-21`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 37** (`docs/working/research-2026-12-07-constraints-amend-pass.md:155`): H3 and S11 each shared one prune (H3 with H1 at `research-2026-11-26-code-review-every-pass.md:161`; S11 with H2 at `research-2026-11-19-area-b-ask-habituation.md:122`); say "pruned nothing alone".
- **Claim 40** (`docs/working/research-2026-12-07-constraints-amend-pass.md:167`): the Residuals section has eight bullets, but the last (`gate-pin-filter-drivers.md:55`) reports none found; say "seven residuals".

### Unverifiable
- **Claim 35** (`docs/working/research-2026-12-07-constraints-amend-pass.md:140-152`): reader B's per-line tally; needs a full re-count over sixteen design sections (the doc already says it was not re-counted).
- **Claim 36b** (`docs/working/research-2026-12-07-constraints-amend-pass.md:154`): "pulled apart three times" as an exhaustive count; the three instances are verified (36a).

---

## Execution log

All commands ran with cwd `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass` at ce133901. Output is reproduced verbatim.

**E1** — 2026-12-08T00:56:11Z and 00:56:16Z

```
$ timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/constraints.md
constraints ok 4-hard 10-soft: docs/constraints.md (draft)
exit 0
$ timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/working/research-2026-12-07-constraints-amend-pass.md
constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)
exit 0
```

**E2** — 2026-12-08T00:55Z (block comparison, string equality, word counts; D = the research doc)

```
$ diff <(git show main:docs/constraints.md) <(sed -n '20,43p' $D)
17c17
< S3: Reuse the existing reviewed mechanism (launcher, installer, gate, helper) before adding a second; one trust regime and one code path per job, and one source of truth per rule or grammar, never restated.
---
> S3: ... never restated. Where reuse and the S8 line pull apart, reuse ranks higher: changing a reviewed mechanism, even when that touches the image build or needs a live check, beats a new second copy that is smaller or easier to revert.
24c24
< S11: Portable where it costs little: ...
\ No newline at end of file
---
> S11: Portable where it costs little: ...
diff exit 1
$ git show e9e38cce:docs/constraints.md | diff - <(git show main:docs/constraints.md) && echo same-e9-main
same-e9-main
$ N=$(sed -n 36p $D | sed 's/.*never restated\. //'); echo "$N" | wc -w
39
$ echo "It outranks the S8 line where the two pull apart." | wc -w
10
$ [ "$(sed -n 51p $D)" = "+$(sed -n 36p $D)" ] && echo diffplus-eq
diffplus-eq
$ [ "$(sed -n 50p $D)" = "-$(git show main:docs/constraints.md | grep '^S3:')" ] && echo diffminus-eq
diffminus-eq
$ [ "$(sed -n 179p $D)" = "> $N" ] && echo quote-eq
quote-eq
```
(The two `...` in the diff output above elide repeated S3/S11 text that is shown in full on the preceding line; nothing else is elided.)

**E3** — 2026-12-08T00:59:26Z

```
$ timeout 30 rg -n -i 'constraints\.md|soft (line|constraint)|prun|tiebreak|amend' docs/failure-patterns.md
exit 1
$ timeout 30 rg -n -i 'constraint|reuse|second copy|second implementation' docs/failure-patterns.md
34:Reuse an existing category when it fits. If none fit, add yours to this list in the same commit so the next diagnosis can reuse it.
52:The categories below are **the** categories — reuse one rather than coining a new
exit 0
```

**E4** — 2026-12-08T00:56:11Z (first 30 characters of each match)

```
$ rg -n '^[-*> ]*[*_]*[HS][0-9]' docs/working/research-2026-12-07-constraints-amend-pass.md | cut -c1-30
22:H1: Code that gates, review
25:H2: A gate or boundary fail
28:H3: Every behavioural chang
31:H4: An LLM judgment is a de
34:S1: Security measures are p
35:S2: Cost scales by passes,
36:S3: Reuse the existing revi
37:S4: Put mechanical steps in
38:S5: Establish the motive be
39:S6: A new script, skill or
40:S7: Measure before budgetin
41:S8: Keep units small and de
42:S10: Spend the user's atten
43:S11: Portable where it cost
50:-S3: Reuse the existing rev
```

No process was left running; every command ran in the foreground under `timeout` or completed immediately.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to the output path named at the end of this prompt, structured per the code-fact-check skill, with every checkable claim in the research doc verdicted.
- Answered: yes — all eight focus areas verdicted; 41 claims, 2 Mostly accurate, 2 Unverifiable (reader-B counts the doc itself flags as not re-counted).
- Out of scope: the `docs/reviews/` records in the diff (context only); design judgments (option ranking, "would have flipped C1") as non-checkable rationale; reading `scripts/build-loop.sh` to confirm which gate calls the filter pin covers.
- Escalate: nothing blocking; two one-word precision fixes (Claims 37, 40) for the author if wanted.
- Decisions I made: captured raw output inline in an Execution log appendix instead of `docs/reviews/execution-logs/`, because the brief allows writing only this report; verdicted the eight drift-table rows as citation checks plus one tally claim rather than re-adjudicating each label-only/false-alarm judgment.
