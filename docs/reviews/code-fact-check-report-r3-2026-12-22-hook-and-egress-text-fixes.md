# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-hook-and-egress-text-fixes (HEAD e5efe1ef, merge-base b800499c)
**Scope:** `git diff main...HEAD`, excluding docs/reviews/; plus the five commit messages
**Commit:** e5efe1ef
**Checked:** 2026-12-22
**Total claims checked:** 18
**Summary:** 17 verified, 0 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**How it was run.** I wrote my own hook probe (scratch HOME). The Bash write guard refused it because it named settings files, and I did not work around that. Hook behaviour therefore rests on a full read of `hooks/auto-approve-allowed-commands.sh` (1,073 lines) and the repo's bats suites.

Executed evidence, all with cwd at the worktree:
- **E1**, 18:22:49 -0800: `timeout 550 bats test/auto-approve-allowed-commands.bats`. Exit 0, 48 of 48 ok. Output: `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-hook-and-egress-text-fixes/f3/hook-bats.log`
- **E2**, 18:22:12 -0800: `bats test/link-claude-home-wiring.bats` (17 ok), `bats -f android test/cc-isolated-functions.bats` (4 ok), `bats -f comment test/hooks/live-verify-gate.bats` (13 ok), each under `timeout`. Each exit 0. Output: `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-hook-and-egress-text-fixes/f3/bats.log`
- **E3**, 18:22:49 -0800: for `main` and `HEAD`, `git show "${r}:hooks/wiring.json" | jq -S 'del(._comment)' | sha256sum`, and the same for the android profile piped through `sed 's/#.*//' | grep -v '^[[:space:]]*$'`. Exit 0. Output: `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-hook-and-egress-text-fixes/f3/hashes.log`

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "with Host plugins.gradle.org it served that portal on 2026-12-15 … this adds no reach"

**Location:** `devcontainer-config/egress/android.txt:73-76`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded status and title for `/`, and the name being listed separately; does not establish body identity, other paths, or present-day behaviour.
**Legibility-target:** for-orchestrator-synthesis

The raw record reads `plugins.gradle.org             fronted=[200 <title>Gradle - Plugins] direct=[200 <title>Gradle - Plugins]` (`docs/human-author/answers-12-15-26.txt:23`). `plugins.gradle.org` is an uncommented entry in the profile. The Q-393 pointer resolves, and the correction in that entry agrees.

**Evidence:** `docs/human-author/answers-12-15-26.txt:21-26`, `docs/working/watching.md:408-420`

## Claim 2: "Each outside Host tried got 403 … on 2026-11-07 (… no direct comparison …) and … on 2026-12-15, each of which answered 200 directly" (and "GET / only")

**Location:** `devcontainer-config/egress/android.txt:73-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all seven Host results, both dates and the request path against the raw pastes; does not establish refusal of untried Hosts or paths.
**Legibility-target:** for-orchestrator-synthesis

- **2026-11-07:** four lines, each `fronted=[403 <title>403 Forbidden]`, with no direct column (`docs/human-author/answers-11-7-26.txt:9-14`).
- **2026-12-15:** `registry.npmjs.org             fronted=[403 <title>403 Forbidden] direct=[200 ]`. The Maven and Cloudflare lines have the same shape (`docs/human-author/answers-12-15-26.txt:24-26`).
- **Path:** both probes use curl's default GET on `https://plugins-artifacts.gradle.org/`.

**Evidence:** `docs/human-author/answers-11-7-26.txt:7-15`, `docs/human-author/answers-12-15-26.txt:19-27`

## Claim 3: "On 2026-11-20 the proxy reached the name at the two addresses it also used for plugins.gradle.org and services.gradle.org"

**Location:** `devcontainer-config/egress/android.txt:82-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two addresses and the Q-045 summary (reflowed text); does not establish a shared Host policy, as the text itself says.
**Legibility-target:** for-orchestrator-synthesis

The record has `40 plugins-artifacts.gradle.org 104.16.72.101:443` and `39 plugins-artifacts.gradle.org 104.16.73.101:443`, and the same two addresses for the other two names (`docs/human-author/answers-11-20-26.txt:30-33,44-45`). Q-045 says "403 for every target" and "Five targets were tried"; its command prints a `direct=` column.

**Evidence:** `docs/human-author/answers-11-20-26.txt:30-45`, `docs/working/questions-archive.md` (entry Q-045)

## Claim 4: The profile's allowed names are unchanged from main

**Location:** `devcontainer-config/egress/android.txt`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the non-comment content and the composed android list; does not establish live firewall behaviour.
**Legibility-target:** for-automated-gate

The hash is `b2833367eed3…` on both main and HEAD (E3). The test "the android profile adds exactly its seven names to base, and no comment text" passes (E2).

**Evidence:** `f3/hashes.log`, `f3/bats.log` (full paths above), `test/cc-isolated-functions.bats:719-738`

## Claim 5: Research table, five rows on where the hook does each thing

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:13-19`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row against the code; does not establish Claude Code's own enforcement of deny rules.
**Legibility-target:** for-orchestrator-synthesis

- **Row 1, `E` record:** `test("^Edit(\\(|$)"))) | "E"` (`hooks/auto-approve-allowed-commands.sh:294`), then `E) EDIT_DENY=true ;;` (`:386`). Unknown trust folder: `if [[ -z "$key" ]]; then printf '%s\0' assume-edit-deny ""; fi` (`:251`).
- **Row 2, only to approve less:** `EDIT_DENY` is consumed only at `:916` (`--argjson edit_deny "$EDIT_DENY"`). The filter's one use, at `:812`, yields a refusal reason.
- **Row 3, writers and `cd`:** `IN("cp","mv","install","ln","tee")` plus sed with `-i` (`:767-770`); `cmd_name == "cd" and any(words; unresolved or lit_word == "-")` (`:814`).
- **Row 4, trust:** `shared=deny-only user_local=deny-only` by default (`:223`), raised to `allow` only after `workspace_trusted "$key"` (`:240-245`).
- **Row 5, Bash denies:** the deny array is shape-checked at `:288-292`, and no Bash deny string is emitted.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:189-389,722-824,906-946`, `f3/hook-bats.log` (tests 10, 38-47)

## Claim 6: The Gradle paragraph ("Both request `/` only … four outside Hosts gave 403, with no direct column")

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers files, headings, dates and values; does not establish anything beyond the two pastes.
**Legibility-target:** for-orchestrator-synthesis

It matches the same raw lines quoted in Claims 1 and 2, under `Q-255:` (`docs/human-author/answers-11-7-26.txt:7`) and `Q-458:` (`docs/human-author/answers-12-15-26.txt:19`).

**Evidence:** `docs/human-author/answers-11-7-26.txt:7-15`, `docs/human-author/answers-12-15-26.txt:19-27`

## Claim 7: Project state, FP-073, and the named files and tests

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:4-7,25-27,40-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence, ancestry and test names; does not establish the review process's quality.
**Legibility-target:** for-orchestrator-synthesis

The merge-base is b800499c, and 54f4eb4c is an ancestor of main (`Merge branch 'fix/auto-approve-narrowing'`). The `init-firewall.sh` comment commits are on main (fca40d32d, 1c21e14c5, 0fc972f7d). FP-073 reads `symptom:guard-defers-to-deny-rules-that-were-never-wired` (`docs/failure-patterns.md:215`). The brief, the rubric and both test files exist.

**Evidence:** `docs/failure-patterns.md:215`, `test/cc-isolated-functions.bats:719`, `test/link-claude-home-wiring.bats`

## Claim 8: "Both hashes are equal before and after: a7c719226ec4… b2833367eed3…"

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:48-53`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main against HEAD; does not cover `_comment` content, which differs by design.
**Legibility-target:** for-automated-gate

E3 reproduces both prefixes on both refs.

**Evidence:** `f3/hashes.log` (full path above)

## Claim 9: The `live-verify-gate.sh` paragraph

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern, the comment-only pass and the header's request; the other-worktree case rests on the header and on reading that the hook uses its own cwd's index, and I did not run it.
**Legibility-target:** for-orchestrator-synthesis

- **Pattern:** `enforcement='^devcontainer-config/(…|egress/)'` cannot match `hooks/wiring.json`.
- **Comment-only pass:** `comment_only_diff` leaves the trailer out of `need`, and the comment tests pass (E2).
- **Header:** "write the trailer on every commit that changes a gated file". It also says a commit from another checkout "is not checked"; the hook judges its own checkout's index instead.

**Evidence:** `hooks/live-verify-gate.sh` (header NARROWING and WHICH COMMITS IT SEES; `enforcement=`; `comment_only_diff`), `f3/bats.log`

## Claim 10: "For the dev cycle", items 1-3 and "already right"

**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:57-63`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three items and the README, hook-header and `init-firewall.sh` statements; does not establish that the author's wider sweep of guides, skills and tests missed nothing.
**Legibility-target:** for-orchestrator-synthesis

- **Item 1:** the test name is verbatim at `test/auto-approve-allowed-commands.bats:188`, and its body denies only `Bash(...)` and `Bash`.
- **Item 2:** `docs/decisions/log.md:99` says "is the open watch Q-393" and "tried no Host shown to be served by that front end (the limits are in `devcontainer-config/egress/android.txt`…". Q-393 is ANSWERED.
- **Item 3:** the close line says "The name does not front", and the "Correction 2026-12-15" line reverses it.
- **"Already right":** `README.md:163` and the RESIDUAL comment in `init-firewall.sh` agree with the new text.

**Evidence:** `test/auto-approve-allowed-commands.bats:188-199`, `docs/decisions/log.md:99`, `docs/working/watching.md:410,418`, `README.md:163`

## Claim 11: "It emits only `allow` or nothing, and it leaves deny rules to Claude Code, which applies `permissions.deny` even after a hook `allow` (host test Q-082)"

**Location:** `guides/bare-host-hook-wiring.md:217-222`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's output and its handling of Bash denies; Claude Code's side rests on the recorded host test and was not re-run.
**Legibility-target:** for-orchestrator-synthesis

The only stdout decision is `"permissionDecision":"allow"` (`hooks/auto-approve-allowed-commands.sh:504`). Tests 9 and 10 pass. The next sentence qualifies "leaves deny rules" for `Edit`, so the two agree.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:53-86,502-509`, `f3/hook-bats.log`

## Claim 12: "The hook does read whether an `Edit` deny rule exists, only to approve less: with one, it does not approve a write by the commands it knows as writers (`cp`, `mv`, `sed -i` and a few more) when it cannot be sure of the target"

**Location:** `guides/bare-host-hook-wiring.md:223-227`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six writers with non-literal arguments and a non-literal `cd` or `cd -`; does not establish coverage of other writers, symlinked literal targets, or `Edit` denies in settings the hook does not read (managed settings, `--settings`).
**Legibility-target:** for-orchestrator-synthesis

Same code as Claim 5, rows 1-3. "A few more" is `install`, `ln` and `tee`. Tests 45-47 cover 34 refused spellings, the literal cases still approved, and the case with no `Edit` deny. The hook refuses on any non-literal argument, a source included; the guide defers to the header for that exact rule, and the header states it.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:86-99,751-770,811-816`, `test/auto-approve-allowed-commands.bats:685-752`, `f3/hook-bats.log`

## Claim 13: "The hook also does not approve from a project's allow rules in a workspace you have not trusted", and the section pointers

**Location:** `guides/bare-host-hook-wiring.md:225-230`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the untrusted case and the four named header sections; global allow rules still approve in an untrusted workspace, which the sentence does not deny.
**Legibility-target:** for-orchestrator-synthesis

Tests 38-43 pass. The header has WRITE TARGETS (`:88`, whose residuals are the writes an `Edit` deny may not stop), PROJECT RULES NEED TRUST (`:125`), DENY RULES ARE CLAUDE CODE'S (`:69`) and FAILS CLOSED (`:101`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:69-146,222-261`, `f3/hook-bats.log`

## Claim 14: The new "Routes by Host to Gradle's own portal" bullet

**Location:** `guides/cc-isolated-usage.md:1128-1138`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Hosts, dates, statuses, the profile listing and the 2026-10-20 addition; does not establish untried Hosts or paths, as the text says.
**Legibility-target:** for-orchestrator-synthesis

It rests on the same raw lines as Claims 1 and 2. It agrees with the RESIDUAL comment in `devcontainer-config/init-firewall.sh`: "each got 403 through it against 200 direct, while plugins.gradle.org … was served through it".

**Evidence:** `docs/human-author/answers-11-7-26.txt:9-14`, `docs/human-author/answers-12-15-26.txt:21-26`, `devcontainer-config/init-firewall.sh:1235-1275`, `docs/decisions/log.md:99`

## Claim 15: "A 403 here is a refusal for the Hosts tried (five on 2026-09-23, four on 2026-11-07, three on 2026-12-15)", and the trimmed "Refuses" bullet

**Location:** `guides/cc-isolated-usage.md:1139-1151`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three counts and the names left in the bullet; the counts are per test, not distinct Hosts (`www.cloudflare.com` is in all three).
**Legibility-target:** for-orchestrator-synthesis

The Q-045 table lists the same five refusing names, and `releases.lean-lang.org` as "nginx default page for every target". The move left no sentence in the section false or inconsistent.

**Evidence:** `docs/working/questions-archive.md` (entry Q-045), `docs/human-author/answers-11-7-26.txt:11-14`, `docs/human-author/answers-12-15-26.txt:24-26`

## Claim 16: "so that hook does not apply Bash deny rules (Q-092)"; the file parses; `hooks` and `permissions` unchanged

**Location:** `hooks/wiring.json:46-52`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Bash denies and everything outside `_comment`; does not cover the `Edit` deny check, which this comment does not mention.
**Legibility-target:** for-automated-gate

Test 10 approves commands under matching Bash denies. The hash without `_comment` is `a7c719226ec4…` on both refs, so the file parses and both sections are unchanged. The linker-wiring suite passes 17 of 17.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:277-297`, `f3/hashes.log`, `f3/hook-bats.log`, `f3/bats.log`

## Claim 17: Commit-message statements: 54f4eb4c, hashes, "Size: 61" and "Size: 70 code lines", the gate-pattern note, the pass summaries

**Location:** commits 4f3af792, a720d781, d155b96d
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the checkable statements; the size figures hold when files under docs/ are excluded, and "no container was run" is the author's statement, which I cannot check.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...` gives 38 + 23 = 61 at a720d781 and 42 + 28 = 70 at d155b96d for the four files. The header does say `install` or `ln -sf` runs onto a path "spelled literally or with $HOME" (`hooks/auto-approve-allowed-commands.sh:97-99`). The android hash is unchanged at every commit.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:88-99`, `hooks/live-verify-gate.sh` (`enforcement=`)

## Claim 18: "Drift check over the fix commit: three 'unverified claim' findings, each checked against its source and correct"

**Location:** commit b025acdd (message body)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the run and its count can be confirmed; does not dispute the three facts, which I found correct independently.
**Legibility-target:** for-orchestrator-synthesis

The repo holds only a prose summary, not the tool's output: "Drift checks (`lite-review.py --mode fix-drift`), all "unverified claim", Low, each checked against its source and correct" (`docs/reviews/code-review-rubric-2026-12-22-hook-and-egress-text-fixes.md`, last paragraph). The three underlying statements hold (Claims 2, 10, 17). The saved raw output would settle it. The rubric already tracks this as C6, marked fixed by recording the summary. No text in the four files depends on it.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-hook-and-egress-text-fixes.md` (row C6 and last paragraph)

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None in the diff. The three stale items outside the brief's paths (test name, decision-log row 76, Q-393's close line) are real and already listed in the research doc.

### Mostly Accurate
None.

### Unverifiable
- **Claim 18** (commit b025acdd): the drift check's raw output is not on record. No action needed on the text; already rubric row C6.

## Goal-Alignment Note

- **Success criterion restated:** a claim-by-claim report in the code-fact-check format on whether the branch's text matches the code and raw records, returned in the final message.
- **Answered:** all five items in the shared block. Nothing that runs changed: both parsed-content hashes match main, and the 82 tests I ran pass.
- **Out of scope:** code quality, the files under docs/reviews/ as review subjects, and Claude Code's own deny enforcement (recorded host tests only).
- **Escalate:** nothing. My own hook probe was refused by the write guard, so hook behaviour rests on the code read plus the repo's bats suites. I changed nothing in the worktree and left no process running.
