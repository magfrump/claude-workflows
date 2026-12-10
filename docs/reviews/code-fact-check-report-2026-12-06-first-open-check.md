Commit: d7a87e99

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-04-first-open-check-build (branch feat/first-open-check)
**Scope:** full branch `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` and its commit messages, pass 3 (the final confirming pass)
**Commit:** d7a87e99
**Replication:** k=3
**Checked:** 2026-12-06
**Total claims checked:** 151 replicate claims (r1 51, r2 57, r3 43), merged below into the clusters that carry a non-Verified verdict from any replicate; every other cluster was Verified by all replicates that surfaced it (see the replicate reports `-r1.md`, `-r2.md`, `-r3.md`, whose Verified sections stand as written)
**Summary:** 4 Incorrect, 3 Stale, 7 Mostly accurate, 3 Unverifiable clusters (most-severe-wins)

Merge note: this is the orchestrator's mechanical collation of the three replicate reports; no verdict or evidence here is the orchestrator's own. Claim texts are abridged from the replicates; the full evidence is in the replicate named as winner.

---

## Claim 1: `--list` reports host tools as matching the bless; the guide's error row says `--list` shows which entry points refuse, and names cc-push.sh and cc-verify.sh as causes

**Location:** `devcontainer-config/cc-isolated.sh:521-536`, `guides/cc-isolated-usage.md:1169`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--list`'s `lerr` check list and the guide's error row; does not cover the launch refusal itself (verified correct).
**Replicate verdicts:** r1=Incorrect (claims 20 Stale, 40 Incorrect) · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "edited cc-first-open.sh in a blessed copy: `--list` printed 'Host tools — match the bless (… cc-first-open.sh)' while a launch refused" · r1+r2: "a changed cc-push.sh only warns; cc-verify.sh is not checked by the launcher" · r1: "comment at :521 says 'the two files it executes'; now three"
**Legibility-target:** for-author

`--list`'s `lerr` line checks cc-exit-scan.sh and cc-gitdir.sh only (winner r1, evidence `fc1/`).

**Evidence:** `devcontainer-config/cc-isolated.sh:521-536`, `guides/cc-isolated-usage.md:1169`

---

## Claim 2: `FO_TIMEOUT` is "seconds for each walk, and for the reads after it"; cdc29a3d "the reads after the walks have their own FO_TIMEOUT deadline"

**Location:** `devcontainer-config/cc-first-open.sh:26`, `:245`, `:279`; guide `:285-291`; research `:121`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the deadline check and the post-loop hashing; nothing fails open (settings stay off or the digest is correct), the cost is launch latency.
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r2: "a 3 GiB sparse script named by a hook, FO_TIMEOUT=1: 29 s, no error" · r3: "4 GiB script named by .mcp.json: 34 s, no error, acknowledgeable digest" · r1+r2+r3: "the deadline is polled between matched files only; the named-script hashes after the loop (:279) have none"
**Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-first-open.sh:245`, `:279`

---

## Claim 3: guide "on without asking": instruction files and `@` imports "are listed on a screen, never gated"; header "instruction files alone do not count / listed, not gated"

**Location:** `guides/cc-isolated-usage.md:237-241`, `devcontainer-config/cc-first-open.sh:15-20`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the on path and linked instruction files.
**Replicate verdicts:** r1=Mostly accurate (claims 4, 35) · r2=Incorrect · r3=Mostly accurate (claims 3, 4b, 32)
**Replicate annotations:** r2: "in the on case no screen prints; the `@~` import was not listed" · r1+r3: "a linked instruction file is gated (`AGENTS.md -> notes.md` stayed off until acknowledged); `CLAUDE.md -> AGENTS.md` is common" · r1+r2: "links under .claude and FIFOs/devices also count as configuration"
**Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-first-open.sh:211-214`, `:289-291`

---

## Claim 4: the anchoring refusal reason "a relative path follows the session's current directory"

**Location:** `devcontainer-config/cc-first-open.sh:113`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed reason only; the refusal itself is correct for every case tried.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Incorrect
**Replicate annotations:** r3: "printed also for `/usr/local/bin/tool`, URLs and `node -e 1`, none relative; before cdc29a3d these got 'not an in-checkout file, nor a reviewed interpreter running one'" · r2: "also for `/usr/bin/node \"$CLAUDE_PROJECT_DIR\"/x` and `bash -x …`" · r3: "test 'commands that … leave the checkout' now refused by the anchoring rule first; no hook case exercises leaving the checkout"
**Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-first-open.sh:110-114`, `test/cc-first-open.bats:144`

---

## Claim 5: "(a linked directory the walk does not enter)"

**Location:** `devcontainer-config/cc-first-open.sh:260`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Unreachable since `fo_rec "$p" || continue` at `:259`; settings still stay off.
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** none
**Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-first-open.sh:259-260`

---

## Claim 6: research doc counts and pass-1 bullet

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:65-66`, `:84`, `:101`, `:57`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Doc text only.
**Replicate verdicts:** r1=Mostly accurate (25, 27) · r2=Stale (:65), Mostly accurate (:57, :84) · r3=Stale (20, 26), Mostly accurate (23)
**Replicate annotations:** r1+r2+r3: "cc-isolated.sh is +16 (net +11), not +14; live-verify-gate.sh changes 3 lines" · r1+r2: "':84' 'as for the other host tools' holds only for cc-exit-scan/cc-gitdir" · r3: "':101' pass-1 bullet still says 'any YAML key spelling'" · r2+r3: "':57' the digest also covers linked instruction files and symlinks under any .claude, including .claude/worktrees"
**Legibility-target:** for-author

**Evidence:** research doc lines cited.

---

## Claim 7: commit-message history before b9602221 and cdc29a3d's "host-tool prose lists corrected", "418 of 418"

**Location:** commits.txt
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** History; cannot be edited; noted only.
**Replicate verdicts:** r1=Stale/Incorrect (44c) · r2=Incorrect (history) · r3=Stale
**Replicate annotations:** r1+r2+r3: "418 of 418 names no suites (Unverifiable)"
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** commits.txt

---

## Claim 8: front matter "between the first two --- lines"

**Location:** `devcontainer-config/cc-first-open.sh:197-202`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Every listed spelling and nine to fourteen more are caught; not established whether Claude Code reads front matter after a leading blank, with CR-only endings, a `--- !!map` opener, or a flow key with its colon on the next line.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (with misses noted) · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "line 1 must be `---`; CR-only line endings not scanned" · r3: "`{ \"hooks\"\n : x }` missed" · r2: "`--- !!map` opener treated as no front matter"
**Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-first-open.sh:197-206`

---

## Claim 9: `@R` stands for `$CLAUDE_PROJECT_DIR`

**Location:** `devcontainer-config/cc-first-open.sh:56-59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Equal only for root-level settings; matters only if Claude Code loads a nested settings file.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=—
**Replicate annotations:** none
**Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-first-open.sh:56-59`

---

## Claim 10: test names and comments

**Location:** `test/cc-first-open.bats:176`, `test/cc-isolated-functions.bats:1589`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Test text only.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "':176' the remote URL server fetches and is acknowledgeable; only uvx is refused" · r2+r3: "':1589' the stub's `up` prints nothing; the assertion uses the self-probe line" · r2: "no case covers 'a rejected settings file or skill is not read further'"
**Legibility-target:** for-author

**Evidence:** cited lines.

---

## Claim 11: "It defines functions only"

**Location:** `devcontainer-config/cc-first-open.sh:1-2`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** It also sets defaults, FO_CLAUDE included.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=—
**Replicate annotations:** none
**Legibility-target:** for-author

**Evidence:** `devcontainer-config/cc-first-open.sh:22-38`

---

## Claim 12: what `--setting-sources user` drops; Claude Code runs hooks from the session's cwd; the owner's `ps` check on an interactive session; research smoke-run figures

**Location:** `cc-first-open.sh:11-15`, `:110`; research `:89-90`, `:115`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Needs a logged-in Claude Code run or its documentation (no egress here).
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "`/workspace/` cannot be something Claude Code's docs recommend; it is the container's mount point" · r3: "for `claude -p` the flags stay visible in process args"
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** research doc §1.

---

## Escalations

- `devcontainer-config/cc-isolated.sh:531`: `--list` does not check cc-first-open.sh (r1, r2, r3) → addressee: security-reviewer / api-consistency-reviewer (both ran).
- `devcontainer-config/cc-first-open.sh:197-202`: front-matter openers and line endings the matcher does not scan (r1, r3) → security-reviewer (ran).

## Verdict stability

12 clusters with any non-Verified verdict. All reporting replicates agreed on 5 (claims 5, 7, 10, 11, 12). Disagreed on 7: claim 1 (Incorrect/Stale split within r1 only), 2 (r1 MA, r2 I, r3 MA), 3 (r1 MA, r2 I, r3 MA), 4 (r2 MA, r3 I), 6 (Stale vs MA), 8 (r2 Verified-with-misses vs MA), 9 (single-replicate). Agreement on this subset: 5/12; the full-report agreement including the Verified clusters is higher and not recomputed here.
