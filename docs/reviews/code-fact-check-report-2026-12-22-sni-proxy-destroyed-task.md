Commit: 00e30e4f

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** git diff main...HEAD at 00e30e4f, one new research doc; review pass 1, a loop pass
**Checked:** 2026-12-22
**Total claims checked:** 36
**Summary:** 30 verified, 3 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable
**Commit:** 00e30e4f
**Replication:** k=1 (loop pass, decision 031)

Condensed by the orchestrator from the subagent's returned report: the six claims that are not Verified are kept in full substance, the 30 Verified ones as one list. `RD` is docs/working/research-2026-12-22-sni-proxy-destroyed-task.md; line numbers are at 00e30e4f.

---

## Claim 1: "Prior pruning grep: no matches found for asyncio, garbage, half-clos, strong ref in `docs/decisions/`."

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:104`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the literal grep result; the conclusion that no earlier decision prunes a fix still holds.
**Legibility-target:** for-author

Two hits, both "garbage" in an unrelated sense: "and **fails closed** on a garbage count."

**Evidence:** `docs/decisions/020-self-improvement-loop-dogfoods-repo-process.md:54`, `:80`

---

## Claim 2: "the kernel gives up on the unacknowledged end of file after about 15 minutes … which this fix turns into a close"

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:124`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the setting, the arithmetic and the error path by reading; the timeout was not run.
**Legibility-target:** for-author

Holds only when the path dies before the upstream acknowledges the end of file. After that nothing is outstanding and no keepalive is set, so the relay is held for good.

**Evidence:** `/proc/sys/net/ipv4/tcp_retries2`, `devcontainer-config/cc-sni-proxy.py:174-213`

---

## Claim 3: "The other hits are prose or fixtures: … three saved reviews and one saved test-strategy skill copy"

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:135`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the inventory of tracked hits; "prose or fixtures" is right for all of them.
**Legibility-target:** for-author

Omits seven tracked transcripts under `runs/review-arms/e7-fable-3x/`, and the "skill copy" is a saved review.

**Evidence:** `runs/review-arms/baseline-2026-08-06/corpus/critic-test-strategy.md:3`

---

## Claim 4: "Earlier cycle records (2026-12-14 and 2026-12-15) call the warning "teardown"."

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:275`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording of the two files; their decision stands.
**Legibility-target:** for-author

True of three entries of 2026-12-14 and only the first of 2026-12-15.

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:596`, `docs/working/cycles/cycle-2026-12-15.md:43`, `:267`

---

## Claim 5: "Four 55-second looks at the kernel's socket table … found none half-closed."

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:100`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that no output of this observation is on record.
**Legibility-target:** for-orchestrator-synthesis

A past look at live state, with no saved output or script (paraphrased, no quote available).

**Evidence:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:100`

---

## Claim 6: "The strong set with a done callback is the pattern Python's own `create_task` documentation recommends. [assumed]"

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:145`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the documentation was not consulted; the doc tags it as assumed.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:145`

---

## Verified (30)

Rerun by the checker on its own extraction of the appendix scripts: every row of the state table in both modes; the unforced drop (655 to 658 connections); `SIGTERM` and `SIGINT`; the patch applying cleanly; the tests failing and passing as stated; fixes 2, 3, 5 and 6 rebuilt from their descriptions; 2 descriptors per held relay and the 1,024 limit; an unexpected error now logged. Read: every quoted line of Python's asyncio library, the log readers, the gate's pattern, the Q-427 and Q-502 entries, the cycle counts, H1 to H6.

## Escalations

- The end-of-file timeout gap (Claim 2) should reach the later build's pre-mortem. Raised by the checker; addressee orchestrator. Actioned: the draft now has keepalive.
