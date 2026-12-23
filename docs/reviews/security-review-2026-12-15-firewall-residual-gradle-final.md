# Security Review — docs/firewall-residual-gradle-front-end (final confirming pass)

**Scope:** branch diff `git diff f2e7a622...1c21e14c` (5 files; one enforcement file, `devcontainer-config/init-firewall.sh`, comment lines only)
**Date:** 2026-12-15
**Based on:** code-fact-check k=3 merged (`docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end-r1.md`, `-r2.md`, `-r3.md`); pass-1 rubric `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md`
Commit: 1c21e14c

## Trust Boundary Map

```
B1: [agent-session TLS client (allowlisted SNI, chosen HTTP Host)] → [cc-sni-proxy.py: SNI-only check, then splice] → [front end behind plugins-artifacts.gradle.org (Cloudflare, 104.16.72/73.101)]
B2: [host-probe records (answers files, watching.md, questions-archive)] → [RESIDUAL comment in init-firewall.sh / android.txt / guides/cc-isolated-usage.md] → [owner's accepted-risk decisions on the opt-in android profile]
```

B1 is unchanged by this diff (no rule or code byte changed); it is the residual the comment describes. B2 is the boundary the diff actually touches: what the record says about B1 decides how a reader weighs the android profile.

```
S1: HTTP Host inside the TLS stream  — request-time  — UNTRUSTED (all sinks); invisible to the proxy by design
S2: host-probe output on record     — deploy-time (owner-pasted) — trusted as evidence for the GET / Hosts it names only
S3: comment text in init-firewall.sh — code-constant (root-owned image payload) — not executed; trusted for nothing but reader guidance
```

What enters from outside is the Host header (S1), which no layer inspects; the diff only changes how S2 is summarized in S3. The diff assumes that summary is what a future accepted-risk reader relies on, so its accuracy is the security property under review.

## Findings

#### F1. Records still classify plugins-artifacts.gradle.org as refusing Host routing, though Q-393's own reading rule says it fronts

**Severity:** Low
**Location:** `guides/cc-isolated-usage.md:1128-1135` (not in diff); `docs/working/watching.md:303,310-311` (not in diff); routing gap in `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:85-87`
**Boundary:** B2
**Move:** #5 (invert: what does the record now fail to say), #11 (bypass families of the residual)
**Confidence:** High (on the contradiction); the reach it implies is already allowlisted
**Legibility-target:** for-owner (records correction routed via the dev cycle)

Evidence: Q-393's reading rule (`watching.md:310`): "On the other four, a `fronted=` that matches that line's `direct=` means the name fronts, and the profile and guide must say so". The recorded line (`343660d0:docs/human-author/answers-12-15-26.txt`): "plugins.gradle.org fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]" while the control "plugins-artifacts.gradle.org fronted=[200 ] direct=[200 ]" has no title, so the front end routed by Host. Q-393 `Closes:` (`watching.md:311`): "If the name fronts, file agent work to correct the profile's comment, `guides/cc-isolated-usage.md` and the RESIDUAL comment". The guide still lists the name under "**Refuses (403) or ignores Host:** ... `plugins-artifacts.gradle.org` ... got 403 for each of four foreign Hosts". The research doc's "For the dev cycle" routes only Q-393's closure line ("The name does not front"), not the guide or the profile. This branch's comment is correct on the point (it states plugins.gradle.org "was served through it"), but the operator-facing guide, which is where someone deciding whether to enable `android` reads, still files the name with the refusers. No new reach today (plugins.gradle.org is itself allowlisted), but the record understates demonstrated Host routing on a name whose other same-front-end tenants are untested.

**Recommendation:** Extend the research doc's "For the dev cycle" item 1 (or the marker) to name the guide's "Refuses (403) or ignores Host" bullet and android.txt's DOMAIN FRONTING paragraph as due under Q-393's "If the name fronts" branch, alongside the closure-line correction.

#### F2. Limit clause scopes the untested residual to Gradle names; the records do not

**Severity:** Informational
**Location:** `devcontainer-config/init-firewall.sh:1262-1263`
**Boundary:** B1, B2
**Move:** #11
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: "So it is refused for the Hosts tried; routing to other names that front end serves for Gradle, as it did for plugins.gradle.org, is not ruled out." The records cover seven outside Hosts, GET `/` only (fact-check r3). They do not rule out any untried Host, Gradle's or another tenant's. The likely mechanism (a CDN that allows SNI/Host mismatch within a zone or account and refuses it across accounts) would make Gradle-account names the realistic exposure, but that is background belief, not on record, and the "shared edge" of the refused Hosts is itself recorded as unverified (`watching.md:310`). The exposure that would matter is a write-capable Gradle-hosted name behind the same front end, which no probe tried. The wording narrows the open set to what is likeliest without saying so. This repeats pass-1 C1 from the other side: the fix closed the over-broad reading, and the new wording is now the narrower one.

**Recommendation:** Adopt r3's wording or equivalent: "routing to other Hosts that front end serves, such as Gradle's own (as it did for plugins.gradle.org), is not ruled out". Optional, comment only.

#### F3. "refused for the Hosts tried" is literally false for one Host tried

**Severity:** Informational
**Location:** `devcontainer-config/init-firewall.sh:1262`
**Boundary:** B2
**Move:** #5
**Confidence:** High
**Legibility-target:** for-author

Evidence: the sentence just before it reports plugins.gradle.org "was served through it", so "So it is refused for the Hosts tried" counts only the outside Hosts. A skimming reader who starts at "So" gets a broader refusal than the record shows. Fold into F2's rewording ("it refused the outside Hosts tried").

**Recommendation:** Say "the outside Hosts tried" if F2's edit is taken.

#### F4. Fact-check carry-overs bearing on B2 (records, not the comment's logic)

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:54,79`; the comment's "(questions-archive Q-255)" citation at `init-firewall.sh:1257`
**Boundary:** B2
**Move:** #2 (assumed accuracy upstream)
**Confidence:** High (all three are fact-check verdicts)
**Legibility-target:** for-author

Evidence: pre-mortem item 2 still quotes the replaced guard "routing among the front end's own tenants is not ruled out" (all three replicates); line 54 states the outside Hosts "share a provider's edge" as fact, though Q-393 records it as "the loop's belief, unverified" (r2, r3); the comment cites "questions-archive Q-255", whose entry over-claims ("can't be used to reach other sites") and whose raw output is `docs/human-author/answers-11-7-26.txt:11-14` (r1, r2). The first two misstate the guard the pre-mortem relies on. The third sends a reader to an over-claiming summary.

**Recommendation:** Update pre-mortem item 2 to quote the current clause, mark "share a provider's edge" as unverified, and add the archive Q-255 over-claim to the dev-cycle records item next to Q-393's.

## Untested bypass candidates

The diff adds no guardrail. These bypasses of the existing residual (B1) were enumerated and not tested, because the sandbox has no egress and host probes may not be re-run:
1. Host set to another `gradle.org` name behind the same front end (e.g. docs, a scan/upload endpoint). Untested: not probed. F2 covers this.
2. Host set to an unrelated tenant on the same CDN account or zone. Untested: only seven outside Hosts were ever tried.
3. A non-root path or a method other than GET/HEAD under a refused Host, in case a Host-routing origin rule is path-scoped. Untested: every probe was `GET /` or `HEAD /`.

## Endorsement Claims

- **Claim:** The diff changes no non-comment line of `devcontainer-config/init-firewall.sh`.
  **Location:** `devcontainer-config/init-firewall.sh:1248-1264`
  **Evidence:** executed
  **Verified:** `git diff f2e7a622...1c21e14c -- devcontainer-config/` filtered to `+`/`-` lines not starting with `#`: zero lines (grep rc=1); `bash -n` rc=0; the fact-check's live-verify-gate runs (rc=0 on diff, rc=2 on a code-line control).
  **Not verified:** the image rebuild's trust-manifest hash churn (`cc-isolated.sh` blessed hash), which changes as expected for any edit to this file.
  **route: code-fact-check**
- **Claim:** Each probe result the new comment states matches the raw output on record.
  **Location:** `devcontainer-config/init-firewall.sh:1255-1261`
  **Evidence:** read-static
  **Verified:** read `answers-11-7-26.txt:11-14` (four 403s, fronted only) and `343660d0:answers-12-15-26.txt` Q-458 block (three 403 vs 200 direct; plugins.gradle.org served with title).
  **Not verified:** the 2026-10-28 Q-214 release run, which included the probe and has no output on record (r3).
- **Claim:** Both commits touching the enforcement file carry a `Live-verified:` trailer.
  **Location:** commits fca40d32, 1c21e14c
  **Evidence:** executed
  **Verified:** `git log f2e7a622..1c21e14c -- devcontainer-config/init-firewall.sh` shows `Live-verified: no — comment-only change ...` on both.
  **Not verified:** that the merge commit onto main keeps the gate's comment-only path (the gate runs on the merge in the main checkout).

## Primitive sweep

Primitive sweep: no dangerous primitives in scope (comment-only change to the enforcement file; the remaining files are markdown).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Guide/profile still class plugins-artifacts as refusing; Q-393's "if it fronts" branch not routed | Low | B2 | `guides/cc-isolated-usage.md:1128-1135`, `watching.md:303,311` | High |
| 2 | Limit clause narrows the untested residual to Gradle names | Informational | B1, B2 | `init-firewall.sh:1262-1263` | Medium |
| 3 | "refused for the Hosts tried" counts only the outside Hosts | Informational | B2 | `init-firewall.sh:1262` | High |
| 4 | Research doc's stale pre-mortem quote, edge-as-fact, Q-255 archive over-claim | Informational | B2 | research doc :54, :79; comment :1257 | High |

## Overall Assessment

No security property changes: the enforcement file's diff is comment-only (executed check) and both commits carry the trailer. The comment now makes the residual more accurate than before: it states the demonstrated Host routing to plugins.gradle.org and stops claiming a plain refusal. Its limit clause is somewhat narrower than the evidence (F2/F3, optional rewording). The most important item lies outside the diff (F1): by Q-393's own reading rule the name fronts, so the operator guide's "Refuses (403) or ignores Host" listing and the android profile are due for correction, and the branch's dev-cycle routing names only the watch's closure line. That needs a records follow-up, not a merge block. Safe to merge on the executed claims. The read-static claim is scoped by its named Not-verified hop.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/security-review-2026-12-15-firewall-residual-gradle-final.md, structured per the security-reviewer skill.
- Answered: whether non-comment bytes changed (none, executed); whether the comment overstates or understates the residual (more accurate than before; the limit clause slightly narrows the untested set, F2/F3); records consistency on B2 (F1, F4).
- Out of scope: re-running host probes (no egress); editing watching.md, the guide or android.txt (other owners/loops); hostile-loop bypasses (constraints S1).
- Escalate: F1. Q-393's "If the name fronts" branch (correct `guides/cc-isolated-usage.md` and android.txt) has no route; add it to the dev-cycle records item.
