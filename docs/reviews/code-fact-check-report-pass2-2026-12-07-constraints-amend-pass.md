Commit: a630b8fd

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass`, branch `docs/constraints-amend-pass`)
**Scope:** `git diff 4b3512c0..HEAD -- docs/working/research-2026-12-07-constraints-amend-pass.md` (fix commit a630b8fd, addressing pass 1's findings); the rest of the doc and the docs/reviews/ artifacts are context only
**Checked:** 2026-12-07
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 14
**Summary:** 13 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log `docs/reviews/hallucination-patterns.md` read first. Its closest entries are count claims (lines 28, 30: test tallies that did not match `bats --count`). Claims 1, 3, 4 and 6 below are counts of that kind. Every one was recounted against its source and matches, so none repeats the pattern.

Legibility-target names who reads the claim and acts on it: **owner** (the owner-question text), **cycle** (the dev cycle and loops reading the research doc), **skill author** (the constraints-builder notes).

---

## Claim 1: "The proposed block adds one sentence (39 words) to the S3 line and nothing else."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner, cycle
**Scope:** Covers the word count of the appended sentence (whitespace-split). It does not establish the "nothing else" half of the claim, which pass 1 checked and which this diff does not change.

The appended sentence at `:36` is `Where reuse and the S8 line pull apart, reuse ranks higher: changing a reviewed mechanism, even when that touches the image build or needs a live check, beats a new second copy that is smaller or easier to revert.` A python3 `str.split()` count gives 39 (see Claim 6 for the command).

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:36`; scratch run under `/tmp/claude-1000/s/138577515640/scratchpad/2026-12-07-constraints-amend-pass/fc2/` (command and output in Claim 6)

---

## Claim 2: "Verdicts use that audit's words, **label only** (...), **unwritten rule decided** and **false alarm**, plus one of this pass's own, **changed the pick** (the audit's nearest term was "acted as hard")."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle
**Scope:** Covers the audit's verdict vocabulary and the "label only" gloss. It does not establish that this pass applied the verdicts the same way the audit did; that is a judgment call, not a checkable fact.

The audit's list, `docs/working/research-2026-11-11-constraint-drift-audit.md:27`: "Verdicts: **acted as hard** (a soft line removed an option that would otherwise have competed), **label only** (the record says "pruned" but the option lost on the ranking soft lines are for, or on a hard or brief line too), **unwritten rule decided**, **false alarm**." "changed the pick" does not appear in the audit, and "acted as hard" is its only verdict for a soft line deciding an outcome. The doc's gloss on "label only" paraphrases the audit's.

**Evidence:** `docs/working/research-2026-11-11-constraint-drift-audit.md:27`

---

## Claim 3: "Of the eight flagged records, none had its outcome changed by a soft line: five are label only, two false alarms, and one (f6d555d8) was decided by a rule outside the file"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:82`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner, cycle
**Scope:** Covers the tally against the doc's own table at `:70-77`. It does not re-derive each row's verdict from its source record; pass 1 did that, and this diff changes no verdict except in the f0726391 and e4977f85 cells (Claims 7 and 8).

The table's verdict column reads: f6d555d8 "unwritten rule decided" (`:70`); 58efb632 "label only" (`:71`); 7df8055c "false alarm" (`:72`); 42e61464 "label only" (`:73`); 044545c3 "false alarm" (`:74`); 8a9f9a84 "label only" (`:75`); f0726391 "label only" (`:76`); e4977f85 "label only" (`:77`). That is five label only (58efb632, 42e61464, 8a9f9a84, f0726391, e4977f85), two false alarms (7df8055c, 044545c3) and one unwritten rule (f6d555d8). The Q-424 row (`:78`) is "not a drift-check flag", so eight flagged records is also correct. This fixes pass 1's miscount ("Six are label only and two false alarms", which added up to nine).

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:70-78`

---

## Claim 4: "The 2026-11-11 audit's six records had the same shape (one unwritten rule, the rest wording or false alarms, no changed pick), with different counts."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle
**Scope:** Covers the audit's per-case verdicts and its summary. It does not establish a per-record count for the audit, because two of the audit's cases carry two verdicts each; the claim avoids giving one.

The audit's verdicts per case: case 1 (605d4c18) "**label only**" for the checklist and "**unwritten rule decided**" for the script home (`research-2026-11-11-constraint-drift-audit.md:32-33`); case 2 "**Label only**" (`:39`); case 3 "**Label only**" (`:46`); case 4 "**False alarm**" (`:52`); case 5 "**False alarm** for drift" (`:57`); case 6 "**Label only**" and "**False alarm**" (`:62-63`). Its summary: "One real drift: an unwritten rule decided a pick (case 1)" (`:68`) and "Four "pruned on a soft line" flags were wording" (`:70`). No case gets "acted as hard". So the audit has one unwritten rule, the rest label only or false alarm, and no changed pick, which is the stated shape. Its counts differ from this pass's (by flag: four label only, three false alarms, one unwritten rule).

**Evidence:** `docs/working/research-2026-11-11-constraint-drift-audit.md:27-70`

---

## Claim 5: "each option of the S3 question quotes its exact text, so answering it is the ratification"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:108`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle
**Scope:** Covers whether each of options [1] to [4] states the exact text it commits. It does not establish that the cycle will file the entry with those texts intact.

Option [1] is "Append the sentence above to the S3 line" (`:187`), and the sentence is quoted at `:179`. Option [2] quotes "It outranks the S8 line where the two pull apart." (`:188`). Option [3] quotes the clause it removes, ", and a change one `git revert` undoes" (`:189`). Option [4] is "`docs/constraints.md` stays as it is" (`:190`), which has no text to quote.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:177-190`

---

## Claim 6: The quoted sentence of option [1] is the sentence in the copy-ready block and the diff fence, and it is 39 words; option [2]'s sentence is 10 words

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:177-179, 187-188`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers byte equality of the `:179` quote (after `> `) with the tail of the S3 line from "Where reuse" in `:36` and `:51`, and the whitespace-split word counts. It does not establish equality with the copy of the sentence in the owner's entry once the cycle files it.

Command, run in `/tmp/claude-1000/s/138577515640/scratchpad/2026-12-07-constraints-amend-pass/fc2/` at about 2026-12-08T00:50Z (exit 0). It used a python3 heredoc that compared `L[178][2:]` with the substring from "Where reuse and the S8 line pull apart" in `L[35]` and in `L[50]`, then split each sentence on whitespace. Output: `True True 39` and `10`. The output was not saved to a file, because the brief allowed edits to this report only. The line above is the full output.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:36`, `:51`, `:179`, `:188`; cwd `/tmp/claude-1000/s/138577515640/scratchpad/2026-12-07-constraints-amend-pass/fc2/`

---

## Claim 7: "label only: (9) prints the pick's zero lines plus a second class of 26 lines nobody acts on (`:51`, `:55-64`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** cycle
**Scope:** Covers the (9) row and the candidate list at the cited lines. It does not establish which rule produces (9)'s zero-line class: the source says only "git's block, with the looser matches printed as a second class of line". Reading it as the pick's own zero lines fits the "0 and 26" cell, but the source does not say it outright, hence Medium.

`docs/working/research-2026-11-26-live-verify-trailer-scan.md:51` lists "(9) git's block, with the looser matches printed as a second class of line". `:61` reads "| (9) two classes of line | 0 and 26 | pruned: 26 lines nobody acts on (S10) |". `:58` gives the pick "| (4) line below the subject | 0 | kept |". The citations `:51` (the candidate list) and `:55-64` (the table rows) are correct. Pass 1's drift, "(9) is the pick (4) plus 26 noisy lines", is gone.

**Evidence:** `docs/working/research-2026-11-26-live-verify-trailer-scan.md:51`, `:55-64`

---

## Claim 8: e4977f85 row: "option 4 pruned on the S10 line in two design choices, option 5 on the S2 line in the first (`:44`)" / "in the first, option 5 "the loop cannot answer it anyway" (`:44`); in "What [4] does", option 4 leaves the owner's choice "never acted on" (`:52`). The roadmap record (`docs/roadmap.md:238`) puts both under one choice"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle
**Scope:** Covers the two design choices' prune lines and the roadmap line. It does not establish whether option 5 of the second choice was pruned on a soft line. The source says "5 (the owner's words)" (`:54`), and the doc does not claim otherwise.

First choice, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:44`: "Pruned: 4 makes a finished merge wait on the user when a fail-closed alternative exists (S10); 5 spends a dispatch per question (S2) and the loop cannot answer it anyway." "What [4] does", `:52`: "4. Leave [4] `unrecognized` (record and final message only): the owner's choice is never acted on (S10)." `:54`: "Pruned: 2 (out of scope here), 3 (...), 4 (S10), 5 (the owner's words)." Roadmap, `docs/roadmap.md:238`: "e4977f85's research doc (..., "What [4] does") pruned option 4 on S10 and option 5 on S2". That line puts both prunes under one choice, which is what the doc says.

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:44`, `:52`, `:54`; `docs/roadmap.md:238`

---

## Claim 9: "Its return question, Q-278, was rewritten on 2026-11-18 as an fyi (Q-300, answered `seen`) and a watch, Q-301 (`docs/working/watching.md:85`), which brings the run-or-refuse question back once an answer could change what the script does. No wording is proposed here: writing the exception in would settle what that watch is meant to ask."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:132`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner, cycle
**Scope:** Covers Q-278's rewrite note, Q-300's route and answer, and Q-301's location, purpose and interim. It does not establish whether Q-301's conditions have fired since; no iteration record was read.

`docs/working/questions-archive.md:7564` (Q-278): "**Rewritten 2026-11-18 as fyi Q-300 (withdrawn: no answer changes anything today) and watch Q-301**". `:7544-7546`: "### Q-300 · test-confinement-question-withdrawn" / "**Needs:** you: fyi · **Opened:** 2026-11-18 · **Status:** ANSWERED" / "Q-300: seen". `docs/working/watching.md:85` is the heading "### Q-301 · test-confinement-fallback-reachable", and its body (`:88`) reads: "Bring the test-confinement script's run-or-refuse question (...) back to the owner once an answer could change what the script does." The watch's interim supports the "no wording" reasoning: "No line is added to `docs/constraints.md` while this is open."

**Evidence:** `docs/working/questions-archive.md:7544-7546`, `:7561-7564`; `docs/working/watching.md:85-96`

---

## Claim 10: "the merge of `fix/gate-pin-filter-drivers` (999a9f3e) pinned filter drivers for the gate's read calls, and its research doc (..., "Residuals") states what is left (filters in the three write calls, relocated submodule work trees)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:167`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle
**Scope:** Covers the merge identity, the read-call pin and the contents of the Residuals section. It does not establish whether every residual counts as "gate work under the H1 line"; at least one (global lfs config) is a correctness gap, not an H1 one.

`git log -1 999a9f3e` shows "Merge branch 'fix/gate-pin-filter-drivers' (build-loop approved merge)". The design chose "**B. Pin the four read-only calls (...); leave the three writes (restore, fast-forward, `worktree add`) unpinned.**" (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30`, excerpt; the enclosing Design section runs `:23-44` and was read). The doc's parenthetical, however, names two residuals as if they were the whole list. The section "## Residuals (stated, not closed)" (`:45-55`) has eight bullets. They include the two named: "A filter still runs in the three write calls" (`:53`) and "Relocated submodule work tree" (`:50`). They also include "Global lfs config" (`:47`, "may deserve its own brief"), "Enumeration window" (`:48`), "Cost" (`:49`), a failing or hanging filter (`:51`), "False refusal" (`:54`) and "Other config families" (`:55`, none found). A more precise version: "states what is left (among it, filters in the three write calls and relocated submodule work trees)". The conclusion, that nothing remains for this doc, still holds.

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:23-55`; `git log --oneline -1 999a9f3e`

---

## Claim 11: Option [1]'s and [2]'s cost cells: "One commit; 39 words in every loop prompt" / "One commit; 10 words per prompt"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:187-188`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the word counts only. It does not establish the "in every loop prompt" mechanism, which belongs to the unchanged S2/Cost framing that pass 1 checked.

Same run as Claim 6: 39 and 10 words. This replaces pass 1's "about 45" and "about 12".

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:179`, `:188`; run in Claim 6

---

## Claim 12: "The security cost it discounts: an image-build change goes through `install.sh` or the Dockerfile, and a self-merged `install.sh` reaches your host at the next release (the known interim exception in hard constraint H1). Such a change still needs its `Live-verified:` trailer and live check."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:181`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the H1 exception text, the image build's path through install.sh and the Dockerfile, and the gate's trailer requirement for those two files. Three adjacent facts are not covered. A comment-only diff to an enforcement file is exempt from the trailer (`hooks/live-verify-gate.sh:130-195`). Other files COPYed into the image (`init-firewall.sh`, `egress/`) are also enforcement files. And `cc-exit-scan.sh`, the file the motivating C2 reuse builds on, is a host tool that needs `Host-tool-tested:`, not `Live-verified:` (`:124`). None of these contradicts the sentence, which names only install.sh and the Dockerfile.

`docs/constraints.md:3` (H1): "Known interim exception (Q-149 [2]): the health check runs the change's own `scripts/` and `test/`, and a self-merged `install.sh` reaches the host at the next release." `hooks/live-verify-gate.sh:116`: `enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'`. `:195`: `if [ -n "$boundary_touched" ] && ! comment_only_diff "$boundary_touched"; then need+=("Live-verified"); fi`. `CLAUDE.md:11`: "A change to an enforcement file needs a `Live-verified:` (or `Host-tool-tested:`) trailer". `devcontainer-config/install.sh:121` assembles the build payload (`PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh ... claude-home)`). The brief for the reuse build states the same rule: "`install.sh` and the Dockerfile are enforcement files, so the change carries a `Live-verified:` trailer" (`docs/working/briefs/2026-12-07-git-exec-state-c2.md:21`).

**Evidence:** `docs/constraints.md:3`; `hooks/live-verify-gate.sh:113-124`, `:130-195`; `CLAUDE.md:11`; `devcontainer-config/install.sh:121`; `docs/working/briefs/2026-12-07-git-exec-state-c2.md:21`

---

## Claim 13: "The reuse build of the git exec-state flag (brief `docs/working/briefs/2026-12-07-git-exec-state-c2.md`) already follows your Q-424 answer, so nothing waits on this." and "**Read:** ..., sections "Design choice" and "Proposed diff"."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:183`, `:192`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the brief's existence and goal and the presence of both named sections. It does not establish that the build loop has started or finished.

The brief exists. Its goal (`docs/working/briefs/2026-12-07-git-exec-state-c2.md:8`) reads "Build the read-only "git exec state" section ... with sub-choice C2 of the design pass: reuse `devcontainer-config/cc-exit-scan.sh`'s reviewed snapshot". Its motive (`:12`) is "The owner answered Q-424 [2] ("abandon C1 for C2")". The research doc has "## Design choice: how the S3 and S8 lines rank (divergent design)" (`:87`) and "## Proposed diff" (`:45`).

**Evidence:** `docs/working/briefs/2026-12-07-git-exec-state-c2.md:1-21`; `docs/working/research-2026-12-07-constraints-amend-pass.md:45`, `:87`

---

## Claim 14: "The H2 line's unstated `unshare` exception goes with watch Q-301 (the test-confinement script's run-or-refuse question, waiting until an answer could change what the script does)" and the skill note "seven of eight here, the eighth an unwritten rule; on 2026-11-11, five of six, the sixth also an unwritten rule"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:198`, `:209`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** cycle, skill author
**Scope:** Covers Q-301's description (`:198`) and the record-level counts in the skill note (`:209`). It does not settle one classification question: the note counts the two false alarms here as "the record's wording", while the audit's summary uses "wording" for four label-only flags and keeps the false alarms apart (`research-2026-11-11-constraint-drift-audit.md:70`). The audit's own definition of "wording" (the option lost "on the ranking ... or on a brief line") does cover false alarms, so the count stands.

`:198` matches `docs/working/watching.md:88`, quoted in Claim 9. Skill note: here, 5 label only plus 2 false alarms make seven, and f6d555d8 is the unwritten rule (Claim 3). On 2026-11-11, cases 2 to 6 carry only label-only or false-alarm verdicts, and case 1 is the unwritten rule (`research-2026-11-11-constraint-drift-audit.md:32-33`, `:68`), so five of six with the sixth an unwritten rule. This fixes pass 1's "eight of eight / six of six".

**Evidence:** `docs/working/watching.md:85-96`; `docs/working/research-2026-11-11-constraint-drift-audit.md:27-70`; `docs/working/research-2026-12-07-constraints-amend-pass.md:70-77`

---

## Parse run (provenance only, not a counted claim): `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/working/research-2026-12-07-constraints-amend-pass.md`

Recorded here so the run has provenance. The doc's statement of this result (`:62`) is unchanged by the fix and was checked in pass 1. Run in `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass` at 2026-12-08T00:50:37Z, exit 0. Output (captured to `/tmp/claude-1000/s/138577515640/scratchpad/2026-12-07-constraints-amend-pass/fc2/parse.txt`): `constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`. This matches `:62`. `rg -n '^[-*> ]*[*_]*[HS][0-9]'` lists the block's fourteen lines (`:22-43`) plus `:50` (`-S3:`), also as `:62` says. The fix commit did not break the parse.

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- none

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-12-07-constraints-amend-pass.md:167`): the parenthetical names two of the eight Residuals bullets as though they were the whole list. Write "among it" or similar. The other residuals are global lfs config, the enumeration window, cost, failing or hanging filters, false refusal and other config families.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-07-constraints-amend-pass/docs/reviews/code-fact-check-report-2026-12-07-docs-constraints-amend-pass-pass2.md, structured per the code-fact-check skill, verdicting every checkable claim the fix commit changed or added.
- Answered: yes. All seven listed claim groups and every other changed hunk in the diff were verdicted. The parse was run.
- Out of scope: the docs/reviews/ artifacts in 9450f494 and a630b8fd, and the unchanged rest of the research doc (pass 1).
- Escalate: nothing blocking. Claim 10 is a one-word fix.
- Decisions I made: I ran the parse and the word counts and recorded their output inline and in scratch rather than under `docs/reviews/execution-logs/`, because the brief allowed edits to this report only. I counted the 2026-11-11 audit by record, not by flag, for the skill note (Claim 14), because the note counts records.
