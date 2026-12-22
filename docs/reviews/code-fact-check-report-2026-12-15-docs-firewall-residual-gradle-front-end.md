Commit: 0fc972f7

# Code Fact-Check Report

**Repository:** claude-workflows (branch `docs/firewall-residual-gradle-front-end`)
**Scope:** `git diff f2e7a622...0fc972f7`: `devcontainer-config/init-firewall.sh` RESIDUAL comment, `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`, the four branch commit messages
**Checked:** 2026-12-15
**Total claims checked:** 9 (merged clusters)
**Summary:** 7 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable
**Commit:** 0fc972f7
**Replication:** k=3

Merged by the orchestrator, most-severe-wins, from `-r1.md` (22 claims), `-r2.md` (18), `-r3.md` (20), all `Commit: 0fc972f7` (pass 3, the final confirming pass). This report replaces pass 2's merged report (1c21e14c); that pass's findings and fixes are rows A4-A8 and C3-C4 of the rubric.

---

## Claim 1: The 2026-09-23 Gradle names were services.gradle.org and plugins.gradle.org, both 403

**Location:** `devcontainer-config/init-firewall.sh:1251-1252`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `questions-archive.md:1346`; `answers-9-23-26.txt:198, 223-232`; covers only the five Hosts tried, path `/`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "only the five Hosts tried, path /"

## Claim 2: plugins-artifacts.gradle.org listed 2026-10-20, after that test

**Location:** `devcontainer-config/init-firewall.sh:1255-1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `android.txt:66`; decision-log row 76; commit 9ad2de46.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 3: "probed twice on the host with output on record, GET / only"

**Location:** `devcontainer-config/init-firewall.sh:1256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Q-214's block has no output (`questions-archive.md:4665`); the two recorded runs request `https://plugins-artifacts.gradle.org/` with curl's default GET.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "herald's 2026-11-20 HEAD checks were in-sandbox, not host fronting probes"

## Claim 4: 2026-11-07 (Q-255; output in docs/human-author/answers-11-7-26.txt): four Hosts 403, no direct comparison

**Location:** `devcontainer-config/init-firewall.sh:1257-1259`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `answers-11-7-26.txt:9-14`; the command prints only `fronted=`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "the archive's Q-255 entry only summarizes and over-claims; routed in 'For the dev cycle' item 1"

## Claim 5: 2026-12-15: three outside Hosts 403 vs 200 direct; plugins.gradle.org served; Gradle's own and on the profile

**Location:** `devcontainer-config/init-firewall.sh:1259-1262`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `343660d0:answers-12-15-26.txt:22-26`; `watching.md:309`; `android.txt:87`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "the control line has no title, so the plugins.gradle.org 200 is real routing by Host" · r2: "watching.md:303 still says 'The name does not front'; routed"

## Claim 6: Limit sentence "refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out"

**Location:** `devcontainer-config/init-firewall.sh:1262-1264`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Seven distinct outside Hosts refused; one Gradle Host routed; no record rules out an untried Host; no shared-edge claim made.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "the path limit rests on 'GET / only' earlier in the paragraph, not on this sentence"

## Claim 7: Research doc evidence table, wording history, pre-mortem quotes, "For the dev cycle" items, 139 characters, word-for-word, failure-pattern grep, comment-only diff

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** awk length 139 at f2e7a622; word diff shows insertions and re-wrap only; grep empty at both commits; 0 non-comment changed lines; `bash -n` 0.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 8: Research doc line 13 cites history-terminal-entries "lines 7 and 15" for the command and result

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:13`
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The command spans lines 14-15.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly Accurate
**Replicate annotations:** r1: "the command spans lines 14-15; line 15 holds the URL the doc relies on"

## Claim 9: Commit messages (fca40d32, 3921af95, 1c21e14c, 0fc972f7)

**Location:** branch commits
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** All hold; fca40d32's "the firewall suites pass" was written before the full six-suite run (539 ok at 1c21e14c, rc=0; six suites sum 213+102+105+60+45+14=539). Immutable; rubric A3.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly Accurate · r2=Verified (scope caveat) · r3=Mostly Accurate
**Replicate annotations:** r3: "'firewall-related' is loose for questions-doc.bats and live-verify-gate.bats" · r1+r2+r3: "only init-firewall-rules.bats re-run at 0fc972f7 (102/102)"

## Escalations

- Records outside the diff out of step with the 2026-12-15 probe: `docs/working/watching.md:303`, the archive's Q-255 entry (`questions-archive.md:8854`), `guides/cc-isolated-usage.md:1128-1135`. r1, r2, r3; addressee: orchestrator. Already routed in the research doc's "For the dev cycle" items 1-2.

## Verdict stability

9 clusters; 7 with all three replicates agreeing; 2 disagreeing (claim 8: r3 Mostly Accurate vs Verified; claim 9: r2 Verified vs Mostly Accurate). Agreement 7/9 = 78%.
