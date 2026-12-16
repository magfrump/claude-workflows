Commit: 1c21e14c

# Code Fact-Check Report

**Repository:** claude-workflows (branch `docs/firewall-residual-gradle-front-end`)
**Scope:** `git diff f2e7a622...1c21e14c`: `devcontainer-config/init-firewall.sh` RESIDUAL comment, `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`, the three branch commit messages
**Checked:** 2026-12-15
**Total claims checked:** 12 (merged clusters)
**Summary:** 6 verified, 5 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable
**Commit:** 1c21e14c
**Replication:** k=3

Merged by the orchestrator, most-severe-wins, from `-r1.md`, `-r2.md`, `-r3.md` (all `Commit: 1c21e14c`). Clusters below; the replicates hold the full evidence. Pass 1 (k=1, fca40d32) is superseded by this report; its three Mostly-accurate findings were fixed in 3921af95 and are recorded in the rubric.

---

## Claim 1: The 2026-09-23 Gradle names were services.gradle.org and plugins.gradle.org, and both refused (403)

**Location:** `devcontainer-config/init-firewall.sh:1251-1252`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Q-045 SNI list (`questions-archive.md:1346`) and the raw 403s (`answers-9-23-26.txt:223-232`); does not establish refusal for Hosts beyond the five tried.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish refusal for Hosts beyond the five tried"

## Claim 2: plugins-artifacts.gradle.org listed 2026-10-20, after that test

**Location:** `devcontainer-config/init-firewall.sh:1255-1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `android.txt:66`, decision-log row 76, commit 9ad2de46.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 3: "probed twice on the host, GET / only"

**Location:** `devcontainer-config/init-firewall.sh:1256`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Both recorded commands GET `https://plugins-artifacts.gradle.org/`; "twice" counts only runs with output on record.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly Accurate
**Replicate annotations:** r3: "Q-214's 2026-10-28 release block included the same probe and was answered 'done', but no output was pasted; suggest 'twice with output on record'" · r1+r2: "herald's 79 HEAD probes ran in the sandbox and were not fronting probes"

## Claim 4: 2026-11-07, four Hosts each 403, no direct comparison

**Location:** `devcontainer-config/init-firewall.sh:1256-1258`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `answers-11-7-26.txt:11-14`; the command prints only `fronted=`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 5: The comment cites "(questions-archive Q-255)" for the 2026-11-07 result

**Location:** `devcontainer-config/init-firewall.sh:1256-1257`
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The archive's Q-255 entry (`questions-archive.md:8854`) gives only a summary that over-claims ("can't be used to reach other sites") and points to `history-terminal-entries-2026-11-18.md`; the raw output is `docs/human-author/answers-11-7-26.txt:11-14`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=Verified (scope caveat)
**Replicate annotations:** r1: "the same over-claim as watching.md's closure line; correct both in one records correction" · r3: "the archive's Q-255 entry does not name the four Hosts"

## Claim 6: 2026-12-15, three outside Hosts 403 through the name vs 200 direct; plugins.gradle.org served; it is Gradle's own and on the profile

**Location:** `devcontainer-config/init-firewall.sh:1258-1261`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `git show 343660d0:docs/human-author/answers-12-15-26.txt` lines 22-26; watching.md Q-393; `android.txt:62,:89`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 7: Limit clause "routing to other names that front end serves for Gradle, as it did for plugins.gradle.org, is not ruled out"

**Location:** `devcontainer-config/init-firewall.sh:1261-1263`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Both halves are supported; but no record rules out any untried Host (Gradle or not) or any path other than `/`, so naming only Gradle names as the open set is narrower than the records.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly Accurate
**Replicate annotations:** r3: "suggest 'routing to other Hosts that front end serves, such as Gradle's own (as it did for plugins.gradle.org), is not ruled out'" · r1: "read on its own, the Gradle-only 'not ruled out' could suggest untried non-Gradle Hosts are ruled out" · r2: "the residue is untried non-Gradle Hosts; 'refused for the Hosts tried' already covers them" · r1+r2+r3: "that the refused outside Hosts share the name's edge is recorded only as an unverified belief"

## Claim 8: Research doc citations, line counts, word-for-word claim, android.txt agreement, failure-pattern grep

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** 139 characters measured; paragraphs compared with whitespace normalized; grep run at f2e7a622 and 1c21e14c.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 9: Research doc line 54, the refused outside Hosts "share a provider's edge"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:54`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Q-393 records the shared edge as "the loop's belief, unverified".
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** none

## Claim 10: Pre-mortem item 2 quotes the limit clause

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Quotes the fca40d32 wording that 1c21e14c replaced.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** none

## Claim 11: Hook and test claims (comment_only_diff passes, has_trailer finds the trailer, bash -n, cc-isolated hashes the file)

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md` pre-mortem items 1 and 3
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Hook functions run on the branch diff rc=0; control with a code line rc=2; with the trailer rc=0; `init-firewall-rules.bats` 102 ok; `cc-isolated-functions.bats` 213 ok. The hook's command parsing at commit time was not re-run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 12: Commit messages of fca40d32, 3921af95, 1c21e14c

**Location:** branch commits
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** All claims hold; fca40d32's "the firewall suites pass" was confirmed by the replicates for one or two suites only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (scope caveat)
**Replicate annotations:** r1+r2+r3: "only init-firewall-rules.bats (r1 also cc-isolated-functions.bats) was re-run" — orchestrator note: the full six-suite run at 1c21e14c passed, 539 ok, 0 not ok (`bats-final.txt` in the loop's scratch dir), so the claim now holds.

## Escalations

- `docs/working/watching.md:303` (Q-393 closure line, "The name does not front") and the archive's Q-255 entry (`questions-archive.md:8854`, "can't be used to reach other sites") over-claim beyond their own recorded lines. r1, r2, r3; addressee: orchestrator (route to the dev cycle; this loop may not edit either file).

## Verdict stability

12 clusters; 7 with all three replicates agreeing (claims 1, 2, 4, 6, 8, 10, 11); 5 disagreeing (claims 3, 5, 7, 12: Verified vs Mostly Accurate; claim 9: r1 did not surface it). Agreement 7/12 = 58%.
