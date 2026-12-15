# Security Review — docs/firewall-residual-gradle-front-end

**Scope:** `git diff f2e7a622...HEAD` (HEAD fca40d32): `devcontainer-config/init-firewall.sh` (RESIDUAL comment, SNI proxy section), `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md` (new)
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end.md` (18 claims: 15 Verified, 3 Mostly accurate, 0 Incorrect)
Commit: fca40d32

Saved under this name because `docs/reviews/security-review-2026-12-15.md` already exists from another branch's review.

## Trust Boundary Map

The diff changes no rule. The boundaries it *describes* are:

```
B1: [agent process, tcp/443]            → [nat DNAT → cc-sni-proxy.py, SNI allowlist check] → [upstream resolved from SNI name]
B2: [encrypted HTTP Host inside the TLS] → [front end behind an allowlisted name (Cloudflare edge for *.gradle.org)] → [tenant the front end picks by Host]
B3: [RESIDUAL comment text]              → [reader: owner, review loops, future profile edits] → [trust decisions about which names to allowlist]
```

B2 is the residual the comment documents (domain fronting; the proxy sees only SNI). B3 is the boundary this diff actually touches: the comment is input to later human and agent decisions.

| Source | Mutability | Trust classification |
|---|---|---|
| S1: Host header chosen by in-container client | request-time | UNTRUSTED toward the front end's routing (B2); the proxy never sees it |
| S2: SNI chosen by in-container client | request-time | UNTRUSTED; checked against the allowlist and re-resolved by the proxy (B1) |
| S3: recorded host-probe outputs (answers-9-23-26, answers-11-7-26, 343660d0:answers-12-15-26) | deploy-time record (owner-pasted) | trusted as evidence for the comment's claims; limited to the Hosts and the request shape (GET /) probed |
| S4: the RESIDUAL comment | code-constant (root-owned image payload) | trusted as documentation only; no code reads it |

Nothing in the diff is executed: 16 changed lines, all `#` comment lines (`git diff ... | grep '^[+-]' | grep -v '^[+-]#'` printed nothing beyond the `+++/---` headers), and `bash -n` passes. The only security question is whether B3 carries an accurate picture of B2.

## Findings

#### 1. "the front end's own tenants" is ambiguous about which tenants are refused

**Severity:** Informational
**Location:** `devcontainer-config/init-firewall.sh:1261-1262`
**Boundary:** B3 (describing B2)
**Move:** 1 (trust boundaries), 5 (invert: what does the 403 prevent?)
**Confidence:** Medium
**Legibility-target:** a future reader deciding whether a new `*.gradle.org` or Cloudflare-hosted name widens reach

Evidence (verbatim): `So it is refused for the Hosts tried; routing among the front end's own tenants is not ruled out.`

The front end behind `plugins-artifacts.gradle.org` is a Cloudflare edge (the profile records 104.16.72.101/104.16.73.101 for it). Read literally, Cloudflare's "own tenants" include `registry.npmjs.org` and `www.cloudflare.com`, which the 2026-12-15 probe shows refused. What the evidence actually supports is narrower: Hosts outside Gradle's account were refused, and a Host on Gradle's own account (`plugins.gradle.org`) was served. So the unruled-out set is other `gradle.org` names on the same account (e.g. a forum or docs host carrying user-written content), not Cloudflare tenants in general. The comment does not overstate safety, since the limit clause is there, but a reader may resolve the ambiguity in either direction. No mechanism is created or widened, so this stays Informational.

**Recommendation:** Optional reword, e.g. "refused for Hosts on other accounts tried; other gradle.org names on the same front end may be reachable through it (plugins.gradle.org was)." Not merge-blocking.

#### 2. watching.md Q-393 closure line says "The name does not front" (not in this diff)

**Severity:** Informational
**Location:** `docs/working/watching.md:303` (main; not changed by this branch)
**Boundary:** B3
**Move:** 2 (implicit assumption carried in a record)
**Confidence:** High
**Legibility-target:** the owner and dev-cycle loops reading closed watches as settled facts

Evidence (verbatim): `The name does not front: registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each read fronted=[403 Forbidden] against a direct=[200]; the control plugins-artifacts.gradle.org read 200 both ways.`

The recorded output (343660d0:`docs/human-author/answers-12-15-26.txt:23`) shows `plugins.gradle.org fronted=[200 <title>Gradle - Plugins]`: the name *does* route by Host to at least one other site. The closure line omits that line and states the broader conclusion the new comment correctly avoids. A later loop quoting the watch instead of the comment would carry the overstatement into a profile or guide. The fact-check report flagged this too. The new comment is right and the record is wrong; since the comment cites `watching.md, Q-393` as its source, a reader who follows the citation meets the contradiction.

**Recommendation:** In a follow-up (or this branch, if in scope), amend the Q-393 closure line to "refused for the three outside Hosts; plugins.gradle.org (Gradle's own, already on the profile) was served through it".

No findings against the init-firewall.sh rule logic: no non-comment byte changed.

## Untested bypass candidates

The diff modifies no guardrail, but the comment makes claims about one (the front end's Host policy behind an allowlisted SNI). Candidates that the recorded probes do not cover, all untested because the sandbox has no egress and host probes are out of bounds for this review:

1. **Other `gradle.org` names on the same Cloudflare account** (e.g. forum or docs hosts with user-written content) sent as Host through SNI `plugins-artifacts.gradle.org`. The `plugins.gradle.org` 200 suggests same-account routing works; whether any such name is attacker-writable is unknown. The comment's limit clause covers this.
2. **HTTP version / Host-carriage variants**: the probe used curl defaults (likely HTTP/2 with `:authority` from `-H Host`). Forced HTTP/1.1, an absolute-form request line, or `:authority` and `Host` disagreeing were not tried.
3. **Request shape**: GET / only (the comment says so). A path-dependent rule at the edge (e.g. a Worker on some paths) would not show up.
4. **Edge-IP variance**: a single run from one host location; a different PoP or address returned by the container's resolver was not exercised.

Because these are untested, no endorsement below claims the front end "cannot" be used for fronting; the comment does not claim that either.

## Endorsement Claims

- **Claim:** The branch changes no executable byte of `init-firewall.sh`; all 16 changed lines are `#` comments.
  **Location:** `devcontainer-config/init-firewall.sh:1251-1263`
  **Evidence:** executed
  **Verified:** `git diff f2e7a622...HEAD -- devcontainer-config/init-firewall.sh | grep '^[+-]' | grep -v '^[+-]#'` printed only the file headers; `bash -n` returned 0. The fact-check executed `hooks/live-verify-gate.sh` on the diff (rc=0).
  **Not verified:** the trust-manifest hash in `cc-isolated.sh` will change (expected; the next launch asks for re-blessing), which was not exercised here.
  **route: code-fact-check**

- **Claim:** Each per-probe statement in the new comment matches the recorded output lines (Hosts, 403 vs 200, `plugins.gradle.org` served, no direct column on 2026-11-07).
  **Location:** `devcontainer-config/init-firewall.sh:1255-1261`
  **Evidence:** read-static
  **Verified:** compared against 343660d0:`docs/human-author/answers-12-15-26.txt:21-26`; the fact-check verified the 2026-09-23 and 2026-11-07 clauses against answers-9-23-26.txt and answers-11-7-26.txt.
  **Not verified:** the 2026-11-07 raw output itself (relied on the fact-check report).

- **Claim:** The new comment states the served case and a limit clause, where the old text ("Gradle ... front ends refused (403)") had neither and read as covering `plugins-artifacts.gradle.org`, which the 2026-09-23 test never probed.
  **Location:** `devcontainer-config/init-firewall.sh:1251-1262`
  **Evidence:** read-static
  **Verified:** old vs new text in the diff; Q-045's SNI list via the research doc and `android.txt:18`.
  **Not verified:** `guides/cc-isolated-usage.md`'s wording on the same residual (not in scope, not read).

## Primitive sweep

Primitive sweep: no dangerous primitives in scope (comment-only change; the research doc contains a quoted host command but nothing executes it).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | "front end's own tenants" ambiguous about which tenants are refused | Informational | B3 (B2) | `devcontainer-config/init-firewall.sh:1261-1262` | Medium |
| 2 | Q-393 closure line says "The name does not front" despite plugins.gradle.org being served (outside diff) | Informational | B3 | `docs/working/watching.md:303` | High |

## Overall Assessment

This is a comment-only change to an enforcement file. No rule, heredoc or executable line changed (executed check), so the change cannot weaken the boundary. The comment is more accurate than the text it replaces. It names the two Gradle hosts the 2026-09-23 test covered, reports both later probes with their limits (GET / only, no direct comparison on 2026-11-07), states that `plugins.gradle.org` was served through the name, and says routing among same-account tenants is not ruled out. It does not overstate safety. The one wording nit (Finding 1) is optional. The real overstatement sits in `watching.md`'s Q-393 closure line (Finding 2), which this branch does not touch; correcting it is the most useful follow-up. Under S1, no bypass family widens. Safe to merge on security grounds. The executed endorsement covers the no-code-change claim, and the two read-static claims name their unread hop.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/security-review-2026-12-15.md, structured per the security-reviewer skill.
- Answered: saved as `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md` instead, because `security-review-2026-12-15.md` already exists from another branch's review (per the brief's fallback). It covers: no non-comment byte changed (executed); the comment does not overstate safety and its limit clause matches the recorded outputs; the residual is stated correctly.
- Out of scope: re-running host probes (no egress); `guides/cc-isolated-usage.md` wording; hostile-loop scenarios (S1).
- Escalate: none for merge. Finding 2 (the watching.md Q-393 closure line contradicting the recorded `plugins.gradle.org` 200) should go to the dev cycle as a records correction.
