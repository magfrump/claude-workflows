Commit: 0fc972f7

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-15-firewall-residual-gradle-front-end`, branch `docs/firewall-residual-gradle-front-end`)
**Scope:** full branch diff `f2e7a622...0fc972f7` (pass 3, replicate r1): `devcontainer-config/init-firewall.sh:1241-1266`, `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`, and the bodies of commits fca40d32, 3921af95, 1c21e14c, 0fc972f7. Review artifacts under `docs/reviews/` were verdicted only where the research doc or a commit relies on them.
**Checked:** 2026-12-15
**Total claims checked:** 22
**Summary:** 21 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 33 lines) read first. The nearest logged class is "a measured value quoted from a checked-in artifact that does not contain it" (line 26). Every quoted probe value below was checked against its raw record for that reason. None of them matches the pattern.

No host probe was re-run (the sandbox has no egress). Each host result is checked against the owner's recorded output.

Legibility-target tags follow the code-review default: Verified/Unverifiable go to `for-orchestrator-synthesis`, Mostly accurate/Stale/Incorrect go to `for-author`.

---

## Claim 1: "The Maven Central, Gradle (services.gradle.org and plugins.gradle.org) and release.lean-lang.org front ends refused (403)"

**Location:** `devcontainer-config/init-firewall.sh:1251-1252`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the 2026-09-23 probe's Gradle SNIs were exactly these two names, and that both got 403 for all five Hosts. It does not establish refusal for Hosts or paths other than the five Hosts at `/` (Q-045 says the same at `docs/working/questions-archive.md:1370-1371`).
**Legibility-target:** for-orchestrator-synthesis

The probe loop's SNI list (`docs/working/questions-archive.md:1346`) contains `services.gradle.org plugins.gradle.org` and no other gradle.org name: `for sni in dl.google.com maven.google.com repo.maven.apache.org repo1.maven.org services.gradle.org plugins.gradle.org elan.lean-lang.org ...`. The raw output (`docs/human-author/answers-9-23-26.txt:223-232`) shows `fronted=[403 %header{server} <title>403 Forbidden]` on all ten Gradle lines. The archive's table (`questions-archive.md:1366`) also reads `` `services.gradle.org`, `plugins.gradle.org`, ... | refuses | 403 for every target ``. `grep -c plugins-artifacts docs/human-author/answers-9-23-26.txt` returns `0`.

**Evidence:** `docs/working/questions-archive.md:1346,1366,1370-1371`; `docs/human-author/answers-9-23-26.txt:198,223-232`

---

## Claim 2: "plugins-artifacts.gradle.org (android profile, listed 2026-10-20, after that test)"

**Location:** `devcontainer-config/init-firewall.sh:1255-1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listing date and its order relative to the 2026-09-23 test. It does not establish when the name was first released to a running container (that was 2026-10-28, Q-214).
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/egress/android.txt:66` reads `# plugins-artifacts.gradle.org was added on 2026-10-20 (decision log #76)`, and the name is listed at `:88`. Decision log row 76 (`docs/decisions/log.md:99`) is dated `2026-10-20`. `git log -S` on android.txt finds the introducing commit `9ad2de46 2026-10-20 fix(egress): ... android lists plugins-artifacts`.

**Evidence:** `devcontainer-config/egress/android.txt:66,88`; `docs/decisions/log.md:99`; commit 9ad2de46

---

## Claim 3: "was probed twice on the host with output on record, GET / only"

**Location:** `devcontainer-config/init-firewall.sh:1256`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that exactly two host fronting probes of this name have output on record (2026-11-07 and 2026-12-15), and that both request `/` with curl's default method. It does not cover the Q-214 release block, which carried the same probe with no output pasted, so "with output on record" is the right qualifier. It also excludes herald's 2026-11-20 sandbox HEAD probes, which were not host fronting probes.
**Legibility-target:** for-orchestrator-synthesis

Of the human-author answer files, only `answers-11-7-26.txt`, `answers-12-15-26.txt` and `answers-11-20-26.txt` mention `plugins-artifacts`. The 11-20 hits are herald's address counts and HEAD status (`answers-11-20-26.txt:78`: `79 plugins-artifacts.gradle.org	200`). They are not a Host probe. Q-214 (`questions-archive.md:4665`) says `No output was pasted, so the fronting probe's four lines ... are not on record`.

Neither recorded probe passes `-I` or `-X`, so curl sends GET to `/`:
- 11-07 (`answers-11-7-26.txt:10`): `... "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"`
- 12-15 (`343660d0:docs/human-author/answers-12-15-26.txt:21`): the same `https://plugins-artifacts.gradle.org/`

**Evidence:** `docs/human-author/answers-11-7-26.txt:9-14`; `343660d0:docs/human-author/answers-12-15-26.txt:21-26`; `docs/working/questions-archive.md:4665,4674`; `docs/human-author/answers-11-20-26.txt:30-31,78`

---

## Claim 4: "2026-11-07 (Q-255; output in docs/human-author/answers-11-7-26.txt): www.google.com, www.python.org, www.cloudflare.com and github.com each got 403 through it, with no direct comparison."

**Location:** `devcontainer-config/init-firewall.sh:1257-1259`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the cited file holds the raw output, that all four Hosts got 403, and that the command printed no direct column. It does not establish the run date beyond the file name and the history doc's "answered 2026-11-07". The Q-255 archive entry, also cited by ID, over-claims (see Claim 16).
**Legibility-target:** for-orchestrator-synthesis

`docs/human-author/answers-11-7-26.txt:11-14` reads:
```
www.google.com   fronted=[403 <title>403 Forbidden]
www.python.org   fronted=[403 <title>403 Forbidden]
www.cloudflare.com fronted=[403 <title>403 Forbidden]
github.com       fronted=[403 <title>403 Forbidden]
```
The command at `:10` prints only `fronted=[%s]`, so there is no direct comparison. `docs/working/history-terminal-entries-2026-11-18.md:7` dates it: `Q-255: first half answered 2026-11-07 (answers-11-7-26.txt): all four fronted probes ... returned 403 Forbidden`.

**Evidence:** `docs/human-author/answers-11-7-26.txt:7-15`; `docs/working/history-terminal-entries-2026-11-18.md:7,13-16`

---

## Claim 5: "2026-12-15 (watching.md, Q-393): registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each got 403 through it against 200 direct, while plugins.gradle.org, Gradle's own and itself on the profile, was served through it."

**Location:** `devcontainer-config/init-firewall.sh:1259-1262`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every recorded value in the clause and that plugins.gradle.org is on the android profile. It does not establish when the probe ran beyond "sent back 2026-12-15". "Served" is read from a matching status and title, not from a body comparison.
**Legibility-target:** for-orchestrator-synthesis

Raw output (`343660d0:docs/human-author/answers-12-15-26.txt:23-26`):
```
plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]
registry.npmjs.org             fronted=[403 <title>403 Forbidden] direct=[200 ]
repo.maven.apache.org          fronted=[403 <title>403 Forbidden] direct=[200 <title>Index of /]
www.cloudflare.com             fronted=[403 <title>403 Forbidden] direct=[200 <title>Cloudflare: Build for the agent era]
```
`docs/working/watching.md:309` records the same five lines under Q-393. `devcontainer-config/egress/android.txt:87` lists `plugins.gradle.org`.

**Evidence:** `343660d0:docs/human-author/answers-12-15-26.txt:19-27`; `docs/working/watching.md:301-312`; `devcontainer-config/egress/android.txt:87`

---

## Claim 6: "So it is refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out."

**Location:** `devcontainer-config/init-firewall.sh:1262-1264`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both halves. All seven distinct outside Hosts tried (four on 2026-11-07, three on 2026-12-15, www.cloudflare.com in both) got 403. The one Gradle Host tried was routed, so no record rules out other untried Hosts. The verdict leans on the "GET / only" qualifier two sentences earlier (`:1256`) for the path and method limit, which this sentence does not repeat. It does not establish that the refused Hosts are refused on other paths or methods, and no record establishes that. Q-393's belief that the refused Hosts share the name's provider edge (`watching.md:310`, "unverified in the sandbox") is rightly left out of the comment, and nothing here depends on it.
**Legibility-target:** for-orchestrator-synthesis

The sentence does not overstate. "Outside Hosts" excludes the served plugins.gradle.org, which was the pass-2 A6 problem (`docs/reviews/code-review-rubric-...md:26`). "Hosts not tried" is the whole set the records leave open, not only Gradle names. It does not understate either: it states the demonstrated routing. The Hosts and statuses are the ones quoted under Claims 4 and 5. The archive's Q-045 caveat for the same kind of 403 (`questions-archive.md:1370-1371`: `"Refuses" means the front end rejected a mismatched SNI/Host for all five, not that it would for every tenant`) is consistent with this limit.

**Evidence:** `devcontainer-config/init-firewall.sh:1256,1262-1264`; `docs/human-author/answers-11-7-26.txt:11-14`; `343660d0:docs/human-author/answers-12-15-26.txt:23-26`; `docs/working/watching.md:310,312`

---

## Claim 7: comment-only change; the other front ends' statements and the closing sentence are kept word for word

**Location:** `devcontainer-config/init-firewall.sh:1248-1254,1265`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that every changed line in the branch's init-firewall.sh diff is a `#` comment line, that the script still parses, and that the Google, elan, reservoir, Maven Central, release/releases.lean, lakecache and TLS-interception statements keep their words (re-wrapped). It does not establish runtime behaviour. A comment-only change has none to establish.
**Legibility-target:** for-orchestrator-synthesis

- Command: `git diff f2e7a622 0fc972f7 -- devcontainer-config/init-firewall.sh | grep -E '^[+-][^+-]' | grep -vE '^[+-]#'`
  - cwd: `/workspace/.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end`
  - rc=1 (no non-comment changed line)
- Command: `bash -n devcontainer-config/init-firewall.sh`
  - rc=0
- Run at 2026-12-16T00:0xZ. The output is reproduced in this claim because both commands print nothing.

Wording check:
- Old `:1251-1253` (at f2e7a622): `The Maven Central, Gradle and release.lean-lang.org front ends` / `refused (403); releases.lean-lang.org ignores Host; lakecache (Azure Blob)` / `refused another account (Q-053). The two lean names were removed (Q-051). Closing it needs TLS interception, which this design rules out.`
- New: the same words. The only insertion is `(services.gradle.org and plugins.gradle.org)`, and `Closing it needs ...` moved to its own line at `:1265`.

**Evidence:** `devcontainer-config/init-firewall.sh:1248-1265`; `f2e7a622:devcontainer-config/init-firewall.sh:1248-1253`

---

## Claim 8: "Failure-pattern grep: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md` returned no lines"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the exact grep returns nothing at both 0fc972f7 and f2e7a622. It does not establish that no failure pattern is relevant under other keywords.
**Legibility-target:** for-orchestrator-synthesis

I ran the same grep in the worktree, then `git show f2e7a622:docs/failure-patterns.md | grep -inE '<same>'`. Both exit rc=1 with no output (2026-12-16T00:0xZ, cwd the worktree). The output is empty, so it is reproduced here rather than in a log file.

**Evidence:** `docs/failure-patterns.md` (no match)

---

## Claim 9: AC1 reading list: Q-393 location, answers file under Q-458 at 343660d0, Q-045 and Q-255 descriptions, "history-terminal-entries-2026-11-18.md lines 7 and 15, the raw output in answers-11-7-26.txt lines 11-14"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:9-13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited location and description. It does not establish that the author read them, which no record can show.
**Legibility-target:** for-orchestrator-synthesis

- Q-393's heading is at `docs/working/watching.md:301`, under `## Closed` (`:299`), with `**Status:** ANSWERED` (`:302`).
- `343660d0:docs/human-author/answers-12-15-26.txt:19` is `Q-458:`, followed by the five lines.
- History doc `:7` holds the result line and `:15` the `for tgt in ...` command.
- `answers-11-7-26.txt:11-14` holds the four output lines (quoted in Claim 4).
- Brief exists at f2e7a622 (`git cat-file -e` succeeded).

**Evidence:** `docs/working/watching.md:299-312`; `docs/working/history-terminal-entries-2026-11-18.md:7,15`; `docs/human-author/answers-11-7-26.txt:11-14`; `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md`

---

## Claim 10: "Old (main, lines 1251-1253)" block, and "the old last line was 139 characters"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:17-23,57`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old block's line numbers and text at f2e7a622 and the length of line 1253. It also covers that the doc's "New:" block equals the current `init-firewall.sh:1251-1265` byte for byte.
**Legibility-target:** for-orchestrator-synthesis

- Command: `git show f2e7a622:devcontainer-config/init-firewall.sh | awk 'NR>=1241 && NR<=1254{print NR": "length($0)...}'`
  - Prints `1253: 139: # refused another account (Q-053). ... which this design rules out.`
- I extracted the "New:" fence from the research doc to `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/p3-r1/new.txt` and ran `diff` against `awk 'NR>=1251&&NR<=1265' devcontainer-config/init-firewall.sh`. It reports no difference (`NEW-MATCH`).

**Evidence:** `f2e7a622:devcontainer-config/init-firewall.sh:1251-1253`; `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/p3-r1/new.txt`

---

## Claim 11: Evidence table rows 1-6 (Gradle names; listed 2026-10-20; twice with output on record / GET /; 2026-11-07 citation and archive over-claim; 2026-12-15 lines; itself on the profile)

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:49-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's quoted source. The row 4 phrase "points there" is checked as follows: the archive's Q-255 entry points to the history doc, which in turn names answers-11-7-26.txt. The archive entry does not name the answers file directly.
**Legibility-target:** for-orchestrator-synthesis

- Row 1: `android.txt:30-31` reads `the two Gradle names then listed (services. and plugins.gradle.org)`.
- Row 2: `android.txt:66` reads `added on 2026-10-20 (decision log #76)`.
- Row 3: Q-214's command is at `questions-archive.md:4674`, and its no-output note at `:4665`.
- Row 4: the archive's Q-255 entry reads `can't be used to reach other sites (all four probes returned 403). Full record: docs/working/history-terminal-entries-2026-11-18.md` (`questions-archive.md:8854`).
- Row 5: Q-393's quoted lines match `watching.md:309` and the raw file (Claim 5). The doc's `direct=[200]` for npm matches the raw `direct=[200 ]`, trimmed.
- Row 6: `android.txt:87`.

**Evidence:** `devcontainer-config/egress/android.txt:30-31,66,87`; `docs/working/questions-archive.md:4665,4674,8854`; `docs/working/watching.md:309`

---

## Claim 12: Limit-clause row, wording history: "pass 1's security finding 1 said 'the front end's own tenants' could be read to include the refused outside Hosts (which Q-393 believes, unverified, share a provider's edge); the pass-2 fact-check (r3) found the Gradle-only rewording too narrow"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attribution of each step to its review record and the "unverified" belief. It does not re-judge those reviews' findings.
**Legibility-target:** for-orchestrator-synthesis

- `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33`: `#### 1. "the front end's own tenants" is ambiguous about which tenants are refused`.
- r3 report claim 7 (`docs/reviews/code-fact-check-report-...-r3.md:146-153`), Mostly accurate: `The clause names only Gradle names as the open set, so a reader can take the residual as narrower than the records show.`
- `watching.md:310`: `That the last three share a provider's edge with the name is the loop's belief, unverified in the sandbox`.
- The rubric's C1 and A6 (`code-review-rubric-...md:26,36`) agree.

**Evidence:** `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33-44`; `docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end-r3.md:146-153`; `docs/working/watching.md:310`

---

## Claim 13: "Statements changed besides Gradle: none. The Maven Central, Google, lean and lakecache statements are kept word for word"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:57`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence as Claim 7. It covers the comment at `:1248-1254` and does not reach the other RESIDUAL comment near `:981`, which the diff does not touch.
**Legibility-target:** for-orchestrator-synthesis

See Claim 7's executed diff check and wording comparison. The Google, elan and reservoir lines (`init-firewall.sh:1248-1250`) do not appear in the diff.

**Evidence:** `devcontainer-config/init-firewall.sh:1248-1254`

---

## Claim 14: "android.txt (AC3) Left unchanged: it agrees with the probe ... It does not cite the 2026-12-15 probe"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:59-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted android.txt wording, that android.txt is not in the branch diff, and that it has no 2026-12-15 or Q-393 mention. It does not establish whether AC3 obliges a citation. That is the brief's call, and the doc routes it (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

- `android.txt:77-81`: `That is a refusal for those Hosts, not for every tenant of the name's front end ... a front end that routes by Host among its own tenants would also have refused all four; the test does not rule that out.`
- `grep -n "2026-12-15\|Q-393" devcontainer-config/egress/android.txt` exits rc=1.
- `git diff f2e7a622 0fc972f7 --name-only | grep android` finds nothing.

**Evidence:** `devcontainer-config/egress/android.txt:73-88`

---

## Claim 15: Pre-mortem items 1-3: `comment_only_diff` passes it; item 2 quotes the limit clause; `cc-isolated.sh` hashes `init-firewall.sh`

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79-81`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `comment_only_diff` exists and gates the trailer, that item 2's quote matches `init-firewall.sh:1262-1264` exactly, and that `init-firewall.sh` is in `enforcement_files()`. It does not establish the next-launch probe flow end to end, which I did not trace beyond the manifest file list.
**Legibility-target:** for-orchestrator-synthesis

- `hooks/live-verify-gate.sh:137` defines `comment_only_diff() {`, and `:195` reads `if [ -n "$boundary_touched" ] && ! comment_only_diff "$boundary_touched"; then need+=("Live-verified"); fi`.
- `devcontainer-config/cc-isolated.sh:145-150` reads `enforcement_files() { ... echo "init-firewall.sh"`.
- Item 2 quotes `"refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out"`, which is identical to the joined comment lines `:1262-1264`.

**Evidence:** `hooks/live-verify-gate.sh:137-160,195`; `devcontainer-config/cc-isolated.sh:145-153`; `devcontainer-config/init-firewall.sh:1262-1264`

---

## Claim 16: "For the dev cycle" item 1: watching.md Q-393's closure line and the archive's Q-255 entry say the name does not front, broader than the recorded plugins.gradle.org line; source "review pass 1, security finding 2"; "this loop may not edit watching.md"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each quote, the over-claim relative to the recorded lines, and the scope restriction. It does not establish how the cycle will word the correction.
**Legibility-target:** for-orchestrator-synthesis

- `watching.md:303`: `The name does not front: registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each read fronted=[403 Forbidden] ...; the control plugins-artifacts.gradle.org read 200 both ways.` The line omits `:309`'s `plugins.gradle.org fronted=[200 Gradle - Plugins]`.
- `questions-archive.md:8854`: `can't be used to reach other sites`.
- Rubric `:37` (C2) is sourced to `security-reviewer F2`.
- Brief `:35` reads `Editing ... docs/working/watching.md ...: the dev cycle owns those.`

**Evidence:** `docs/working/watching.md:303,309`; `docs/working/questions-archive.md:8854`; `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md:37,39`; `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:35`

---

## Claim 17: "For the dev cycle" item 2: Q-393's reading rule quote; `guides/cc-isolated-usage.md` (lines 1128-1135) still lists the name under "Refuses (403) or ignores Host"; the brief puts the guide out of scope; AC3 asks for a correction only on disagreement

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:89`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, the guide lines, the brief's scope lines and the final-pass security F1 attribution. It does not decide whether the rule's "must say so" applies, which is left to the cycle.
**Legibility-target:** for-orchestrator-synthesis

- `watching.md:310`: `a `fronted=` that matches that line's `direct=` means the name fronts, and the profile and guide must say so`. This matches the doc's quote.
- `guides/cc-isolated-usage.md:1128-1134`: `**Refuses (403) or ignores Host:** ... `plugins-artifacts.gradle.org` (added to `android` on 2026-10-20 ...) got 403 for each of four foreign Hosts ...`.
- Brief `:33`: `` `guides/cc-isolated-usage.md`: the watch found the name does not front, so no guide change is due. ``
- Brief `:18` (AC3): `If ... android.txt's comment on this name disagrees with the probe, correct it`.
- `security-review-2026-12-15-firewall-residual-gradle-final.md:27`: `#### F1. Records still classify plugins-artifacts.gradle.org as refusing Host routing`.

**Evidence:** `docs/working/watching.md:310`; `guides/cc-isolated-usage.md:1115-1140`; `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:18,33`; `docs/reviews/security-review-2026-12-15-firewall-residual-gradle-final.md:27`

---

## Claim 18: "Live-verified: no. No behaviour changes; `bash -n` and the firewall suites pass."

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bash -n` at 0fc972f7, the six-suite record at 1c21e14c, and my spot-check of `test/init-firewall-rules.bats` at 0fc972f7. It does not cover the other five suites re-run at 0fc972f7. Between 1c21e14c and 0fc972f7 only comment lines of init-firewall.sh changed and no test file changed (`git diff 1c21e14c 0fc972f7 --name-only -- test/` returns 0 files).
**Legibility-target:** for-orchestrator-synthesis

- Command: `timeout 300 bats test/init-firewall-rules.bats`
  - cwd: the worktree, at 0fc972f7
  - started 2026-12-16T00:03:17Z
  - rc=0, `1..102`, 102 ok, 0 not ok
- The six-suite record `bats-final.txt` reads `1..539`: 539 `ok`, 0 `not ok`. `bats-final.rc` holds `rc=0` and `final-head.txt` holds `1c21e14c`.

**Evidence:**
- `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/p3-r1/bats-ifr.txt`, `bats-ifr.rc`, `bats-ifr.ts`
- `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/bats-final.txt`, `bats-final.rc`, `final-head.txt`

---

## Claim 19: fca40d32 body: "Comment only; no rule or profile change. android.txt agrees already." and trailer "bash -n ... and the firewall suites pass"

**Location:** commit fca40d32 (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the commit touches only init-firewall.sh (comment lines) and the research doc, and that android.txt agrees. The "firewall suites pass" part was stated when pass 1 had confirmed only `init-firewall-rules.bats` (rubric A3). It holds by the later six-suite record at 1c21e14c, but that record does not show a run at fca40d32 itself.
**Legibility-target:** for-author

- `git show --stat fca40d32` lists `devcontainer-config/init-firewall.sh | 16` and the research doc only.
- Rubric A3 (`code-review-rubric-...md:23`): `Commit fca40d32's body says "the firewall suites pass" while pass 1 had confirmed only test/init-firewall-rules.bats ... the immutable commit body is otherwise left as is`.

The precise version would be "bash -n and init-firewall-rules.bats pass". The commit is immutable, and the rubric records this as accepted.

**Evidence:** commit fca40d32; `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md:23`

---

## Claim 20: 3921af95 body: "the Q-255 command and result quote are in history-terminal-entries-2026-11-18.md and answers-11-7-26.txt, not the archive entry; the old comment line was 139 characters, not 141"

**Location:** commit 3921af95 (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both corrections and that the commit touches only the research doc (8 lines). It does not cover anything else.
**Legibility-target:** for-orchestrator-synthesis

- The command and the result line are at `history-terminal-entries-2026-11-18.md:7,15`. The archive's Q-255 entry (`questions-archive.md:8846-8871`) holds no `fronted=` command.
- The length 139 is confirmed in Claim 10.
- `git show --stat 3921af95` shows only the research doc.

**Evidence:** `docs/working/history-terminal-entries-2026-11-18.md:7,15`; `docs/working/questions-archive.md:8846-8871`; commit 3921af95

---

## Claim 21: 1c21e14c body: names security F1; "Adds the pass-1 rubric and reports, and routes the watching.md Q-393 closure-line wording to the cycle"

**Location:** commit 1c21e14c (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files added and the routing. The narrowed wording this commit introduced was later replaced by 0fc972f7. That is history, not a current claim.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 1c21e14c` lists five files:
- `init-firewall.sh` (3 lines)
- a code-fact-check report (376)
- the rubric (60)
- `security-review-2026-12-15-firewall-residual-gradle.md` (116)
- the research doc (9)

The routing is the research doc's "For the dev cycle" item 1 (Claim 16).

**Evidence:** commit 1c21e14c; `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33`

---

## Claim 22: 0fc972f7 body: the listed fixes, "Adds the pass-2 reports and rubric", "guide and watching.md left to the cycle", trailer "bash -n passes and the six firewall-related suites pass (539 ok at 1c21e14c)"

**Location:** commit 0fc972f7 (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed fix as present in the tree, the added files, that neither the guide nor watching.md is in the branch diff, and the 539 count. It does not cover a six-suite run at 0fc972f7 itself, and the trailer does not claim one (see Claim 18 for the one-suite spot-check).
**Legibility-target:** for-orchestrator-synthesis

The listed fixes are present in the tree:
- The comment cites `docs/human-author/answers-11-7-26.txt` (`:1257`).
- It says `twice on the host with output on record` (`:1256`).
- The limit sentence reads as quoted in Claim 6.
- The pre-mortem quote is current (Claim 15).
- The edge belief is marked `believes, unverified` in the research doc (`:55`).
- "For the dev cycle" item 2 exists (`:89`).

Added files: `git diff 1c21e14c 0fc972f7 --stat` shows the r1, r2 and r3 reports, the final security review and the rubric.

Neither the guide nor watching.md is in the branch diff: `git diff f2e7a622 0fc972f7 --name-only | grep -E 'watching|guides|android'` exits rc=1.

The 539 count:
- `timeout 60 bats --count` on the six suites `rg -l init-firewall test/` lists prints `539` (executed 2026-12-16, cwd the worktree, rc=0).
- `bats-final.txt` holds 539 `ok` lines and 0 `not ok`.

**Evidence:** commit 0fc972f7; `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/bats-final.txt`; `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/bats-final.rc`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 19** (commit fca40d32): "the firewall suites pass" was stated when only one suite had been run. The later six-suite record at 1c21e14c bears it out. The commit is immutable and rubric A3 already records this. No action.

### Unverifiable
None.

No Incorrect verdict, so nothing is added to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to the path named at the end of this prompt, structured per the code-fact-check skill.
- Answered: yes. All 8 priority claim groups were verdicted against their raw records: 21 Verified, 1 Mostly accurate (the immutable fca40d32 trailer, already in rubric A3).
- Out of scope: re-running host probes (no egress); re-running the five other bats suites at 0fc972f7 (one suite spot-checked; no test file and no non-comment line changed since the 539-ok record); review artifacts' own claims beyond what the research doc and commits rely on.
- Escalate: none for this branch. The over-claims at `watching.md:303` and archive Q-255 and the guide's listing at `guides/cc-isolated-usage.md:1128-1135` are real record drift outside the diff. They are already routed in the research doc's "For the dev cycle" items 1-2.
