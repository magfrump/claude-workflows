# Code Fact-Check Report

**Repository:** claude-workflows (branch fix/lite-review-list-envelope)
**Scope:** branch diff 1be1ed7c..37006643 (scripts/lite-review.py, test/lite-review-fix-drift-prompt.bats, docs/working/research-2026-12-15-lite-review-list-envelope.md, the rubric's statuses, both commit messages); final confirming pass
**Commit:** 37006643
**Replication:** k=3
**Checked:** 2026-12-15
**Total claims checked:** 20
**Summary:** 15 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Merged by the orchestrator, most-severe-wins, from the three replicate reports (summaries in `code-fact-check-report-final-r{1,2,3}-2026-12-15-lite-review-list-envelope.md`). Pass 1's k=1 report (Commit 8d8a2b70) is superseded by this file; its one Mostly Accurate item (the docstring's host-list wording) was fixed in 37006643 and is Verified below (Claim 1).

## Claim 1: docstring: host list "a JSON list (its contents unrecorded; modelled as the run's messages, …)"

**Location:** `scripts/lite-review.py:69-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** A list was observed (traceback only); contents unrecorded holds (63 `*.json` result files, all dicts). Does not establish the host list's contents.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "rubric line cites are 8d8a2b70's; the text sits ~4 lines lower at HEAD"

## Claim 2: docstring: one type=result element judged; 0/2+ or other JSON exits non-zero naming what it saw

**Location:** `scripts/lite-review.py:73-74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** dict, list (0/1/2+), non-dict elements, scalars and null; order-independent.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "a dict is returned unchecked whatever its type and judged later in main()"

## Claim 3: docstring: raw-envelope.json keeps the whole decoded envelope, a list included

**Location:** `scripts/lite-review.py:75-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Success path with `--out`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "the file is written only on a passing verdict; a failed or unread call leaves no raw record (pre-existing for call failures)"

## Claim 4: docstring: findings.json is read from the result element

**Location:** `scripts/lite-review.py:76-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** result, usage, num_turns; mode/model/range come from argv.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** none

## Claim 5: result_of() docstring

**Location:** `scripts/lite-review.py:269-271`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** All three branches.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 6: `--out` help: "an object or a list"

**Location:** `scripts/lite-review.py:295-296`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** What reaches the write; scalars exit first.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** see Claim 3

## Claim 7: bats helper comment (modelled shape) and "The raw envelope keeps the whole decoded list"

**Location:** `test/lite-review-fix-drift-prompt.bats:196-201,225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Helper construction and the `list 3` assertion.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 8: reproduction fails on 1be1ed7c's script with the owner's line-289 AttributeError

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:7-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Bats case and hand run on the base script.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "'branch tip 1be1ed7c' is the branch's base; clear in context"

## Claim 9: "Same line and error as the owner's Q-472 host run (answers-12-15-26.txt:1)"

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:17`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Line and error match; `:1` is the `Q-472:` header, the traceback is at `:10-15`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "`:1` is the entry heading"

## Claim 10: strict stub refuses any argv but run_claude()'s

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:21`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** argc and every flag pinned; the system-prompt value only non-empty.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r3: "accepts any non-empty system prompt (its own comment says so)"

## Claim 11: modelled result fields match the recorded object envelope

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Keys present in the u2b2 raw envelope.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 12: no recorded list envelope in the repo; CLI help documents "json" (single result); stream-json references

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:26-28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** `*.json` files (not jsonl); this sandbox's binary.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 13: past CLI versions printed `json --verbose` as an array; a `verbose: true` setting would explain it

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:28`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Needs a host call or the CLI changelog; the doc labels it unverified.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

## Claim 14: design notes (helper in caller; mismatch messages; dict needs no type; order-independent)

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:29,33-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** All branches executed.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "H2's 'a cost-saving pre-step instead falls through to the full step' clause: nothing in workflows/review-fix-loop.md:125-170 says what the loop does on a non-zero lite exit"

## Claim 15: review-pass-1 bullet (one in-repo reader; init metadata; revisit trigger)

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:35`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `extract-replay-rows.py:18,23` is the only opener; `build-replay-table.py:64` only names the path.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 16: Failure-pattern grep/skip lines

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:40-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Entries exist and match; the library is on the floor.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "the two entries' causes differ (guard-misses-subject, fail-open); they share fix:fail-closed"

## Claim 17: tests run (31/31, 5 new, lint 140 files, confine probe exit 3)

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:48-50`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This sandbox at HEAD.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 18: corrected Q-472 paste

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:54-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** argv 7/6, prompt on stdin, temp dir removed, under bash and zsh with a stub. Not the real CLI's output.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "does not establish the real CLI accepts a trailing `--tools \"\"` with a stdin prompt"

## Claim 19: commit 8d8a2b70 body: "raw-envelope.json keeps what the call printed"

**Location:** commit 8d8a2b70
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same JSON value, re-serialized (indent=2), not the printed bytes. Corrected at HEAD by 37006643's wording.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

## Claim 20: commit 37006643 body: accepted notes "recorded in the research doc with a revisit trigger"

**Location:** commit 37006643
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Only the init-metadata note carries a trigger; the runs/ reader note does not (the rubric marks C1 Fixed).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

## Submitted Claims

## Claim 21: a list reaches the verdict check only with exactly one dict type=result; every other list and every JSON scalar exits 1 with "call verdict unread" before any FINDINGS line

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:268-283`, `:314-319`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Every top-level JSON shape json.loads returns (lists with 0/1/2+ results, empty, scalars, nested; int, str, null, bool, float), in-process and through a PATH-stub subprocess; stdout empty on every exit. Not the result element's own fields (the existing is_error/subtype check) nor non-JSON output (unchanged run_claude path).
**Legibility-target:** for-orchestrator-synthesis

## Claim 22: an object envelope goes through the same is_error/subtype check as before; result_of returns a dict unchanged, no type requirement

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:272-273`, `:314-317`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Head `:317` and base `1be1ed7c:289` are byte-identical; dicts with no type and with type=assistant reach the check. raw-envelope.json is now written from `raw`, the same object for a dict.
**Legibility-target:** for-orchestrator-synthesis

## Claim 23: the host's real list stays a handful of elements, so neither the scan nor the raw file grows with the diff

**Submitted by:** performance-reviewer
**Location:** `scripts/lite-review.py:268-283`, `:349-350`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The scan is O(L). Whether the host list holds few elements or echoes the prompt is unrecorded; needs one captured host envelope under the real flags. File size also grows with output length.
**Legibility-target:** for-orchestrator-synthesis

## Claims Requiring Attention

### Mostly Accurate
- Claim 9: research doc cite `:1` → fixed in e5b2be82 (`:1-16`, traceback at 10-15).
- Claim 10: stub system-prompt latitude → fixed in e5b2be82.
- Claim 19, Claim 20: commit-message wording on this unmerged branch; the branch may only gain commits, so the corrected wording lives at HEAD and in the later commits.

### Unverifiable
- Claim 13 (labelled unverified in the doc).

## Escalations

- `docs/working/research-2026-12-15-lite-review-list-envelope.md:34` / `workflows/review-fix-loop.md:125-170` (r1) → security-reviewer: H2's fall-through clause vs lite-review's exit-1 path.
- `scripts/lite-review.py:345-350` (r1+r2+r3) → api-consistency-reviewer: raw-envelope.json is written only on a passing verdict.

## Verdict stability

20 clusters; 16 with all replicates agreeing; 4 disagreeing: Claim 9 (r1=Mostly accurate, r2=r3=Verified), Claim 10 (r2=Mostly accurate, r1=r3=Verified), Claim 20 (r1=Verified (compound), r2=r3=Mostly accurate), Claim 4 agreed (compound only). Agreement rate 16/20 = 80%.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report in the skill's format, returned whole as your final message (not written to a file), with `Commit: 37006643` at the top.
- Answered: yes (all three replicates)
- Out of scope: code quality and design; the real host envelope; gate execution.
- Escalate: the two Escalations above.
