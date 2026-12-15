Commit: fca40d32

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end`)
**Scope:** branch diff `git diff f2e7a6225a6d4ead22773852ada0656a4e46ca2e...HEAD` (branch `docs/firewall-residual-gradle-front-end`, HEAD fca40d32): `devcontainer-config/init-firewall.sh` (RESIDUAL comment, lines 1241-1264), `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md` (new), and the commit message of fca40d32
**Checked:** 2026-12-15
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 18
**Summary:** 15 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Claim 15 (a misstated count, 141 vs 139) resembles the logged "count misstated in a commit/doc" family (entries at lines 28, 30, 33); it is not a fabricated symbol, so it is not logged.

Legibility-target: each claim carries a `Legibility-target:` line naming who must be able to act on it. `owner` = the repo owner reading the comment or record; `maintainer` = an agent or reviewer editing the firewall later.

Execution logs (scratch, outside the repo; this pass may write only this report):
`/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc1/bashn.log`,
`/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc1/hook.log`,
`/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc1/bats.log`.

---

## Claim 1: "The Maven Central, Gradle (services.gradle.org and plugins.gradle.org) and release.lean-lang.org front ends refused (403)"

**Location:** `devcontainer-config/init-firewall.sh:1251-1252`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the 2026-09-23 test's Gradle SNIs were exactly these two names and each returned 403 for all five Hosts tried; does not establish refusal for Hosts not tried (the comment's following clauses and Q-045 itself carry that limit).
**Legibility-target:** maintainer

The Q-045 probe loop lists exactly two Gradle names:

```
# docs/working/questions-archive.md (### Q-045 command block)
for sni in dl.google.com maven.google.com repo.maven.apache.org repo1.maven.org services.gradle.org plugins.gradle.org elan.lean-lang.org ...
```

The raw output records 403 for every target on both names:

```
# docs/human-author/answers-9-23-26.txt:223,228
services.gradle.org   Host:www.google.com   fronted=[403 %header{server} <title>403 Forbidden] direct=[200 %header{server} <title>Google]
plugins.gradle.org    Host:www.google.com   fronted=[403 %header{server} <title>403 Forbidden] direct=[200 %header{server} <title>Google]
```

(excerpt; lines 223-232 hold all ten Gradle rows, each `fronted=[403 ...]` — read). The archive's result table also states "`services.gradle.org`, `plugins.gradle.org`, `release.lean-lang.org` | refuses | 403 for every target".

**Evidence:** `docs/working/questions-archive.md` (`### Q-045`), `docs/human-author/answers-9-23-26.txt:198,223-232`

---

## Claim 2: "plugins-artifacts.gradle.org (android profile, listed 2026-10-20, after that test)"

**Location:** `devcontainer-config/init-firewall.sh:1255-1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listing date and that it postdates the 2026-09-23 test; does not establish when the name was first released to a running container (Q-214, 2026-10-28).
**Legibility-target:** maintainer

`devcontainer-config/egress/android.txt:62`: "plugins-artifacts.gradle.org was added on 2026-10-20 (decision log #76)", and `docs/decisions/log.md:99` opens `| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org`**`. 2026-10-20 is after 2026-09-23; the name is absent from the Q-045 SNI list (Claim 1).

**Evidence:** `devcontainer-config/egress/android.txt:62,90`, `docs/decisions/log.md:99`

---

## Claim 3: "was probed twice on the host, GET / only"

**Location:** `devcontainer-config/init-firewall.sh:1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two recorded host fronting probes (2026-11-07, 2026-12-15) and that both request the root path with curl's default method; does not cover herald's in-container HEAD probes of 2026-11-20 (not fronting probes, and not on the host) or the Q-214 ask of 2026-10-28, whose output was never pasted.
**Legibility-target:** maintainer

2026-11-07 command: `"$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"` (`docs/human-author/answers-11-7-26.txt:10`); 2026-12-15 command: `"$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"` (`git show 343660d0:docs/human-author/answers-12-15-26.txt` line 21). The `probe` function is `curl -sS -m 10 -o "$b" -w '%{http_code}' "$@"` with no `-I`/`-X`, so the method is GET. The Q-214 ask records "No output was pasted, so the fronting probe's four lines ... are not on record" (`docs/working/questions-archive.md`, `### Q-214`), so "twice" counts only recorded runs.

**Evidence:** `docs/human-author/answers-11-7-26.txt:9-14`, `343660d0:docs/human-author/answers-12-15-26.txt:21-26`, `docs/working/questions-archive.md:4660-4674`

---

## Claim 4: "2026-11-07 (questions-archive Q-255): www.google.com, www.python.org, www.cloudflare.com and github.com each got 403 through it, with no direct comparison."

**Location:** `devcontainer-config/init-firewall.sh:1256-1258`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four Hosts, the 403s and the absence of a direct column; does not establish that the cited archive entry itself names the four Hosts (it states "all four probes returned 403" and points to `docs/working/history-terminal-entries-2026-11-18.md`, which names them).
**Legibility-target:** maintainer

Raw output:

```
# docs/human-author/answers-11-7-26.txt:11-14
www.google.com   fronted=[403 <title>403 Forbidden]
www.python.org   fronted=[403 <title>403 Forbidden]
www.cloudflare.com fronted=[403 <title>403 Forbidden]
github.com       fronted=[403 <title>403 Forbidden]
```

The command's `printf '%-16s fronted=[%s]\n'` prints no `direct=` column (`answers-11-7-26.txt:10`). Archive Q-255: "the other half passed on 2026-11-07: `plugins-artifacts.gradle.org` ... (all four probes returned 403). Full record: `docs/working/history-terminal-entries-2026-11-18.md`", and that file's line 7 names the four Hosts.

**Evidence:** `docs/human-author/answers-11-7-26.txt:9-14`, `docs/working/questions-archive.md` (`### Q-255`, "Done so far"), `docs/working/history-terminal-entries-2026-11-18.md:7,15`

---

## Claim 5: "2026-12-15 (watching.md, Q-393): registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each got 403 through it against 200 direct, while plugins.gradle.org ... was served through it."

**Location:** `devcontainer-config/init-firewall.sh:1258-1261`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three refused Hosts, their direct 200s and the plugins.gradle.org 200 with a title matching direct, in both watching.md and the committed answers file; does not establish what a non-root path or another Gradle tenant would return.
**Legibility-target:** owner

```
# git show 343660d0:docs/human-author/answers-12-15-26.txt, lines 23-26 (under Q-458)
plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]
registry.npmjs.org             fronted=[403 <title>403 Forbidden] direct=[200 ]
repo.maven.apache.org          fronted=[403 <title>403 Forbidden] direct=[200 <title>Index of /]
www.cloudflare.com             fronted=[403 <title>403 Forbidden] direct=[200 <title>Cloudflare: Build for the agent era]
```

`docs/working/watching.md` `### Q-393` (under `## Closed`, line 299/301) carries the same five lines in summary form.

**Evidence:** `343660d0:docs/human-author/answers-12-15-26.txt:19-27`, `docs/working/watching.md:299-301` (`### Q-393`)

---

## Claim 6: "plugins.gradle.org, Gradle's own and itself on the profile"

**Location:** `devcontainer-config/init-firewall.sh:1260-1261`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the android profile lists plugins.gradle.org; does not establish anything about other profiles.
**Legibility-target:** maintainer

`devcontainer-config/egress/android.txt:89`: `plugins.gradle.org` (an uncommented allowlist line, directly above `plugins-artifacts.gradle.org` at :90).

**Evidence:** `devcontainer-config/egress/android.txt:89-90`

---

## Claim 7: "So it is refused for the Hosts tried; routing among the front end's own tenants is not ruled out."

**Location:** `devcontainer-config/init-firewall.sh:1261-1262`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the conclusion follows from, and does not exceed, the recorded probes (seven distinct outside Hosts refused; one own-Gradle Host served); does not establish whether any non-Gradle tenant of that front end is reachable.
**Legibility-target:** owner

Seven outside Hosts were refused across the two probes (Claims 4, 5) and the one Gradle Host tried was served (Claim 5), so a refusal limited to the Hosts tried and an open question for the front end's own tenants is the narrowest reading the records support. It matches Q-393's "Reading it": "a refusal on all four means refused for these too", and android.txt:77-79 "a front end that routes by Host among its own tenants would also have refused all four; the test does not rule that out". Note: Q-393's closure line says "The name does not front" (`docs/working/watching.md`, `### Q-393` status line) — broader than this comment; the comment is the more careful of the two, so no defect in the diff.

**Evidence:** `docs/working/watching.md` (`### Q-393`, "Reading it"), `devcontainer-config/egress/android.txt:71-83`

---

## Claim 8: other front ends' statements kept word for word ("Statements changed besides Gradle: none")

**Location:** `devcontainer-config/init-firewall.sh:1248-1254`; `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:51`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Google, lean, Maven Central, lakecache and Q-051 statements and the closing TLS-interception sentence; does not establish anything outside the RESIDUAL paragraph (the diff touches nothing else).
**Legibility-target:** maintainer

The diff's only removed lines are 1251-1253 of main; the re-added text keeps "The Maven Central, ... and release.lean-lang.org front ends refused (403); releases.lean-lang.org ignores Host; lakecache (Azure Blob) refused another account (Q-053). The two lean names were removed (Q-051)." and "Closing it needs TLS interception, which this design rules out." verbatim, inserting only "(services.gradle.org and plugins.gradle.org)" (paraphrased — no quote available because the claim is about the absence of other textual changes, checked by comparing `git diff f2e7a622...HEAD` removed and added lines).

**Evidence:** `devcontainer-config/init-firewall.sh:1248-1264`, `git diff f2e7a622...HEAD -- devcontainer-config/init-firewall.sh`

---

## Claim 9: "Brief: `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md` (at f2e7a622)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the file exists at that commit; does not check the brief's content.
**Legibility-target:** maintainer

`git cat-file -e f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md` succeeded (paraphrased — no quote available because the claim is about file existence, not a snippet).

**Evidence:** `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md`

---

## Claim 10: "Failure-pattern grep: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md` returned no lines"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that exact grep on the worktree's `docs/failure-patterns.md`; does not establish that no failure pattern is relevant under other wording.
**Legibility-target:** maintainer

Command: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md`; cwd `/workspace/.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end`; exit 1 (no match), no output; 2026-12-15 ~23:43Z (paraphrased — no quote available because the claim covers absence of output; the run printed only `grep rc=1`).

**Evidence:** `docs/failure-patterns.md` (bare path; zero matches)

---

## Claim 11: "Watch Q-393 (`docs/working/watching.md`, under `## Closed` in effect, Status ANSWERED)"; "The comment on main, ... lines 1241-1253"; "Old (main, lines 1251-1253)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:9,11,17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section placement and status of Q-393 and the line numbers on f2e7a622; does not re-verify the brief's own line references.
**Legibility-target:** maintainer

`docs/working/watching.md:299` is `## Closed` and `:301` is `### Q-393 · gradle-fronting-host-probe` with `**Status:** ANSWERED`. On f2e7a622, line 1241 is `# RESIDUAL. Same shape as the resolver's: ...` and lines 1251-1253 are the three lines the research doc quotes as Old.

**Evidence:** `docs/working/watching.md:299-303`, `f2e7a622:devcontainer-config/init-firewall.sh:1241-1253`

---

## Claim 12: "Q-045's probe loop names exactly these two Gradle SNIs; `android.txt` says the same ("the two Gradle names then listed")"; "`android.txt`: "added on 2026-10-20 (decision log #76)""

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:42-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claims 1 and 2; does not add new evidence.
**Legibility-target:** maintainer

`devcontainer-config/egress/android.txt:30`: "Gradle names then listed (services. and plugins.gradle.org)" (the phrase "the two Gradle names then listed" spans :29-30); `:62` "was added on 2026-10-20 (decision log #76)".

**Evidence:** `devcontainer-config/egress/android.txt:29-30,62`

---

## Claim 13: "Both probe commands request `https://plugins-artifacts.gradle.org/` (Q-255 in the archive; Q-393's command)" and "Q-255 archive entry ("all four fronted probes ... returned 403 Forbidden"); its command prints only `fronted=`"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:44-45`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the facts (both commands request the root path; the 2026-11-07 command prints only `fronted=`; four 403s) and where each is recorded; does not affect the init-firewall.sh comment, which cites Q-255 only for the result.
**Legibility-target:** maintainer

The facts are right, but the archive's `### Q-255` entry holds neither the command nor the quoted phrase. It says "(all four probes returned 403). Full record: `docs/working/history-terminal-entries-2026-11-18.md`". The 2026-11-07 command is in the archive under Q-214:

```
# docs/working/questions-archive.md:4674 (### Q-214)
for tgt in www.google.com www.python.org www.cloudflare.com github.com; do printf '%-16s fronted=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"; done; rm -f "$b"
```

and in `docs/working/history-terminal-entries-2026-11-18.md:15`. The phrase "all four fronted probes through plugins-artifacts.gradle.org returned 403 Forbidden" is at `history-terminal-entries-2026-11-18.md:7`. Precise version: "the Q-255 record in `history-terminal-entries-2026-11-18.md` (command and result; the archive's Q-255 summarises it)".

**Evidence:** `docs/working/questions-archive.md:4674` (`### Q-214`), `docs/working/questions-archive.md` (`### Q-255`), `docs/working/history-terminal-entries-2026-11-18.md:7,15`

---

## Claim 14: Q-393's recorded lines quoted (`registry.npmjs.org fronted=[403 Forbidden] direct=[200]` etc.) and "android.txt lists `plugins.gradle.org`"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:46-47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the quoted lines match watching.md's summary form and agree with the raw answers file at 343660d0; does not claim they are byte-identical to the raw output (watching.md drops `<title>` markers and shortens the Cloudflare title).
**Legibility-target:** maintainer

See Claim 5 for the raw lines; watching.md `### Q-393`: "registry.npmjs.org fronted=[403 Forbidden] direct=[200] / repo.maven.apache.org fronted=[403 Forbidden] direct=[200 Index of /] / www.cloudflare.com fronted=[403 Forbidden] direct=[200 Cloudflare]".

**Evidence:** `docs/working/watching.md` (`### Q-393`), `343660d0:docs/human-author/answers-12-15-26.txt:23-26`, `devcontainer-config/egress/android.txt:89`

---

## Claim 15: "plus re-wrapping (the old last line was 141 characters)"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:51`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the length of main's line 1253; does not bear on the edit's content (the point, an overlong line, holds).
**Legibility-target:** maintainer

Command: `git show f2e7a622:devcontainer-config/init-firewall.sh | python3 -c "...split(b'\n')[1252]; print(len(l), len(l.decode()))"`; cwd the worktree; exit 0; 2026-12-15 ~23:43Z; output `139 139` (bytes and characters). The line is `# refused another account (Q-053). The two lean names were removed (Q-051). Closing it needs TLS interception, which this design rules out.` Precise version: 139 characters. Resembles the logged count-misstatement family in `docs/reviews/hallucination-patterns.md:28-33`.

**Evidence:** `f2e7a622:devcontainer-config/init-firewall.sh:1253` (output printed inline above; not captured to file because this pass may not write repo files other than this report)

---

## Claim 16: "android.txt ... Left unchanged: it agrees with the probe ... It does not cite the 2026-12-15 probe"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:55`; commit fca40d32 message ("android.txt agrees already")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the DOMAIN FRONTING paragraph's agreement with both probes and the absence of any 2026-12-15 / Q-393 mention; does not check `guides/cc-isolated-usage.md`.
**Legibility-target:** owner

`devcontainer-config/egress/android.txt:73-79`: "That is a refusal for those Hosts, not for every tenant of the name's front end ... a front end that routes by Host among its own tenants would also have refused all four; the test does not rule that out." `grep -n '2026-12-15\|Q-393' devcontainer-config/egress/android.txt` returned nothing.

**Evidence:** `devcontainer-config/egress/android.txt:71-83`

---

## Claim 17: "`hooks/live-verify-gate.sh`'s comment-only check (`comment_only_diff`) passes it; `bash -n` and `test/init-firewall-rules.bats` pass"; trailer `Live-verified: no` satisfies the gate (`has_trailer`); "`cc-isolated.sh` hashes `init-firewall.sh`"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:69,75,79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook run against this exact staged diff, with and without the commit's message, plus a non-comment control; covers `bash -n` and `test/init-firewall-rules.bats` only, not the other suites that read init-firewall.sh (`test/cc-isolated-functions.bats`, `test/install-host.bats`); does not establish live-container behaviour (no rule changed).
**Legibility-target:** maintainer

Runs at 2026-12-15T23:43:45Z-23:43:51Z:
- `timeout 30 bash -n devcontainer-config/init-firewall.sh`, cwd the worktree: exit 0 (`bashn.log`).
- Hook: a `git clone --no-checkout` of the worktree into the scratch dir, `git checkout f2e7a622`, then `git checkout fca40d32 -- <the two files>` to stage the branch diff; cwd that clone; `jq -n --arg c "$CMD" '{tool_input:{command:$c}}' | timeout 30 bash hooks/live-verify-gate.sh`. Results (`hook.log`): `git commit -m "x"` (no trailer) → rc=0, because `comment_only_diff` passes the set; `git commit -F msg.txt` (the fca40d32 message) → rc=0. Control: appending a `true` line to init-firewall.sh → `git commit -m "x"` rc=2 "BLOCKED: this commit changes the cc-isolated boundary", and with `-F msg.txt` rc=0, so `has_trailer` finds `Live-verified:` in the body.
- `timeout 300 bats test/init-firewall-rules.bats`, cwd the worktree: exit 0, 102 tests, last line `ok 102 the fail-closed trap points at the launcher, never a bare devcontainer up` (`bats.log`).

`hooks/live-verify-gate.sh:208-209`: `has_trailer() { grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"; }`. `devcontainer-config/cc-isolated.sh:145-150`: `enforcement_files()` echoes `init-firewall.sh`.

**Evidence:** `hooks/live-verify-gate.sh:137-213`, `devcontainer-config/cc-isolated.sh:145-153`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc1/bashn.log`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc1/hook.log`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc1/bats.log`

---

## Claim 18: commit fca40d32 message: "Comment only; no rule or profile change." and "Live-verified: no — comment-only change, no behaviour changes; bash -n devcontainer-config/init-firewall.sh and the firewall suites pass"

**Location:** commit `fca40d32` message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the diff changes only comment lines in init-firewall.sh, touches no egress profile, and that `bash -n` and `test/init-firewall-rules.bats` pass; does not establish "the firewall suites" plural, since this pass ran one suite.
**Legibility-target:** owner

`git diff f2e7a622...HEAD --stat` lists only `devcontainer-config/init-firewall.sh | 16 ++++-` and the new research doc; every changed line in init-firewall.sh starts with `#` (confirmed mechanically by the hook's `comment_only_diff`, Claim 17). "The firewall suites" (plural) is asserted; this pass verified one of the three suites that read init-firewall.sh (Claim 17's scope). Precise version: name the suites run. Rated Mostly accurate for the unchecked plural; nothing points to a failure in the others.

**Evidence:** `git show fca40d32` (bare locator), `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/fc1/bats.log`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 13** (`docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:44-45`): the command and the quote "all four fronted probes ... returned 403 Forbidden" are not in the archive's Q-255 entry; they are in `history-terminal-entries-2026-11-18.md:7,15` (the command is also under archive Q-214, line 4674). Point the citation there.
- **Claim 15** (`docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:51`): the old line was 139 characters, not 141.
- **Claim 18** (commit fca40d32): "the firewall suites pass" — this pass confirmed `test/init-firewall-rules.bats` only; name which suites ran.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end.md, structured per the code-fact-check skill.
- Answered: every claim in the init-firewall.sh comment edit checks out against the recorded probe outputs (answers-9-23-26.txt, answers-11-7-26.txt, answers-12-15-26.txt at 343660d0, watching.md Q-393, android.txt, log row 76). The hook, `bash -n` and the main firewall bats suite were run, and they behave as the research doc says. Three Mostly-accurate findings, all in the research doc or the commit message and none in the comment: a citation that points to archive Q-255 when the text is in the history file, 141 vs 139 characters, and "suites" plural with one suite confirmed.
- Out of scope: no host probes were re-run (no egress); `test/cc-isolated-functions.bats` and `test/install-host.bats` were not run; `guides/cc-isolated-usage.md` was not checked; hallucination log not updated (no fabrication found, and this pass may write only this report).
- Escalate: none. One thing to note, which is not a defect in this diff: Q-393's closure line in watching.md says "The name does not front", which is broader than the new comment's limit clause.
