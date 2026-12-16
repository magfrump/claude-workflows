Commit: 0fc972f7

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end`)
**Scope:** branch diff `git diff f2e7a6225a6d4ead22773852ada0656a4e46ca2e...0fc972f7`: `devcontainer-config/init-firewall.sh` (RESIDUAL comment, lines 1241-1266; enclosing context 1180-1280 read), `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md`, and the four branch commit messages (fca40d32, 3921af95, 1c21e14c, 0fc972f7). `docs/reviews/` artifacts verdicted only where the research doc or commits rely on them. Final confirming pass, iteration 3, replicate r3.
**Checked:** 2026-12-15
**Total claims checked:** 20
**Summary:** 18 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The relevant logged family is test-count claims in commit messages that do not match the suites (entries at `:28`, `:30`, `:33`: "All 85 tests ... but the suites hold 97", "mode1-equiv 33 ... holds 25", "2481 ok ... holds 2435"). Claim 20 ("539 ok") was checked against that family and does not match it: the recorded run and the suites' `@test` counts both give 539.

No host probe was re-run (no egress). Every host result is checked against the owner's recorded output.

---

## Claim 1: "The Maven Central, Gradle (services.gradle.org and plugins.gradle.org) and release.lean-lang.org front ends refused (403)"

**Location:** `devcontainer-config/init-firewall.sh:1251-1252`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers that the 2026-09-23 probe's SNI list held exactly these two Gradle names and that all ten Gradle rows read fronted=403; does not establish refusal for any Host beyond the five tried or any path other than `/` (the comment's context and Q-045 both say the test used five Hosts).

The probe loop lists exactly two Gradle SNIs: `for sni in dl.google.com maven.google.com repo.maven.apache.org repo1.maven.org services.gradle.org plugins.gradle.org elan.lean-lang.org ...` (`docs/working/questions-archive.md:1346`). The raw output gives 403 on every Gradle row, for example `plugins.gradle.org               Host:www.google.com                               fronted=[403 %header{server} <title>403 Forbidden]` (`docs/human-author/answers-9-23-26.txt:228`). All ten rows at `:223-232` read `fronted=[403` (paraphrased — no quote available because the claim covers ten near-identical lines; `grep -n -i gradle` on the file returns only `:198` and `:223-232`). The archive's results table agrees: `` | `repo.maven.apache.org`, `repo1.maven.org`, `services.gradle.org`, `plugins.gradle.org`, `release.lean-lang.org` | refuses | 403 for every target | `` (`docs/working/questions-archive.md:1366`).

**Evidence:** `docs/working/questions-archive.md:1346`, `docs/working/questions-archive.md:1366-1371`, `docs/human-author/answers-9-23-26.txt:198`, `docs/human-author/answers-9-23-26.txt:223-232`

---

## Claim 2: "plugins-artifacts.gradle.org (android profile, listed 2026-10-20, after that test)"

**Location:** `devcontainer-config/init-firewall.sh:1255-1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers the listing date, the profile, and the ordering relative to the 2026-09-23 test; does not establish anything about the name's behaviour.

`# plugins-artifacts.gradle.org was added on 2026-10-20 (decision log #76), in the` (`devcontainer-config/egress/android.txt:66`), and the name is listed at `devcontainer-config/egress/android.txt:88`. Log row 76 is dated `| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org`` (`docs/decisions/log.md:99`). 2026-10-20 is after 2026-09-23, and the 2026-09-23 SNI list (Claim 1) does not hold the name.

**Evidence:** `devcontainer-config/egress/android.txt:66`, `devcontainer-config/egress/android.txt:88`, `docs/decisions/log.md:99`

---

## Claim 3: "was probed twice on the host with output on record, GET / only."

**Location:** `devcontainer-config/init-firewall.sh:1256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers that exactly two host runs of a fronting probe against the name have output on record, and that both request only `/`; does not establish that no unrecorded run happened (the Q-214 release block carried the same probe with no output pasted, which is what "with output on record" excludes).

Q-214's block carried the probe, `for tgt in www.google.com www.python.org www.cloudflare.com github.com; do printf '%-16s fronted=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"; done; rm -f "$b"` (`docs/working/questions-archive.md:4674`), but its answer says `No output was pasted, so the fronting probe's four lines and the herald probe result are not on record` (`docs/working/questions-archive.md:4665`). The two runs with output are 2026-11-07 (`docs/human-author/answers-11-7-26.txt:9-14`) and 2026-12-15 (`git show 343660d0:docs/human-author/answers-12-15-26.txt:21-26`). Both commands request `https://plugins-artifacts.gradle.org/` with curl's default method, GET (quoted at `answers-11-7-26.txt:10` and `343660d0:answers-12-15-26.txt:21`). The other files that mention the name in `docs/human-author/` hold herald's in-sandbox HEAD probes (`docs/human-author/answers-11-20-26.txt:78`, `79 plugins-artifacts.gradle.org	200`), not host fronting probes (paraphrased — no quote available because the claim covers absence: `grep -rln plugins-artifacts docs/human-author/` returns only these three files).

**Evidence:** `docs/working/questions-archive.md:4665-4674`, `docs/human-author/answers-11-7-26.txt:9-14`, `343660d0:docs/human-author/answers-12-15-26.txt:21-26`, `docs/human-author/answers-11-20-26.txt:30-31`, `docs/human-author/answers-11-20-26.txt:78`

---

## Claim 4: "2026-11-07 (Q-255; output in docs/human-author/answers-11-7-26.txt): www.google.com, www.python.org, www.cloudflare.com and github.com each got 403 through it, with no direct comparison."

**Location:** `devcontainer-config/init-firewall.sh:1257-1259`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers that the cited file holds the Q-255 command and its four 403 lines and that the command prints no direct column; does not establish the date beyond the file's name and the history record (`history-terminal-entries-2026-11-18.md:7` says "answered 2026-11-07").

The file holds it under `Q-255:` (`docs/human-author/answers-11-7-26.txt:7`):

```
# docs/human-author/answers-11-7-26.txt:10-14
for tgt in www.google.com www.python.org www.cloudflare.com github.com; do printf '%-16s fronted=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)"; done; rm -f "$b"
www.google.com   fronted=[403 <title>403 Forbidden]
www.python.org   fronted=[403 <title>403 Forbidden]
www.cloudflare.com fronted=[403 <title>403 Forbidden]
github.com       fronted=[403 <title>403 Forbidden]
```

The `printf` format prints only `fronted=[%s]`, so there is no direct comparison. The date: `Q-255: first half answered 2026-11-07 (answers-11-7-26.txt): all four fronted probes through plugins-artifacts.gradle.org returned 403 Forbidden` (`docs/working/history-terminal-entries-2026-11-18.md:7`).

**Evidence:** `docs/human-author/answers-11-7-26.txt:7-15`, `docs/working/history-terminal-entries-2026-11-18.md:7`

---

## Claim 5: "2026-12-15 (watching.md, Q-393): registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each got 403 through it against 200 direct, while plugins.gradle.org, Gradle's own and itself on the profile, was served through it."

**Location:** `devcontainer-config/init-firewall.sh:1259-1262`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers the four non-control lines of the recorded output, their presence in watching.md's Q-393, and that `plugins.gradle.org` is on the android profile; does not establish anything about paths other than `/` or Hosts not tried.

Raw output: `registry.npmjs.org             fronted=[403 <title>403 Forbidden] direct=[200 ]`, `repo.maven.apache.org          fronted=[403 <title>403 Forbidden] direct=[200 <title>Index of /]`, `www.cloudflare.com             fronted=[403 <title>403 Forbidden] direct=[200 <title>Cloudflare: Build for the agent era]`, `plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]` (`git show 343660d0:docs/human-author/answers-12-15-26.txt:23-26`, under `Q-458:` at `:19`). The watch records the same five lines: `- **2026-12-15, sent back before the release (`docs/human-author/answers-12-15-26.txt`, under Q-458):** plugins-artifacts.gradle.org fronted=[200] direct=[200] / plugins.gradle.org fronted=[200 Gradle - Plugins] direct=[200 Gradle - Plugins] / registry.npmjs.org fronted=[403 Forbidden] direct=[200] / ...` (`docs/working/watching.md:309`). `plugins.gradle.org` is on the profile at `devcontainer-config/egress/android.txt:87`.

**Evidence:** `343660d0:docs/human-author/answers-12-15-26.txt:19-26`, `docs/working/watching.md:301-312`, `devcontainer-config/egress/android.txt:87`

---

## Claim 6: "So it is refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out."

**Location:** `devcontainer-config/init-firewall.sh:1262-1264`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers both halves against the records: refused for exactly the seven distinct outside Hosts tried on the two host runs, and Host routing shown once (to `plugins.gradle.org`), so no untried Host is ruled out; does not establish, and no record establishes, refusal on any path other than `/` (the sentence leans on the "GET / only" qualifier two sentences earlier rather than restating it), or that the refused Hosts share the name's edge (recorded only as Q-393's unverified belief, and the comment does not assert it).

The outside Hosts tried are the four at `docs/human-author/answers-11-7-26.txt:11-14` plus `registry.npmjs.org` and `repo.maven.apache.org` from `343660d0:docs/human-author/answers-12-15-26.txt:24-25` (`www.cloudflare.com` appears in both): seven distinct Hosts, every one `fronted=[403`. The only non-control Host served is `plugins.gradle.org` (Claim 5). "Outside" excludes `plugins.gradle.org`, which fixes the earlier rubric finding A6 that "refused for the Hosts tried" read as covering it. Nothing records a probe of any other Host or path, so the "not ruled out" half is exactly what the records leave open. The comment states no shared-edge claim; Q-393 records it as belief only: `That the last three share a provider's edge with the name is the loop's belief, unverified in the sandbox` (`docs/working/watching.md:310`). The sentence neither overstates (it claims refusal only for Hosts tried) nor understates (it names the one demonstrated routing).

**Evidence:** `devcontainer-config/init-firewall.sh:1255-1265`, `docs/human-author/answers-11-7-26.txt:11-14`, `343660d0:docs/human-author/answers-12-15-26.txt:22-26`, `docs/working/watching.md:310-312`

---

## Claim 7: "Failure-pattern grep: `grep -inE 'fronting|residual|stale-comment|comment-claims|doc-drift|probe.*pending' docs/failure-patterns.md` returned no lines"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator
**Scope:** Covers the grep's empty result on the worktree file and on the f2e7a622 version; does not establish that no failure pattern is relevant under other keywords.

Command: `cd /workspace/.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end && grep -inE '<pattern>' docs/failure-patterns.md; git show f2e7a622:docs/failure-patterns.md | grep -inE '<pattern>'`, run 2026-12-16T00:0xZ (UTC; 2026-12-15 local). Both printed nothing, exit 1 (paraphrased — no quote available because the claim covers absence: the output was empty; transcript lines `grep rc=1`, `at-base rc=1`). The output was not saved to a file because it was empty, so no captured-output path exists.

**Evidence:** `docs/failure-patterns.md` (whole file, grep), `f2e7a622:docs/failure-patterns.md`

---

## Claim 8: "What was read" citations (Q-393 under `## Closed`; answers under Q-458, commit 343660d0; comment lines 1241-1253; Q-045 Gradle names; Q-255 "command and the one-line result are in `docs/working/history-terminal-entries-2026-11-18.md` lines 7 and 15, the raw output in `docs/human-author/answers-11-7-26.txt` lines 11-14")

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:9-13`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every locator in the list; does not establish more than locators. The one imprecision is that the Q-255 command spans history lines 14-15, not line 15 alone.

`## Closed` is at `docs/working/watching.md:299` and `### Q-393 · gradle-fronting-host-probe` at `:301`, `**Status:** ANSWERED` at `:302`. The answers sit under `Q-458:` in commit 343660d0 (`343660d0:docs/human-author/answers-12-15-26.txt:19`). On f2e7a622, `devcontainer-config/init-firewall.sh:1241` is `# RESIDUAL. Same shape as the resolver's:` and `:1253` ends `Closing it needs TLS interception, which this design rules out.` History line 7 holds the one-line result (Claim 4). The command is two lines: `b=$(mktemp); probe() { r=$(curl ...` at `docs/working/history-terminal-entries-2026-11-18.md:14` and `for tgt in ... https://plugins-artifacts.gradle.org/)"; done; rm -f "$b"` at `:15`. So "line 15" names the request line but not the `probe()` definition. Precise version: "lines 7 and 14-15". The raw-output range `answers-11-7-26.txt` 11-14 is exact (Claim 4).

**Evidence:** `docs/working/watching.md:299-302`, `343660d0:docs/human-author/answers-12-15-26.txt:19`, `f2e7a622:devcontainer-config/init-firewall.sh:1241-1253`, `docs/working/history-terminal-entries-2026-11-18.md:7`, `docs/working/history-terminal-entries-2026-11-18.md:13-16`, `docs/human-author/answers-11-7-26.txt:11-14`

---

## Claim 9: "Old (main, lines 1251-1253)" block quoting the old text

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:17-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers that the three quoted lines are f2e7a622's lines 1251-1253 byte for byte; does not cover the "New:" block (Claim 13 covers it through the word diff).

`git show f2e7a622:devcontainer-config/init-firewall.sh | sed -n 1251,1253p` prints `# third-party site. The Maven Central, Gradle and release.lean-lang.org front ends` / `# refused (403); releases.lean-lang.org ignores Host; lakecache (Azure Blob)` / `# refused another account (Q-053). The two lean names were removed (Q-051). Closing it needs TLS interception, which this design rules out.`, which matches the doc's block.

**Evidence:** `f2e7a622:devcontainer-config/init-firewall.sh:1251-1253`

---

## Claim 10: Evidence table rows "Gradle (services.gradle.org and plugins.gradle.org)", "listed 2026-10-20", "twice with output on record / GET / only", and "itself on the profile"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:49-51`, `:54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers each row's quoted source text and locator; does not re-verdict the comment clauses (Claims 1-3, 5).

The row 49 quote is `# Gradle names then listed (services. and plugins.gradle.org) answered 403 to each` (`devcontainer-config/egress/android.txt:31`, preceded by "the two" at `:30`). The row 50 quote is `added on 2026-10-20 (decision log #76)` (`android.txt:66`). Row 51 says Q-214 carried the probe without output (`docs/working/questions-archive.md:4665`, `:4674`) and the Q-255 command requests `https://plugins-artifacts.gradle.org/` (`docs/working/history-terminal-entries-2026-11-18.md:15`). Row 54 says `plugins.gradle.org` is listed (`android.txt:87`).

**Evidence:** `devcontainer-config/egress/android.txt:30-31`, `devcontainer-config/egress/android.txt:66`, `devcontainer-config/egress/android.txt:87`, `docs/working/questions-archive.md:4665-4674`, `docs/working/history-terminal-entries-2026-11-18.md:15`

---

## Claim 11: Evidence rows for 2026-11-07 (cited as answers file "because the archive's Q-255 entry only summarizes (and over-claims, 'can't be used to reach other sites')") and 2026-12-15 (Q-393's recorded lines)

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:52-53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers the quotes, locators and the over-claim characterisation; does not establish the archive entry's other statements.

Archive Q-255: `- **Done so far:** the other half passed on 2026-11-07: `plugins-artifacts.gradle.org`, the name added with the fix, can't be used to reach other sites (all four probes returned 403). Full record: `docs/working/history-terminal-entries-2026-11-18.md`.` (`docs/working/questions-archive.md:8854`). That is a summary pointing to the history file, and it over-claims against `plugins.gradle.org`'s later 200. "points there" reads as the history file, which is what it names. The four row-53 quotes match `docs/working/watching.md:309` verbatim (that line drops curl's `<title>` prefix, as the raw file at `343660d0:...:23-26` shows it).

**Evidence:** `docs/working/questions-archive.md:8846-8854`, `docs/working/history-terminal-entries-2026-11-18.md:7`, `docs/human-author/answers-11-7-26.txt:11-14`, `docs/working/watching.md:309`

---

## Claim 12: Limit-clause row and its wording history ("pass 1's security finding 1 said 'the front end's own tenants' could be read to include the refused outside Hosts (which Q-393 believes, unverified, share a provider's edge); the pass-2 fact-check (r3) found the Gradle-only rewording too narrow")

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers the quoted review findings, the edge belief's status, and the two prior wordings in history; does not re-verdict those reviews' own conclusions.

Security pass 1: `#### 1. "the front end's own tenants" is ambiguous about which tenants are refused` and `Read literally, Cloudflare's "own tenants" include `registry.npmjs.org` and `www.cloudflare.com`, which the 2026-12-15 probe shows refused.` (`docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33`, `:44`). The pass-2 r3 report, as committed in 0fc972f7, at `:425`: `the limit names only Gradle names as the open set. The records leave every untried Host and path open`. The edge belief: `docs/working/watching.md:310` (Claim 6). History: fca40d32's comment read `# tried; routing among the front end's own tenants is not ruled out.` and 1c21e14c's read `# tried; routing to other names that front end serves for Gradle, as it did for` (from `git show <commit>:devcontainer-config/init-firewall.sh`, lines 1262-1263).

**Evidence:** `docs/reviews/security-review-2026-12-15-firewall-residual-gradle.md:33-44`, `0fc972f7:docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end-r3.md:146-153`, `0fc972f7:docs/reviews/code-fact-check-report-2026-12-15-docs-firewall-residual-gradle-front-end-r3.md:425`, `fca40d32:devcontainer-config/init-firewall.sh:1262-1263`, `1c21e14c:devcontainer-config/init-firewall.sh:1262-1264`

---

## Claim 13: "Statements changed besides Gradle: none. The Maven Central, Google, lean and lakecache statements are kept word for word; ... plus re-wrapping (the old last line was 139 characters)." (and the pre-mortem's "the diff is comment lines only")

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:57`, `:79`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator
**Scope:** Covers the word diff of the whole init-firewall.sh change, the absence of non-comment changed lines, `bash -n`, and the old line length; does not establish the gate's acceptance (that was recorded by earlier passes, rubric verification row, and not re-run here).

Commands in cwd `/workspace/.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end`, 2026-12-16T00:0xZ: `git diff --word-diff=plain f2e7a622...0fc972f7 -- devcontainer-config/init-firewall.sh` shows insertions only (`{+(services.gradle.org and+}`, `{+# plugins.gradle.org)+}`, the new sentences, and `#` re-wrap markers). The only deletions are three `[-#-]` re-wrap markers. Every Maven Central, Google, lean and lakecache word survives in order. `git diff ... | grep '^[-+][^-+]' | grep -v '^[-+]#'` printed nothing, and `bash -n devcontainer-config/init-firewall.sh` exited 0. `git show f2e7a622:devcontainer-config/init-firewall.sh | sed -n 1253p | awk '{print length($0)}'` printed `139`. The output is in this session's transcript only (paraphrased — no quote available because the full word diff is reproduced above in its essential tokens; no captured file was written for these read-only git commands).

**Evidence:** `devcontainer-config/init-firewall.sh:1248-1265`, `f2e7a622:devcontainer-config/init-firewall.sh:1248-1253`

---

## Claim 14: "android.txt ... Left unchanged: it agrees with the probe. Its DOMAIN FRONTING paragraph states the 2026-11-07 result as 'a refusal for those Hosts, not for every tenant of the name's front end' ... It does not cite the 2026-12-15 probe"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers the quote, the paraphrase of the not-ruled-out sentence, the absence of a 2026-12-15 citation, and that the branch leaves android.txt untouched; does not decide whether Q-393's reading rule obliges an android.txt change (Claim 17).

`# Hosts, not for every tenant of the name's front end (Q-045 says the same of its` (`devcontainer-config/egress/android.txt:78`, after `That is a refusal for those` at `:77`), and `# by that front end, so a front end that routes by Host among its own tenants would` / `# also have refused all four; the test does not rule that out.` (`:80-81`). `grep -n "2026-12-15\|Q-393" devcontainer-config/egress/android.txt` returns nothing, and `git diff --name-only f2e7a622...0fc972f7 -- devcontainer-config/egress` is empty (paraphrased — no quote available because the claim covers absence: both commands printed nothing).

**Evidence:** `devcontainer-config/egress/android.txt:73-86`

---

## Claim 15: Pre-mortem guards: "`hooks/live-verify-gate.sh`'s comment-only check (`comment_only_diff`)"; item 2's quoted limit clause; "`cc-isolated.sh` hashes `init-firewall.sh`"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:79-81`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers that the gate function exists and gates the `Live-verified` requirement, that item 2's quote matches the current comment, and that init-firewall.sh is on the hashed enforcement list; does not trace `compute_manifest` end to end or re-run the gate.

`comment_only_diff() {` (`hooks/live-verify-gate.sh:137`), used as `if [ -n "$boundary_touched" ] && ! comment_only_diff "$boundary_touched"; then need+=("Live-verified"); fi` (`:195`). The item 2 quote "refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out" matches `devcontainer-config/init-firewall.sh:1262-1264` word for word across the line breaks, which fixes rubric A4's stale-quote finding. `enforcement_files()` emits `echo "init-firewall.sh"` (`devcontainer-config/cc-isolated.sh:145-150`) under the comment `# or define the boundary. Keep this list and host_tool_files (below) in step with` (`:135`) (excerpt ends :150; enclosing enforcement_files() continues to :167 — read).

**Evidence:** `hooks/live-verify-gate.sh:137`, `hooks/live-verify-gate.sh:195-196`, `devcontainer-config/init-firewall.sh:1262-1264`, `devcontainer-config/cc-isolated.sh:135-167`

---

## Claim 16: "For the dev cycle" item 1: watching.md Q-393's closure line "says 'The name does not front', broader than its own recorded lines, which show `plugins.gradle.org` served"; archive Q-255 "can't be used to reach other sites"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers both quotes and the contradiction with the recorded `plugins.gradle.org` line, plus the brief's ban on editing watching.md; does not decide what the corrected wording should be.

`... The name does not front: registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com each read fronted=[403 Forbidden] against a direct=[200]; the control plugins-artifacts.gradle.org read 200 both ways.` (`docs/working/watching.md:303`). The same entry records `plugins.gradle.org fronted=[200 Gradle - Plugins] direct=[200 Gradle - Plugins]` (`:309`). The archive's Q-255 quote is at `docs/working/questions-archive.md:8854` (Claim 11). The brief excludes `` Editing `docs/roadmap.md`, the questions files, `docs/working/watching.md` `` (`f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:35`).

**Evidence:** `docs/working/watching.md:303`, `docs/working/watching.md:309`, `docs/working/questions-archive.md:8854`, `f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:35`

---

## Claim 17: "For the dev cycle" item 2: Q-393's reading rule quote; guide lines 1128-1135 list the name under "Refuses (403) or ignores Host"; brief puts the guide out of scope; "AC3 asks for an `android.txt` correction only on disagreement"

**Location:** `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:89`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers the reading-rule quote, the guide locator and content, the brief's scope lines and AC3, and the final-pass security F1 source; does not settle whether the rule's "must say so" applies (the item routes that to the cycle).

`On the other four, a `fronted=` that matches that line's `direct=` means the name fronts, and the profile and guide must say so` (`docs/working/watching.md:310`). The guide reads `- **Refuses (403) or ignores Host:** `repo.maven.apache.org`,` (`guides/cc-isolated-usage.md:1128`), continuing `` `release.lean-lang.org`; `plugins-artifacts.gradle.org` (added to `android` `` (`:1130`) through `:1135`. The brief: `` - `guides/cc-isolated-usage.md`: the watch found the name does not front, so no guide change is due. `` (`f2e7a622:docs/working/briefs/...:33`, under `## Out of scope`) and AC3 `3. If `devcontainer-config/egress/android.txt`'s comment on this name disagrees with the probe, correct it in the same change; if it already agrees, leave it and say so in the research doc.` (`:18`). Final security F1: `#### F1. Records still classify plugins-artifacts.gradle.org as refusing Host routing, though Q-393's own reading rule says it fronts` (`docs/reviews/security-review-2026-12-15-firewall-residual-gradle-final.md:27`).

**Evidence:** `docs/working/watching.md:310`, `guides/cc-isolated-usage.md:1128-1135`, `f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:18`, `f2e7a622:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:31-35`, `docs/reviews/security-review-2026-12-15-firewall-residual-gradle-final.md:27`

---

## Claim 18: Commit fca40d32: "Name the 2026-09-23 Gradle hosts and add the 2026-11-07 (Q-255) and 2026-12-15 (Q-393) host probes ... Comment only; no rule or profile change. android.txt agrees already." and trailer "bash -n devcontainer-config/init-firewall.sh and the firewall suites pass"

**Location:** commit `fca40d32` message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the content claims against fca40d32's own diff (comment and research doc only) and that the firewall suites pass on its code; does not establish that the full suite set was run at fca40d32 (the run on record is at 1c21e14c, and pass 1 confirmed only `test/init-firewall-rules.bats` there, rubric A3).

`git show --stat fca40d32` lists only `devcontainer-config/init-firewall.sh | 16 ++++-` and the research doc (paraphrased — no quote available because the claim is about the file list of a commit, not a snippet). The limit it describes ("own-tenant routing not ruled out") matches fca40d32's comment text `routing among the front end's own tenants is not ruled out` (`fca40d32:devcontainer-config/init-firewall.sh:1263`). Later commits replaced that text, so the message is accurate for its own commit. The trailer's "the firewall suites pass" is backed by the 1c21e14c run (Claim 20). init-firewall.sh's non-comment lines are the same at both commits, so the result carries over by reasoning, but no run at fca40d32 is on record. Rubric `A3` records this and marks it `Fixed: the full set of` suites run later (`docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md:23`).

**Evidence:** `fca40d32:devcontainer-config/init-firewall.sh:1255-1264`, `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md:23`

---

## Claim 19: Commit 3921af95: "the Q-255 command and result quote are in history-terminal-entries-2026-11-18.md and answers-11-7-26.txt, not the archive entry; the old comment line was 139 characters, not 141." Notes: "research doc only."

**Location:** commit `3921af95` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator
**Scope:** Covers the factual corrections and the file list; does not re-verdict pass 1's report.

`git show 3921af95` touches only `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md` (`8 ++++----`), and its diff changes `141` to `139` and re-points the citations (paraphrased — no quote available because the claim covers a commit's file list). The 139 is confirmed by execution (Claim 13). The archive's Q-255 entry holds no command or 403 quote, only the summary at `docs/working/questions-archive.md:8854`, while the command and result are at `history-terminal-entries-2026-11-18.md:7`, `:14-15` and `answers-11-7-26.txt:9-14` (Claims 4, 8).

**Evidence:** `docs/working/questions-archive.md:8846-8878`, `docs/working/history-terminal-entries-2026-11-18.md:7-16`, `docs/human-author/answers-11-7-26.txt:9-14`

---

## Claim 20: Commits 1c21e14c and 0fc972f7: 1c21e14c "Name what the evidence supports: other names that front end serves for Gradle ... routes the watching.md Q-393 closure-line wording to the cycle"; 0fc972f7 "cite the raw 2026-11-07 output, say 'twice with output on record', and state the limit as ...; Research doc: stale pre-mortem quote, the edge belief marked unverified, a second 'For the dev cycle' item ... Adds the pass-2 reports and rubric." Trailer: "bash -n passes and the six firewall-related suites pass (539 ok at 1c21e14c)"

**Location:** commits `1c21e14c`, `0fc972f7` messages
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator
**Scope:** Covers each described change against the commits' diffs, and the 539-ok six-suite record at 1c21e14c, plus a spot-check of `test/init-firewall-rules.bats` at 0fc972f7; does not re-run the other five suites at 0fc972f7. "Firewall-related" is loose for `questions-doc.bats` and `live-verify-gate.bats`, which test the records and the gate rather than the firewall.

1c21e14c's comment reads `# tried; routing to other names that front end serves for Gradle, as it did for` (`1c21e14c:devcontainer-config/init-firewall.sh:1263`), and its research doc gains `## For the dev cycle` / `1. `docs/working/watching.md`, Q-393's closure line, says "The name does not front"` (`1c21e14c:docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:85-87`). 0fc972f7's comment carries `2026-11-07 (Q-255; output in docs/human-author/answers-11-7-26.txt):`, `with output on record` and the new limit (`devcontainer-config/init-firewall.sh:1256-1264`). Its research doc has the current pre-mortem quote (Claim 15), `which Q-393 believes, unverified, share a provider's edge` (`:55`) and item 2 (`:89`). Its stat adds the `-r1`/`-r2`/`-r3` reports and `security-review-...-final.md` and modifies the rubric (paraphrased — no quote available because the claim covers a commit's file list, from `git show --stat 0fc972f7`).

Test record: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/bats-final.txt` opens `1..539`, holds 539 `^ok ` lines and 0 `^not ok`, and `bats-final.rc` reads `rc=0`. `final-head.txt` reads `1c21e14c`. Mapping the record's test names to files gives `cc-isolated-functions.bats` (213 `@test`), `init-firewall-rules.bats` (102), `install-host.bats` (105), `questions-doc.bats` (60), `hooks/live-verify-gate.bats` (45) and `scripts/dev-cycle-runtime-log.bats` (14). That is six suites, and `python3 -c 'print(213+102+105+60+45+14)'` printed `539`. Spot-check: `timeout 300 bats test/init-firewall-rules.bats` in cwd `/workspace/.worktrees/wt-2026-12-15-firewall-residual-gradle-front-end` at HEAD `0fc972f7`, started 2026-12-16T00:03:30Z and finished 00:04:15Z, exit 0, `1..102`, 102 ok, 0 not ok. This does not match the logged test-count hallucination family (`docs/reviews/hallucination-patterns.md:28`, `:30`, `:33`).

**Evidence:** `1c21e14c:devcontainer-config/init-firewall.sh:1262-1264`, `devcontainer-config/init-firewall.sh:1255-1265`, `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:55-89`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/bats-final.txt`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/bats-final.rc`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/p3-r3/init-firewall-rules.txt`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-firewall-residual-gradle-front-end/p3-r3/init-firewall-rules.rc`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md:13`): the Q-255 command spans `history-terminal-entries-2026-11-18.md` lines 14-15, not line 15 alone. Precise version: "lines 7 and 14-15". Optional.
- **Claim 18** (commit `fca40d32`): "the firewall suites pass" was recorded at 1c21e14c, not at fca40d32, and carries over by reasoning only. Already recorded as rubric A3; nothing to fix in a merged history.

### Unverifiable
(none)

No Incorrect verdict, so nothing is added to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to the path named at the end of this prompt, structured per the code-fact-check skill.
- Answered: all eight focus areas. (1) Q-045's Gradle names were exactly services. and plugins.gradle.org, all 403 (Claim 1). (2) Listed 2026-10-20, after the test (Claim 2). (3) Twice with output on record, GET / only (Claim 3). (4) answers-11-7-26.txt holds the four 403s and the command shows no direct column (Claim 4). (5) The 2026-12-15 lines match the raw file and the watch (Claim 5). (6) The limit sentence neither overstates nor understates; it leaves the path limit to the earlier "GET / only" and asserts no shared edge (Claim 6). (7) Research doc table, wording history, pre-mortem quote, both dev-cycle items, 139, word for word and the grep: verified, with one locator nit (Claims 7-17). (8) All four commit messages, including 539 ok across six suites at 1c21e14c, with init-firewall-rules.bats re-run green at 0fc972f7 (Claims 18-20).
- Out of scope: re-running any host probe (no egress); whether Q-393's reading rule obliges guide or android.txt changes (routed to the cycle by the research doc); verdicting the docs/reviews artifacts beyond the passages relied on.
- Escalate: none for merge. The records follow-ups already routed (watching.md:303 and archive Q-255 over-claims; guide:1128-1135 vs Q-393's reading rule) stay with the dev cycle.
