Commit: 1c21e14c

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-15-firewall-residual-gradle-front-end`, branch `docs/firewall-residual-gradle-front-end`)
**Scope:** branch diff `git diff f2e7a622...1c21e14c`: `devcontainer-config/init-firewall.sh` (RESIDUAL comment, lines 1241-1264, read in context 1180-1275), `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`, the three branch commit messages. `docs/reviews/` artifacts on the branch are verdicted only where the research doc or a commit relies on them.
**Checked:** 2026-12-15
**Total claims checked:** 20
**Summary:** 18 verified, 1 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Replicate r1 (final confirming pass). Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim matches a logged fabrication pattern; the counted values here (139 characters, suite results) were re-measured, not taken on trust, because the log's count-misstatement family (e.g. "fast suite (2481 ok)") is the nearest match.

Legibility-target: every claim below is tagged with who reads the text it sits in. `reader` = a future reader of the firewall comment; `reviewer` = a reviewer of this branch (research doc, commits).

Execution provenance for the executed claims: scratch dir `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc3a/`. `exec.log` (2026-12-15T23:51:50Z, cwd that dir, `timeout 30 bash run.sh <worktree>`, exit 0) holds the hook-function run and `bash -n`; `bats.log` (`timeout 300 bats test/init-firewall-rules.bats`, cwd the worktree, exit 0, 102 ok); `bats2.log` (`timeout 400 bats test/cc-isolated-functions.bats`, cwd the worktree, exit 0, 213 tests, 0 `not ok`). `run.sh` sources lines 137-190 of `hooks/live-verify-gate.sh` verbatim and replaces only `git diff --cached` with the branch diff `f2e7a622 1c21e14c` for the file. These are scratch paths, not repo files; they may be cleared.

---

## Claim 1: "The Maven Central, Gradle (services.gradle.org and plugins.gradle.org) and release.lean-lang.org front ends refused (403)"

**Location:** `devcontainer-config/init-firewall.sh:1251-1252`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the 2026-09-23 test's only Gradle SNIs were these two and that each returned 403 for all five Hosts; does not establish refusal for Hosts beyond the five tried (the comment's 403 is that test's result only, as Q-045 itself says).
**Legibility-target:** reader

The Q-045 probe loop names the SNIs:

```
# docs/working/questions-archive.md:1346
for sni in dl.google.com maven.google.com repo.maven.apache.org repo1.maven.org services.gradle.org plugins.gradle.org elan.lean-lang.org ...
```

The raw output shows 403 for every target on both Gradle names, e.g.:

```
# docs/human-author/answers-9-23-26.txt:223, :228
services.gradle.org              Host:www.google.com   fronted=[403 %header{server} <title>403 Forbidden] direct=[200 ...<title>Google]
plugins.gradle.org               Host:www.google.com   fronted=[403 %header{server} <title>403 Forbidden] direct=[200 ...<title>Google]
```

Lines 223-232 are 403 for all ten Gradle pairs. Archive table row: "`repo.maven.apache.org`, `repo1.maven.org`, `services.gradle.org`, `plugins.gradle.org`, `release.lean-lang.org` | refuses | 403 for every target" (`docs/working/questions-archive.md:1366`). `android.txt:30-31` agrees: "the two Gradle names then listed (services. and plugins.gradle.org) answered 403".

**Evidence:** `docs/working/questions-archive.md:1342-1371`, `docs/human-author/answers-9-23-26.txt:198-232`, `devcontainer-config/egress/android.txt:30-33`

---

## Claim 2: "plugins-artifacts.gradle.org (android profile, listed 2026-10-20, after that test)"

**Location:** `devcontainer-config/init-firewall.sh:1255-1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listing date and that it follows the 2026-09-23 test; does not establish anything about the name's front end.
**Legibility-target:** reader

`android.txt:67`: "plugins-artifacts.gradle.org was added on 2026-10-20 (decision log #76)". `docs/decisions/log.md:99`: "| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org`**". The adding commit is `9ad2de46` dated 2026-10-20 (paraphrased — no quote available because this is `git log -S` output, not file text: `9ad2de46 2026-10-20 fix(egress): pin the resolver to phase A's answers; android lists plugins-artifacts`). The name is absent from the Q-045 SNI list (Claim 1 quote).

**Evidence:** `devcontainer-config/egress/android.txt:67-68`, `docs/decisions/log.md:99`, `devcontainer-config/egress/android.txt:90`

---

## Claim 3: "was probed twice on the host, GET / only"

**Location:** `devcontainer-config/init-firewall.sh:1256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two host fronting probes (2026-11-07, 2026-12-15): both curl invocations with no method flag against the root path; does not count herald's 79 in-sandbox HEAD probes of 2026-11-20 (not a host probe, not a fronting probe), which a reader could take "twice" to deny — they are a different kind of probe and android.txt records them separately.
**Legibility-target:** reader

```
# docs/human-author/answers-11-7-26.txt:10
for tgt in ...; do printf ... "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"; done
```

```
# git show 343660d0:docs/human-author/answers-12-15-26.txt:21
... "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")" ...
```

`probe()` is `curl -sS -m 10 -o "$b" -w '%{http_code}' "$@"` in both, with no `-X`/`-I`, so each request is GET of `/`. Herald's probes are described in `android.txt:69-72` as "Each probe was a HEAD request for the root path" inside herald's sandbox.

**Evidence:** `docs/human-author/answers-11-7-26.txt:9-10`, `343660d0:docs/human-author/answers-12-15-26.txt:21`, `devcontainer-config/egress/android.txt:68-72`

---

## Claim 4: "2026-11-07 ...: www.google.com, www.python.org, www.cloudflare.com and github.com each got 403 through it, with no direct comparison."

**Location:** `devcontainer-config/init-firewall.sh:1256-1258`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four Hosts, their 403s and the absence of a `direct=` column; does not establish what any other Host would get.
**Legibility-target:** reader

```
# docs/human-author/answers-11-7-26.txt:11-14
www.google.com   fronted=[403 <title>403 Forbidden]
www.python.org   fronted=[403 <title>403 Forbidden]
www.cloudflare.com fronted=[403 <title>403 Forbidden]
github.com       fronted=[403 <title>403 Forbidden]
```

The command prints only `fronted=` (`printf '%-16s fronted=[%s]\n'`, `answers-11-7-26.txt:10`). `history-terminal-entries-2026-11-18.md:7`: "all four fronted probes through plugins-artifacts.gradle.org returned 403 Forbidden (www.google.com, www.python.org, www.cloudflare.com, github.com)".

**Evidence:** `docs/human-author/answers-11-7-26.txt:7-15`, `docs/working/history-terminal-entries-2026-11-18.md:7,14-15`

---

## Claim 5: "(questions-archive Q-255)" as the citation for the 2026-11-07 result

**Location:** `devcontainer-config/init-firewall.sh:1256-1257`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the archive's Q-255 entry exists and records the 2026-11-07 403 result with a pointer to the full record; does not establish that the entry lists the four Hosts or states the limit (it does neither).
**Legibility-target:** reader

The archive entry holds only a summary and a pointer:

```
# docs/working/questions-archive.md:8854
- **Done so far:** the other half passed on 2026-11-07: `plugins-artifacts.gradle.org`, the name added with the fix, can't be used to reach other sites (all four probes returned 403). Full record: `docs/working/history-terminal-entries-2026-11-18.md`.
```

A reader following the citation gets the date and "all four probes returned 403" but not the Host list, and meets the broader "can't be used to reach other sites", which is the same over-claim the research doc routes to the cycle for watching.md's Q-393 closure line (Claim 18). The Host list and command are one hop on, in `history-terminal-entries-2026-11-18.md:7,14-15`. The research doc's evidence table (`research-...md:46`) states this ("The archive's Q-255 entry summarizes it and points there"); the comment does not. Precise version would cite the history file, or the archive entry with "(record in history-terminal-entries-2026-11-18.md)". Optional; not misleading on the result itself.

**Evidence:** `docs/working/questions-archive.md:8846-8854`, `docs/working/history-terminal-entries-2026-11-18.md:7`

---

## Claim 6: "2026-12-15 (watching.md, Q-393): registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each got 403 through it against 200 direct, while plugins.gradle.org ... was served through it."

**Location:** `devcontainer-config/init-firewall.sh:1258-1261`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the raw lines at commit 343660d0 and their copy in watching.md Q-393; does not establish what the front end does for any other Host, or that the three refused Hosts share the name's edge (watching.md calls that "the loop's belief, unverified").
**Legibility-target:** reader

```
# git show 343660d0:docs/human-author/answers-12-15-26.txt:22-26
plugins-artifacts.gradle.org   fronted=[200 ] direct=[200 ]
plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]
registry.npmjs.org             fronted=[403 <title>403 Forbidden] direct=[200 ]
repo.maven.apache.org          fronted=[403 <title>403 Forbidden] direct=[200 <title>Index of /]
www.cloudflare.com             fronted=[403 <title>403 Forbidden] direct=[200 <title>Cloudflare: Build for the agent era]
```

watching.md Q-393 (`docs/working/watching.md:301`, under `## Closed` at :299) carries the same five lines in its "2026-12-15, sent back" bullet. The served case is real routing by Host: the name's own Host returned no title while Host `plugins.gradle.org` returned "Gradle - Plugins".

**Evidence:** `343660d0:docs/human-author/answers-12-15-26.txt:19-27`, `docs/working/watching.md:299-313`

---

## Claim 7: "plugins.gradle.org, Gradle's own and itself on the profile"

**Location:** `devcontainer-config/init-firewall.sh:1260-1261`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the android profile lists `plugins.gradle.org` and that it is Gradle's plugin portal; does not establish that the profile is in effect for any given project (opt-in).
**Legibility-target:** reader

```
# devcontainer-config/egress/android.txt:89-90
plugins.gradle.org
plugins-artifacts.gradle.org
```

`android.txt:62`: "# The plugin portal (gradlePluginPortal()). It serves plugin markers itself".

**Evidence:** `devcontainer-config/egress/android.txt:62-90`

---

## Claim 8: "So it is refused for the Hosts tried; routing to other names that front end serves for Gradle, as it did for plugins.gradle.org, is not ruled out."

**Location:** `devcontainer-config/init-firewall.sh:1261-1263`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both halves against every record: the seven distinct outside Hosts tried were all refused, one Gradle Host was routed to, and no record rules routing to further Gradle names in or out; does not establish refusal for untried non-Gradle Hosts — "refused for the Hosts tried" carries that, but a reader who reads the limit clause alone could take the Gradle-only "not ruled out" to imply other Hosts are ruled out, which no record shows.
**Legibility-target:** reader

First half: the refused Hosts are www.google.com, www.python.org, www.cloudflare.com, github.com (Claim 4) and registry.npmjs.org, repo.maven.apache.org, www.cloudflare.com (Claim 6); no outside Host got anything but 403. Second half: `plugins.gradle.org fronted=[200 <title>Gradle - Plugins]` (Claim 6 quote) shows the front end routes by Host to at least one Gradle name. No record probes another gradle.org Host through the name (paraphrased — no quote available because the claim covers absence: the only two probe commands through the name are quoted in Claim 3, and their Host lists contain no other Gradle name).

On whether the refused outside Hosts are on the same edge: the only record is watching.md's "That the last three share a provider's edge with the name is the loop's belief, unverified in the sandbox" (`docs/working/watching.md`, Q-393 "Reading it" bullet). android.txt records that on 2026-11-20 the name was reached at "104.16.72.101, 104.16.73.101", the same addresses as plugins.gradle.org and services.gradle.org, and adds "a shared address does not show a shared Host policy" (`android.txt:83-86`). So the comment's choice not to assert same-edge for the outside Hosts matches the records; it does not understate anything recorded. The narrowing from pass 1 (security finding 1, `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33-44`) matches what the evidence supports. services.gradle.org shares the addresses but was never tried as a Host through this name; it falls inside "other names that front end serves for Gradle".

**Evidence:** `devcontainer-config/init-firewall.sh:1255-1264`, `docs/human-author/answers-11-7-26.txt:11-14`, `343660d0:docs/human-author/answers-12-15-26.txt:22-26`, `docs/working/watching.md:301-313`, `devcontainer-config/egress/android.txt:74-88`

---

## Claim 9: "Failure-pattern grep: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md` returned no lines"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that exact grep on the worktree's `docs/failure-patterns.md` at 1c21e14c; does not establish that no pattern covers the case under other words.
**Legibility-target:** reviewer

Command: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md`; cwd the worktree; 2026-12-15 ~23:50Z; exit 1, no output (paraphrased — no quote available because the result is the absence of output; captured in this session's transcript only, the scratch `exec.log` does not hold it).

**Evidence:** `docs/failure-patterns.md` (whole file, grep)

---

## Claim 10: "the command and the one-line result are in `docs/working/history-terminal-entries-2026-11-18.md` lines 7 and 15, the raw output in `docs/human-author/answers-11-7-26.txt` lines 11-14" (and "also under Q-214 in the archive")

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:13`, `:44-46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited line holding what is said; the command spans lines 14-15 (the `probe()` definition is line 14), so "line 15" points at the loop that holds the URL, which is what the "GET / only" row needs.
**Legibility-target:** reviewer

`history-terminal-entries-2026-11-18.md:7` holds the one-line result (Claim 4 quote); `:15` is `for tgt in www.google.com www.python.org www.cloudflare.com github.com; do printf '%-16s fronted=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"; done; rm -f "$b"`. `answers-11-7-26.txt:11-14` are the four result lines. The same loop sits in archive Q-214 (`### Q-214` at `questions-archive.md:4662`; the loop at `:4674`).

**Evidence:** `docs/working/history-terminal-entries-2026-11-18.md:5-16`, `docs/human-author/answers-11-7-26.txt:7-15`, `docs/working/questions-archive.md:4662-4674`

---

## Claim 11: "Watch Q-393 (`docs/working/watching.md`, under `## Closed` in effect, Status ANSWERED): the five lines sent back 2026-12-15 (answers file ..., under Q-458, commit 343660d0)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers location, status and the commit holding the raw lines; "in effect" is unneeded (the entry is literally under `## Closed`).
**Legibility-target:** reviewer

`docs/working/watching.md:299` is `## Closed`; `:301` `### Q-393 · gradle-fronting-host-probe`; next line `**Needs:** deferred · **Opened:** 2026-12-01 · **Status:** ANSWERED`. `git show 343660d0:docs/human-author/answers-12-15-26.txt:19` is `Q-458:` followed by the five lines (Claim 6 quote).

**Evidence:** `docs/working/watching.md:299-303`, `343660d0:docs/human-author/answers-12-15-26.txt:19-27`

---

## Claim 12: "The comment on main, `devcontainer-config/init-firewall.sh` lines 1241-1253 (the RESIDUAL paragraph ...)" and "Old (main, lines 1251-1253)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:11`, `:17-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers line numbers and quoted text at f2e7a622; does not establish the state of main after f2e7a622.
**Legibility-target:** reviewer

At f2e7a622, line 1241 is `# RESIDUAL. Same shape as the resolver's: an attacker who can obtain a name under` and lines 1251-1253 are the three quoted lines verbatim, ending `# refused another account (Q-053). The two lean names were removed (Q-051). Closing it needs TLS interception, which this design rules out.` (`git show f2e7a622:devcontainer-config/init-firewall.sh`, lines 1241, 1251-1253). Line 1254 starts the zone paragraph (`# Base's one zone, ...`), so 1241-1253 is the paragraph. The "New" block (`:27-42`) matches the diff's added lines and `init-firewall.sh:1251-1264` at 1c21e14c.

**Evidence:** `f2e7a622:devcontainer-config/init-firewall.sh:1241-1254`, `devcontainer-config/init-firewall.sh:1241-1264`

---

## Claim 13: "The Maven Central, Google, lean and lakecache statements are kept word for word; the only edit inside the existing sentence is naming the two Gradle hosts, plus re-wrapping (the old last line was 139 characters)."

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:56`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text of lines 1248-1253 old vs 1248-1254 new and the old line's length; "re-wrapping" includes moving "Closing it needs TLS interception, which this design rules out." to its own line after the new clauses (the research doc's Design choices note says so).
**Legibility-target:** reviewer

Command: `git show f2e7a622:devcontainer-config/init-firewall.sh | awk 'NR>=1241 && NR<=1256 {print NR": "length($0)": "$0}'`; cwd the worktree; exit 0; 2026-12-15 ~23:49Z; output line `1253: 139: # refused another account (Q-053). ...` (in this session's transcript; not captured to a file). The diff (`git diff f2e7a622...1c21e14c -- devcontainer-config/init-firewall.sh`) removes lines 1251-1253 and adds text whose words, joined, differ from the old only by ` (services.gradle.org and plugins.gradle.org)` and the inserted plugins-artifacts sentences (paraphrased — no quote available because the comparison is across re-wrapped lines; both versions are quoted in full in the research doc at `:19-23` and `:27-42`).

**Evidence:** `f2e7a622:devcontainer-config/init-firewall.sh:1248-1253`, `devcontainer-config/init-firewall.sh:1248-1264`

---

## Claim 14: "Left unchanged: it agrees with the probe. Its DOMAIN FRONTING paragraph states the 2026-11-07 result as 'a refusal for those Hosts, not for every tenant of the name's front end' and that routing among the front end's own tenants is not ruled out ... It does not cite the 2026-12-15 probe"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted phrase, the not-ruled-out statement and the absence of any 2026-12-15/Q-393 citation; does not establish that android.txt states the 2026-12-15 served case (it does not).
**Legibility-target:** reviewer

```
# devcontainer-config/egress/android.txt:79-82
# Hosts, not for every tenant of the name's front end (Q-045 says the same of its
# own 403s). The test had no direct comparison and tried no Host shown to be served
# by that front end, so a front end that routes by Host among its own tenants would
# also have refused all four; the test does not rule that out.
```

`grep -n '12-15\|Q-393\|2026-12' devcontainer-config/egress/android.txt` returns nothing (paraphrased — no quote available because the claim covers absence).

**Evidence:** `devcontainer-config/egress/android.txt:74-88`

---

## Claim 15: Pre-mortem 1: "the diff is comment lines only; `hooks/live-verify-gate.sh`'s comment-only check (`comment_only_diff`) passes it; `bash -n` and `test/init-firewall-rules.bats` pass" (with the commit claim that the gate needs a `Live-verified:` trailer otherwise, `has_trailer` grepping the message)

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `comment_only_diff` (hook lines 137-190, verbatim) on the branch diff of `init-firewall.sh` and `has_trailer` (lines 208-210) on the commit messages; does not establish the hook's command-parsing path (lines 1-136, which choose `files` from the index at commit time), since the commits were already made.
**Legibility-target:** reviewer

```
# hooks/live-verify-gate.sh:179-184
    case "$stripped" in
      '') continue ;;              # blank or whitespace-only
      '#'*) continue ;;            # comment
      '//'*) [ "$slashes" = 1 ] && continue ;;  # jsonc comment, devcontainer.json only
    esac
    return 1                       # a real line changed
```

```
# hooks/live-verify-gate.sh:208-210
has_trailer() {  # $1 = trailer name
  grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"
}
```

Executed (provenance in the header): `exec.log` records `comment_only_diff rc=0`, `has_trailer(fca40d32) rc=0`, `has_trailer(1c21e14c) rc=0`, `has_trailer(3921af95) rc=1` (no trailer needed: 3921af95's message says "research doc only", and `git show --stat 3921af95` shows that one file changed, so the hook does not gate it), `bash -n exit=0`. `bats.log`: `test/init-firewall-rules.bats` 102 ok, exit 0. So the comment-only branch passes even without a trailer, and both firewall commits carry one anyway.

**Evidence:** `hooks/live-verify-gate.sh:137-214`; scratch `fc3a/exec.log`, `fc3a/bats.log`

---

## Claim 16: Pre-mortem 2: "the limit clause says 'refused for the Hosts tried; routing among the front end's own tenants is not ruled out'"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted wording against the comment at 1c21e14c; does not affect the guard's substance (the comment still has a limit clause and states the served case).
**Legibility-target:** reviewer

The quote is the fca40d32 wording that 1c21e14c replaced (security review finding 1 quotes it verbatim at `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:42`). The comment now reads:

```
# devcontainer-config/init-firewall.sh:1261-1263
# itself on the profile, was served through it. So it is refused for the Hosts
# tried; routing to other names that front end serves for Gradle, as it did for
# plugins.gradle.org, is not ruled out.
```

1c21e14c updated the "New" block and the evidence-table "Limit clause" row (`research-...md:48`) but not this pre-mortem quote. Fix: quote the current clause.

**Evidence:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79`, `devcontainer-config/init-firewall.sh:1261-1263`

---

## Claim 17: Pre-mortem 3: "`cc-isolated.sh` hashes `init-firewall.sh`, so the blessed hash changes"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:80`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `init-firewall.sh` is in the hashed enforcement list; does not establish the launch-time probe prompt behaviour (not traced).
**Legibility-target:** reviewer

```
# devcontainer-config/cc-isolated.sh:145-150
enforcement_files() {
  local cfg
  cfg="$(config_dir)"
  echo "devcontainer.json"
  echo "Dockerfile"
  echo "init-firewall.sh"
```

(excerpt ends :150; enforcement_files() continues past :152 — not read further, the listed name is the claim.) `test/cc-isolated-functions.bats` passed at 1c21e14c (`bats2.log`, 213 tests, exit 0).

**Evidence:** `devcontainer-config/cc-isolated.sh:139-152`

---

## Claim 18: "For the dev cycle" 1: "`docs/working/watching.md`, Q-393's closure line, says 'The name does not front', broader than its own recorded lines, which show `plugins.gradle.org` served through the name ... (this loop may not edit watching.md)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:87`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the closure line's wording, its contradiction with the entry's own lines, and the brief's no-edit rule; does not establish that the archive's Q-255 entry, which the comment also cites, has the same over-claim (it does — Claim 5 — and the item does not mention it).
**Legibility-target:** reviewer

```
# docs/working/watching.md:303
Q-393: met — ... The name does not front: registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each read fronted=[403 Forbidden] against a direct=[200]; the control plugins-artifacts.gradle.org read 200 both ways.
```

The same entry's recorded lines include `plugins.gradle.org fronted=[200 Gradle - Plugins] direct=[200 Gradle - Plugins]`. The brief at f2e7a622 lists among its out-of-scope items: "Editing `docs/roadmap.md`, the questions files, `docs/working/watching.md` or `docs/working/idea-log.md`: the dev cycle owns those." (`docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:35`).

**Evidence:** `docs/working/watching.md:301-313`, `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:35`

---

## Claim 19: Commit fca40d32: "Name the 2026-09-23 Gradle hosts and add the 2026-11-07 (Q-255) and 2026-12-15 (Q-393) host probes ... with the limit: refused for the Hosts tried, own-tenant routing not ruled out. Comment only; no rule or profile change. android.txt agrees already. ... bash -n devcontainer-config/init-firewall.sh and the firewall suites pass"

**Location:** `git log fca40d32` (message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the description of the commit's own diff (accurate for fca40d32; the limit wording was later narrowed by 1c21e14c), no rule/profile change, android.txt agreement (Claim 14), and `bash -n` plus the two bats suites that exercise `init-firewall.sh`'s rules and hashing, run at 1c21e14c (comment-only deltas since fca40d32); does not establish `test/install-host.bats` or `test/questions-doc.bats`, which also mention `init-firewall` and were not run.
**Legibility-target:** reviewer

`git diff f2e7a622...1c21e14c --stat` touches `devcontainer-config/` only in `init-firewall.sh`, and `comment_only_diff` returns 0 on it (Claim 15). Executed: `bash -n exit=0` (`exec.log`), `init-firewall-rules.bats` 102 ok (`bats.log`), `cc-isolated-functions.bats` 0 `not ok`, exit 0 (`bats2.log`).

**Evidence:** `devcontainer-config/init-firewall.sh:1251-1264`; scratch `fc3a/exec.log`, `fc3a/bats.log`, `fc3a/bats2.log`

---

## Claim 20: Commits 3921af95 and 1c21e14c: "the Q-255 command and result quote are in history-terminal-entries-2026-11-18.md and answers-11-7-26.txt, not the archive entry; the old comment line was 139 characters, not 141" / "Review pass 1, security F1: 'the front end's own tenants' could be read to include the refused outside Hosts ... Adds the pass-1 rubric and reports, and routes the watching.md Q-393 closure-line wording to the cycle."

**Location:** `git log 3921af95`, `git log 1c21e14c` (messages)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each stated fact and the files each commit carries; does not re-verdict the pass-1 reports' own claims beyond those the branch relies on.
**Legibility-target:** reviewer

Archive Q-255 holds no command or result quote (Claim 5 quote); the history file and answers file do (Claim 10); 139 (Claim 13). Security review finding 1: "#### 1. \"the front end's own tenants\" is ambiguous about which tenants are refused" (`docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33`), finding 2 is the watching.md closure line (`:48`). `git show --stat 1c21e14c` lists `init-firewall.sh` (3 +-), the research doc (9 +-) and three new `docs/reviews/` files (376, 60, 116 lines): the code-fact-check report, rubric and security review (paraphrased — no quote available because this is git stat output with truncated paths). The research doc's "For the dev cycle" item routes the closure line (Claim 18).

**Evidence:** `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33-60`, `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md:22`

---

## Claims Requiring Attention

### Stale
- **Claim 16** (`docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79`): pre-mortem 2 quotes the pre-1c21e14c limit clause ("routing among the front end's own tenants is not ruled out"); quote the current Gradle-names wording.

### Mostly Accurate
- **Claim 5** (`devcontainer-config/init-firewall.sh:1256-1257`): "(questions-archive Q-255)" leads to a summary that lists no Hosts and says the name "can't be used to reach other sites"; the record with the Hosts is `docs/working/history-terminal-entries-2026-11-18.md`. Optional: cite that file, or add the archive entry's over-claim to the "For the dev cycle" records correction alongside watching.md's.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to the path named at the end of this prompt, structured per the code-fact-check skill.
- Answered: all nine claim groups in the brief were checked against the holding records (answers-9-23-26.txt, answers-11-7-26.txt, history-terminal-entries lines 7/14-15, `343660d0:answers-12-15-26.txt`, watching.md Q-393, archive Q-045/Q-214/Q-255, android.txt, log row 76, the hook). Every factual statement in the new comment holds; the limit clause is supported and understates nothing the records show (no record places the refused outside Hosts on the same edge, and no record rules Gradle-name routing in or out beyond plugins.gradle.org). One stale quote in the research doc's pre-mortem; one optional citation tightening in the comment.
- Out of scope: host probes (no egress; recorded output only); `test/install-host.bats` and `test/questions-doc.bats` not run; the hook's command-parsing path at commit time (commits already made).
- Escalate: none for merge. The archive Q-255 "can't be used to reach other sites" line is the same records over-claim as watching.md's Q-393 closure line; the cycle could correct both together.
