Commit: 1c21e14c

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-15-firewall-residual-gradle-front-end`, branch `docs/firewall-residual-gradle-front-end`)
**Scope:** branch diff `f2e7a622...1c21e14c`: `devcontainer-config/init-firewall.sh` (RESIDUAL comment, lines 1241-1264 at 1c21e14c), `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`, and the three branch commit messages (fca40d32, 3921af95, 1c21e14c). `docs/reviews/` artifacts verdicted only where the research doc or commits rely on them. Replicate r2 of 3.
**Checked:** 2026-12-15
**Total claims checked:** 21
**Summary:** 18 verified, 2 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) was read; no claim below matches a logged pattern. No host probe was re-run (no egress): every probe result is verdicted against the recorded raw output.

Legibility-target tags: **comment** = a reader of `init-firewall.sh`; **research** = a reader of the research doc (reviewer / dev cycle); **commit** = a reader of `git log`.

Executed checks (provenance):
- Hook run: `bash -c '<script>'` in cwd `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3b/clone` (a `--shared` clone checked out at f2e7a622 with 1c21e14c's `init-firewall.sh` staged), 2026-12-15T23:51:52Z; output `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3b/hook-run.txt`. Run A (branch file, no trailer) exit 0; run B (control, one code line added, no trailer) exit 2; run C (same, `Live-verified: no` in message) exit 0.
- `timeout 500 bats test/init-firewall-rules.bats` in the worktree, 2026-12-15 ~23:53Z, exit 0, 102 ok / 0 not ok; output `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3b/bats-run.txt`.
- `bash -n devcontainer-config/init-firewall.sh` in the worktree, exit 0; non-comment `+/-` line count in the branch diff of `init-firewall.sh` = 0 (same Bash call, output shown inline in this session; reproduced by run A above).
- `git show f2e7a622:docs/failure-patterns.md | grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending'` exit 1, no lines.
- `git show f2e7a622:devcontainer-config/init-firewall.sh | sed -n 1241,1253p | awk '{print length($0)}'`: line 1253 = 139.

---

## Claim 1: "The Maven Central, Gradle (services.gradle.org and plugins.gradle.org) and release.lean-lang.org front ends refused (403)"

**Location:** `devcontainer-config/init-firewall.sh:1251-1252`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the 2026-09-23 test's Gradle SNIs were exactly these two names and that every target got 403 through each; does not establish refusal for Hosts other than the five tried (the comment does not claim it). Legibility-target: comment.

The Q-045 probe loop names exactly two Gradle SNIs:

```
docs/human-author/answers-9-23-26.txt:198
for sni in dl.google.com maven.google.com repo.maven.apache.org repo1.maven.org services.gradle.org plugins.gradle.org elan.lean-lang.org ...
```

and all ten Gradle rows are 403, e.g. `services.gradle.org  Host:www.google.com  fronted=[403 ... <title>403 Forbidden] direct=[200 ... <title>Google]` (`answers-9-23-26.txt:223`) through `plugins.gradle.org  Host:azureopendatastorage.blob.core.windows.net  fronted=[403 ...]` (`:232`). The archive table agrees: "`repo.maven.apache.org`, `repo1.maven.org`, `services.gradle.org`, `plugins.gradle.org`, `release.lean-lang.org` | refuses | 403 for every target" (`docs/working/questions-archive.md`, Q-045 entry, line 1366).

**Evidence:** `docs/human-author/answers-9-23-26.txt:198`, `docs/human-author/answers-9-23-26.txt:223-232`, `docs/working/questions-archive.md:1328-1380`, `docs/working/questions-archive.md:1366`

---

## Claim 2: "plugins-artifacts.gradle.org (android profile, listed 2026-10-20, after that test)"

**Location:** `devcontainer-config/init-firewall.sh:1255-1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listing date and that it postdates 2026-09-23; does not establish the install/release date (released 2026-10-28 per Q-214). Legibility-target: comment.

`devcontainer-config/egress/android.txt:66`: "plugins-artifacts.gradle.org was added on 2026-10-20 (decision log #76)"; `docs/decisions/log.md:99`: "| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org`...". The name is on the profile (`android.txt:88`). 2026-10-20 is after 2026-09-23.

**Evidence:** `devcontainer-config/egress/android.txt:62-67`, `devcontainer-config/egress/android.txt:88`, `docs/decisions/log.md:99`

---

## Claim 3: "was probed twice on the host, GET / only"

**Location:** `devcontainer-config/init-firewall.sh:1256`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two recorded host fronting probes (2026-11-07 and 2026-12-15), both a default-method curl of `https://plugins-artifacts.gradle.org/`; does not count the Q-214 ask of 2026-10-28 (no output was pasted, so it is not a recorded probe) or herald's 2026-11-20 HEAD probes (inside the sandbox, not on the host, not fronting probes).

Both commands request the root path with no `-I`/`-X`, so curl sends GET:

```
docs/human-author/answers-11-7-26.txt:10
for tgt in www.google.com www.python.org www.cloudflare.com github.com; do printf '%-16s fronted=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"; done; rm -f "$b"
```

```
git show 343660d0:docs/human-author/answers-12-15-26.txt:21
... for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"
```

Q-214 records "No output was pasted, so the fronting probe's four lines ... are not on record" (`questions-archive.md:4665`), so "twice" is the recorded count. Legibility-target: comment.

**Evidence:** `docs/human-author/answers-11-7-26.txt:9-14`, `343660d0:docs/human-author/answers-12-15-26.txt:19-27`, `docs/working/questions-archive.md:4662-4675`

---

## Claim 4a: "2026-11-07 ...: www.google.com, www.python.org, www.cloudflare.com and github.com each got 403 through it, with no direct comparison."

**Location:** `devcontainer-config/init-firewall.sh:1256-1258`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four Hosts, the 403 on each, and the absence of a `direct=` column; does not establish anything about Hosts not tried. Legibility-target: comment.

```
docs/human-author/answers-11-7-26.txt:11-14
www.google.com   fronted=[403 <title>403 Forbidden]
www.python.org   fronted=[403 <title>403 Forbidden]
www.cloudflare.com fronted=[403 <title>403 Forbidden]
github.com       fronted=[403 <title>403 Forbidden]
```

The command's `printf` prints only `fronted=[%s]` (`answers-11-7-26.txt:10`, quoted in Claim 3). Dated 2026-11-07 by `docs/working/history-terminal-entries-2026-11-18.md:7`: "first half answered 2026-11-07 (answers-11-7-26.txt): all four fronted probes through plugins-artifacts.gradle.org returned 403 Forbidden".

**Evidence:** `docs/human-author/answers-11-7-26.txt:7-15`, `docs/working/history-terminal-entries-2026-11-18.md:7`, `docs/working/history-terminal-entries-2026-11-18.md:13-16`

---

## Claim 4b: "(questions-archive Q-255)" as the citation for the 2026-11-07 result

**Location:** `devcontainer-config/init-firewall.sh:1256-1257`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the cited archive entry holds the stated result; does not establish that a reader following it meets the Host names or the raw lines. Legibility-target: comment.

The archive's Q-255 entry holds only a summary and a pointer:

```
docs/working/questions-archive.md:8854
- **Done so far:** the other half passed on 2026-11-07: `plugins-artifacts.gradle.org`, the name added with the fix, can't be used to reach other sites (all four probes returned 403). Full record: `docs/working/history-terminal-entries-2026-11-18.md`.
```

It gives the date, the count and the 403, but not the four Host names or "no direct comparison", and its gloss "can't be used to reach other sites" is broader than the comment (the same over-reach the research doc routes for Q-393's closure line). The full record is `history-terminal-entries-2026-11-18.md:7,15` and `answers-11-7-26.txt:11-14`, as commit 3921af95 itself says for the research doc. The citation reaches the result in one hop, so this is a precision point, not an error. Precise version: cite "Q-255; record in history-terminal-entries-2026-11-18.md" or accept the one-hop pointer.

**Evidence:** `docs/working/questions-archive.md:8846-8854`, `docs/working/history-terminal-entries-2026-11-18.md:7`

---

## Claim 5: "2026-12-15 (watching.md, Q-393): registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each got 403 through it against 200 direct"

**Location:** `devcontainer-config/init-firewall.sh:1258-1260`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three outside Hosts' fronted/direct pairs in the raw output at 343660d0 and their copy in watching.md; does not establish whether those Hosts share the name's edge (see Claims 7 and 12).

```
git show 343660d0:docs/human-author/answers-12-15-26.txt:24-26
registry.npmjs.org             fronted=[403 <title>403 Forbidden] direct=[200 ]
repo.maven.apache.org          fronted=[403 <title>403 Forbidden] direct=[200 <title>Index of /]
www.cloudflare.com             fronted=[403 <title>403 Forbidden] direct=[200 <title>Cloudflare: Build for the agent era]
```

`docs/working/watching.md` Q-393 (`- **2026-12-15, sent back before the release ...`) records the same five lines. Legibility-target: comment.

**Evidence:** `343660d0:docs/human-author/answers-12-15-26.txt:19-27`, `docs/working/watching.md` (Q-393 entry, "2026-12-15, sent back" bullet)

---

## Claim 6: "while plugins.gradle.org, Gradle's own and itself on the profile, was served through it"

**Location:** `devcontainer-config/init-firewall.sh:1260-1261`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the fronted response matched the direct one (status and title) and that `plugins.gradle.org` is the Gradle plugin portal and on the android profile; does not establish byte-identical bodies (the probe compares status and first title only).

`343660d0:docs/human-author/answers-12-15-26.txt:23`: `plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]`. `devcontainer-config/egress/android.txt:62`: "# The plugin portal (gradlePluginPortal())", and `android.txt:87`: `plugins.gradle.org`. Legibility-target: comment.

**Evidence:** `343660d0:docs/human-author/answers-12-15-26.txt:23`, `devcontainer-config/egress/android.txt:62`, `devcontainer-config/egress/android.txt:87`

---

## Claim 7: "So it is refused for the Hosts tried; routing to other names that front end serves for Gradle, as it did for plugins.gradle.org, is not ruled out."

**Location:** `devcontainer-config/init-firewall.sh:1261-1263`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that (a) all seven outside Hosts tried across both probes were refused, (b) the front end did route by Host to one Gradle name, so other Gradle-served names are open; does not establish anything for untried Hosts outside Gradle (e.g. other customers of the same provider edge), which no record tests either way and which the clause neither rules in nor out.

(a): seven outside Hosts, all 403 (Claims 4a, 5). (b): `plugins.gradle.org` served (Claim 6). No record shows routing to any other Gradle name, nor refusal of one, so "not ruled out" is the supported reading (paraphrased — no quote available because the claim covers absence of a record: grep of watching.md, questions-archive.md, android.txt and the answers files for another gradle.org Host through this SNI found none).

On the brief's sub-questions: whether the refused outside Hosts sit on the same edge is not recorded. Q-393's own reading says "That the last three share a provider's edge with the name is the loop's belief, unverified in the sandbox" (`docs/working/watching.md`, Q-393 "Reading it" bullet); the only recorded addresses are the name's own, `104.16.72.101, 104.16.73.101` (`android.txt:81-84`). The comment makes no edge claim, so it does not overstate. Understatement check: the clause names Gradle-served names as the open residual; the residue a reader might wrongly treat as closed is untried non-Gradle Hosts. "refused for the Hosts tried" carries that limit, and Q-045's own wording ("not that it would for every tenant") matches, so this is a residue to keep in view, not a defect. Legibility-target: comment.

**Evidence:** `devcontainer-config/init-firewall.sh:1255-1264`, `docs/working/watching.md` (Q-393 "Reading it" and "Interim"), `devcontainer-config/egress/android.txt:73-86`, `docs/human-author/answers-11-7-26.txt:11-14`, `343660d0:docs/human-author/answers-12-15-26.txt:22-26`

---

## Claim 8: "Failure-pattern grep: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md` returned no lines"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact grep against `docs/failure-patterns.md` at f2e7a622 (the branch does not change that file); does not establish that no differently worded pattern applies.

Executed `git show f2e7a622:docs/failure-patterns.md | grep -inE '<pattern>'`: exit 1, no output (paraphrased — no quote available because the claim covers absence of matching lines). Legibility-target: research.

**Evidence:** `docs/failure-patterns.md` (at f2e7a622); command and result listed under "Executed checks" above

---

## Claim 9: citations "`docs/working/history-terminal-entries-2026-11-18.md` lines 7 and 15, the raw output in `docs/human-author/answers-11-7-26.txt` lines 11-14"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:13`, `:50-51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four line citations; does not cover the archive citation in the comment (Claim 4b).

`history-terminal-entries-2026-11-18.md:7` is the one-line result ("all four fronted probes through plugins-artifacts.gradle.org returned 403 Forbidden ..."); `:15` is the `for tgt in ...` command line; `answers-11-7-26.txt:11-14` are the four `fronted=[403 ...]` lines (quoted in Claim 4a). Legibility-target: research.

**Evidence:** `docs/working/history-terminal-entries-2026-11-18.md:7`, `docs/working/history-terminal-entries-2026-11-18.md:15`, `docs/human-author/answers-11-7-26.txt:11-14`

---

## Claim 10: "The comment on main ... lines 1241-1253"; "Old (main, lines 1251-1253)"; "the old last line was 139 characters"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:11`, `:17-23`, `:56`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line range and the length of line 1253 at f2e7a622; does not establish main's current tip (main may have moved past f2e7a622).

At f2e7a622, line 1241 is `# RESIDUAL. Same shape as the resolver's: an attacker who can obtain a name under`, line 1251 is `# third-party site. The Maven Central, Gradle and release.lean-lang.org front ends`, and line 1253 is `# refused another account (Q-053). The two lean names were removed (Q-051). Closing it needs TLS interception, which this design rules out.`, length 139 (awk `length($0)`). The quoted "Old" block at `:20-22` matches lines 1251-1253 verbatim. Legibility-target: research.

**Evidence:** `f2e7a622:devcontainer-config/init-firewall.sh:1241-1253`

---

## Claim 11: "the Q-255 command ... also under Q-214 in the archive"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the identical command text is in the archive's Q-214 entry; does not establish that Q-214's run produced output (it did not).

`docs/working/questions-archive.md:4674`: `for tgt in www.google.com www.python.org www.cloudflare.com github.com; do printf '%-16s fronted=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"; done; rm -f "$b"`, identical to `history-terminal-entries-2026-11-18.md:15`. Legibility-target: research.

**Evidence:** `docs/working/questions-archive.md:4662-4675`, `docs/working/history-terminal-entries-2026-11-18.md:15`

---

## Claim 12: "'the front end's own tenants' could be read to include the refused outside Hosts, which share a provider's edge"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:54`
**Type:** Reference / Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the reasoning for the rewording (it matches security finding 1); does not establish the edge-sharing fact, which the records hold only as a belief.

The relative clause states as fact what Q-393 records as unverified: "That the last three share a provider's edge with the name is the loop's belief, unverified in the sandbox" (`docs/working/watching.md`, Q-393 "Reading it" bullet). The security review's basis is the name's own addresses only: "The front end behind `plugins-artifacts.gradle.org` is a Cloudflare edge (the profile records 104.16.72.101/104.16.73.101 for it). Read literally, Cloudflare's 'own tenants' include `registry.npmjs.org` and `www.cloudflare.com`" (`docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:44`). No record gives addresses for the three refused Hosts, and `repo.maven.apache.org` is not shown on that edge by anything on record. The rewording's rationale stands either way (the old phrase was ambiguous). Precise version: "which may share a provider's edge (Q-393: believed, unverified)". Not carried into the comment. Legibility-target: research.

**Evidence:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:54`, `docs/working/watching.md` (Q-393), `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33-44`, `devcontainer-config/egress/android.txt:81-84`

---

## Claim 13: "The Maven Central, Google, lean and lakecache statements are kept word for word; the only edit inside the existing sentence is naming the two Gradle hosts, plus re-wrapping"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of lines 1248-1253 (old) against 1248-1254 and 1264 (new); does not cover the new sentences added after them (Claims 2-7).

The diff's removed text is `The Maven Central, Gradle and release.lean-lang.org front ends` / `refused (403); releases.lean-lang.org ignores Host; lakecache (Azure Blob)` / `refused another account (Q-053). The two lean names were removed (Q-051). Closing it needs TLS interception, which this design rules out.`; the added text carries the same words with `(services.gradle.org and` / `plugins.gradle.org)` inserted after "Gradle", re-wrapped, and "Closing it needs TLS interception, which this design rules out." moved to its own line at `init-firewall.sh:1264`. Lines 1248-1250 (Google, elan, reservoir) are unchanged context. Legibility-target: research.

**Evidence:** `git diff f2e7a622...1c21e14c -- devcontainer-config/init-firewall.sh`, `devcontainer-config/init-firewall.sh:1248-1264`

---

## Claim 14: "android.txt ... Left unchanged: it agrees with the probe ... It does not cite the 2026-12-15 probe"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:58-60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that android.txt is not in the branch diff, that its paragraph says refusal-for-those-Hosts and own-tenant routing not ruled out, and that it has no 2026-12-15 / Q-393 reference; does not establish that android.txt's other statements (rotation, herald check) are current.

`android.txt:77-78`: "That is a refusal for those Hosts, not for every tenant of the name's front end"; `:79-81`: "a front end that routes by Host among its own tenants would also have refused all four; the test does not rule that out." `grep -n '12-15\|Q-393\|Q-458' devcontainer-config/egress/android.txt` returned nothing (paraphrased — no quote available because the claim covers absence of matching lines). `git diff --stat f2e7a622...1c21e14c -- devcontainer-config/egress` is empty. Legibility-target: research.

**Evidence:** `devcontainer-config/egress/android.txt:73-88`

---

## Claim 15: "`hooks/live-verify-gate.sh`'s comment-only check (`comment_only_diff`) passes it; `bash -n` and `test/init-firewall-rules.bats` pass"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook on this branch's `init-firewall.sh` change staged on f2e7a622, plus a positive control, and `has_trailer` accepting the `Live-verified:` trailer the commits carry; does not establish the other firewall suites (only `init-firewall-rules.bats` was run here).

`comment_only_diff` returns non-zero on any `+`/`-` line whose stripped body is not blank or `#`-led (`hooks/live-verify-gate.sh:176-184`, ending `return 1  # a real line changed`; excerpt ends :184; enclosing comment_only_diff() continues to :190, where an empty diff also returns non-zero — read). `has_trailer` is `grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"` (`:208-210`), where `msg` is the command plus any `-F` file (`:199-206`). Run A (branch file, message with no trailer) exited 0; run B (control: one code line added) exited 2 with "BLOCKED: this commit changes the cc-isolated boundary"; run C (same, message `Live-verified: no`) exited 0. `bash -n` exit 0; the bats file 102/102 ok, exit 0. Legibility-target: research.

**Evidence:** `hooks/live-verify-gate.sh:137-190`, `hooks/live-verify-gate.sh:195-213`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3b/hook-run.txt`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3b/bats-run.txt`

---

## Claim 16: "Guard: the limit clause says \"refused for the Hosts tried; routing among the front end's own tenants is not ruled out\""

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79`
**Type:** Staleness / Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the quoted clause is the comment's current text; does not judge whether the new wording is the better guard (Claim 7).

The quote was the comment's text at fca40d32 (`git show fca40d32:devcontainer-config/init-firewall.sh:1262`: `# tried; routing among the front end's own tenants is not ruled out.`). Commit 1c21e14c rewrote it to `# tried; routing to other names that front end serves for Gradle, as it did for` / `# plugins.gradle.org, is not ruled out.` (`init-firewall.sh:1262-1263`), and updated the evidence table row (`research...md:54`) but not this pre-mortem line. `grep -n "own tenants" devcontainer-config/init-firewall.sh` now returns nothing. Fix: quote the current clause. Legibility-target: research.

**Evidence:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79`, `devcontainer-config/init-firewall.sh:1261-1263`, `fca40d32:devcontainer-config/init-firewall.sh:1261-1262`

---

## Claim 17: "`docs/working/watching.md`, Q-393's closure line, says 'The name does not front', broader than its own recorded lines, which show `plugins.gradle.org` served through the name"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:87`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the closure line's text and its tension with the entry's own recorded lines; does not establish whether "front" was meant to exclude Gradle-owned Hosts (the closure line names only the three outside Hosts and the control).

`docs/working/watching.md` Q-393 status line: "The name does not front: registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each read fronted=[403 Forbidden] against a direct=[200]; the control plugins-artifacts.gradle.org read 200 both ways." The same entry records `plugins.gradle.org fronted=[200 Gradle - Plugins] direct=[200 Gradle - Plugins]` and its "Reading it" bullet says "a `fronted=` that matches that line's `direct=` means the name fronts", so by the entry's own rule the plugins.gradle.org line is a match. The comment does cite "watching.md, Q-393" (`init-firewall.sh:1258`). Legibility-target: research (dev cycle).

**Evidence:** `docs/working/watching.md` (Q-393 entry), `devcontainer-config/init-firewall.sh:1258`

---

## Claim 18: fca40d32 message: "Name the 2026-09-23 Gradle hosts and add the 2026-11-07 (Q-255) and 2026-12-15 (Q-393) host probes ... with the limit: refused for the Hosts tried, own-tenant routing not ruled out. Comment only; no rule or profile change. android.txt agrees already. ... bash -n devcontainer-config/init-firewall.sh and the firewall suites pass"

**Location:** `git log fca40d32` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the content and comment-only nature of fca40d32's change, the android.txt agreement, `bash -n`, and `test/init-firewall-rules.bats` (run at 1c21e14c, whose `init-firewall.sh` differs from fca40d32's only in comment lines); does not establish the other suites that read `init-firewall.sh` (`cc-isolated-functions.bats`, `install-host.bats`, `live-verify-gate.bats` etc. were not run here).

fca40d32's limit clause was `routing among the front end's own tenants is not ruled out` (`fca40d32:devcontainer-config/init-firewall.sh:1262`), matching "own-tenant routing not ruled out". No `egress/` file is in the branch diff (Claim 14). Executed results as in Claim 15. Legibility-target: commit.

**Evidence:** `fca40d32:devcontainer-config/init-firewall.sh:1251-1263`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3b/bats-run.txt`

---

## Claim 19: 3921af95 message: "the Q-255 command and result quote are in history-terminal-entries-2026-11-18.md and answers-11-7-26.txt, not the archive entry; the old comment line was 139 characters, not 141"

**Location:** `git log 3921af95` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the archive's Q-255 entry (which holds neither the command nor the quote) and the line length; does not cover the Q-214 entry, which does hold the same command (the research doc says so, Claim 11).

The archive Q-255 entry (`questions-archive.md:8846-8880`) contains a summary and a pointer, not the `for tgt in ...` command or the phrase "all four fronted probes ... returned 403 Forbidden" (that phrase is at `history-terminal-entries-2026-11-18.md:7`). Length 139: Claim 10. The commit's diff touches only the research doc (`git show 3921af95 --stat`: 1 file, 4+/4-). Legibility-target: commit.

**Evidence:** `docs/working/questions-archive.md:8846-8856`, `docs/working/history-terminal-entries-2026-11-18.md:7`, `f2e7a622:devcontainer-config/init-firewall.sh:1253`

---

## Claim 20: 1c21e14c message: "Review pass 1, security F1: 'the front end's own tenants' could be read to include the refused outside Hosts. Name what the evidence supports ... Adds the pass-1 rubric and reports, and routes the watching.md Q-393 closure-line wording to the cycle. ... Live-verified: no — comment-only change, no behaviour changes; bash -n passes"

**Location:** `git log 1c21e14c` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers F1's content, the files added, the dev-cycle routing, comment-only and `bash -n`; does not establish that every reference to the old wording was updated (Claim 16 shows one was not, though the message does not claim that).

Security review F1 heading: "#### 1. \"the front end's own tenants\" is ambiguous about which tenants are refused" (`docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33`). `git show 1c21e14c --stat` lists the code-fact-check report, rubric and security review under `docs/reviews/`, `init-firewall.sh` (3 lines) and the research doc. The routing is `research...md:85-87` (Claim 17). Comment-only and `bash -n`: Claim 15. Legibility-target: commit.

**Evidence:** `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33-44`, `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:85-87`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3b/hook-run.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 16** (`docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79`): the pre-mortem still quotes the pre-1c21e14c limit clause ("routing among the front end's own tenants is not ruled out"); quote the current clause.

### Mostly Accurate
- **Claim 4b** (`devcontainer-config/init-firewall.sh:1256-1257`): "questions-archive Q-255" holds only a summary (count, 403, date; no Host names; glossed as "can't be used to reach other sites") and points to `history-terminal-entries-2026-11-18.md`, where the record is. Optional: cite that file.
- **Claim 12** (`docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:54`): "which share a provider's edge" is stated as fact; Q-393 records it as an unverified belief. Say "believed to share".

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to the path named at the end of this prompt, structured per the code-fact-check skill.
- Answered: saved at `docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end-r2.md`; all nine claim groups in the brief verdicted against the holding records (Q-045 raw output, answers-11-7-26.txt, 343660d0's answers file, watching.md, history-terminal-entries, log row 76, the hook executed). The comment itself is accurate; one stale research-doc line and two precision points.
- Out of scope: re-running host probes (no egress); the firewall suites other than `init-firewall-rules.bats`; whether the comment wording is the best guard (security critic's lane); the docs/reviews/ artifacts beyond the claims the research doc and commits rely on.
- Escalate: none for merge. Claim 16 is a one-line research-doc fix the loop can make; the edge-sharing question (Claim 7/12) stays open on the records and is already in the watch's own reading.
