Commit: 1c21e14c

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-15-firewall-residual-gradle-front-end`)
**Scope:** `git diff f2e7a622...1c21e14c` (branch `docs/firewall-residual-gradle-front-end`): `devcontainer-config/init-firewall.sh` RESIDUAL comment (lines 1241-1264), `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`, and the three branch commit messages. Pass-1 review artifacts under `docs/reviews/` are checked only where the research doc or a commit relies on them. Replicate r3 of the final confirming pass.
**Checked:** 2026-12-15
**Total claims checked:** 22
**Summary:** 17 verified, 4 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The nearest logged family is "count misstated in a commit/doc" (test tallies, corpus sizes). Claim 15 (139 characters) and Claim 3 ("twice") are counts; 139 is now correct, and "twice" is an undercount risk, not a fabrication. Nothing here is logged.

Legibility-target tags: `owner` = text the owner reads to decide or act (the firewall comment, which the owner meets as the boundary's record); `agent` = text a later agent reads to act (research doc, commit bodies).

No network egress was used. Every host-behaviour claim is checked against recorded output, never re-probed. Execution logs are in the scratch dir `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3c/` because this pass may write only this report. Their key lines are quoted inline.

---

## Claim 1: "The Maven Central, Gradle (services.gradle.org and plugins.gradle.org) and release.lean-lang.org front ends refused (403)"

**Location:** `devcontainer-config/init-firewall.sh:1251-1253`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the 2026-09-23 test's SNI list held exactly these two Gradle names and that all ten Gradle rows were fronted=403. It does not establish refusal for any Host beyond the five tried, which the archive itself says.
**Legibility-target:** owner

The probe loop's SNI list:

```
# docs/human-author/answers-9-23-26.txt:198
for sni in dl.google.com maven.google.com repo.maven.apache.org repo1.maven.org services.gradle.org plugins.gradle.org elan.lean-lang.org release.lean-lang.org releases.lean-lang.org reservoir.lean-lang.org lakecache.blob.core.windows.net; do
```

No other `*.gradle.org` name is in it. Every Gradle row reads `fronted=[403 %header{server} <title>403 Forbidden]`, for example `services.gradle.org  Host:www.google.com  fronted=[403 ... <title>403 Forbidden] direct=[200 ... <title>Google]` (`answers-9-23-26.txt:223`) and `plugins.gradle.org  Host:azureopendatastorage...  fronted=[403 ...]` (`:232`). The excerpt is one line of ten: lines 223-232 hold all ten Gradle rows, each 403, and all were read. The archive's Q-045 table agrees: "`repo.maven.apache.org`, `repo1.maven.org`, `services.gradle.org`, `plugins.gradle.org`, `release.lean-lang.org` | refuses | 403 for every target", and it adds "'Refuses' means the front end rejected a mismatched SNI/Host for all five, not that it would for every tenant."

**Evidence:** `docs/human-author/answers-9-23-26.txt:198,223-232`, `docs/working/questions-archive.md:1328-1390` (`### Q-045`)

---

## Claim 2: "plugins-artifacts.gradle.org (android profile, listed 2026-10-20, after that test)"

**Location:** `devcontainer-config/init-firewall.sh:1255-1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the date the name was added to `android.txt` and that the date is after 2026-09-23. It does not establish when the name first reached a running container, which was the release on 2026-10-28 (Q-214).
**Legibility-target:** owner

`android.txt` says "plugins-artifacts.gradle.org was added on 2026-10-20 (decision log #76)". `docs/decisions/log.md:99` is row `| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org`...`. The pickaxe on `android.txt` dates the adding commit as `9ad2de46 2026-10-20 fix(egress): pin the resolver to phase A's answers; android lists plugins-artifacts`.

**Evidence:** `devcontainer-config/egress/android.txt:59-60`, `docs/decisions/log.md:99`, `git log -S'plugins-artifacts.gradle.org' -- devcontainer-config/egress/android.txt`

---

## Claim 3: "was probed twice on the host, GET / only"

**Location:** `devcontainer-config/init-firewall.sh:1256-1257`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the two host fronting probes whose output is on record (2026-11-07, 2026-12-15) and that both request the root path with curl's default method, GET. It does not establish that no third host run happened: the 2026-10-28 Q-214 release block included the same probe, was answered "done", and kept no output.
**Legibility-target:** owner

"GET / only" holds. Both commands fetch the root with no `-I` or `-X` flag: `probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/`, inside `curl -sS -m 10 -o "$b" -w '%{http_code}' "$@"` (`docs/human-author/answers-11-7-26.txt:9-10`; `git show 343660d0:docs/human-author/answers-12-15-26.txt` line 21).

"Twice" counts only the recorded runs. Step 1 of the Q-214 block was this same probe: `# 1. Fronting probe for the new android name (the Q-045 probe).`, followed by the identical `for tgt in www.google.com ...` loop (`docs/working/questions-archive.md:4672-4674`). Its answer reads: "**Answered (docs/human-author/answers-10-28-26.txt): done.** No output was pasted, so the fronting probe's four lines and the herald probe result are not on record" (`questions-archive.md:4665`). So a 2026-10-28 run is possible but not recorded. A more precise wording would be "was probed twice on the host with output kept" (or "on record"). This does not change the conclusion, since an unrecorded run adds no evidence either way.

**Evidence:** `docs/human-author/answers-11-7-26.txt:9-14`, `343660d0:docs/human-author/answers-12-15-26.txt:21-26`, `docs/working/questions-archive.md:4662-4674`

---

## Claim 4: "2026-11-07 (questions-archive Q-255): www.google.com, www.python.org, www.cloudflare.com and github.com each got 403 through it, with no direct comparison."

**Location:** `devcontainer-config/init-firewall.sh:1256-1258`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four Hosts, the four 403s and the missing direct column. It does not establish that the cited archive entry itself names the four Hosts: archive Q-255 says only "all four probes returned 403" and points to the history file, which does name them.
**Legibility-target:** owner

Raw output:

```
# docs/human-author/answers-11-7-26.txt:10-14
for tgt in www.google.com www.python.org www.cloudflare.com github.com; do printf '%-16s fronted=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"; done; rm -f "$b"
www.google.com   fronted=[403 <title>403 Forbidden]
www.python.org   fronted=[403 <title>403 Forbidden]
www.cloudflare.com fronted=[403 <title>403 Forbidden]
github.com       fronted=[403 <title>403 Forbidden]
```

The `printf` prints only `fronted=`, so there is no direct comparison. `docs/working/history-terminal-entries-2026-11-18.md:7` reads "all four fronted probes through plugins-artifacts.gradle.org returned 403 Forbidden (www.google.com, www.python.org, www.cloudflare.com, github.com)". Archive Q-255 (`questions-archive.md:8854`) reads "(all four probes returned 403). Full record: `docs/working/history-terminal-entries-2026-11-18.md`".

**Evidence:** `docs/human-author/answers-11-7-26.txt:7-14`, `docs/working/history-terminal-entries-2026-11-18.md:7,15`, `docs/working/questions-archive.md:8846-8854`

---

## Claim 5: "2026-12-15 (watching.md, Q-393): registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each got 403 through it against 200 direct, while plugins.gradle.org ... was served through it."

**Location:** `devcontainer-config/init-firewall.sh:1258-1261`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three refusals with 200 direct, the served `plugins.gradle.org`, and that watching.md Q-393 holds those lines. It does not establish that the response served for `plugins.gradle.org` came from the same backend as a direct request; it shows only the same status and title.
**Legibility-target:** owner

From the commit the brief names, not the working tree:

```
# git show 343660d0:docs/human-author/answers-12-15-26.txt, lines 22-26 (under "Q-458:" at line 19)
plugins-artifacts.gradle.org   fronted=[200 ] direct=[200 ]
plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]
registry.npmjs.org             fronted=[403 <title>403 Forbidden] direct=[200 ]
repo.maven.apache.org          fronted=[403 <title>403 Forbidden] direct=[200 <title>Index of /]
www.cloudflare.com             fronted=[403 <title>403 Forbidden] direct=[200 <title>Cloudflare: Build for the agent era]
```

`docs/working/watching.md` (Q-393, at line 301, under `## Closed` at line 299) carries the same five lines in its "2026-12-15, sent back before the release" bullet. The `plugins.gradle.org` fronted title differs from the control's empty title, so the front end routed by Host to it rather than serving the name's own root.

**Evidence:** `343660d0:docs/human-author/answers-12-15-26.txt:19-27`, `docs/working/watching.md:299-310`

---

## Claim 6: "plugins.gradle.org, Gradle's own and itself on the profile"

**Location:** `devcontainer-config/init-firewall.sh:1260-1261`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `plugins.gradle.org` is an `android.txt` entry and that it is a gradle.org name. It does not establish that reaching it through the name adds no request capability beyond reaching it directly, though that follows from its being listed.
**Legibility-target:** owner

`devcontainer-config/egress/android.txt:89-90` lists both `plugins.gradle.org` and `plugins-artifacts.gradle.org`, under the comment "The plugin portal (gradlePluginPortal())" (`:55`).

**Evidence:** `devcontainer-config/egress/android.txt:55,89-90`

---

## Claim 7: "So it is refused for the Hosts tried; routing to other names that front end serves for Gradle, as it did for plugins.gradle.org, is not ruled out."

**Location:** `devcontainer-config/init-firewall.sh:1261-1263`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that both halves are supported: refused for exactly the seven distinct Hosts tried, and served for one Gradle Host, so other Gradle names are not ruled out. It does not establish, and no record establishes, that the front end refuses non-Gradle Hosts other than those seven, or any path other than `/`. The clause names only Gradle names as the open set, so a reader can take the residual as narrower than the records show.
**Legibility-target:** owner

Both halves are supported. "Refused for the Hosts tried": Claims 4 and 5. "As it did for plugins.gradle.org": `plugins.gradle.org fronted=[200 <title>Gradle - Plugins]` (`343660d0:docs/human-author/answers-12-15-26.txt:23`).

On the brief's questions:

- **Do the refused outside Hosts share the edge?** No record establishes this. Q-393's own reading says: "That the last three share a provider's edge with the name is the loop's belief, unverified in the sandbox" (`docs/working/watching.md`, Q-393 "Reading it"). The only address record ties the name to Gradle's other names, not to npm, Maven or Cloudflare: "the proxy reached the name at the two addresses it also used for plugins.gradle.org and services.gradle.org (104.16.72.101, 104.16.73.101 ...) ... a shared address does not show a shared Host policy" (`devcontainer-config/egress/android.txt:84-88`).
- **Does any record rule routing in or out?** The 2026-12-15 record rules routing in for one Gradle Host (above). No record rules it out for any Host except the seven tried, all with GET /.

The text this change leaves in `android.txt` keeps the broader limit: "a refusal for those Hosts, not for every tenant of the name's front end" (`android.txt:78-79`). Q-045 says the same of its own 403s: "not that it would for every tenant" (`questions-archive.md`, `### Q-045`). Narrowing the open set to "names that front end serves for Gradle" is an inference from three refused outside Hosts, plus four refused without a direct check (security pass 1, finding 1: "the unruled-out set is other `gradle.org` names on the same account"). The records do not establish it. The comment does not overstate safety outright, because "refused for the Hosts tried" is stated first, but the open set it names is narrower than the evidence supports. A precise version: "So it is refused for the Hosts tried; routing to other Hosts that front end serves, such as Gradle's own (as it did for plugins.gradle.org), is not ruled out."

**Evidence:** `devcontainer-config/init-firewall.sh:1261-1263`, `343660d0:docs/human-author/answers-12-15-26.txt:22-26`, `docs/working/watching.md:301-310`, `devcontainer-config/egress/android.txt:72-88`, `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33-46`

---

## Claim 8: The change is comment-only: no rule, heredoc or executable line changed, and `bash -n` passes (fca40d32 and 1c21e14c bodies; research doc pre-mortem item 1)

**Location:** `devcontainer-config/init-firewall.sh:1241-1264`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every added and removed line of `init-firewall.sh` in `f2e7a622...1c21e14c`, plus shell syntax. It does not establish runtime behaviour in a live container, which no one ran (`Live-verified: no`).
**Legibility-target:** agent

Command (cwd `/workspace/.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end`, 2026-12-15T23:51Z): `git diff f2e7a622...1c21e14c -- devcontainer-config/init-firewall.sh | grep '^[+-]' | grep -v '^[+-][+-]' | grep -v '^[+-]#'` printed nothing. `bash -n devcontainer-config/init-firewall.sh` exited 0. The scoped `comment_only_diff` run in Claim 18 returned 0 on the same diff.

**Evidence:** `devcontainer-config/init-firewall.sh:1241-1264`; console output of this run (empty grep, `bashn=0`); `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3c/exec.log`

---

## Claim 9: "Failure-pattern grep: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md` returned no lines"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted grep at 1c21e14c and at f2e7a622. It does not establish that no failure pattern with other wording applies.
**Legibility-target:** agent

Run in the worktree at 2026-12-15T23:52Z, the grep exited 1 with no output. The same grep over `git show f2e7a622:docs/failure-patterns.md` also exited 1.

**Evidence:** `docs/failure-patterns.md` (claim covers absence of matching lines; console `rc=1` twice)

---

## Claim 10: "Watch Q-393 (`docs/working/watching.md`, under `## Closed` in effect, Status ANSWERED): the five lines sent back 2026-12-15 (answers file ..., under Q-458, commit 343660d0)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section, the status, the answers file and commit, and the Q-458 heading. It does not cover the "Reading it" text beyond what Claim 7 uses.
**Legibility-target:** agent

`watching.md:299` is `## Closed`. `:301-302` read `### Q-393 · gradle-fronting-host-probe` / `**Needs:** deferred · ... **Status:** ANSWERED`. `git show 343660d0 --stat` lists only `docs/human-author/answers-12-15-26.txt | 36 +++`, and line 19 of that file is `Q-458:`.

**Evidence:** `docs/working/watching.md:299-302`, `343660d0:docs/human-author/answers-12-15-26.txt:19`

---

## Claim 11: "The comment on main, ... lines 1241-1253" / "Old (main, lines 1251-1253)" and the quoted old text

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:11,17-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers line numbers and text at f2e7a622, the branch base. It does not track main after f2e7a622 (main's tip 03d040f0 is a later dev-cycle merge).
**Legibility-target:** agent

At f2e7a622, line 1241 is `# RESIDUAL. Same shape as the resolver's: ...`, and lines 1251-1253 are, character for character, the three quoted lines, ending `# refused another account (Q-053). The two lean names were removed (Q-051). Closing it needs TLS interception, which this design rules out.`. Line 1254 starts the zone paragraph (`# Base's one zone, ...`).

**Evidence:** `f2e7a622:devcontainer-config/init-firewall.sh:1241-1254`

---

## Claim 12: "Q-045 ... (`services.gradle.org` and `plugins.gradle.org` were the Gradle names, `plugins-artifacts.gradle.org` was not yet listed) and Q-255 (... the command and the one-line result are in `history-terminal-entries-2026-11-18.md` lines 7 and 15, the raw output in `answers-11-7-26.txt` lines 11-14)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited line number. It does not cover what the archive Q-255 entry itself holds; Claim 14 covers that.
**Legibility-target:** agent

The one-line result is at `history-terminal-entries-2026-11-18.md:7` (quoted in Claim 4). The command is at `:15`: `for tgt in www.google.com www.python.org www.cloudflare.com github.com; do printf '%-16s fronted=[%s]\n' ...`. The raw lines are at `answers-11-7-26.txt:11-14` (quoted in Claim 4). The Q-045 SNI list is in Claim 1.

**Evidence:** `docs/working/history-terminal-entries-2026-11-18.md:7,15`, `docs/human-author/answers-11-7-26.txt:11-14`, `docs/human-author/answers-9-23-26.txt:198`

---

## Claim 13: Evidence-table rows for "Gradle (...)", "listed 2026-10-20", "GET / only" ("the Q-255 command in ... line 15, also under Q-214 in the archive"), and the 2026-11-07 and 2026-12-15 rows

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:48-53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's cited source and quoted text. It does not re-verify the 2026-12-15 lines in their raw `<title>` form: row 52 quotes watching.md's form ("403 Forbidden", "200 Index of /"), which matches watching.md.
**Legibility-target:** agent

- `android.txt:72-73` reads "the two Gradle names then listed (services. and plugins.gradle.org)" (row 48).
- `android.txt:59-60` reads "added on 2026-10-20 (decision log #76)" (row 49).
- `questions-archive.md:4674`, under `### Q-214`, holds the identical `for tgt ... https://plugins-artifacts.gradle.org/)` loop (row 50).
- `questions-archive.md:8854` holds "Full record: `docs/working/history-terminal-entries-2026-11-18.md`" (row 51, "summarizes it and points there").
- Row 52's four quoted lines match the `watching.md` Q-393 bullet.

**Evidence:** `devcontainer-config/egress/android.txt:59-60,72-73`, `docs/working/questions-archive.md:4674,8854`, `docs/working/watching.md:306`

---

## Claim 14: "Limit clause | ... Worded after review pass 1 (security finding 1): 'the front end's own tenants' could be read to include the refused outside Hosts, which share a provider's edge."

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:54`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the rewording followed security finding 1 and that finding's content. It does not establish the shared provider edge, which the row states as fact and Q-393 records as unverified.
**Legibility-target:** agent

Security finding 1: "#### 1. 'the front end's own tenants' is ambiguous about which tenants are refused ... Read literally, Cloudflare's 'own tenants' include `registry.npmjs.org` and `www.cloudflare.com`" (`docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33,44`). The row's closing relative clause, "which share a provider's edge", states as fact something the cited watch calls "the loop's belief, unverified in the sandbox" (`watching.md`, Q-393 "Reading it"). No record in scope shows the addresses `registry.npmjs.org` or `www.cloudflare.com` resolve to. A precise version: "which may share a provider's edge (unverified; Q-393)".

**Evidence:** `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33-46`, `docs/working/watching.md:308`

---

## Claim 15: "The Maven Central, Google, lean and lakecache statements are kept word for word; the only edit inside the existing sentence is naming the two Gradle hosts, plus re-wrapping (the old last line was 139 characters)."

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:56`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old paragraph (f2e7a622:1241-1253) against the new one (1241-1264), with whitespace normalized, the Gradle parenthetical removed and the inserted block removed. It also covers the old line 1253's length. It does not cover the zone paragraph that follows, which is untouched by the diff.
**Legibility-target:** agent

The command ran in the scratch dir at 2026-12-15T23:51Z. It joined each paragraph with `sed 's/^# //' | tr '\n' ' ' | tr -s ' '`, then ran a Python comparison that strips `' (services.gradle.org and plugins.gradle.org)'` and the span from `plugins-artifacts.gradle.org (android` to `Closing it needs`. It printed `True`. `git show f2e7a622:devcontainer-config/init-firewall.sh | sed -n 1253p | awk '{print length($0)}'` printed `139`. Matches the logged count-misstatement family only in kind: the count is now correct, and 3921af95 fixed the 141.

**Evidence:** `f2e7a622:devcontainer-config/init-firewall.sh:1241-1253`, `devcontainer-config/init-firewall.sh:1241-1264`; scratch `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3c/old.txt`, `.../new.txt`

---

## Claim 16: "android.txt ... Left unchanged: it agrees with the probe. ... It does not cite the 2026-12-15 probe; that is a missing record, not a disagreement, and the brief asks for a correction only on disagreement."

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that android.txt is unchanged on the branch, that it has no 2026-12-15 or Q-393 mention, that its stated limit is consistent with the probe, and what brief AC3 says. It does not establish that android.txt and the new comment state the same open set: android.txt's is broader (Claim 7).
**Legibility-target:** agent

`git show f2e7a622:devcontainer-config/egress/android.txt | diff - devcontainer-config/egress/android.txt` printed nothing. `grep -n '2026-12-15\|Q-393' devcontainer-config/egress/android.txt` exited 1. android.txt's limit: "a front end that routes by Host among its own tenants would also have refused all four; the test does not rule that out" (`android.txt:81-83`). Brief AC3: "If `devcontainer-config/egress/android.txt`'s comment on this name disagrees with the probe, correct it in the same change; if it already agrees, leave it and say so in the research doc."

**Evidence:** `devcontainer-config/egress/android.txt:72-88`, `f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md` (AC3)

---

## Claim 17: Pre-mortem item 1, "`hooks/live-verify-gate.sh`'s comment-only check (`comment_only_diff`) passes it; `bash -n` and `test/init-firewall-rules.bats` pass"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `comment_only_diff` as extracted verbatim from the hook and applied to the branch's `-U0` diff of `init-firewall.sh`, plus `bash -n` and the bats suite at 1c21e14c. It does not run the full hook under a real `git commit` PreToolUse invocation; the staged-index path was stubbed by a `git` function that returns the branch diff.
**Legibility-target:** agent

- **Hook function.** The function was extracted with `sed -n '/^comment_only_diff() {/,/^}/p' hooks/live-verify-gate.sh`, and `git` was overridden to `cat` the output of `git diff -U0 --no-color --no-textconv --no-ext-diff f2e7a622 1c21e14c -- devcontainer-config/init-firewall.sh`, with `commit_all=0`. Cwd was the scratch dir, at 2026-12-15T23:51:40Z, under `timeout 20`, exit 0. Output: `comment_only_diff_rc=0`. The function returns non-zero on any `+`/`-` line whose stripped body is not blank or `#`-led: `return 1   # a real line changed` (`hooks/live-verify-gate.sh:181`). So rc=0 means every changed line is a comment.
- **Bats.** `timeout 300 bats test/init-firewall-rules.bats` ran in the worktree at 2026-12-15T23:52:15Z and exited 0, with 0 `not ok` lines out of 102 (last line `ok 102 the fail-closed trap points at the launcher, never a bare devcontainer up`).

**Evidence:** `hooks/live-verify-gate.sh:137-186`; `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3c/exec.log`, `.../fc3c/bats-init-firewall-rules.log`, `.../fc3c/run.sh`

---

## Claim 18: `Live-verified: no — ...` trailers satisfy the gate (fca40d32, 1c21e14c; brief AC4 "which `hooks/live-verify-gate.sh` accepts")

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:71,89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `has_trailer`'s regex matching the fca40d32 message body. The gate would not even reach that check, since Claim 17's `comment_only_diff` returns 0. It does not cover the message-file discovery path (`-F <file>` parsing).
**Legibility-target:** agent

`hooks/live-verify-gate.sh:208-209`: `has_trailer() {  # $1 = trailer name` / `grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"`. The same run as Claim 17 fed it `git log -1 --format=%B fca40d32` and got `has_trailer_rc=0`. The function is a grep of the message text, so any `Live-verified:` line passes, whatever its value. `cc-isolated.sh`'s `enforcement_files()` echoes `init-firewall.sh` (`devcontainer-config/cc-isolated.sh:150`), so this is an enforcement file, as pre-mortem item 3 says.

**Evidence:** `hooks/live-verify-gate.sh:195,208-213`, `devcontainer-config/cc-isolated.sh:145-150`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3c/exec.log`

---

## Claim 19: Pre-mortem item 2, "Guard: the limit clause says 'refused for the Hosts tried; routing among the front end's own tenants is not ruled out', and the served case (`plugins.gradle.org`) is stated."

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted guard text against the comment at 1c21e14c. It does not judge whether the old or the new wording is the better guard (Claim 7).
**Legibility-target:** agent

1c21e14c replaced that wording. The comment now reads `# tried; routing to other names that front end serves for Gradle, as it did for` / `# plugins.gradle.org, is not ruled out.` (`devcontainer-config/init-firewall.sh:1262-1263`). The research doc updated its "New:" block (`:39-40`) and its evidence row (`:54`) to match, but item 2 still quotes the fca40d32 text, which no longer exists in the file (paraphrased — no quote available because the claim covers absence: `grep -n "own tenants" devcontainer-config/init-firewall.sh` matches nothing in the RESIDUAL paragraph). The fix is to quote the current clause.

**Evidence:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:39-40,54,79`, `devcontainer-config/init-firewall.sh:1261-1263`

---

## Claim 20: "For the dev cycle 1. `docs/working/watching.md`, Q-393's closure line, says 'The name does not front', broader than its own recorded lines, which show `plugins.gradle.org` served through the name ... (this loop may not edit watching.md)."

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:87`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the closure line's text, the recorded line it conflicts with, and the brief's exclusion of watching.md. It does not establish that the dev cycle has picked up the item.
**Legibility-target:** agent

`watching.md:303`: "The name does not front: registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each read fronted=[403 Forbidden] against a direct=[200]; the control plugins-artifacts.gradle.org read 200 both ways." The closure line does not mention `plugins.gradle.org`. The watch's own recorded bullet holds `plugins.gradle.org fronted=[200 Gradle - Plugins] direct=[200 Gradle - Plugins]`. Brief, Out of scope: "Editing `docs/roadmap.md`, the questions files, `docs/working/watching.md` or `docs/working/idea-log.md`: the dev cycle owns those."

**Evidence:** `docs/working/watching.md:303,306`, `f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md` (Out of scope)

---

## Claim 21: Commit fca40d32: "Name the 2026-09-23 Gradle hosts and add the 2026-11-07 (Q-255) and 2026-12-15 (Q-393) host probes ... with the limit: refused for the Hosts tried, own-tenant routing not ruled out. Comment only; no rule or profile change. android.txt agrees already." Trailer: "bash -n ... and the firewall suites pass"

**Location:** `fca40d32` (commit message)
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message as true of fca40d32's own diff, plus `bash -n` and `test/init-firewall-rules.bats` re-run at 1c21e14c. The "own-tenant" limit wording was later superseded by 1c21e14c. The check does not re-run the other suites that mention `init-firewall`.
**Legibility-target:** agent

`git show --stat fca40d32` lists only `devcontainer-config/init-firewall.sh | 16 ++++-` and the research doc. android.txt is untouched (Claim 16), and the init-firewall diff is comment-only (Claim 8). The bats re-run is in Claim 17. The other suites found by `rg -l init-firewall test/` (`live-verify-gate.bats`, `cc-isolated-functions.bats`, `install-host.bats` and others) were not run here (paraphrased — no quote available because the claim covers suites not executed in this pass).

**Evidence:** `git show --stat fca40d32`; `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3c/bats-init-firewall-rules.log`

---

## Claim 22: Commits 3921af95 ("the Q-255 command and result quote are in history-terminal-entries-2026-11-18.md and answers-11-7-26.txt, not the archive entry; the old comment line was 139 characters, not 141") and 1c21e14c ("'the front end's own tenants' could be read to include the refused outside Hosts ... Adds the pass-1 rubric and reports, and routes the watching.md Q-393 closure-line wording to the cycle. ... comment-only ... bash -n passes")

**Location:** `3921af95`, `1c21e14c` (commit messages)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each factual statement against the files and stats. It does not verdict 1c21e14c's narrowed wording as the right fix (Claim 7 does).
**Legibility-target:** agent

- **3921af95.** Archive Q-255 holds neither the command nor the quote. It points to the history file (`questions-archive.md:8854`), and the command and quote are at `history-terminal-entries-2026-11-18.md:7,15` and `answers-11-7-26.txt:10-14`. The count is 139 (Claim 15). `--stat` shows the research doc only, `4 insertions(+), 4 deletions(-)`.
- **1c21e14c.** `--stat` lists `init-firewall.sh | 3 +-`, the pass-1 code-fact-check report, the rubric, the security review and the research doc. The routed item is at the research doc's line 87 (Claim 20). The comment-only claim and `bash -n` are covered by Claim 8.

**Evidence:** `git show --stat 3921af95 1c21e14c`, `docs/working/questions-archive.md:8854`, `docs/working/history-terminal-entries-2026-11-18.md:7,15`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 19** (`docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79`): pre-mortem item 2 still quotes the pre-1c21e14c limit clause ("routing among the front end's own tenants is not ruled out"). Quote the current clause.

### Mostly Accurate
- **Claim 3** (`devcontainer-config/init-firewall.sh:1256-1257`): "probed twice" counts the recorded runs only. Q-214's 2026-10-28 block included the same probe, was answered "done", and kept no output. Say "twice with output on record".
- **Claim 7** (`devcontainer-config/init-firewall.sh:1261-1263`): the limit names only Gradle names as the open set. The records leave every untried Host and path open, as android.txt and Q-045 say, and no record shows the refused Hosts share the edge. Consider "routing to other Hosts that front end serves, such as Gradle's own (as it did for plugins.gradle.org), is not ruled out."
- **Claim 14** (`docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:54`): "which share a provider's edge" is stated as fact, but Q-393 records it as unverified belief.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to the path named at the end of this prompt, structured per the code-fact-check skill.
- Answered: all nine brief claim groups were verdicted against the raw records (answers files, the 343660d0 commit, archive, watching.md, android.txt, log.md, the hook), with three executed checks (comment-only diff via the hook's own function, `bash -n` plus `test/init-firewall-rules.bats`, and the word-for-word and 139-character comparison). The report is saved at `docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end-r3.md`.
- Out of scope: host re-probes (no egress). Whether the front end routes to untried Hosts. Suites other than `init-firewall-rules.bats`. The hallucination-pattern log was not appended (no fabrication found, and this pass may edit only this report).
- Escalate: none blocking. Claim 7 (limit clause narrower than the records) is a wording judgment for the merge reviewer. It reverses the direction of pass-1 security finding 1's suggestion, so it should be weighed against that finding rather than applied mechanically. Claim 19 is a one-line research-doc fix.
