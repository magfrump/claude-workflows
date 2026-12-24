# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-hook-and-egress-text-fixes (branch docs/hook-and-egress-text-fixes)
**Scope:** `git diff main...HEAD` at e5efe1ef, full branch without docs/reviews/, plus the commit messages; final confirming pass
**Checked:** 2026-12-22
**Commit:** e5efe1ef
**Replication:** k=3
**Total claims checked:** 19
**Summary:** 17 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Merged most-severe-wins from the three replicate reports (`code-fact-check-report-r1-2026-12-22-hook-and-egress-text-fixes.md`, `-r2-`, `-r3-`), which hold the full evidence. Claims follow replicate 1's list; replicate 1's claim 14 is split in two (14 and 15) because replicate 2 judged the failure-pattern line alone. E1 to E5 are replicate 1's commands, listed in its report. A write guard refused each replicate's own hook fixture; none worked around it, so hook behaviour rests on the code and the repo's bats suites.

---

## Claim 1: "SNI plugins-artifacts.gradle.org routes by Host to Gradle's own plugin portal: with Host plugins.gradle.org it served that portal on 2026-12-15 ... listed below in its own right, so this adds no reach"

**Location:** `devcontainer-config/egress/android.txt:73-77`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded `GET /` result and the profile listing; does not establish other paths, today's behavior, or routing to other Gradle sites.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish body identity beyond the title" · r3: "does not establish body identity, other paths, or present-day behaviour"

The name's own Host returned no title, while the other Host returned the portal's title, both through the name and directly. The profile lists `plugins.gradle.org`, and Q-393 resolves, with a dated correction that agrees.

**Evidence:** `docs/human-author/answers-12-15-26.txt:22-23` "`plugins-artifacts.gradle.org   fronted=[200 ] direct=[200 ]`" / "`plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]`"; `docs/working/watching.md:408-420`

---

## Claim 2: Each outside Host got 403 on the two dates; "no direct comparison" (2026-11-07); "each of which answered 200 directly" (2026-12-15); "GET / only"; the allowed names are unchanged

**Location:** `devcontainer-config/egress/android.txt:73-81`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all seven Host results, the request path and the profile's name set; does not establish refusal of untried Hosts or paths.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: other paths and untried Hosts not covered

- **2026-11-07:** the four Hosts got 403, and the command has no direct column.
- **2026-12-15:** the three Hosts got 403 through the name and 200 directly.
- **Request path:** both commands request only `/`.
- **Names:** E5 gives `b2833367eed3...` for main and HEAD. E3's "adds exactly its seven names" passes.

**Evidence:** `docs/human-author/answers-11-7-26.txt:10-14` "`www.google.com   fronted=[403 <title>403 Forbidden]`" (the other three match); `docs/human-author/answers-12-15-26.txt:24-26` "`registry.npmjs.org             fronted=[403 <title>403 Forbidden] direct=[200 ]`" (the other two are also 403 against 200); `L/android.log`

---

## Claim 3: The 2026-11-20 addresses, and "plugins.gradle.org got 403 in a similar test on 2026-09-23 (Q-045: five Hosts, each with a direct comparison)"

**Location:** `devcontainer-config/egress/android.txt:82-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded addresses and the five Q-045 lines; does not establish current DNS answers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: does not establish a shared Host policy (the text says so)

All three names appear at 104.16.72.101 and 104.16.73.101. The five `plugins.gradle.org` rows are all 403, each with a direct column.

**Evidence:** `docs/human-author/answers-11-20-26.txt:30-33,44-45` "`40 plugins-artifacts.gradle.org 104.16.72.101:443`"; `docs/human-author/answers-9-23-26.txt:228-232`

---

## Claim 4: The profile and guide agree with the RESIDUAL comment in init-firewall.sh

**Location:** `devcontainer-config/egress/android.txt:73-86`, `guides/cc-isolated-usage.md:1128-1139`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Hosts, dates, statuses and stated limits; does not re-verify the older Google and lean results.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: watch Q-393's own closing line is not consistent with its correction (claim 17)

All three texts give the same seven results and the same limit on untried Hosts.

**Evidence:** `devcontainer-config/init-firewall.sh`, RESIDUAL block: "`through it against 200 direct, while plugins.gradle.org, Gradle's own and`" / "`itself on the profile, was served through it. So it is refused for the`" / "`outside Hosts tried; routing to Hosts not tried, as it routed`"

---

## Claim 5: "It emits only `allow` or nothing, and it leaves deny rules to Claude Code"

**Location:** `guides/bare-host-hook-wiring.md:217-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's only decision output and its handling of deny strings; does not establish Claude Code's own precedence, which rests on host test Q-082.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: Claude Code's own precedence rests on host test Q-082, not re-run

`main` has one decision `echo`, and it says `allow`. No deny string is matched against a command. The Q-092 test passes in E1. The next paragraph of the guide states the one `Edit` exception.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`, `main`: "`echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}'`"; `L/aa-full.log`

---

## Claim 6: "The hook does read whether an `Edit` deny rule exists, only to approve less"

**Location:** `guides/bare-host-hook-wiring.md:222`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flow from settings file to `EDIT_DENY` to refusal; does not cover Edit denies in managed or `--settings` files, which the header says are not read. The guide does not mention that the hook also assumes a deny when the session's folder is unknown.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: Edit denies in managed or `--settings` files are not read · r1: the guide does not mention that a deny is assumed when the session's folder is unknown

`EDIT_DENY` is used once, as `$edit_deny` in `SHAPE_FILTER`, and that use yields a refusal reason. E1 tests 45-47 pass.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`: "`(select(any((.deny // [])[]; type == "string" and test("^Edit(\\(|$)"))) | "E")`"; "`E) EDIT_DENY=true ;;`"; "`elif $edit_deny and any($calls[]; writer)`" (excerpt ends inside SHAPE_FILTER; remainder read)

---

## Claim 7: "with one, it does not approve a write by the commands it knows as writers (`cp`, `mv`, `sed -i` and a few more) when it cannot be sure of the target"

**Location:** `guides/bare-host-hook-wiring.md:222-224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cp, mv, install, ln, tee and `sed -i`, with an unresolved argument or beside a non-literal `cd` or `cd -`; does not cover other writers, or a literal path that resolves elsewhere through a symlink.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: other writers and symlinked literal targets not covered · r2: `sed` with `-i` from an expansion not covered; "also refuses some cases where the target is certain (`cp $S b`)" · r3: Edit denies in settings the hook does not read not covered

"A few more" is install, ln and tee. The code refuses on any non-literal argument, not only the target. The guide's wording is a summary and sends readers to the header for "the exact rule". E1 test 45 covers all six writers, `cd $D` and `cd -`. Test 46 shows literal writes are still approved.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`: "`($n | IN("cp","mv","install","ln","tee"))`" / "`or ($n == "sed" and any(words; lit_word | test("^-([^-efl]*[iI]|-i)")))`"; "`or (cmd_name == "cd" and any(words; unresolved or lit_word == "-"))`"; `test/auto-approve-allowed-commands.bats:685-710`

---

## Claim 8: The WRITE TARGETS section "has the exact rule and the writes that an `Edit` deny may still not stop"; the other named sections say what is left on deny rules

**Location:** `guides/bare-host-hook-wiring.md:224-228`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that all four named header sections exist and hold the described content; does not re-measure the 2.1.354 results they cite.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish a complete list, since the header's own list of other writers is open-ended"

The section states the rule and then lists residuals. PROJECT RULES NEED TRUST, DENY RULES ARE CLAUDE CODE'S and FAILS CLOSED also exist, and the last two carry RESIDUAL text on deny rules.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`, header: "`# WRITE TARGETS. Edit(PATH) deny rules also stop Bash writes to PATH where`"; "`# glob decides the name written). RESIDUALS: other writers (dd, rsync, rm,`"

---

## Claim 9: "does not approve from a project's allow rules in a workspace you have not trusted in Claude Code"

**Location:** `guides/bare-host-hook-wiring.md:226-227`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers project `settings.json` and `settings.local.json`; does not say that a trusted workspace always counts (the header lists narrower cases), and global allow rules still approve in an untrusted workspace.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: global allow rules still approve in an untrusted workspace · r1+r2: a trusted project's rules are ignored in some narrower cases

Both project files default to `deny-only`, and only the trusted branch raises them. E1 tests 38-40, 42 and 43 pass.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`, `settings_files`: "`shared=deny-only user_local=deny-only`"; "`&& workspace_trusted "$key"; then`"; "`[[ "$root" == "$pdir" ]] && shared=allow`" (function read whole)

---

## Claim 10: Usage guide: the Gradle bullet's facts, "added to `android` on 2026-10-20", "already on the `android` profile"

**Location:** `guides/cc-isolated-usage.md:1128-1139`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each Host, date, status and reference in the bullet; does not establish behavior beyond `GET /` on those dates.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: `GET /` on those dates only

The facts are the same as in claims 1 and 2. Decision-log row 76 is dated 2026-10-20 and gives the redirect reason. Archive entry Q-255 records the 2026-11-07 result and links the full record.

**Evidence:** `docs/decisions/log.md:99` "`| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org``"; `docs/working/questions-archive.md`, Q-255: "`all four probes returned 403`"; plus the claim 1 and 2 sources

---

## Claim 11: "(five on 2026-09-23, four on 2026-11-07, three on 2026-12-15)", and the remaining "Refuses (403) or ignores Host" list

**Location:** `guides/cc-isolated-usage.md:1140-1152`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts of Hosts and the list after the Gradle name moved out; does not establish current front-end behavior.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: the counts are per test, not distinct Hosts (`www.cloudflare.com` is in all three)

Three is the number of Hosts refused on 2026-12-15, which is what the sentence counts. The remaining names match Q-045's table. I found no sentence in this section that the edit made false.

**Evidence:** `docs/working/questions-archive.md`, Q-045 table: "`| `repo.maven.apache.org`, `repo1.maven.org`, `services.gradle.org`, `plugins.gradle.org`, `release.lean-lang.org` | refuses | 403 for every target |`"

---

## Claim 12: "so that hook does not apply Bash deny rules (Q-092)"; the file parses; `hooks` and `permissions` are unchanged

**Location:** `hooks/wiring.json:48-52`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Bash deny strings and the parsed content outside `_comment`; does not cover the untouched comment lines above.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: a malformed deny array still makes the hook approve nothing · r3: the comment does not mention the `Edit` check

E5 gives `a7c719226ec4...` for main and HEAD, so the file parses and nothing outside `_comment` changed. E2 passes. In E1, the hook still approves commands that match Bash deny rules.

**Evidence:** `test/auto-approve-allowed-commands.bats:188-199` "`jq -n '{permissions:{deny:["Bash(*.credentials.json*)","Bash"]}}'`" followed by "`approved`"; `L/wiring.log`, `L/aa-full.log`

---

## Claim 13: Research doc, "What the sources say": all five table rows and the Gradle paragraph

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:9-22`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named symbol and what it does, and the two raw outputs; does not claim the rows list every condition in the hook.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: the header's list of writers it does not cover is not shown to be exhaustive

Every symbol exists and behaves as stated, including `assume-edit-deny` for an unknown trust folder. The deny array is shape-checked for type and NULs, and no Bash deny string becomes a record.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`: "`if [[ -z "$key" ]]; then printf '%s\0' assume-edit-deny ""; fi`"; plus the claim 1, 2, 6, 7 and 9 sources

---

## Claim 14: Research doc: "dispatched at b800499c"; the narrowing 54f4eb4c and the init-firewall.sh fix are "already on main"; the brief and rubric paths

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:4-7,25-27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers hashes, ancestry and path existence; does not cover the quality of the review the rubric records.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=— · r3=Verified (compound)
**Replicate annotations:** none

`git merge-base main HEAD` is b800499c. Both 54f4eb4c and 0fc972f7d are ancestors of main. Both paths exist.

**Evidence:** `git merge-base main HEAD`, `git merge-base --is-ancestor` for both commits (paraphrased; the replicate quotes no output)

---

## Claim 15: "Failure-pattern grep: FP-073 … (Pattern: `fronting|gradle|auto-approve|deny-rule|doc-drift|stale-doc|comment-claim`.)"

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:25-27`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hits of the stated pattern in `docs/failure-patterns.md`; does not establish that FP-190 bears on this work.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r2: "does not establish that FP-190 bears on this work"; it "looks incidental"

The stated pattern matches two entries, not one: FP-073 (`docs/failure-patterns.md:215`) and FP-190 (`:332`, on the substring `comment-claim` in "so-a-comment-claiming-the-read-stops-was-false"). FP-190 is about a swallowed awk failure and looks incidental. The precise version is "FP-073 (FP-190 also matches; not relevant)". Low consequence, internal doc only.

**Evidence:** `docs/failure-patterns.md:215`, `docs/failure-patterns.md:332`, `hash.log`

---

## Claim 16: Research doc: the live-verify gate matches the android profile but not `hooks/wiring.json`, passes a comment-only diff with no trailer, misses commits from another checkout, and its header asks for the trailer on every such commit

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's pattern, comment-only escape and stated limits; does not replay the gate against this branch's actual commits.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: the other-checkout case was not run (header: "probed, not tested")

E4 passes, including "a comment-only edit to an egress list passes without a trailer". From another checkout, the gate judges that checkout's own index, which fits "does not see".

**Evidence:** `hooks/live-verify-gate.sh`: "`enforcement='^devcontainer-config/(Dockerfile|...|install\.sh$|egress/)'`" (middle elided; whole script read); header: "`write the trailer on every commit`" / "`that changes a gated file`"; `L/gate.log`

---

## Claim 17: Research doc, "For the dev cycle": the three items, and README, hook header and init-firewall.sh "already right"

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:57-63`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the three quoted items and the three "already right" files; my own search of guides, skills, tests, README and decisions found no further stale current text, but a pattern search cannot prove there is none.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: `README.md:163` is broader than the code, which covers six writers (security finding 1; rubric C7) · r1+r3: a search cannot prove no further stale text

- **Item 1:** the test name matches exactly, and its deny rules are Bash only.
- **Item 2:** row 76 still has both quoted statements.
- **Item 3:** the Q-393 closing line is as quoted, and the correction sits lower in the entry.

**Evidence:** `test/auto-approve-allowed-commands.bats:188`; `docs/decisions/log.md:99` "`A probe with a direct comparison is the open watch Q-393`"; `docs/working/watching.md:410` "`The name does not front:`"; `README.md:163` "`when an `Edit(...)` deny rule exists, gives no answer for a file write whose arguments are not all literal`"

---

## Claim 18: Commit messages 4f3af792, a720d781, d155b96d: what changed and since when, the hashes, "Size: 61" and "Size: 70 code lines against main"

**Location:** commits 4f3af792, a720d781, d155b96d (text now at `guides/bare-host-hook-wiring.md:222`)
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the factual statements and counts; does not judge "likeliest untried case", which is opinion.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: does not establish by mutation that the pre-mortem's tests fail on the described defect · r3: "no container was run" cannot be checked

- **"Since 54f4eb4c":** the hook at 54f4eb4c^1 has no `EDIT_DENY` or `workspace_trusted`; at 54f4eb4c, 6 lines match.
- **Sizes:** `git diff --numstat main...<commit>` without `docs/` gives 9+9+11+3+15+8+3+3 = 61 and 14+14+9+3+16+8+3+3 = 70.
- **d155b96d's account of the older guide text:** it matches that commit's removed lines.
- **`b2833367eed3`:** it matches E5.

**Evidence:** `git show d155b96d -- guides/bare-host-hook-wiring.md`: "`-  Bash writes: other writers get through, and so do an allow-listed `install` or`" / "`-  `ln -sf` onto a literal path (Claude Code 2.1.354).`"

---

## Claim 19: "Drift check over the fix commit: three "unverified claim" findings, each checked against its source and correct."

**Location:** commit b025acdd (tracked at `docs/reviews/code-review-rubric-2026-12-22-hook-and-egress-text-fixes.md:38`)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the drift check's run and count can be confirmed; does not cast doubt on the underlying statements, which I found correct.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1+r2+r3: the three underlying facts hold

The rubric now summarizes three items for 4f3af792..a720d781 and says each was checked. All three hold on my own reading: the row 76 and Q-393 statements, the 2.1.354 header statement, and `/` only. I found no raw tool output on the branch, and re-running the tool needs a live `claude`, which this review forbids. The rubric already tracks this as C6. No text change is needed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-hook-and-egress-text-fixes.md`, row C6: "`b025acdd's message cites a drift check with no output on record`"

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 15** (research doc, failure-pattern line): the pattern also hits FP-190. Fixed after the pass (rubric A3).

### Unverifiable
- **Claim 19** (commit b025acdd): no raw drift-check output on the branch (rubric C6).

## Escalations

- `README.md:163`: "a file write whose arguments are not all literal" is broader than the six writers the hook checks (r2; addressee: orchestrator). Read by the security critic, which filed it as its finding 1; rubric C7.
- `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:57-63`: the three stale texts outside this branch's paths are real (r1; addressee: orchestrator). Already listed there for the dev cycle.

## Verdict stability

19 clusters; 18 where all reporting replicates agreed; 1 disagreement (claim 15: Verified, Mostly accurate, Verified). Agreement rate 18/19, 95%.
