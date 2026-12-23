# Security Review — docs/firewall-residual-gradle-front-end (pass 3, final confirming)

**Scope:** `git diff f2e7a622...0fc972f7` (9 files; one enforcement file, `devcontainer-config/init-firewall.sh`, the rest docs/review artifacts)
**Date:** 2026-12-15
**Based on:** code-fact-check pass 3, k=3 merged (`docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end-r1.md`, `-r2.md`, `-r3.md`, Commit 0fc972f7); rubric `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md` rows A4-A8, C1-C4
Commit: 0fc972f7

## Trust Boundary Map

The diff changes no rule, no code path and no data flow. The only boundary it touches is documentary: the RESIDUAL comment is what a reader (owner, loop, future reviewer) uses to judge how far the SNI proxy's exact-name allowlist bounds agent egress. A wrong comment there can widen trust by misreading, not by mechanism.

```
B1: [agent process, tcp/443] → [cc-sni-proxy.py: SNI exact-name allowlist, peek-then-splice] → [front end behind allowlisted name; HTTP Host chosen by agent, unseen by proxy]
B2: [host probe records (answers-*.txt, watching.md)] → [RESIDUAL comment in init-firewall.sh:1243-1265] → [reader's risk judgment (profile/guide/decision edits)]
```

B1 is unchanged by the diff (context only). B2 is the boundary the diff edits.

```
S1: agent-chosen HTTP Host header   — request-time  — UNTRUSTED (all sinks; invisible to the proxy)
S2: android.txt allowlist entries   — deploy-time   — trusted for SNI admission; says nothing about Host routing behind the name
S3: owner-pasted host probe output  — code-constant once committed (343660d0, answers-11-7-26.txt, answers-9-23-26.txt) — trusted as evidence for the exact Hosts/paths it covers only
S4: the RESIDUAL comment text       — code-constant — trusted by readers; must not claim more than S3 shows
```

What enters: nothing new at runtime. What crosses: S3 evidence into S4 prose. The assumption under review is that S4 states S3's coverage (three Hosts 2026-12-15 with direct comparison, four Hosts 2026-11-07 without, GET / only) and no more.

## Findings

#### Plan step 1 promised a `Live-verified: no` trailer that none of the three commits carries

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:72`; commits fca40d32, 1c21e14c, 0fc972f7
**Boundary:** B2
**Move:** 11 (enumerate bypasses for a guardrail: the live-verify gate's comment-only narrowing)
**Confidence:** High
**Legibility-target:** for-author

Evidence: plan reads "1. This doc and the comment edit, one commit with a `Live-verified: no` trailer (comment-only)."; `git log --format='%(trailers)' f2e7a622..0fc972f7 -- devcontainer-config/init-firewall.sh` shows only `Co-Authored-By` and `Claude-Session` on all three commits. The gate does not require one: `hooks/live-verify-gate.sh:195` skips the trailer when `comment_only_diff` passes, and this pass re-confirmed comment-only (non-comment lines of the file identical at f2e7a622 and 0fc972f7; `bash -n` rc 0). No mechanism is weakened; the only cost is that `git log --grep=Live-verified` will not find this enforcement-file edit, and the doc ends with a `Live-verified: no.` line where a commit trailer was planned. Either reword plan step 1 to "no trailer needed (comment-only, gate narrowing Q-009)" or accept as is.

**Recommendation:** Align the plan line with what landed; no code change.

No other findings. On the focus question (overstate/understate), checked against the raw records directly:

- 2026-09-23 clause "Gradle (services.gradle.org and plugins.gradle.org) ... refused (403)": `answers-9-23-26.txt` lines for both names show `fronted=[403 ...]` against `direct=[200 ...]` for www.google.com, www.python.org, www.cloudflare.com, github.com (and 403 vs 400 for the Azure host). Matches.
- 2026-11-07 clause: `answers-11-7-26.txt:9-14` shows four Hosts, each `fronted=[403 <title>403 Forbidden]`, with no `direct=` column. Comment says "with no direct comparison". Matches.
- 2026-12-15 clause: `343660d0:answers-12-15-26.txt` (under Q-458) shows registry.npmjs.org, repo.maven.apache.org, www.cloudflare.com `fronted=[403]` vs `direct=[200]`, and `plugins.gradle.org fronted=[200 <title>Gradle - Plugins]`. Matches; the comment states the served case rather than hiding it.
- Limit sentence: "refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out" together with "GET / only" bounds the claim by Host set and by path. It does not claim a shared provider edge (rubric A8 kept that out). It does not overstate: the comment never says the name cannot front. It does not understate: the only observed routing (to plugins.gradle.org) is already allowlisted on the same profile, so it adds no reach beyond S2, and the comment says so ("itself on the profile").
- Out-of-diff records that still over-claim (watching.md Q-393 closure "The name does not front", archive Q-255, `guides/cc-isolated-usage.md:1128-1135`) are routed in the research doc's "For the dev cycle" items 1-2 (rubric C2-C4); not re-filed here.

## Untested bypass candidates

The guardrail the diff describes (B1, SNI exact-name admission) is unchanged and not endorsed here. Candidates the comment's evidence does not cover, listed because no probe may be run from this sandbox (no egress) and the comment already flags them as not ruled out:

1. Host values not tried (other Gradle-operated names, other tenants of the same CDN) with SNI `plugins-artifacts.gradle.org` — untested; would need a host probe.
2. Paths other than `/` with an outside Host (a front end can 403 on `/` and route a specific path) — untested; comment's "GET / only" names this limit.
3. Edge address variance: the host probe resolved the name through the host's DNS, while the proxy resolves it through the container resolver; a different edge could apply different Host policy — untested; android.txt:69-70 records the proxy reaching the same two addresses once, not a policy check.

## Endorsement Claims

- **Claim:** The diff changes no non-comment line of `devcontainer-config/init-firewall.sh`.
  **Location:** `devcontainer-config/init-firewall.sh:1248-1265`
  **Evidence:** executed
  **Verified:** `diff` of the file with `^\s*#` lines removed at f2e7a622 and 0fc972f7 printed nothing (IDENTICAL); `git diff -U0` changed lines all begin with `#`; `bash -n` rc 0 at 0fc972f7.
  **Not verified:** the trust-manifest hash in `cc-isolated.sh` (it hashes the file, so it changes by design; research doc pre-mortem item 3).
  **route: code-fact-check**

- **Claim:** Each probe clause in the new comment text is backed by a line in the cited raw record, for the Hosts and the path stated.
  **Location:** `devcontainer-config/init-firewall.sh:1251-1264`
  **Evidence:** read-static
  **Verified:** read `docs/human-author/answers-9-23-26.txt:215-235`, `docs/human-author/answers-11-7-26.txt:1-20`, `git show 343660d0:docs/human-author/answers-12-15-26.txt` lines 15-30, `docs/working/watching.md:301-312`, `devcontainer-config/egress/android.txt` (2026-10-20 listing at its plan-reported line 53); agrees with fact-check r1-r3 (0 Incorrect, 0 Stale).
  **Not verified:** whether the owner's pasted outputs were produced by exactly the commands shown (host-side, outside this sandbox).

## Primitive sweep

Primitive sweep: no dangerous primitives in scope (comment-only change to the enforcement file; other files are Markdown).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Plan promised a `Live-verified: no` trailer; commits carry none (gate does not require it; comment-only confirmed) | Informational | B2 | `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:72` | High |

## Overall Assessment

No findings within the code paths read beyond one Informational plan/commit mismatch. No non-comment byte of `init-firewall.sh` changed (executed). The rewritten RESIDUAL comment states the 2026-09-23, 2026-11-07 and 2026-12-15 results as the records show them, and it bounds its limit by Host set and path without overstating or understating; the one observed routing goes to a name already on the profile, and the comment says that. The remaining over-claims sit in records outside this diff and are routed to the dev cycle. Safe to merge on the executed claim; the read-static claim is scoped with its Not-verified hop named.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/security-review-2026-12-15-firewall-residual-gradle-pass3.md, structured per the security-reviewer skill.
- Answered: the comment neither overstates nor understates the residual against the raw records (S3 to S4 at B2); no non-comment byte changed (executed diff and `bash -n`).
- Out of scope: watching.md Q-393 closure line, archive Q-255, `guides/cc-isolated-usage.md:1128-1135`, android.txt's missing 2026-12-15 citation (routed in the research doc's "For the dev cycle" items 1-2); host probes for untried Hosts/paths (no egress).
- Escalate: none.
