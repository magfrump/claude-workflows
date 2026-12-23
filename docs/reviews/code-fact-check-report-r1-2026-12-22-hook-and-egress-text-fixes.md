# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-hook-and-egress-text-fixes
**Scope:** `git diff main...HEAD` (merge base b800499c, tip e5efe1ef), without docs/reviews/, plus the commit messages
**Commit:** e5efe1ef
**Checked:** 2026-12-22 (2026-12-23T02:2x UTC)
**Total claims checked:** 18
**Summary:** 17 verified, 0 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**What ran.** All commands ran in the worktree above, under `timeout`. The logs are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-hook-and-egress-text-fixes/f1/` (L below).

| ID | Command | Exit | Start (UTC) | Log |
|---|---|---|---|---|
| E1 | `bats --jobs 8 test/auto-approve-allowed-commands.bats` (48 of 48 ok) | 0 | 02:23:10 | `L/aa-full.log` |
| E2 | `bats test/link-claude-home-wiring.bats` | 0 | 02:22:37 | `L/wiring.log` |
| E3 | `bats -f android test/cc-isolated-functions.bats` (4 of 4) | 0 | just after E2 | `L/android.log` |
| E4 | `bats -f comment test/hooks/live-verify-gate.bats` (13 of 13) | 0 | just after E3 | `L/gate.log` |
| E5 | The research doc's two hash pipelines, on `git show main:<file>` and `git show HEAD:<file>` | not recorded | about 02:22 | none; output quoted in claims 2 and 17 |

**Limits**
- **Refused probe:** a write guard refused my own hook probe (scratch HOME with settings fixtures). I did not work around it. Runtime evidence for the hook is the repo's own suite (E1) plus a full read of the hook.
- **Hallucination log:** I compared the claims with the entries in `docs/reviews/hallucination-patterns.md` (long entries read only in part). None matched.

---

## Claim 1: "SNI plugins-artifacts.gradle.org routes by Host to Gradle's own plugin portal: with Host plugins.gradle.org it served that portal on 2026-12-15 ... listed below in its own right, so this adds no reach"

**Location:** `devcontainer-config/egress/android.txt:73-77`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded `GET /` result and the profile listing; does not establish other paths, today's behavior, or routing to other Gradle sites.
**Legibility-target:** for-orchestrator-synthesis

The name's own Host returned no title, while the other Host returned the portal's title, both through the name and directly. The profile lists `plugins.gradle.org`, and Q-393 resolves, with a dated correction that agrees.

**Evidence:** `docs/human-author/answers-12-15-26.txt:22-23` "`plugins-artifacts.gradle.org   fronted=[200 ] direct=[200 ]`" / "`plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]`"; `docs/working/watching.md:408-420`

## Claim 2: Each outside Host got 403 on the two dates; "no direct comparison" (2026-11-07); "each of which answered 200 directly" (2026-12-15); "GET / only"; the allowed names are unchanged

**Location:** `devcontainer-config/egress/android.txt:73-81`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all seven Host results, the request path and the profile's name set; does not establish refusal of untried Hosts or paths.
**Legibility-target:** for-orchestrator-synthesis

- **2026-11-07:** the four Hosts got 403, and the command has no direct column.
- **2026-12-15:** the three Hosts got 403 through the name and 200 directly.
- **Request path:** both commands request only `/`.
- **Names:** E5 gives `b2833367eed3...` for main and HEAD. E3's "adds exactly its seven names" passes.

**Evidence:** `docs/human-author/answers-11-7-26.txt:10-14` "`www.google.com   fronted=[403 <title>403 Forbidden]`" (the other three match); `docs/human-author/answers-12-15-26.txt:24-26` "`registry.npmjs.org             fronted=[403 <title>403 Forbidden] direct=[200 ]`" (the other two are also 403 against 200); `L/android.log`

## Claim 3: The 2026-11-20 addresses, and "plugins.gradle.org got 403 in a similar test on 2026-09-23 (Q-045: five Hosts, each with a direct comparison)"

**Location:** `devcontainer-config/egress/android.txt:82-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded addresses and the five Q-045 lines; does not establish current DNS answers.
**Legibility-target:** for-orchestrator-synthesis

All three names appear at 104.16.72.101 and 104.16.73.101. The five `plugins.gradle.org` rows are all 403, each with a direct column.

**Evidence:** `docs/human-author/answers-11-20-26.txt:30-33,44-45` "`40 plugins-artifacts.gradle.org 104.16.72.101:443`"; `docs/human-author/answers-9-23-26.txt:228-232`

## Claim 4: The profile and guide agree with the RESIDUAL comment in init-firewall.sh

**Location:** `devcontainer-config/egress/android.txt:73-86`, `guides/cc-isolated-usage.md:1128-1139`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Hosts, dates, statuses and stated limits; does not re-verify the older Google and lean results.
**Legibility-target:** for-orchestrator-synthesis

All three texts give the same seven results and the same limit on untried Hosts.

**Evidence:** `devcontainer-config/init-firewall.sh`, RESIDUAL block: "`through it against 200 direct, while plugins.gradle.org, Gradle's own and`" / "`itself on the profile, was served through it. So it is refused for the`" / "`outside Hosts tried; routing to Hosts not tried, as it routed`"

## Claim 5: "It emits only `allow` or nothing, and it leaves deny rules to Claude Code"

**Location:** `guides/bare-host-hook-wiring.md:217-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's only decision output and its handling of deny strings; does not establish Claude Code's own precedence, which rests on host test Q-082.
**Legibility-target:** for-orchestrator-synthesis

`main` has one decision `echo`, and it says `allow`. No deny string is matched against a command. The Q-092 test passes in E1. The next paragraph of the guide states the one `Edit` exception.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`, `main`: "`echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}'`"; `L/aa-full.log`

## Claim 6: "The hook does read whether an `Edit` deny rule exists, only to approve less"

**Location:** `guides/bare-host-hook-wiring.md:222`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flow from settings file to `EDIT_DENY` to refusal; does not cover Edit denies in managed or `--settings` files, which the header says are not read. The guide does not mention that the hook also assumes a deny when the session's folder is unknown.
**Legibility-target:** for-orchestrator-synthesis

`EDIT_DENY` is used once, as `$edit_deny` in `SHAPE_FILTER`, and that use yields a refusal reason. E1 tests 45-47 pass.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`: "`(select(any((.deny // [])[]; type == "string" and test("^Edit(\\(|$)"))) | "E")`"; "`E) EDIT_DENY=true ;;`"; "`elif $edit_deny and any($calls[]; writer)`" (excerpt ends inside SHAPE_FILTER; remainder read)

## Claim 7: "with one, it does not approve a write by the commands it knows as writers (`cp`, `mv`, `sed -i` and a few more) when it cannot be sure of the target"

**Location:** `guides/bare-host-hook-wiring.md:222-224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cp, mv, install, ln, tee and `sed -i`, with an unresolved argument or beside a non-literal `cd` or `cd -`; does not cover other writers, or a literal path that resolves elsewhere through a symlink.
**Legibility-target:** for-orchestrator-synthesis

"A few more" is install, ln and tee. The code refuses on any non-literal argument, not only the target. The guide's wording is a summary and sends readers to the header for "the exact rule". E1 test 45 covers all six writers, `cd $D` and `cd -`. Test 46 shows literal writes are still approved.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`: "`($n | IN("cp","mv","install","ln","tee"))`" / "`or ($n == "sed" and any(words; lit_word | test("^-([^-efl]*[iI]|-i)")))`"; "`or (cmd_name == "cd" and any(words; unresolved or lit_word == "-"))`"; `test/auto-approve-allowed-commands.bats:685-710`

## Claim 8: The WRITE TARGETS section "has the exact rule and the writes that an `Edit` deny may still not stop"; the other named sections say what is left on deny rules

**Location:** `guides/bare-host-hook-wiring.md:224-228`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that all four named header sections exist and hold the described content; does not re-measure the 2.1.354 results they cite.
**Legibility-target:** for-orchestrator-synthesis

The section states the rule and then lists residuals. PROJECT RULES NEED TRUST, DENY RULES ARE CLAUDE CODE'S and FAILS CLOSED also exist, and the last two carry RESIDUAL text on deny rules.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`, header: "`# WRITE TARGETS. Edit(PATH) deny rules also stop Bash writes to PATH where`"; "`# glob decides the name written). RESIDUALS: other writers (dd, rsync, rm,`"

## Claim 9: "does not approve from a project's allow rules in a workspace you have not trusted in Claude Code"

**Location:** `guides/bare-host-hook-wiring.md:226-227`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers project `settings.json` and `settings.local.json`; does not say that a trusted workspace always counts (the header lists narrower cases), and global allow rules still approve in an untrusted workspace.
**Legibility-target:** for-orchestrator-synthesis

Both project files default to `deny-only`, and only the trusted branch raises them. E1 tests 38-40, 42 and 43 pass.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`, `settings_files`: "`shared=deny-only user_local=deny-only`"; "`&& workspace_trusted "$key"; then`"; "`[[ "$root" == "$pdir" ]] && shared=allow`" (function read whole)

## Claim 10: Usage guide: the Gradle bullet's facts, "added to `android` on 2026-10-20", "already on the `android` profile"

**Location:** `guides/cc-isolated-usage.md:1128-1139`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each Host, date, status and reference in the bullet; does not establish behavior beyond `GET /` on those dates.
**Legibility-target:** for-orchestrator-synthesis

The facts are the same as in claims 1 and 2. Decision-log row 76 is dated 2026-10-20 and gives the redirect reason. Archive entry Q-255 records the 2026-11-07 result and links the full record.

**Evidence:** `docs/decisions/log.md:99` "`| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org``"; `docs/working/questions-archive.md`, Q-255: "`all four probes returned 403`"; plus the claim 1 and 2 sources

## Claim 11: "(five on 2026-09-23, four on 2026-11-07, three on 2026-12-15)", and the remaining "Refuses (403) or ignores Host" list

**Location:** `guides/cc-isolated-usage.md:1140-1152`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts of Hosts and the list after the Gradle name moved out; does not establish current front-end behavior.
**Legibility-target:** for-orchestrator-synthesis

Three is the number of Hosts refused on 2026-12-15, which is what the sentence counts. The remaining names match Q-045's table. I found no sentence in this section that the edit made false.

**Evidence:** `docs/working/questions-archive.md`, Q-045 table: "`| `repo.maven.apache.org`, `repo1.maven.org`, `services.gradle.org`, `plugins.gradle.org`, `release.lean-lang.org` | refuses | 403 for every target |`"

## Claim 12: "so that hook does not apply Bash deny rules (Q-092)"; the file parses; `hooks` and `permissions` are unchanged

**Location:** `hooks/wiring.json:48-52`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Bash deny strings and the parsed content outside `_comment`; does not cover the untouched comment lines above.
**Legibility-target:** for-orchestrator-synthesis

E5 gives `a7c719226ec4...` for main and HEAD, so the file parses and nothing outside `_comment` changed. E2 passes. In E1, the hook still approves commands that match Bash deny rules.

**Evidence:** `test/auto-approve-allowed-commands.bats:188-199` "`jq -n '{permissions:{deny:["Bash(*.credentials.json*)","Bash"]}}'`" followed by "`approved`"; `L/wiring.log`, `L/aa-full.log`

## Claim 13: Research doc, "What the sources say": all five table rows and the Gradle paragraph

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:9-22`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named symbol and what it does, and the two raw outputs; does not claim the rows list every condition in the hook.
**Legibility-target:** for-orchestrator-synthesis

Every symbol exists and behaves as stated, including `assume-edit-deny` for an unknown trust folder. The deny array is shape-checked for type and NULs, and no Bash deny string becomes a record.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`: "`if [[ -z "$key" ]]; then printf '%s\0' assume-edit-deny ""; fi`"; plus the claim 1, 2, 6, 7 and 9 sources

## Claim 14: Research doc: "dispatched at b800499c"; the narrowing 54f4eb4c and the init-firewall.sh fix are "already on main"; FP-073; the brief and rubric paths

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:4-7,25-27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers hashes, ancestry and path existence; does not cover the quality of the review the rubric records.
**Legibility-target:** for-orchestrator-synthesis

`git merge-base main HEAD` is b800499c. Both 54f4eb4c and 0fc972f7d are ancestors of main. Both paths exist.

**Evidence:** `docs/failure-patterns.md:215` "`**FP-073** 2026-07-30 symptom:guard-defers-to-deny-rules-that-were-never-wired`"

## Claim 15: Research doc: the live-verify gate matches the android profile but not `hooks/wiring.json`, passes a comment-only diff with no trailer, misses commits from another checkout, and its header asks for the trailer on every such commit

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's pattern, comment-only escape and stated limits; does not replay the gate against this branch's actual commits.
**Legibility-target:** for-orchestrator-synthesis

E4 passes, including "a comment-only edit to an egress list passes without a trailer". From another checkout, the gate judges that checkout's own index, which fits "does not see".

**Evidence:** `hooks/live-verify-gate.sh`: "`enforcement='^devcontainer-config/(Dockerfile|...|install\.sh$|egress/)'`" (middle elided; whole script read); header: "`write the trailer on every commit`" / "`that changes a gated file`"; `L/gate.log`

## Claim 16: Research doc, "For the dev cycle": the three items, and README, hook header and init-firewall.sh "already right"

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:57-63`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the three quoted items and the three "already right" files; my own search of guides, skills, tests, README and decisions found no further stale current text, but a pattern search cannot prove there is none.
**Legibility-target:** for-orchestrator-synthesis

- **Item 1:** the test name matches exactly, and its deny rules are Bash only.
- **Item 2:** row 76 still has both quoted statements.
- **Item 3:** the Q-393 closing line is as quoted, and the correction sits lower in the entry.

**Evidence:** `test/auto-approve-allowed-commands.bats:188`; `docs/decisions/log.md:99` "`A probe with a direct comparison is the open watch Q-393`"; `docs/working/watching.md:410` "`The name does not front:`"; `README.md:163` "`when an `Edit(...)` deny rule exists, gives no answer for a file write whose arguments are not all literal`"

## Claim 17: Commit messages 4f3af792, a720d781, d155b96d: what changed and since when, the hashes, "Size: 61" and "Size: 70 code lines against main"

**Location:** commits 4f3af792, a720d781, d155b96d
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the factual statements and counts; does not judge "likeliest untried case", which is opinion.
**Legibility-target:** for-orchestrator-synthesis

- **"Since 54f4eb4c":** the hook at 54f4eb4c^1 has no `EDIT_DENY` or `workspace_trusted`; at 54f4eb4c, 6 lines match.
- **Sizes:** `git diff --numstat main...<commit>` without `docs/` gives 9+9+11+3+15+8+3+3 = 61 and 14+14+9+3+16+8+3+3 = 70.
- **d155b96d's account of the older guide text:** it matches that commit's removed lines.
- **`b2833367eed3`:** it matches E5.

**Evidence:** `git show d155b96d -- guides/bare-host-hook-wiring.md`: "`-  Bash writes: other writers get through, and so do an allow-listed `install` or`" / "`-  `ln -sf` onto a literal path (Claude Code 2.1.354).`"

## Claim 18: "Drift check over the fix commit: three "unverified claim" findings, each checked against its source and correct."

**Location:** commit b025acdd
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the drift check's run and count can be confirmed; does not cast doubt on the underlying statements, which I found correct.
**Legibility-target:** for-orchestrator-synthesis

The rubric now summarizes three items for 4f3af792..a720d781 and says each was checked. All three hold on my own reading: the row 76 and Q-393 statements, the 2.1.354 header statement, and `/` only. I found no raw tool output on the branch, and re-running the tool needs a live `claude`, which this review forbids. The rubric already tracks this as C6. No text change is needed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-hook-and-egress-text-fixes.md`, row C6: "`b025acdd's message cites a drift check with no output on record`"

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
- **Claim 18** (commit b025acdd): the drift check's raw output is not on the branch. Confirming it needs that output or a live re-run. It does not affect the four texts.

## Goal-Alignment Note

- **Success criterion restated:** a claim-by-claim report in the code-fact-check format, returned in the final message.
- **Answered:** all five listed areas. The four corrected texts match the hook code and the raw probe outputs. Nothing that runs changed: the parsed wiring, the profile's names, the hook, the gate and `init-firewall.sh` are all the same as main.
- **Out of scope:** code quality, the records in `docs/reviews/`, and re-measuring Claude Code or the Gradle front end (no network, no live `claude`).
- **Escalate:** nothing blocks the merge. The three leftovers in the research doc (a test name, log row 76, the Q-393 closing line) are real and sit outside this branch's allowed paths.
