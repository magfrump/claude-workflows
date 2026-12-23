# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-hook-and-egress-text-fixes
**Scope:** `git diff main...HEAD` (b800499c..e5efe1ef), excluding docs/reviews/; replicate f2
**Commit:** e5efe1ef
**Checked:** 2026-12-22
**Total claims checked:** 17
**Summary:** 15 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**Refused step.** My own hook probe (throwaway HOME and CLAUDE_CONFIG_DIR) was refused by the policy-file write guard, because the fixture script names settings files. I did not work around it. Hook claims rest on reading the whole hook, plus the repo's own bats suites.

**Execution provenance.** All commands ran with cwd at the worktree. Logs are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-hook-and-egress-text-fixes/f2/`. Every command exited 0.

| Tag | Command | Time (UTC, 2026-12-23) | Result | Log |
|---|---|---|---|---|
| E1 | `timeout 580 bats test/auto-approve-allowed-commands.bats` | 02:23:05 | 48/48 ok | `bats3.log` |
| E2 | `timeout 500 bats test/link-claude-home-wiring.bats` | 02:22:38 | 17/17 ok | `bats1.log` |
| E3 | `timeout 100 bats -f 'exactly its seven names' test/cc-isolated-functions.bats` | just after E2, same call | 1/1 ok | `bats2.log` |
| E4 | `timeout 200 bats -f 'comment-only edit to an egress list\|commenting OUT\|KNOWN GAP' test/hooks/live-verify-gate.bats` | 02:25:11 | 7/7 ok | `bats4.log` |
| E5 | the research doc's two hash pipelines, on `main` and `HEAD`, plus its failure-pattern grep | 02:25:31 | see claims 13 and 14 | `hash.log` |

The hallucination-pattern log was read. No claim matches an entry.

---

## Claim 1: "Each outside Host tried got 403 Forbidden: www.google.com, www.python.org, www.cloudflare.com and github.com on 2026-11-07 (… no direct comparison; output in docs/human-author/answers-11-7-26.txt)"

**Location:** `devcontainer-config/egress/android.txt:76-79`; `guides/cc-isolated-usage.md:1133-1136`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Hosts, status, missing direct column, path `/` and source file; does not establish the probe's exact run date beyond the dated record, or behaviour on other paths or Hosts.
**Legibility-target:** for-orchestrator-synthesis

The command requests `https://plugins-artifacts.gradle.org/` with `fronted=[%s]` only. The four lines read `fronted=[403 <title>403 Forbidden]` (`answers-11-7-26.txt:10-14`).

**Evidence:** `docs/human-author/answers-11-7-26.txt:9-14`

---

## Claim 2: "with Host plugins.gradle.org it served that portal on 2026-12-15 … registry.npmjs.org, repo.maven.apache.org and www.cloudflare.com on 2026-12-15, each of which answered 200 directly"

**Location:** `devcontainer-config/egress/android.txt:73-81`; `guides/cc-isolated-usage.md:1128-1138`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded status and title of `GET /`; does not establish body identity beyond the title, other paths, or today's behaviour (no network here).
**Legibility-target:** for-orchestrator-synthesis

- Served: `plugins.gradle.org fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]` (`answers-12-15-26.txt:23`). The name's own Host gives `200` with no title (`:22`), so the front end did route by Host.
- Refused: the three outside Hosts each show `fronted=[403 <title>403 Forbidden]` against `direct=[200 …]` (`:24-26`).
- "GET / only" holds: curl's default method, and both probe URLs end in `/`.

**Evidence:** `docs/human-author/answers-12-15-26.txt:19-27`

---

## Claim 3: "That name is listed below in its own right, so this adds no reach" / "already on the `android` profile"

**Location:** `devcontainer-config/egress/android.txt:75-76`; `guides/cc-isolated-usage.md:1131-1132`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the presence of `plugins.gradle.org` in the profile and reach to that Host; does not establish reach to untried Hosts, which the text itself excludes.
**Legibility-target:** for-orchestrator-synthesis

The profile ends with the uncommented lines `plugins.gradle.org` and `plugins-artifacts.gradle.org` (`android.txt:87-88`). E3 pins all seven names.

**Evidence:** `devcontainer-config/egress/android.txt:87-88`, `test/cc-isolated-functions.bats:719-738`, `bats2.log`

---

## Claim 4: "On 2026-11-20 the proxy reached the name at the two addresses it also used for plugins.gradle.org and services.gradle.org … plugins.gradle.org got 403 in a similar test on 2026-09-23 (Q-045: five Hosts, each with a direct comparison)"

**Location:** `devcontainer-config/egress/android.txt:82-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the addresses and the 2026-09-23 rows; does not establish a shared Host policy (the text disclaims that).
**Legibility-target:** for-orchestrator-synthesis

- All three names show `104.16.72.101:443` and `104.16.73.101:443` (`answers-11-20-26.txt:30-33,44-45`).
- The five `plugins.gradle.org` rows each show `fronted=[403 …]` with a `direct=` column (`answers-9-23-26.txt:228-232`).

**Evidence:** `docs/human-author/answers-11-20-26.txt:30-45`, `docs/human-author/answers-9-23-26.txt:228-232`

---

## Claim 5: the edited Gradle texts agree with `init-firewall.sh`'s RESIDUAL comment, and their references resolve

**Location:** `devcontainer-config/egress/android.txt:73-86`; `guides/cc-isolated-usage.md:1128-1153`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Hosts, dates, statuses, limits and Q-ID/path existence; does not establish that every cited entry is self-consistent (watch Q-393's close line is not, see Claim 16).
**Legibility-target:** for-orchestrator-synthesis

- RESIDUAL says "refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out" (`init-firewall.sh`, RESIDUAL comment, from about :1255). That is the same limit as "A Host nobody tried … is not covered".
- Q-045, Q-051, Q-052, Q-053 and Q-255 are headings in `questions-archive.md`; Q-393 is at `watching.md:408`.

**Evidence:** `devcontainer-config/init-firewall.sh:1240-1270`, `docs/working/watching.md:408-420`

---

## Claim 6: "A 403 here is a refusal for the Hosts tried (five on 2026-09-23, four on 2026-11-07, three on 2026-12-15)", and the remaining "Refuses (403) or ignores Host" list

**Location:** `guides/cc-isolated-usage.md:1139-1151`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and the names left in the list against the records; does not establish refusals for other tenants, as the text says.
**Legibility-target:** for-orchestrator-synthesis

Q-045's table lists the same five refusing names as "403 for every target" and `releases.lean-lang.org` as "ignores Host" (`questions-archive.md`, Q-045 answer table). The counts match claims 1, 2 and 4. Removing the Gradle name left no broken sentence.

**Evidence:** `docs/working/questions-archive.md:1362-1382`

---

## Claim 7: "It emits only `allow` or nothing, and it leaves deny rules to Claude Code, which applies `permissions.deny` even after a hook `allow` (host test Q-082)"

**Location:** `guides/bare-host-hook-wiring.md:217-221`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's output and its non-use of Bash deny rules; Claude Code's own precedence rests on the Q-082 record and the header's version notes, not re-run (no live `claude`).
**Legibility-target:** for-orchestrator-synthesis

- `main` has one decision output, `"permissionDecision":"allow"`. Every other path there prints nothing to stdout.
- E1 cases 9 ("never ask, deny or defer") and 10 (Bash deny rules do not change the decision) pass.
- Q-082 records "a PreToolUse hook `allow` does **not** override a matching `permissions.deny` rule".
- "Leaves deny rules" is qualified by the next sentence on `Edit`, so the item is consistent with itself.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:409-503`, `docs/working/questions-archive.md:2014-2045`, `bats3.log`

---

## Claim 8: "The hook does read whether an `Edit` deny rule exists, only to approve less: with one, it does not approve a write by the commands it knows as writers (`cp`, `mv`, `sed -i` and a few more) when it cannot be sure of the target"

**Location:** `guides/bare-host-hook-wiring.md:222-224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six writers with non-literal arguments, or beside a non-literal `cd` or `cd -`; does not establish safety for other writers, symlinked literal targets, or `sed` with `-i` from an expansion. The hook also refuses some cases where the target is certain (`cp $S b`).
**Legibility-target:** for-orchestrator-synthesis

- Detection: `test("^Edit(\\(|$)")` emits `E`; `load_rules` sets `EDIT_DENY=true` (`:386`).
- Writers: `IN("cp","mv","install","ln","tee")` (`:769`), or `sed` with `-i`.
- Effect: `$edit_deny and any($calls[]; writer) and …` (`:812-814`) only yields a refusal. So the rule can only reduce approvals.
- E1 cases 45, 46 and 47 pass, including `cd - && cp a t` silent and `cp a.txt ~/.qpp/t` approved.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:319-337,367-389,747-823,900-923`, `test/auto-approve-allowed-commands.bats:685-745`, `bats3.log`

---

## Claim 9: "The WRITE TARGETS section of the hook's header has the exact rule and the writes that an `Edit` deny may still not stop … What is left on deny rules is in DENY RULES ARE CLAUDE CODE'S and FAILS CLOSED"

**Location:** `guides/bare-host-hook-wiring.md:224-229`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence and content of the named sections and the header rule's match with the code; does not establish a complete list, since the header's own list of other writers is open-ended ("…").
**Legibility-target:** for-orchestrator-synthesis

All four section names exist. WRITE TARGETS states the rule ("a line where cp, mv, install, ln, tee or sed -i, or a cd beside one, has any non-literal argument gets no answer") and a RESIDUALS list ("other writers (dd, rsync, rm, touch, mkdir, …)"). It includes the `install` / `ln -sf` gap for literal and `$HOME` paths.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:69-151`

---

## Claim 10: "The hook also does not approve from a project's allow rules in a workspace you have not trusted in Claude Code"

**Location:** `guides/bare-host-hook-wiring.md:226-227`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both project settings files under the hook's trust record; does not cover global allow rules (still used) or `--permissions` (test-only), nor the further cases where a trusted project's rules are ignored.
**Legibility-target:** for-orchestrator-synthesis

`shared` and `user_local` start as `deny-only` and become `allow` only after `workspace_trusted "$key"`. "A" records come only from `allow` files. E1 cases 38-43 pass.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:191-337`, `test/auto-approve-allowed-commands.bats:518-547`, `bats3.log`

---

## Claim 11: "so that hook does not apply Bash deny rules (Q-092). This rule is a string match …"

**Location:** `hooks/wiring.json:48-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's treatment of Bash deny strings and the header pointer; does not establish Claude Code's matcher behaviour beyond the recorded tests. A malformed deny array still makes the hook approve nothing, which "apply" allows for.
**Legibility-target:** for-orchestrator-synthesis

The jq program shape-checks `deny` and emits a record only for `^Edit(\(|$)`. E1 case 10 approves `ls -la` with `Bash(ls:*)` and bare `Bash` denied.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:319-337`, `test/auto-approve-allowed-commands.bats:188-199`, `bats3.log`

---

## Claim 12: research table, "Where the hook does it" (all five rows)

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:13-19`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each named symbol and its role; does not establish that the header's "writers it does not cover" list is exhaustive.
**Legibility-target:** for-orchestrator-synthesis

- `EDIT_DENY` occurs only at `:183`, `:363`, `:386` and `:916`; the last passes it to `SHAPE_FILTER`, whose single use (`:812`) returns a refusal.
- `assume-edit-deny` is emitted when `key` is empty: `if [[ -z "$key" ]]; then printf '%s\0' assume-edit-deny ""; fi`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:183,231-337,747-823,916`

---

## Claim 13: "Both hashes are equal before and after" (a7c719226ec4, b2833367eed3), and the pre-mortem's "Caught by" checks

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:36-53`; commit messages 4f3af792 and d155b96d
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equality of everything in wiring.json outside `_comment` (so `hooks` and `permissions`) and of the uncommented profile lines, and that the named tests pass; does not establish by mutation that each test fails on the described defect.
**Legibility-target:** for-automated-gate

E5 prints `a7c719226ec4…` for `main` and `HEAD`, and `b2833367eed3…` for both. jq parsed both versions, so the JSON is valid. E2 and E3 pass.

**Evidence:** `hash.log`, `bats1.log`, `bats2.log`

---

## Claim 14: "Failure-pattern grep: FP-073 … (Pattern: `fronting|gradle|auto-approve|deny-rule|doc-drift|stale-doc|comment-claim`.)"

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:25-27`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hits of the stated pattern in `docs/failure-patterns.md`; does not establish that FP-190 bears on this work.
**Legibility-target:** for-author

The stated pattern matches two entries, not one: FP-073 (`docs/failure-patterns.md:215`) and FP-190 (`:332`, on the substring `comment-claim` in "so-a-comment-claiming-the-read-stops-was-false"). FP-190 is about a swallowed awk failure and looks incidental. The precise version is "FP-073 (FP-190 also matches; not relevant)". Low consequence, internal doc only.

**Evidence:** `docs/failure-patterns.md:215`, `docs/failure-patterns.md:332`, `hash.log`

---

## Claim 15: "`hooks/live-verify-gate.sh`: its enforcement pattern matches the android profile but not `hooks/wiring.json`, and it lets a comment-only diff through with no trailer … the hook does not see commits made from another checkout and its header asks for the trailer on every such commit"

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:55`; commit 4f3af792 Notes
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern, the comment-only escape, the cross-checkout gap and the header's request; does not establish the other-worktree case by test (the header calls it "probed, not tested").
**Legibility-target:** for-orchestrator-synthesis

- The pattern begins `^devcontainer-config/(` and includes `egress/`, so `hooks/wiring.json` cannot match.
- The header says "write the trailer on every commit that changes a gated file".
- E4 passes: a comment-only egress edit needs no trailer, and the KNOWN GAP cases hold.
- Both commits touching `android.txt` (4f3af792, d155b96d) carry `Live-verified: no — …`. a720d781 does not touch it.

**Evidence:** `hooks/live-verify-gate.sh:24-88,115-200`, `bats4.log`

---

## Claim 16: "For the dev cycle" items 1-3, and "`README.md`'s entry on the hook, the hook's header and `init-firewall.sh` are already right"

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:57-63`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three listed items and those texts on the two claims at issue; does not establish that README is exact about which writers are covered.
**Legibility-target:** for-orchestrator-synthesis

- Item 1: the quoted test name is exact (`auto-approve-allowed-commands.bats:188`), and its body uses only Bash deny rules.
- Item 2: row 76 says "is the open watch Q-393" and "tried no Host shown to be served by that front end (the limits are in `devcontainer-config/egress/android.txt` …)" (`docs/decisions/log.md:99`).
- Item 3: the close line says "The name does not front" (`watching.md:410`); the dated correction lower down reverses it.
- My own searches found no further current text making either false claim (paraphrased — no quote available because the claim covers absence of grep results).
- Residue: `README.md:163` says "gives no answer for a file write whose arguments are not all literal". The code covers six writers only, so for example `rm $X` or `touch $X` is outside it. Pre-existing text, outside this diff.

**Evidence:** `test/auto-approve-allowed-commands.bats:188-199`, `docs/decisions/log.md:99`, `docs/working/watching.md:410-418`, `README.md:163`

---

## Claim 17: b025acdd message: "Drift check over the fix commit: three \"unverified claim\" findings, each checked against its source and correct"

**Location:** commit `b025acdd`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether a raw drift-check output exists to confirm the count; does not question the three underlying facts, which hold in the sources read here.
**Legibility-target:** for-orchestrator-synthesis

No raw output of that run is in the branch (paraphrased — no quote available because the claim covers absence of a file). The rubric now records it in prose ("Over 4f3af792..a720d781: …"), already tracked there as C6. It would take the saved output, or a live `claude` run (barred here), to verify.

The checkable statements in the other commit messages hold:
- "since 54f4eb4c": `EDIT_DENY` and `workspace_trusted` are absent at 54f4eb4c^1 and present at 54f4eb4c.
- "Size: 61" and "Size: 70": numstat outside `docs/` gives 61 at a720d781 and 70 at d155b96d.
- "two Informational findings": rubric rows C1 and C2.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-hook-and-egress-text-fixes.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 14** (`docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:25-27`): the stated pattern also matches FP-190. Name it as not relevant, or drop `comment-claim`.

### Unverifiable
- **Claim 17** (commit b025acdd): needs the drift check's saved output. Already tracked as rubric row C6.

## Goal-Alignment Note

- **Success criterion restated:** a claim-by-claim report in the code-fact-check format, one of three independent replicates, on branch docs/hook-and-egress-text-fixes.
- **Answered:** all five priority areas. No claim in the four shipped texts is wrong. What runs is unchanged: both hashes are equal, and the suites I ran pass. The worktree is clean, and all my test commands completed under `timeout`.
- **Out of scope:** code quality; Claude Code's live permission behaviour (no live `claude`); today's Gradle front-end behaviour (no network); mutation tests of the pre-mortem's checks. I read the rubric to check commit-message claims, so this replicate saw the earlier passes' findings.
- **Escalate:** nothing blocking. Two notes for the orchestrator:
  - `README.md:163` is broader than the code (Claim 16 residue) and outside the brief's Paths.
  - The brief's status line still says `open`; its own last criterion asks for `done` in the merging change.
