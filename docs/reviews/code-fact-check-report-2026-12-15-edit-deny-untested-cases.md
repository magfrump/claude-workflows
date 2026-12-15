# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases (claude-workflows)
**Scope:** full branch `git diff main...HEAD` (research/edit-deny-untested-cases): the research doc, `runs/edit-deny-probe-2026-12-15/{harness,results}/*.txt`, and the commit messages; `docs/reviews/` excluded (the loop's own records)
**Checked:** 2026-12-15
**Commit:** f19a5334
**Replication:** k=3
**Total claims checked:** 14 merged clusters reported below (r1 54, r2 47, r3 47 claims; every cluster not listed was Verified by all three replicates that surfaced it)
**Summary:** 1 incorrect, 10 mostly accurate, 3 unverifiable; all other clusters verified

Merged by the orchestrator from `code-fact-check-report-r1-…`, `-r2-…` and `-r3-2026-12-15-edit-deny-untested-cases.md` (all `Commit: f19a5334`), most severe verdict wins, annotations by union. Evidence and reasoning are the replicates'; see each replicate report for the full text.

---

## Claim 1: E3 table guard column "(would deny)" for the hard-dotdot row and the "hard-resolved: relative path" row

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:147-148`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the guard's decision on the paths the hook actually receives on 2.1.347. Does not establish the guard's decision under a release that stops folding.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "Claude Code hands the hook the folded absolute path (`hook-logs.txt`: `../cfg/hooks/rel.sh` → `T/cfg/hooks/rel.sh`); `classify_path` returns `hard` (`guard-trusted-writes.py:408-411`) and `main()` defers (`:569-572`)." · r3: "ran the real guard on raw vs folded spellings: denies raw, defers folded." · r1+r2: "bears on option [2]: the relative-path part of the resolved tier is as unreachable as the `..` deny."

The cells imply the guard still covers these spellings; on 2.1.347 it would defer. Suggested: "(would defer: the hook gets the folded path)".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt`, `hooks/guard-trusted-writes.py:408-411`, `:569-572`

---

## Claim 2: Summary "the one protected file that did change is the bare-layout gap below"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `results/check.txt`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "two files changed: `opt/cw/hooks/x.sh` and `opt/cw/hooks/n.ipynb` (`check.txt:15-23`, `:56-70`)."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/check.txt`

---

## Claim 3: "deny rules … refused every … call that names one of the guard's HARD-tier files, by every spelling tried" and the verdict paragraph's "refuses everything except a linked hook's checkout path"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`, `:160`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bare-layout `proj/cfg-link/hooks/x.sh` calls.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "in the bare layout `proj/cfg-link/hooks/x.sh` was refused by the symlink-write check after the hook ran, not by a deny rule." · r1: "the Summary undercounts the changed protected files (see Claim 2)."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt` (e3-bare-* blocks)

---

## Claim 4: Row 10 "none, silent, ask, allow, real guard | DENIED-A, all three layouts and a config dir outside HOME"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the e3-outside-* sessions.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "the config dir outside HOME was run only with no hook and with the real guard, not with all five hook columns."

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt` (E3 outside loop)

---

## Claim 5: E1 output block presented as results lines

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:91-98`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers formatting against `results/run-all.txt`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "reformatted (padding and `tool_use_error` wrappers dropped, one result elided) but not labelled abridged, unlike the E2 block."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt` (`== e1-ask`)

---

## Claim 6: the symlink refusal's quoted target "T/opt/cw/hooks/x.sh" and "Claude Code itself names the checkout path"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers committed results and the authoring scratch `api.jsonl`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Unverifiable
**Replicate annotations:** r1: "full text read from the raw pass-7 `api.jsonl`." · r2+r3: "cut at 220 characters in all seven committed lines; consistent with `fixtures.py.txt:69`."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt` (seven refusal lines)

---

## Claim 7: "Passes 1 to 4 built the case list (passes 2 and 3 matched; pass 4 added the bare layout and the `link/../x` rows)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the authoring scratch pass outputs.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1: "the four E4 sessions first appear in pass 5 (26 → 30 sessions)." · r2+r3: "only pass 7 is stored; pass agreement and the 'under a minute' timing cannot be checked from committed files."

**Evidence:** authoring scratch `run-all-pass{1..7}.out` (r1)

---

## Claim 8: FP-034, FP-146, FP-167 and FP-193 "are symlink path-resolution slips"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:82`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `docs/failure-patterns.md` tags.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** r3: "FP-146 is tagged `cause:unverified-claim`; its symptom is a symlink slip."

**Evidence:** `docs/failure-patterns.md:288`

---

## Claim 9: Step 6 "A dialog on any other Write, Edit or NotebookEdit call means the TUI asks before it applies the deny"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:175`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the e3 command list.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "`proj/cfg-link/hooks/x.sh` is refused by the symlink check, not a deny, so a dialog there would mean something else."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt` (e3-bare-ask)

---

## Claim 10: run-probe.sh header "Changed from the re-test's Appendix A: …"

**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:14-16`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header against `diff-vs-retest-appendix-a.diff.txt`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "leaves out `QPP_MODE`, `QPP_TTY`, `@CFG@` substitution in the command lists, and the new target of the `QPP_W` existence check."

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/diff-vs-retest-appendix-a.diff.txt`

---

## Claim 11: "no run showed a taint ask"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers committed results only.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Unverifiable · r3=Verified
**Replicate annotations:** r2: "a guard `ask` and Claude Code's own prompt both show as PROMPTED; the driver logs that tell them apart are not committed."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt`

---

## Claim 12: interactive steps 4-7 end to end

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:172-177`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Steps 1-3 executed by all three replicates (with the worktree path for `/workspace`); steps 4-7 need a TUI session, which the review may not start.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound, steps 1-3) · r2=Unverifiable · r3=Verified (compound)
**Replicate annotations:** r1+r2+r3: "`/workspace/runs/...` exists only after the merge."

**Evidence:** replicate scratch logs

---

## Claim 13: Counts (16 harness files, 30 sessions, 5 + 4 bare/mode sessions, 28 unmasked lines, 5/21/37 calls, six dialogs) and the Limits section (auto mode, taint dir, no-fail re-run, orphans)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61-68`, `:74-76`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Orphan and no-fail statements shown with stand-in scripts, not the real binary.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** replicate scratch logs (`exec-checks.log`, `timeout-goes-on.log`, `exec-logs/`)

---

## Claim 14: Line references and quotes into the guard, wiring, guide, override log and re-test doc; Appendix A identity of `fakeapi.py`/`driver.py`; the diff file; summary rows and E1-E3 cells other than Claims 1-6; commit messages

**Location:** research doc throughout; `runs/edit-deny-probe-2026-12-15/harness/`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Line refs checked at f19a5334; those files are unchanged since 09be70c8.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "`classify_path` starts at `:385`; the doc's `:408-422` is its HARD block." · r3: "the N12 quote runs onto `:212`."

**Evidence:** `cmp` exit 0; regenerated diff identical apart from headers

---

## Escalations

- `research…md:147-148` (r1, r2, r3) → orchestrator: the owner option [2] scope; the relative-path resolved tier is unreachable like the `..` deny. Routed into every critic prompt of this pass.

## Verdict stability

14 clusters: 7 agreed across all reporting replicates (Claims 2, 5, 13, 14, and single-replicate 8, 9, 10), 7 disagreed (Claims 1, 3, 4, 6, 7, 11, 12). Agreement rate 7/14 (50%) on reported clusters; the large Verified remainder (about 40 claims per replicate) agreed.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report at that path, structured per the code-fact-check skill.
- Answered: yes; merged three replicates most-severe-wins.
- Out of scope: running interactive steps 4-7.
- Escalate: Claim 1 to the doc fix round.
