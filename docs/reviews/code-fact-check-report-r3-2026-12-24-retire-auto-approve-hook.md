Commit: 5e089c4a

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-retire-auto-approve-hook
**Scope:** `git diff main...HEAD` (branch chore/retire-auto-approve-hook), without the review reports under docs/reviews
**Checked:** 2026-12-24
**Total claims checked:** 20
**Summary:** 19 verified, 0 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

**Executed runs.** Scripts and raw output are in the scratch directory `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/g3/` (called `g3/` below), not under `docs/reviews/execution-logs/`, because this pass may write only this report. Each script ran with that directory as its working directory, on 2026-12-24 (PST).

| Run | Command | Time | Exit | Output |
|---|---|---|---|---|
| A | `bash a.sh`: recounts, git history, missing file | 13:55:33 | 0 | shown in the claims; the script reruns it |
| B | `bash b.sh`: 15 commands in real `claude` 2.1.358, default mode, fake API, stub shell; no hook, the old hook, a missing hook file | 13:56:13 | 0 | `g3/b.out` |
| C | `bash c.sh`: the wiring tests at HEAD and under six mutations, a merge probe, `install-host.bats` cases, the guard probe | 13:56:13 | 0 | `g3/c.out` |
| D | `bash d.sh`: what Claude Code records for a missing hook file | 13:59:39 | 0 | `g3/d.out` |
| E | `bash e.sh`, then `bash e2.sh`: the branch's own `rerun.sh.txt`, whole corpus | 14:00:17 to 14:04:51 | 0 | `g3/e.out`, `g3/e2.out` |
| F | `bash f.sh`: old hook with no `shfmt`, the after-release check, commit differences | 14:00:18 | 0 | `g3/f.out` |

---

## Claim 1: "elan is fetched from its GitHub release at a pinned version, like git-delta above, and verified against per-arch SHA-256 digests pinned as build ARGs"

**Location:** `devcontainer-config/Dockerfile:421`
**Type:** Configuration / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment's references and that nothing left names the removed layer or its variables; does not establish that the image builds (not built here).
**Legibility-target:** for-author

git-delta is above and pinned: `ARG GIT_DELTA_VERSION=0.18.2` (`devcontainer-config/Dockerfile:89`). The digests are passed as `"ELAN_SHA256_AMD64"` and `"ELAN_SHA256_ARM64"` (`devcontainer-config/devcontainer.json:43-44`). No `shfmt` or `SHFMT` string remains in `devcontainer-config/` (paraphrased — no quote available because the claim covers an empty search result).

**Evidence:** `devcontainer-config/Dockerfile:89`, `devcontainer-config/Dockerfile:421`, `devcontainer-config/devcontainer.json:43-44`

---

## Claim 2: "the release publishes no checksum asset to `sha256sum -c` against"

**Location:** `devcontainer-config/Dockerfile:423`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing about elan's release page; does not establish that the statement is wrong. The branch only rewords it.
**Legibility-target:** for-orchestrator-synthesis

The claim is about files on GitHub. This pass may not fetch. It is not new: main says "(shfmt's discipline: the release publishes no checksum asset to `-c` against)" (main, `devcontainer-config/Dockerfile:462`).

**Evidence:** `devcontainer-config/Dockerfile:423`

---

## Claim 3: "Since FP-161's fix (2026-09-12) the merge matches our hook groups by where they live, which is why this removal reaches old settings by itself"

**Location:** `docs/decisions/023-wire-hooks-from-the-image.md:176-183`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the date, the mechanism, and that "deep equality" and the "strands the old entry" consequence are both in the record above; does not establish the result in a real container after the release.
**Legibility-target:** for-author

`docs/failure-patterns.md:304` reads `**FP-161** 2026-09-12 ... ref:95f5a86`, and commit 95f5a86d9 is dated 2026-09-12. The record holds "Array subtraction is deep equality" (`:43`) and "**Editing `wiring.json` strands the old entry.**". With the location match replaced by array subtraction, the new retirement test fails (run C), so the location match is what removes the entry.

**Evidence:** `docs/decisions/023-wire-hooks-from-the-image.md:43`, `docs/failure-patterns.md:304`, `hooks/lib/wiring-merge.jq:38-47`, `g3/c.out`

---

## Claim 4: Decision-log row 97: what was removed, and its figures ("8 of 65,154", "600 real commands", "0.1 to 0.2 s", "about 1,800 lines")

**Location:** `docs/decisions/log.md:120`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cited research, the line counts, and that no remaining hook emits "allow"; does not establish the 30-day transcript counts afresh (checked against the research only).
**Legibility-target:** for-author

- The research says "It approved 8 of 65,154 commands ... Replayed with no hook and the same rules, all 8 run" (`docs/working/research-2026-12-23-auto-approve-widening.md:65`) and "0 of 600 replayed with this project's rules" (`:98`).
- The same line gives "0.16 s as installed, 0.23 s as on main", which rounds to the row's range.
- The two files at 105c7dc8 have 1,073 and 759 lines, 1,832 together (run A).
- "Added in July": commit 6818d3515, 2026-07-09, says "Claude Code's native prefix matching doesn't handle pipes".
- "Only answer allow or nothing": the old script has one decision line, `"permissionDecision":"allow"` (105c7dc8, `hooks/auto-approve-allowed-commands.sh:504`).
- The guard's `emit` calls give only "ask" and "deny" (paraphrased — no quote available because it is a count over six call sites).
- `shfmt` on main is named only by the hook, `README.md`, the Dockerfile, two decision files, and old records and run data (run C).

**Evidence:** `docs/decisions/log.md:120`, `docs/working/research-2026-12-23-auto-approve-widening.md:65`, `docs/working/research-2026-12-23-auto-approve-widening.md:98`, `g3/c.out`

---

## Claim 5: The corpus table (6 / 128 / 71 / 16 / 0 / 2 of 223 calls; 15 records left out)

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:27-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole table on Claude Code 2.1.358 in default mode; does not establish behaviour in `auto` mode or for commands outside the corpus.
**Legibility-target:** for-orchestrator-synthesis

I re-ran the branch's own script on a checkout of 105c7dc8 (run E). The tally and all 16 changed commands are the same as in `rerun.out.txt`:

```text
distinct calls: 223
with hook RAN       without PROMPTED  16
with hook RAN       without RAN       71
not RAN with the hook, RAN without it: 0
```
(excerpt; the full tally, with 6, 2 and 128, is in `g3/e2.out` — read)

The 15 skipped records are 3 with "no command in input" and 12 with settings that do not parse or have the wrong type (paraphrased — no quote available because it is a tally over a generated plan file). The six examples named after the table are all among the 16.

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt:5-29`, `g3/e.out`, `g3/e2.out`

---

## Claim 6: "`ls /tmp`, `cd sub && ls` and `cd sub && git log` ask, while `cd ./sub && ls` runs"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four commands on 2.1.358 with every part allowed and `sub` present; does not establish a rule for which commands ask.
**Legibility-target:** for-author

With no hook: `ls /tmp`, `cd sub && ls` and `cd sub && git log` give PROMPTED, and `cd ./sub && ls` gives RAN. With the old hook all four run. (`cd ./sub && git log` also asks; the text does not say otherwise.)

**Evidence:** `g3/b.out`

---

## Claim 7: "129 pairs over seven probes. 53 go from running to asking, 0 the other way. That run used the hook from before its narrowing"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored file's counts; does not re-measure those probes on 2.1.354.
**Legibility-target:** for-author

Pairing each real-hook probe with its no-hook twin by order (0 mismatched commands) gives 129 pairs: 53 RAN to PROMPTED, 39 DENIED both, 28 RAN both, 9 PROMPTED both. The narrowing, 54f4eb4c, is not an ancestor of the re-run's merge 0298a02f.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`, `g3/a.sh`

---

## Claim 8: "What exists", "Invariants" and "Design choices"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:10-52`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge rule, the guard comment left alone, the `UserPromptSubmit` choice and the group's old contents; does not establish that every possible user hook group survives (a group that runs only files under our `hooks/` is taken as ours).
**Legibility-target:** for-author

- The merge drops a group when `all((.command // "") | contains($dir + "/hooks/"))` (`hooks/lib/wiring-merge.jq:40-45`), for each event the wiring carries.
- The guard's comment reads `"deny" wins over any auto-approve hook's "allow"` (`hooks/guard-trusted-writes.py:719`), which names no particular hook.
- `UserPromptSubmit` is the only group in the wiring with two hooks (paraphrased — no quote available because it is a property of the whole `hooks` section).

**Evidence:** `hooks/lib/wiring-merge.jq:38-47`, `hooks/guard-trusted-writes.py:719`, `hooks/wiring.json:55-69`, `g3/c.out`

---

## Claim 9: The pre-mortem table, rows 1 to 9

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:58-68`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated mechanism; does not establish that the image builds (row 6 says it was not built) or how the interactive screen shows the error line in row 3.
**Legibility-target:** for-orchestrator-synthesis

- **Row 1:** 0 calls start running (Claim 5).
- **Row 2:** taking the gate out of the wiring makes the retirement test fail.
- **Row 3:** `bash MISSING` exits 127. Claude Code records `"type":"hook_non_blocking_error" ... "exitCode":127` for each shell command, and the 15 verdicts equal the no-hook run's. A group shared with a user's hook and a `$HOME/...` spelling both stay after the merge.
- **Row 4:** the rule `"Bash(*.credentials.json*)"` is in the wiring, and removing it fails its test.
- **Row 6:** the cut is one layer; see Claim 1.
- **Row 8:** an entry under a former config dir stays after the merge. The old script with no `shfmt` on `PATH` prints `shfmt: command not found` to stderr, gives no decision and exits 0.
- **Row 9:** row 97 says "first re-run its tests and trust probes".
- **Rows 5 and 7** are judgments and were not verdicted.

**Evidence:** `g3/b.out`, `g3/c.out`, `g3/d.out`, `g3/f.out`, `hooks/wiring.json:134`

---

## Claim 10: Gotchas and Plan ("about 190 changed code lines, plus the 1,832"; how to run the corpus again; which cases fail on the old wiring)

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:74-98`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sizes, the re-run recipe and the two failing cases; does not judge whether Q-475 waives the size cap.
**Legibility-target:** for-author

- Dockerfile 45, wiring 46, wiring tests 59, guide 41 and README 1 make 192 lines, 2,024 with the deleted files.
- The recipe works as written (run E); the copied files need their `.txt` suffix dropped.
- With the old wiring file and the hook absent, exactly two cases fail: "every command in wiring.json points at a hook that exists" and "the retired auto-approve hook leaves already-merged settings".
- The Q-475 quotations match the archived entry.

**Evidence:** `docs/working/questions-archive.md:18353`, `g3/c.out`, `g3/e.out`

---

## Claim 11: "For the dev cycle": the check command and the follow-up list

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:100-118`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command before the release and on a hook with no command, and each pointer; does not establish the `0` after the release, which needs the new image.
**Legibility-target:** for-orchestrator-synthesis

- The command prints `1` here today, and `0` with exit 0 on a settings file whose hook has no command. The earlier form exits 5 there.
- Q-098 says "If Q-475 ... is answered [1], this watch closes". Q-492 names `trust-matrix.sh.txt` and `live-check.sh.txt`.
- The three roadmap ideas exist (`docs/roadmap.md:110`, `:352`, `:356`).
- Row 53 holds "Revisit if", and the digest prints any row matching `Revisit[^|]*` (`scripts/dev-cycle.sh:394`).
- The Claude Code install (`devcontainer-config/Dockerfile:380`) is below the removed layer, so it is redone.
- #39344 is still stated as fact in exactly the three named files, and the guard build's brief on main does not mention it.

**Evidence:** `docs/working/watching.md:83`, `docs/working/watching.md:344`, `docs/roadmap.md:110`, `scripts/dev-cycle.sh:394`, `devcontainer-config/Dockerfile:380`, `g3/f.out`

---

## Claim 12: The credentials bullet ("`cat`, not `curl -d @FILE`"; the deny holds after a hook `allow`; the glob gap)

**Location:** `guides/bare-host-hook-wiring.md:212-216`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stand-in files under the same rule shapes on 2.1.358; does not list every shell read a `Read(...)` rule stops, and the real login file was not used.
**Legibility-target:** for-author

With `Read(private.txt)` denied and `cat` and `curl` allowed, `cat private.txt` is DENIED and `curl -d @private.txt ...` RAN. With a `Bash(*.q092-canary*)` deny, `curl -d @x.q092-canary ...` is DENIED with the old hook wired too, and `cat x.q092-c*nary` RAN. Q-082's archived answer says "a PreToolUse hook `allow` does **not** override a matching `permissions.deny` rule".

**Evidence:** `g3/b.out`, `docs/working/questions-archive.md:2042-2064`

---

## Claim 13: "where an allow rule covers `ln`, `ln -sf` onto a denied path runs (Claude Code 2.1.354), and the guard does not catch it"

**Location:** `guides/bare-host-hook-wiring.md:217-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers literal, `~` and `$HOME` targets in the stored 2.1.354 verdicts and the guard on a literal settings path; does not cover spellings such as `${HOME}`, which prompt.
**Legibility-target:** for-author

Stored verdict: `p9-nohook RAN - 'ln -sf a.txt ~/.qpp/target.json'`; without the allow rule the same call is PROMPTED. Fed an `ln -sf` onto the global settings path, the guard prints nothing and exits 0. The same call with `cp` gets "deny".

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:148`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:348`, `g3/c.out`

---

## Claim 14: "No hook here approves a command" (which commands ask again; `UNWIRE hook:`; why an old entry can stay; what a missing file does)

**Location:** `guides/bare-host-hook-wiring.md:219-229`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three examples, each listed reason and the missing-file effect; does not establish that the examples are all the commands that ask, or how the error looks on the interactive screen.
**Legibility-target:** for-author

- `cd sub && git log`, `ls /tmp` and `cd /tmp; ls` run with the old hook and ask without it. `ls | wc -l` and `ls && git log | cat` run without it.
- `install.sh` prints `"  UNWIRE hook: " + tojson` for each hook the merge drops (`devcontainer-config/install.sh:1081`); the 11 selected `install-host.bats` cases pass.
- After the merge, entries in a shared group, with a `$HOME` spelling, and under another config dir all remained; the entry in our own group was gone.
- For the missing file, see Claim 9, row 3.

**Evidence:** `devcontainer-config/install.sh:1070-1088`, `g3/b.out`, `g3/c.out`, `g3/d.out`

---

## Claim 15: `_comment` on matching: hook groups by where their commands live, permission rules by their text

**Location:** `hooks/wiring.json:25-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers replacement, idempotence and a stale rule that stays; does not restate the exceptions (legacy single-slash and `Write` forms are pruned), which the comment leaves to `wiring-merge.jq`.
**Legibility-target:** for-author

A settings file holding a group of ours with the retired hook, and a deny rule no longer in the wiring, lost the group and kept the rule. A second merge gave a byte-identical file.

**Evidence:** `hooks/lib/wiring-merge.jq:38-69`, `g3/c.out`

---

## Claim 16: "Every hook here is non-blocking EXCEPT guard-trusted-writes.py ... and live-verify-gate.sh"

**Location:** `hooks/wiring.json:32-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all eight wired hooks' exits and decisions; does not cover an interpreter crash.
**Legibility-target:** for-author

The gate ends in `exit 2` on a missing trailer, and the guard emits "deny" or "ask". `claude-config-audit.sh` also has an `exit 2`, but it is a `PostToolUse` hook: "The edit itself has already happened; nothing is blocked" (`hooks/claude-config-audit.sh:16-17`). The other five end in exit 0. Decision 023 names `CC_SKIP_HOOK_WIRING=1` as the way out.

**Evidence:** `hooks/live-verify-gate.sh:253`, `hooks/claude-config-audit.sh:14-17`, `hooks/log-usage.sh:91`, `hooks/log-usage-post.sh:72`, `hooks/dd-routing-reminder.sh:56`, `hooks/batch-feedback-routing-reminder.sh:98`, `hooks/web-taint-mark.py:3`

---

## Claim 17: "issue #39344 reported that a hook 'ask' overrides permissions.deny (it did not in headless runs on 2.1.347 to 2.1.354, but the guard still defers)"

**Location:** `hooks/wiring.json:39-44`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three versions probed, 2.1.347, 2.1.348 and 2.1.354; does not establish the interactive screen or the issue's own text.
**Legibility-target:** for-author

The re-test on 2.1.347 calls the premise "**Obsolete in a headless run.**" (`docs/working/research-2026-12-15-permission-premises-retest.md:15`). The 2.1.348 run says the deny "holds against a hook `ask`" (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`). The 2.1.354 file has `p1-ask-deny DENIED ask`.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:15`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:6`

---

## Claim 18: `_comment` on `Bash(*.credentials.json*)`

**Location:** `hooks/wiring.json:46-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a command that names the file, a hook `allow`, and the glob gap, on stand-in files; does not establish the rule for every spelling.
**Legibility-target:** for-author

The evidence is Claim 12's: the `curl -d @` form is refused by the string rule and not by the `Read()` rule, and the glob spelling runs.

**Evidence:** `hooks/wiring.json:46-51`, `g3/b.out`

---

## Claim 19: The new and changed cases in the wiring tests check what they say

**Location:** `test/link-claude-home-wiring.bats:185-245`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stale-group, retirement and credentials-rule cases against six mutations; does not establish cover for a group that mixes our hook with the user's: with `all` changed to `any` in the merge, all 18 cases in this file still pass. No name or comment changed here claims that cover, and that line of the merge is not in this diff.
**Legibility-target:** for-orchestrator-synthesis

At HEAD 18 of 18 pass. The cases that fail under each mutation:

| Mutation | Cases that fail |
|---|---|
| Old wiring file, hook absent | 7, 10 (retirement) |
| Deep-equality subtraction | 9 (stale group), 10 |
| Every group on the event dropped | 3, 10, 11 |
| Gate missing from the wiring | 10 |
| Bash deny rule missing | 15 (credentials rule) |
| `any` in place of `all` | none |

The fixture's `Bash` group holds the retired hook and then the gate, as main's wiring does. The stale-group comment's history matches FP-161.

**Evidence:** `test/link-claude-home-wiring.bats:185-245`, `test/link-claude-home-wiring.bats:304-314`, `g3/c.out`

---

## Claim 20: The messages of 71f3b57f, 5e026a41 and ba461461, and completeness of the removal

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:1`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the messages' figures and the changes they name, and a whole-tree search for the hook and `shfmt`; does not cover 5e026a41's known size figure, or the review outcomes the messages report.
**Legibility-target:** for-author

- 71f3b57f: 0 of 223 and 16 (Claim 5), and 1,832 deleted lines.
- 5e026a41: the pre-mortem goes from 7 to 9 rows, and three override-log rows were added.
- ba461461: 2,024 lines (Claim 10), two more override-log rows, and the check and search-text fixes it names are in its diff.
- Outside the excluded records, the hook is named only in `docs/decisions/`, `docs/roadmap.md` (which this unit's brief says not to edit), the guide's removal notice, the guard's generic comment and the retirement test (paraphrased — no quote available because the claim covers a search result over many files). `README.md`'s hook list names only hooks that exist. The only counts of hooks found are in dated decision records.

**Evidence:** `g3/f.out`, `README.md:155-162`, `docs/roadmap.md:47`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
- **Claim 2** (`devcontainer-config/Dockerfile:423`): needs a look at elan's GitHub release page. The statement is carried over from main.

## Goal-Alignment Note

- **Success criterion:** "A report saved at the report path below, structured per the code-fact-check skill."
- **Answered:** all seven groups of claims in the brief, and the three commit messages. The corpus table was reproduced by a full re-run.
- **Out of scope:** building the image, the interactive screen, `auto` mode's classifier, the 30-day transcript counts, and the other review reports.
- **Escalate:** nothing blocks. For information: no case in `test/link-claude-home-wiring.bats` fails if the merge starts dropping a group the user shares with our hook (Claim 19); that gap is older than this branch.
