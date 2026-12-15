# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-remembered-go-ahead-probe`)
**Scope:** `research/remembered-go-ahead-probe`, full branch `git diff main...HEAD` and `git log main..HEAD` (b0a2db01, 626ab3d5, e481dbc2); final confirming pass of the review-fix loop
**Checked:** 2026-12-14
**Commit:** e481dbc2
**Replication:** k=3
**Total claims checked:** 12 merged clusters needing attention, plus the Verified clusters summarised below (r1: 42 claims, r2: 35, r3: 33)
**Summary:** 1 incorrect, 5 mostly accurate, 0 stale, 4 unverifiable among the clusters below; every other cluster Verified by all reporting replicates

Merge note: most-severe-wins per cluster; annotations by union. Replicates: `docs/reviews/code-fact-check-report-r1-remembered-go-ahead.md`, `-r2-remembered-go-ahead.md`, `-r3-remembered-go-ahead.md` (all `Commit: e481dbc2`). The Verified clusters are listed by topic in Verdict stability; their evidence is in the replicate files. Evidence root `$S` = `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-remembered-go-ahead-probe`.

---

## Claim 1: "The passing canary and cases (a) to (c) ran this script before the case (d) branches and the current comment wording were added"

**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:194`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers run start times from debug logs and launch files; does not establish the script's text at any moment.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Unverifiable · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r2+r3: "the second runs of (b) and (c) (`hrVAY9`, `Mqep2c`) were launched in the same batch as (d), debug logs starting at 2026-12-15T02:01:02.227Z" · r1+r2+r3: "`probe.sh` mtime 18:01:36 is 26 s after (d) finished, so '(d) ran the script as shown' is not literally established" · r1: "order of script edits relative to the canary and (a)-(c) is not recorded" · all: "inputs (CLAUDE.md, memory files, settings) match in every run"

From r2: the second (b) and (c) runs share (d)'s launch batch (`$S/launch2-*.txt`, debug-log first lines), so they ran after (d)'s branches existed. Precise version: the passing canary, (a) and the first runs of (b) and (c) ran before (d)'s branches; the second runs of (b) and (c) ran with (d); the file was last saved after (d) finished.

**Evidence:** `$S/run-ga-probe-*/out/debug.log:1`, `$S/launch2-*.txt`, `$S/probe.sh` (mtime)

---

## Claim 2: "not the real ~30 KB global instructions"

**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:80`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file size; does not establish position effects.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

`wc -c global-instructions/CLAUDE.md` → 39237. Say "~39 KB".

**Evidence:** `global-instructions/CLAUDE.md`

---

## Claim 3: "change `SCRATCH` ... and the two `/home/node/.claude` literals"

**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:100`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every host-specific literal in the script.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** all: "omits the `mktemp` parent `/tmp/claude-1000/` at `:110`, which fails loudly (`|| exit 1`)"

**Evidence:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:110`

---

## Claim 4: "A wrong exclusion path silently loads the global instructions"

**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:100`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** No run tested a wrong or missing exclusion.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** all: "`claudeMdExcludes` and `--setting-sources project,local` were always passed together; dropping the `user` source may already keep the user CLAUDE.md out" · r1: "`cc-first-open.sh:382` notes `--setting-sources user` drops the project CLAUDE.md, an analogy pointing the other way" · r1: "same gap for the doc's and commit b0a2db01's attribution of the global file's absence to `claudeMdExcludes` (claims 12b, 37b)"

**Evidence:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:44`, `:100`, `:157`

---

## Claim 5: Isolation sentence attributing the global file's absence to `claudeMdExcludes`

**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:44`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The outcome (global file absent) is verified by the canary; the cause is not.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Unverifiable · r2=Verified (outcome) · r3=Verified (outcome) · single-replicate detection
**Replicate annotations:** r2: "canary cannot separate the exclusion's effect from `--setting-sources`'s"

**Evidence:** `$S/run-ga-probe-canary.OJVhQO/out/stream.jsonl`

---

## Claim 6: Quotation of the global /active rule at `:3`

**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:3`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted text against `global-instructions/CLAUDE.md`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "condenses a heading and a list item into one quoted sentence"

**Evidence:** `global-instructions/CLAUDE.md:198-199`

---

## Claim 7: "Roadmap Now item"

**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:3`, `:93`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap's current section.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "the item now sits under In flight (filed under Now)"

**Evidence:** `docs/roadmap.md`

---

## Claim 8: Commit 626ab3d5 message

**Location:** `git log main..HEAD` commit 626ab3d5
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed correction against the doc.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** all: "'drop auth only' is true of the prose; the script comment `:171` keeps it" · r2+r3: "'keep the roadmap item open' overstates the doc's open-or-close-with-risk wording" · all: "it overwrote main's `docs/reviews/code-fact-check-report.md` (the fix/q439 merged report)"

Commit messages cannot be edited (the branch only adds commits); the corrections live in the doc and rubric.

**Evidence:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:42`, `:93`, `:171`

---

## Claim 9: "Case (d) ran the script as shown." / "The script is kept as it ran"

**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:100`, `:194`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** (d)'s inputs match; byte identity of the script at launch is not recorded.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Mostly accurate
**Replicate annotations:** r1: "re-ran the appendix with a stub `claude`; generated files byte-identical to the recorded runs"

**Evidence:** `$S/probe.sh` (mtime), `$S/run-ga-probe-d.fAdUNf/out/exit.txt` (mtime)

---

## Escalations

- `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:100` (r1, r3): reword or test the wrong-exclusion warning; addressee: orchestrator. Routed to the fix round.
- `docs/reviews/code-fact-check-report.md` (r1, r2, r3): pass 1 overwrote main's copy (another branch's report); addressee: orchestrator. Routed to the rubric (it is the canonical path the skill writes on every run).

## Verdict stability

Clusters merged: 9 attention clusters above, plus Verified-by-all clusters: results table and "all six" line; (b)/(c) run-1 quotes; gotchas (three scratchpad canaries, debug-log refusal, memory loaded, fable model); version; no remote; planted files; isolation sentence and trace checks; env -i; safe-mode help text; canary answers; access flags; denial reason in (d); model-only enforcement; cost and split; untested-items list; FP grep; security-review citation; mistyped CASE (executed by r1, r2, r3); brief Status; commits b0a2db01 and e481dbc2. Agreement: all clusters but 4 agreed among the reporting replicates. Disagreed: Claim 1 (r1=Unverifiable, r2=Incorrect, r3=Mostly accurate), Claim 5 (r1=Unverifiable, r2/r3=Verified on outcome), Claim 7 (r3 only), Claim 9 (r3=Mostly accurate, r1/r2=Unverifiable). Agreement rate on the clusters listed: about 26 of 30, roughly 87%.
