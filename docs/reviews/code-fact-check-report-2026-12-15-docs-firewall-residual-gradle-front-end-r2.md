Commit: 0fc972f7

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end`)
**Scope:** branch diff `git diff f2e7a622...0fc972f7`: `devcontainer-config/init-firewall.sh` (1241-1266), `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`, and the four branch commit messages. Pass 3 (final confirming), replicate r2.
**Checked:** 2026-12-15
**Total claims checked:** 18
**Summary:** 18 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) read first. No claim matches a logged pattern; every symbol, file, line and record named below exists.

Execution logs for this replicate: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/p3-r2/` (`bats-init-firewall-rules.txt` + `.rc`, `failure-grep.txt`, `len-bashn-commentonly.txt`). No network probe was run; every host result is verdicted against its recorded output.

---

## Claim 1: "The Maven Central, Gradle (services.gradle.org and plugins.gradle.org) and release.lean-lang.org front ends refused (403)"

**Location:** `devcontainer-config/init-firewall.sh:1251-1252`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the 2026-09-23 test's Gradle SNIs were exactly these two names and that every Host tried through each got 403; does not establish refusal for Hosts other than the five tried (the comment does not claim it).
**Legibility-target:** for-orchestrator-synthesis

The probe loop lists exactly two Gradle SNIs: `for sni in dl.google.com maven.google.com repo.maven.apache.org repo1.maven.org services.gradle.org plugins.gradle.org ...` (`docs/human-author/answers-9-23-26.txt:198`). All ten Gradle lines read `fronted=[403 %header{server} <title>403 Forbidden]`, e.g. `plugins.gradle.org Host:github.com fronted=[403 ...]` (`answers-9-23-26.txt:223-232`). Q-045's table: "`repo.maven.apache.org`, `repo1.maven.org`, `services.gradle.org`, `plugins.gradle.org`, `release.lean-lang.org` | refuses | 403 for every target" (`docs/working/questions-archive.md`, `### Q-045`, line 1328 onward).

**Evidence:** `docs/human-author/answers-9-23-26.txt:198,223-232`, `docs/working/questions-archive.md:1328-1384`

---

## Claim 2: "plugins-artifacts.gradle.org (android profile, listed 2026-10-20, after that test)"

**Location:** `devcontainer-config/init-firewall.sh:1255-1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listing date and that it postdates 2026-09-23; does not establish the release date (2026-10-28 per Q-214), which the comment does not state.
**Legibility-target:** for-orchestrator-synthesis

`android.txt:66`: "plugins-artifacts.gradle.org was added on 2026-10-20 (decision log #76)"; `docs/decisions/log.md:99`: "| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org`...". The name is on the profile at `android.txt:88`.

**Evidence:** `devcontainer-config/egress/android.txt:66,88`, `docs/decisions/log.md:99`

---

## Claim 3: "was probed twice on the host with output on record, GET / only"

**Location:** `devcontainer-config/init-firewall.sh:1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that exactly two host fronting probes of this name have pasted output (2026-11-07, 2026-12-15) and that both request only the root path; does not cover the 2026-11-20 in-sandbox HEAD checks (not fronting probes, not on the host), which the qualifier rightly excludes.
**Legibility-target:** for-orchestrator-synthesis

The third run carried no output: Q-214, "No output was pasted, so the fronting probe's four lines and the herald probe result are not on record" (`questions-archive.md:4665`). The two with output: `answers-11-7-26.txt:9-14` and `git show 343660d0:docs/human-author/answers-12-15-26.txt:21-26`. Both commands fetch the root: `"$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"` (`answers-11-7-26.txt:10`; same URL in the 12-15 command at its line 21). `curl -o "$b"` with no `-X`/`-I` issues GET (paraphrased — no quote available because this is curl's default-method behaviour, not text in the repo).

**Evidence:** `docs/working/questions-archive.md:4662-4676`, `docs/human-author/answers-11-7-26.txt:9-14`, `343660d0:docs/human-author/answers-12-15-26.txt:21-26`

---

## Claim 4: "2026-11-07 (Q-255; output in docs/human-author/answers-11-7-26.txt): www.google.com, www.python.org, www.cloudflare.com and github.com each got 403 through it, with no direct comparison."

**Location:** `devcontainer-config/init-firewall.sh:1257-1259`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the named file holds the raw output under `Q-255:` with these four Hosts, each 403, and that the command prints no `direct=` column; does not establish that the archive's Q-255 entry lists the Hosts (it only summarizes and over-claims, which the research doc routes to the cycle).
**Legibility-target:** for-orchestrator-synthesis

`answers-11-7-26.txt:7` reads `Q-255:`, followed by the command and `www.google.com   fronted=[403 <title>403 Forbidden]`, `www.python.org   fronted=[403 ...]`, `www.cloudflare.com fronted=[403 ...]`, `github.com       fronted=[403 ...]` (lines 11-14). The printf format is `'%-16s fronted=[%s]\n'` (line 10), so there is no direct comparison.

**Evidence:** `docs/human-author/answers-11-7-26.txt:7-15`, `docs/working/history-terminal-entries-2026-11-18.md:7,14-15`

---

## Claim 5: "2026-12-15 (watching.md, Q-393): registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each got 403 through it against 200 direct, while plugins.gradle.org, Gradle's own and itself on the profile, was served through it."

**Location:** `devcontainer-config/init-firewall.sh:1259-1262`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four recorded lines in both the watch and the raw answers file and that `plugins.gradle.org` is on the android profile; does not establish that watching.md's Q-393 closure line agrees (it says "The name does not front" and omits the `plugins.gradle.org` line; research doc item 1 routes that).
**Legibility-target:** for-orchestrator-synthesis

Raw (`343660d0:docs/human-author/answers-12-15-26.txt:23-26`): `plugins.gradle.org fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]`, `registry.npmjs.org fronted=[403 <title>403 Forbidden] direct=[200 ]`, `repo.maven.apache.org fronted=[403 <title>403 Forbidden] direct=[200 <title>Index of /]`, `www.cloudflare.com fronted=[403 <title>403 Forbidden] direct=[200 <title>Cloudflare: Build for the agent era]`. The control line `plugins-artifacts.gradle.org fronted=[200 ] direct=[200 ]` (line 22) has no title, so the titled 200 for `plugins.gradle.org` shows routing by Host. watching.md's Q-393 repeats the five lines (`docs/working/watching.md:308`). The profile lists `plugins.gradle.org` (`android.txt:87`).

**Evidence:** `343660d0:docs/human-author/answers-12-15-26.txt:21-26`, `docs/working/watching.md:301-312`, `devcontainer-config/egress/android.txt:87`

---

## Claim 6: "So it is refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out."

**Location:** `devcontainer-config/init-firewall.sh:1262-1264`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both halves against the records: all seven distinct outside Hosts (google, python, cloudflare, github; npmjs, maven, cloudflare again) got 403, and no record rules out a Host not tried; the path limit (root only) is carried by "GET / only" two sentences earlier, not by this sentence, and the sentence neither asserts nor depends on the unverified belief that the refused Hosts share the name's edge.
**Legibility-target:** for-orchestrator-synthesis

Neither overstated nor understated. "Refused" is the observation in Claims 4 and 5, and "outside" excludes `plugins.gradle.org`, which was served. Pass 2 raised two problems with the earlier wording: it named only Gradle names as the open set, and "refused for the Hosts tried" could be read to cover `plugins.gradle.org`. This wording fixes both (rubric A6, `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md:26`). Q-393 records the shared edge only as belief: "That the last three share a provider's edge with the name is the loop's belief, unverified in the sandbox" (`watching.md:309`). If the refused Hosts are not served by that edge, a 403 for them says nothing about routing among its own tenants. "Hosts not tried … is not ruled out" already leaves that open, so the sentence still holds. The one gap is that the sentence does not repeat the root-path limit for the Hosts that were tried. It is stated at `:1256` ("GET / only") in the same paragraph, so a reader of the paragraph has it (paraphrased — no quote available because this is a reading of how two sentences of the same comment combine).

**Evidence:** `devcontainer-config/init-firewall.sh:1255-1265`, `docs/human-author/answers-11-7-26.txt:11-14`, `343660d0:docs/human-author/answers-12-15-26.txt:22-26`, `docs/working/watching.md:309`

---

## Claim 7: "Failure-pattern grep: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md` returned no lines"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep as written against `docs/failure-patterns.md` at 0fc972f7 and at f2e7a622 (both zero lines); does not establish that no failure pattern under other words applies.
**Legibility-target:** for-orchestrator-synthesis

Ran the exact command. It printed nothing and exited 1 (grep's no-match code). It also matched 0 lines against `git show f2e7a622:docs/failure-patterns.md`. Command run in `/workspace/.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end` at 2026-12-15T16:05:04-08:00, exit 1.

**Evidence:** `docs/failure-patterns.md`; `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/p3-r2/failure-grep.txt`

---

## Claim 8: AC1 sources: "Watch Q-393 (`docs/working/watching.md`, under `## Closed` in effect, Status ANSWERED) ... (answers file ... under Q-458, commit 343660d0)"; "the comment on main ... lines 1241-1253"; Q-045's SNI list; Q-255's "command and the one-line result are in `docs/working/history-terminal-entries-2026-11-18.md` lines 7 and 15, the raw output in `docs/human-author/answers-11-7-26.txt` lines 11-14"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:9-13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each named location and line number; does not establish that "in effect" is needed: Q-393 is literally under `## Closed` (heading at `watching.md:299`, entry at `:301`), so the hedge is harmless.
**Legibility-target:** for-orchestrator-synthesis

`watching.md:302`: "**Needs:** deferred · **Opened:** 2026-12-01 · **Status:** ANSWERED". The raw file has `Q-458:` followed by the five lines (`343660d0:...answers-12-15-26.txt:19-26`). At f2e7a622 the RESIDUAL paragraph runs from `1241: # RESIDUAL. Same shape as the resolver's...` to line 1253, ending "...which this design rules out." (`git show f2e7a622:devcontainer-config/init-firewall.sh`). History file line 7 is the one-line result ("all four fronted probes through plugins-artifacts.gradle.org returned 403 Forbidden"). Line 15 is the `for tgt in ...` command line (line 14 holds the `probe()` definition). `answers-11-7-26.txt:11-14` are the four output lines.

**Evidence:** `docs/working/watching.md:299-312`, `f2e7a622:devcontainer-config/init-firewall.sh:1241-1253`, `docs/working/history-terminal-entries-2026-11-18.md:7,14-15`, `docs/human-author/answers-11-7-26.txt:11-14`

---

## Claim 9: "Old (main, lines 1251-1253)" and the quoted old text; the quoted new text

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:17-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old block against f2e7a622 and the new block against `init-firewall.sh:1251-1265` at 0fc972f7; does not cover other lines.
**Legibility-target:** for-orchestrator-synthesis

The old three lines match `git diff f2e7a622...0fc972f7`'s `-` lines exactly. The new block matches the `+` lines and the file at `:1251-1265` (`# third-party site. The Maven Central, Gradle (services.gradle.org and` … `# Closing it needs TLS interception, which this design rules out.`).

**Evidence:** `devcontainer-config/init-firewall.sh:1251-1265`, `f2e7a622:devcontainer-config/init-firewall.sh:1251-1253`

---

## Claim 10: Evidence table rows (Gradle names; "listed 2026-10-20"; "twice with output on record"/"GET / only"; 2026-11-07; 2026-12-15; "itself on the profile")

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:49-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's quoted source text and line pointer; "The Q-214 release block of 2026-10-28" is read as the block run and answered 2026-10-28 (opened 2026-10-20); it does not establish the shared-edge belief (the table does not assert it).
**Legibility-target:** for-orchestrator-synthesis

Row 49: `android.txt:31` "the two Gradle names then listed (services. and plugins.gradle.org)". Row 50: `android.txt:66` "added on 2026-10-20 (decision log #76)". Row 51: Q-214 "No output was pasted" (`questions-archive.md:4665`); the same command `... https://plugins-artifacts.gradle.org/)"` is in Q-214 (`questions-archive.md:4674`) and at history line 15. Row 52: history line 7 contains "all four fronted probes through plugins-artifacts.gradle.org returned 403 Forbidden"; the archive's Q-255 entry says "can't be used to reach other sites (all four probes returned 403). Full record: `docs/working/history-terminal-entries-2026-11-18.md`" (`questions-archive.md:8853`). Row 53's four quoted lines match `watching.md:308` (the watch's condensed form). Row 54: `android.txt:87` lists `plugins.gradle.org`.

**Evidence:** `devcontainer-config/egress/android.txt:31,66,87`, `docs/working/questions-archive.md:4665,4674,8853`, `docs/working/history-terminal-entries-2026-11-18.md:7,15`, `docs/working/watching.md:308`

---

## Claim 11: Limit-clause row: "no record rules out any Host not tried, or any path but `/`. Wording history: pass 1's security finding 1 said 'the front end's own tenants' could be read to include the refused outside Hosts (which Q-393 believes, unverified, share a provider's edge); the pass-2 fact-check (r3) found the Gradle-only rewording too narrow."

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attribution of both review findings and the belief marking against the review files and watching.md; does not re-verdict whether the pass-1 finding was right.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33`: "#### 1. \"the front end's own tenants\" is ambiguous about which tenants are refused", and `:44` "Cloudflare's \"own tenants\" include `registry.npmjs.org` and `www.cloudflare.com`, which the 2026-12-15 probe shows refused". The r3 report (header `Commit: 1c21e14c`, so pass 2), at `:153`: "The clause names only Gradle names as the open set, so a reader can take the residual as narrower than the records show." `watching.md:309`: "the loop's belief, unverified in the sandbox". The root-path limit is Claim 3.

**Evidence:** `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33,44`, `docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end-r3.md:1,153,163`, `docs/working/watching.md:309`

---

## Claim 12: "The Maven Central, Google, lean and lakecache statements are kept word for word; the only edit inside the existing sentence is naming the two Gradle hosts, plus re-wrapping (the old last line was 139 characters)."

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old line's length, word-for-word preservation of the other statements, and that the branch changes no non-comment line; does not cover the new lines appended after "(Q-051).", which are new text, not edits.
**Legibility-target:** for-orchestrator-synthesis

At f2e7a622, `awk` reports line 1253 has length 139. `git diff f2e7a622 0fc972f7 -- devcontainer-config/init-firewall.sh` has 0 changed lines that do not start with `#`. Lines 1248-1250 are unchanged context. After removing the inserted "(services.gradle.org and plugins.gradle.org)" and unwrapping, the old sentence reads the same in the new text through "...removed (Q-051)." and "Closing it needs TLS interception, which this design rules out." (`init-firewall.sh:1251-1254,1265`). Command run in the worktree at 2026-12-15T16:05:04-08:00, exit 0.

**Evidence:** `devcontainer-config/init-firewall.sh:1248-1265`; `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/p3-r2/len-bashn-commentonly.txt`

---

## Claim 13: android.txt (AC3): "Left unchanged: it agrees with the probe ... states the 2026-11-07 result as 'a refusal for those Hosts, not for every tenant of the name's front end' and that routing among the front end's own tenants is not ruled out ... It does not cite the 2026-12-15 probe"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted text and the absence of a 2026-12-15 citation; does not establish whether Q-393's "the profile and guide must say so" rule requires android.txt to change (item 2 routes that).
**Legibility-target:** for-orchestrator-synthesis

`android.txt:77-81`: "That is a refusal for those Hosts, not for every tenant of the name's front end ... a front end that routes by Host among its own tenants would also have refused all four; the test does not rule that out." Lines 14-90 contain no "2026-12-15" or "Q-393" (paraphrased — no quote available because this is an absence across the read range). Brief AC3: "if it already agrees, leave it and say so in the research doc" (`f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:18`).

**Evidence:** `devcontainer-config/egress/android.txt:73-88`, `f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:18`

---

## Claim 14: Pre-mortem items 1-3: `comment_only_diff` passes it; item 2 quotes the limit clause; "`cc-isolated.sh` hashes `init-firewall.sh`"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79-81`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the function exists and gates the trailer, that item 2 quotes the current clause exactly, and that `init-firewall.sh` is in the hashed set; does not trace the launch-time re-bless prompt end to end.
**Legibility-target:** for-orchestrator-synthesis

`hooks/live-verify-gate.sh:137` `comment_only_diff() {`; `:195` `if [ -n "$boundary_touched" ] && ! comment_only_diff "$boundary_touched"; then need+=("Live-verified"); fi`. The item 2 quote "refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out" matches `init-firewall.sh:1262-1264` once the comment's line breaks are removed. `cc-isolated.sh:146-150` `enforcement_files() { ... echo "init-firewall.sh"` (excerpt ends :150; enclosing `enforcement_files()` continues past :160 — the cited lines are the fixed list; rest is the profile walk, read to :160). The bats `init-firewall-rules.bats` run is Claim 18.

**Evidence:** `hooks/live-verify-gate.sh:137,195`, `devcontainer-config/cc-isolated.sh:135-160`, `devcontainer-config/init-firewall.sh:1262-1264`

---

## Claim 15: For the dev cycle, item 1: watching.md Q-393's closure line "(and ... the archive's Q-255 entry, 'can't be used to reach other sites'), says 'The name does not front', broader than its own recorded lines ... (review pass 1, security finding 2) ... (this loop may not edit watching.md)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two quoted over-claims, their contrast with the recorded lines, the attributions, and the brief's no-edit rule; does not decide the correction.
**Legibility-target:** for-orchestrator-synthesis

`watching.md:303`: "The name does not front: registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each read fronted=[403 Forbidden] against a direct=[200]; the control plugins-artifacts.gradle.org read 200 both ways." The `plugins.gradle.org` line is omitted, yet it is at `:308`. Archive `:8853`: "can't be used to reach other sites". The pass-2 r1 report (header `Commit: 1c21e14c`) flagged it at `:133`. Security pass 1 finding 2 is the closure line (`security-review-2026-12-15-firewall-residual-gradle.md:48`, per the r1 report's citation at `:439`). Brief: "Editing ... `docs/working/watching.md` ...: the dev cycle owns those" (`brief:35`).

**Evidence:** `docs/working/watching.md:303,308`, `docs/working/questions-archive.md:8853`, `docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end-r1.md:1,133`, `f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:35`

---

## Claim 16: For the dev cycle, item 2: Q-393's reading rule quote; "`guides/cc-isolated-usage.md` (lines 1128-1135) still lists `plugins-artifacts.gradle.org` under 'Refuses (403) or ignores Host'"; "the brief puts the guide out of scope, and AC3 asks for an `android.txt` correction only on disagreement"; "(final-pass security F1)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:89`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, the guide's line range and placement, the brief's scope lines and the F1 attribution; does not decide whether the rule applies to a Gradle name (left to the cycle, as the item says).
**Legibility-target:** for-orchestrator-synthesis

`watching.md:309`: "On the other four, a `fronted=` that matches that line's `direct=` means the name fronts, and the profile and guide must say so". The quote matches. `guides/cc-isolated-usage.md:1128-1135`: "**Refuses (403) or ignores Host:** `repo.maven.apache.org`, ... `plugins-artifacts.gradle.org` (added to `android` on 2026-10-20 ...) got 403 for each of four foreign Hosts ... on 2026-11-07". Brief `:33`: "`guides/cc-isolated-usage.md`: the watch found the name does not front, so no guide change is due." Brief `:18` is AC3. `security-review-2026-12-15-firewall-residual-gradle-final.md:27`: "#### F1. Records still classify plugins-artifacts.gradle.org as refusing Host routing, though Q-393's own reading rule says it fronts".

**Evidence:** `docs/working/watching.md:309`, `guides/cc-isolated-usage.md:1128-1135`, `f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:18,33`, `docs/reviews/security-review-2026-12-15-firewall-residual-gradle-final.md:27`

---

## Claim 17: Commits fca40d32, 3921af95, 1c21e14c, their message claims

**Location:** commit messages `fca40d32`, `3921af95`, `1c21e14c`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each message's description of its own diff (fca40d32: names the hosts, adds both probes and the then-current limit, comment only, android.txt agrees; 3921af95: Q-255 record location and 139; 1c21e14c: security F1 rewording, the pass-1 artifacts, and routing the closure line). Does not cover a recorded suite run at fca40d32 itself. Its "the firewall suites pass" rests on the 1c21e14c record and on this pass's HEAD run of `init-firewall-rules.bats`, and the init-firewall.sh diffs between those commits are comment-only.
**Legibility-target:** for-orchestrator-synthesis

fca40d32 says "Comment only; no rule or profile change. android.txt agrees already". The branch diff changes no non-comment line of `init-firewall.sh` (Claim 12) and does not touch android.txt (`git diff --stat` lists no `egress/` file); android.txt agreement is Claim 13. 3921af95: archive Q-255 holds no command (Claim 10). The history and answers files do (Claim 8). 139 is Claim 12. 1c21e14c: the security F1 text is Claim 11. `git show --stat 1c21e14c` lists `init-firewall.sh` (3 +-), the research doc (9 +-) and three new review files (376, 60, 116 lines) (paraphrased — no quote available because this is git stat output with truncated paths). Its rewording ("other names that front end serves for Gradle") was later found too narrow. The message describes that commit accurately and is superseded by 0fc972f7.

**Evidence:** `devcontainer-config/init-firewall.sh:1251-1265`, `docs/working/questions-archive.md:8846-8856`, `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33`

---

## Claim 18: Commit 0fc972f7: "Review pass 2 (confirming, k=3 fact-check + security) ... Adds the pass-2 reports and rubric ... guide and watching.md left to the cycle. Live-verified: no — comment-only change, no behaviour changes; bash -n passes and the six firewall-related suites pass (539 ok at 1c21e14c)"

**Location:** commit message `0fc972f7`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pass-2 panel, the added files, comment-only status, `bash -n` at HEAD, the six-suite set, the recorded 539/0 result with rc 0 labelled 1c21e14c, and this pass's HEAD re-run of `init-firewall-rules.bats` (102 ok, 0 not ok). Does not establish that the 539-test run ran with a clean tree at exactly 1c21e14c: the record has only `final-head.txt` = `1c21e14c`, written before the run. The other five suites were not re-run at 0fc972f7 (its diff is comment-only).
**Legibility-target:** for-orchestrator-synthesis

The rubric's line 7 reads "Pass 2 panel (1c21e14c): code-fact-check k=3 (opus), security-reviewer (opus)". `git show --stat 0fc972f7` lists the r1/r2/r3 reports, the final security review, the merged report and the rubric. `rg -l init-firewall test/` returns exactly six `.bats` files (cc-isolated-functions, hooks/live-verify-gate, init-firewall-rules, install-host, questions-doc, scripts/dev-cycle-runtime-log). The record's `bats-final.txt` starts `1..539` and has 539 `ok` and 0 `not ok`. `bats-final.rc` holds `rc=0`, and `final-head.txt` holds `1c21e14c`. This pass ran `timeout 300 bats test/init-firewall-rules.bats` in the worktree from 2026-12-15T16:03:05-08:00 to 16:03:44, exit 0, `1..102`, 102 ok, 0 not ok. `bash -n devcontainer-config/init-firewall.sh` exited 0. No bats process remained afterwards.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md:7`; `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/bats-final.txt`, `.../bats-final.rc`, `.../final-head.txt`; `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/p3-r2/bats-init-firewall-rules.txt`, `.../p3-r2/bats-init-firewall-rules.rc`, `.../p3-r2/len-bashn-commentonly.txt`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- None.

### Unverifiable
- None.

Notes outside the verdicts (not defects in this diff):
- Records outside the branch still over-claim: watching.md Q-393's closure line and archive Q-255. The guide also still files the name under "Refuses". All three are routed in the research doc's "For the dev cycle" items 1 and 2.
- The limit sentence (Claim 6) relies on the root-path qualifier stated at `init-firewall.sh:1256`. It reads correctly as part of the paragraph.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to the path named at the end of this prompt, structured per the code-fact-check skill.
- Answered: all 8 claim groups the brief named, as 18 claims. All are Verified against the recorded output: the probe answers files, the archive, watching.md, android.txt, the guide, the brief and the review artifacts. Two checks were executed: `init-firewall-rules.bats` and `bash -n` at HEAD, and the failure-pattern grep and line-length check.
- Out of scope: re-running host probes (no egress); whether Q-393's "must say so" rule obliges guide/profile edits (routed to the cycle); the other five suites at 0fc972f7.
- Escalate: none.
