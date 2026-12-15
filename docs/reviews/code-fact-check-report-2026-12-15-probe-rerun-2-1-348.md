Commit: e55f1399
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348 (branch `research/probe-rerun-2-1-348`)
**Scope:** full branch diff `git diff refs/heads/main...HEAD` at e55f1399, the loop's final confirming pass. Merged from replicates `code-fact-check-report-r1-…`, `-r2-…` and `-r3-2026-12-15-probe-rerun-2-1-348.md` (all `Commit: e55f1399`), most severe verdict wins. The pass-1 k=1 report this file held before is in git history at 208ec5fb.
**Checked:** 2026-12-15
**Total claims checked:** 9 clusters needing attention, listed below. The Verified and Unverifiable clusters are summarised in the last section; per-claim detail is in the replicates (r1: 38 claims, r2: 41, r3: 33).
**Summary:** 1 incorrect, 7 mostly accurate, 1 unverifiable cluster, 0 stale. Every other cluster was verified by all the replicates that raised it.
**Commit:** e55f1399
**Replication:** k=3

This merge collates the replicates' verdicts and adds none of its own. Each claim below carries the winning replicate's evidence.

---

## Claim 1: "Three `claude --version` reads are looser"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers how many `claude --version` reads in this run have no per-call `timeout`. It does not establish any effect on a verdict.
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "the Edit-deny harness's `run-all.sh.txt:15` and `:45` also run it bare, under rerun-editdeny's `timeout 900`; five, not three"

Five reads are looser: `modgap-load.sh:39`, the re-test `run-all.sh:6` and `:47`, and the Edit-deny `run-all.sh:15` and `:45`. The last two produce the `results/edit-deny/run-all.txt` lines 1 and 914 that the version table cites. Doc-only: these reads print a version and decide no verdict.

## Claim 2: "it refuses every `>` redirect"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `:127`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the hook's redirect handling at `hooks/auto-approve-allowed-commands.sh:731-733,784-787`.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "`/dev/null` targets and fd duplications pass; say 'every `>` redirect to a file'"

## Claim 3: "answers `allow` for … `… | tee $HOME/…` when `cp` or `tee` is allowed"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `:127`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the hook's answer to the probe's four commands under the probe's temp config, with and without `Bash(echo:*)`.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "the probe config also allowed `Bash(echo:*)` (`review/hook-home-probe.sh.txt:7`); without it the `echo x | tee` line gets no answer, while `cp` still gets `allow`" · r1+r3: "re-run reproduced `allow` for cp and tee"

## Claim 4: "22 output lines keep a partial scratch path (its uid and scratchpad id only)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121`
**Type:** Factual
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count and content of partial scratch paths in `results/`.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r2: "the count is right, but 21 of the 22 lines hold only `/tmp/claude-1000/s` (the uid); only the which-code-review line also carries the scratchpad id"

## Claim 5: "copy the seven `harness/*.txt` files over HARNESS_DIR"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Factual
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the file count under `runs/probe-rerun-2-1-348-2026-12-15/harness/`.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "eight files; the eighth, `fakeapi-log.py.txt`, is `cr-fake`'s input"

## Claim 6: "`modgap-deny-fake`, `cr-fake` and `cr-registry` take the HARNESS_DIR built above"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the arguments `tools/cr-fake.sh.txt` reads.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "`cr-fake` takes HARNESS_DIR but never reads it (`:10`); it reads `fakeapi-log.py` from its second argument, CRFAKE_DIR (`:30`), which the recipe does not explain"

## Claim 7: the `REVIEW.md` citer list

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`
**Type:** Factual
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `git grep -l 'REVIEW\.md'` at e55f1399.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r3: "now also this branch's own pass-1 fact-check report and rubric, added after the sentence was written; the conclusion (no roadmap item, brief or decision) holds" · r2: "verified against main"

## Claim 8: commit f076bc36 "Main added a line … the cites move by one"

**Location:** commit f076bc36
**Type:** Factual
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the roadmap diff between cc4e280f and ded8a10e.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "main added two items and moved one (net +1); `:44-45` did not move; pass-1 C13 already"

## Claim 9: commit 208ec5fb "5 Mostly accurate, all about the doc"

**Location:** commit 208ec5fb
**Type:** Factual
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the pass-1 report's five Mostly accurate claims.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** r2: "one of the five (pass-1 claim 27) is about a commit message"

---

## Escalations

None. No replicate named a critic in an `Escalate:` item; r1 and r3 noted that the guard's own TODO(N2) spellings are outside their guard probe's coverage (`hooks/guard-trusted-writes.py`), addressee orchestrator, surfaced to the security critic in its prompt.

## Verified and Unverifiable clusters (summary)

Verified by every replicate that raised them (several executed):
- the hook home probe re-run;
- the guard's hard tier for the `$HOME`, `${HOME}`, `"$HOME"` and `$CLAUDE_CONFIG_DIR` spellings of the four shipped `Edit` targets, with nothing for `.qpp`;
- `profiles/interview/settings.json:29`;
- the native `$HOME` prompt;
- the method's six `BASE=` scripts and five helpers;
- `cc()` without the traffic variable;
- `extract.py` byte for byte;
- `compare-editdeny` 914/72/159/0/54;
- the nested-timeout orphan;
- `normalize.py`'s mask;
- the version table's committed files;
- R12 to R15 (including the no-hook `echo ok`);
- E1 to E20, M1 to M5, M7 (s5 defined), M9 and W2 to W5;
- the roadmap cites;
- the pass-1 "Fixed" rows;
- the commit messages of 2c6d94ef, 472e287d and e55f1399.

Unverifiable, in all three replicates (scratch output that was never committed):
- the wrapper version lines and init-event versions (`:22`, `:24`, `:29`);
- R5's stderr line (`:53`), R11's tool list (`:59`) and g12's init (`:60`);
- W2's full base path and W4's "forked" (`:93`, `:95`);
- "two full passes" (`:35`).

## Verdict stability

Of the 9 attention clusters, 5 had every reporting replicate agree. The 4 that disagreed:
- Claim 1: MA / I / MA
- Claim 3: V / MA / V
- Claim 4: MA / MA / V
- Claim 7: MA / V / MA

Claim 9 had a single replicate. Agreement on attention clusters: 5 of 9. The Verified and Unverifiable clusters agreed across replicates.
