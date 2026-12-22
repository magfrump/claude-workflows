# Research: firewall RESIDUAL comment, Gradle front end

Brief: `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md` (at f2e7a622). Branch `docs/firewall-residual-gradle-front-end`.

Failure-pattern grep: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md` returned no lines; no prior failure pattern covers a comment stating a host-probe result.

## What was read (AC1)

- Watch Q-393 (`docs/working/watching.md`, under `## Closed` in effect, Status ANSWERED): the five lines sent back 2026-12-15 (answers file `docs/human-author/answers-12-15-26.txt`, under Q-458, commit 343660d0) and its "Reading it" line.
- `docs/working/research-2026-11-26-egress-android-review-fix-loop.md`, "For the dev cycle", item 1: the probe and how to read it.
- The comment on main, `devcontainer-config/init-firewall.sh` lines 1241-1253 (the RESIDUAL paragraph of the SNI proxy section).
- `devcontainer-config/egress/android.txt`, the DOMAIN FRONTING paragraph above `plugins-artifacts.gradle.org`.
- Q-045 in `docs/working/questions-archive.md` (the 2026-09-23 probe's SNI list: `services.gradle.org` and `plugins.gradle.org` were the Gradle names, `plugins-artifacts.gradle.org` was not yet listed) and Q-255 (the 2026-11-07 probe: four Hosts, 403 each, no `direct=` column; the command and the one-line result are in `docs/working/history-terminal-entries-2026-11-18.md` lines 7 and 14-15, the raw output in `docs/human-author/answers-11-7-26.txt` lines 11-14).

## Old and new text

Old (main, lines 1251-1253):

```
# third-party site. The Maven Central, Gradle and release.lean-lang.org front ends
# refused (403); releases.lean-lang.org ignores Host; lakecache (Azure Blob)
# refused another account (Q-053). The two lean names were removed (Q-051). Closing it needs TLS interception, which this design rules out.
```

New:

```
# third-party site. The Maven Central, Gradle (services.gradle.org and
# plugins.gradle.org) and release.lean-lang.org front ends refused (403);
# releases.lean-lang.org ignores Host; lakecache (Azure Blob) refused another
# account (Q-053). The two lean names were removed (Q-051).
# plugins-artifacts.gradle.org (android profile, listed 2026-10-20, after that
# test) was probed twice on the host with output on record, GET / only.
# 2026-11-07 (Q-255; output in docs/human-author/answers-11-7-26.txt):
# www.google.com, www.python.org, www.cloudflare.com and github.com each got 403
# through it, with no direct comparison. 2026-12-15 (watching.md, Q-393):
# registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each got 403
# through it against 200 direct, while plugins.gradle.org, Gradle's own and
# itself on the profile, was served through it. So it is refused for the
# outside Hosts tried; routing to Hosts not tried, as it routed
# plugins.gradle.org, is not ruled out.
# Closing it needs TLS interception, which this design rules out.
```

## Evidence per clause

| Clause | Rests on |
|---|---|
| "Gradle (services.gradle.org and plugins.gradle.org)" | Q-045's probe loop names exactly these two Gradle SNIs; `android.txt` says the same ("the two Gradle names then listed"). Clarifies which names the 2026-09-23 403 covers; the result is unchanged. |
| "listed 2026-10-20, after that test" | `android.txt`: "added on 2026-10-20 (decision log #76)". |
| "twice with output on record", "GET / only" | The Q-214 release block of 2026-10-28 also carried the probe but no output was pasted, hence "with output on record". Both probe commands request `https://plugins-artifacts.gradle.org/` (the Q-255 command in `docs/working/history-terminal-entries-2026-11-18.md` line 15, also under Q-214 in the archive; Q-393's command). |
| 2026-11-07, four Hosts, 403, no direct comparison; cited as "Q-255; output in answers-11-7-26.txt" because the archive's Q-255 entry only summarizes (and over-claims, "can't be used to reach other sites") | `docs/working/history-terminal-entries-2026-11-18.md` line 7 ("all four fronted probes ... returned 403 Forbidden") and the raw output in `docs/human-author/answers-11-7-26.txt` lines 11-14; the command prints only `fronted=`. The archive's Q-255 entry summarizes it and points there. |
| 2026-12-15, three outside Hosts 403 vs 200 direct; plugins.gradle.org served | Q-393's recorded lines: `registry.npmjs.org fronted=[403 Forbidden] direct=[200]`, `repo.maven.apache.org fronted=[403 Forbidden] direct=[200 Index of /]`, `www.cloudflare.com fronted=[403 Forbidden] direct=[200 Cloudflare]`, `plugins.gradle.org fronted=[200 Gradle - Plugins] direct=[200 Gradle - Plugins]`. |
| "itself on the profile" | `android.txt` lists `plugins.gradle.org`, so reaching it through the name adds no reach. |
| Limit clause | Q-393 "Reading it" and the watch's Interim; the 2026-12-15 probe shows the front end does route by Host (to `plugins.gradle.org`), and no record rules out any Host not tried, or any path but `/`. Wording history: pass 1's security finding 1 said "the front end's own tenants" could be read to include the refused outside Hosts (which Q-393 believes, unverified, share a provider's edge); the pass-2 fact-check (r3) found the Gradle-only rewording too narrow. "Hosts not tried" states exactly what the records leave open. |

Statements changed besides Gradle: none. The Maven Central, Google, lean and lakecache statements are kept word for word; the only edit inside the existing sentence is naming the two Gradle hosts, plus re-wrapping (the old last line was 139 characters).

## android.txt (AC3)

Left unchanged: it agrees with the probe. Its DOMAIN FRONTING paragraph states the 2026-11-07 result as "a refusal for those Hosts, not for every tenant of the name's front end" and that routing among the front end's own tenants is not ruled out, which the 2026-12-15 probe bears out (three outside Hosts refused, Gradle's own `plugins.gradle.org` served). It does not cite the 2026-12-15 probe; that is a missing record, not a disagreement, and the brief asks for a correction only on disagreement.

## Design choices

No choice here has three or more viable options. One-line notes:
- Where the new clauses go: after the Q-045 paragraph's last result and before "Closing it needs TLS interception", so the closing sentence still covers every front end.
- Name the 2026-09-23 Gradle hosts rather than leave "Gradle" bare: otherwise a reader takes the 403 to cover `plugins-artifacts.gradle.org`, which that test never probed.
- Cite watching.md for 2026-12-15 (the brief names it as the record); the answers file is named in this doc, not in the comment, to keep the comment short.

## Plan

1. This doc and the comment edit, one commit with a `Live-verified: no` line (comment-only). As landed, each commit that touches `init-firewall.sh` (fca40d32, 1c21e14c, 0fc972f7) carries it in the message body above the attribution paragraph, so git's trailer parser (`%(trailers)`) does not list it, while `git log --grep 'Live-verified: no'` and the gate's `has_trailer` grep both find it (review pass 3, security finding 1). The gate needs none for a comment-only diff.
2. Tests (AC5): `bash -n`, the suites that read `init-firewall.sh`, the hermeticity lint, the confinement probe.
3. pr-prep Step 0, then `/code-review` passes; brief Status to done; `handoff: ready`.

## Verification (AC5)

- `bash -n devcontainer-config/init-firewall.sh`: exit 0 (at every commit; re-run by each review pass).
- The suites that read `init-firewall.sh` (`rg -l init-firewall test/`: `init-firewall-rules.bats`, `cc-isolated-functions.bats`, `install-host.bats`, `hooks/live-verify-gate.bats`, `questions-doc.bats`, `scripts/dev-cycle-runtime-log.bats`): 539 ok, 0 not ok, exit 0, at 1c21e14c. Only comment lines of `init-firewall.sh` and docs changed after it; `init-firewall-rules.bats` re-run at 0fc972f7 by three replicates, 102/102.
- `scripts/hermeticity-lint --root .`: "140 test file(s) checked, no unstubbed network spawns.", exit 0.
- `scripts/confine-tests.sh --probe` exits 3; its first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the results rest on the runner plus the lint (brief AC5).

## Review

Three passes (`docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md`, `Fact-check runs: 1, 3, 3`): pass 1 `--loop-pass` at fca40d32 (fact-check k=1, security); pass 2 confirming at 1c21e14c (k=3, security); pass 3 confirming at 0fc972f7 (k=3, security), the loop's cap. No red at any pass. Pass 3's two doc nits (a line locator here, and the Plan line above) were fixed after it, in docs only, not re-reviewed.

## Pre-mortem (enforcement file; bypass families)

Assume the change shipped and went wrong:
1. **A code line changed by accident** (the edit touches a heredoc or rule). Guard: the diff is comment lines only; `hooks/live-verify-gate.sh`'s comment-only check (`comment_only_diff`) passes it; `bash -n` and `test/init-firewall-rules.bats` pass.
2. **Comment overstates safety** (reader concludes the name cannot front, and widens nothing but trusts it). Guard: the limit clause says "refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out", and the served case (`plugins.gradle.org`) is stated.
3. **Trust-manifest hash churn**: `cc-isolated.sh` hashes `init-firewall.sh`, so the blessed hash changes and the next launch asks for a probe as it does for any boundary edit. Expected, not a bypass.
4. **Wrong provenance**: a cited record does not hold the stated result. Guard: every clause is tabled above with its source line; the fact-check runs check them.

Bypass families considered for the residual itself (unchanged by this work): fronting by Host to another tenant on an allowlisted name's front end (the residual described); a zone name an attacker can obtain (the zone residual, out of scope); redirects to unlisted names (blocked by exact-name SNI). No rule changes, so no family widens or narrows.

## For the dev cycle

1. `docs/working/watching.md`, Q-393's closure line (and, flagged by the pass-2 fact-check, the archive's Q-255 entry, "can't be used to reach other sites"), says "The name does not front", broader than its own recorded lines, which show `plugins.gradle.org` served through the name (review pass 1, security finding 2). The comment now cites Q-393, so a reader following the citation meets the broader claim. A records correction for the cycle (this loop may not edit watching.md).
2. Q-393's own reading rule ("a `fronted=` that matches that line's `direct=` means the name fronts, and the profile and guide must say so") is met by its `plugins.gradle.org` line, though the name routed only to a Gradle name already on the profile (final-pass security F1). `guides/cc-isolated-usage.md` (lines 1128-1135) still lists `plugins-artifacts.gradle.org` under "Refuses (403) or ignores Host", and `android.txt` does not cite the 2026-12-15 probe. Both were left as they are: the brief puts the guide out of scope, and AC3 asks for an `android.txt` correction only on disagreement (it states no refusal for Gradle's own names). The cycle decides whether that rule's "must say so" applies to a Gradle name.

Live-verified: no. No behaviour changes; `bash -n` and the firewall suites pass.
