Commit: 5e089c4a

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-retire-auto-approve-hook
**Scope:** `git diff main...HEAD` (full branch), without the review reports under `docs/reviews/`; messages of 71f3b57f, 5e026a41, ba461461
**Checked:** 2026-12-24
**Total claims checked:** 23
**Summary:** 21 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Hallucination log read; no claim matches a logged pattern, and none is added.

**Execution provenance.** All runs were on 2026-12-24 (-08:00), on copies. `S` is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/g2`. The pass allows one file in the worktree, so the captured output is in `S`, not in `docs/reviews/execution-logs/`. The Claude Code probes used the real 2.1.358 binary with a fake API and a stub shell: no model call, and no probed command ran.

| Run | Command (cwd) | Exit | Time | Output |
|---|---|---|---|---|
| T1 | `bash S/t1.sh`: `bats test/link-claude-home-wiring.bats` at HEAD and with 5 mutations (clone `S/clone`) | HEAD 0, each mutation 1 | 13:55 | `S/t1.out.txt` |
| T2 | `bash S/t2.sh`: old wiring merged by the linker, then the new one; `install.sh`'s by-name program (`S/t2`) | 0 | 13:56 | `S/t2.out.txt` (its entry counts are inflated, because the temp path itself holds "auto-approve"; T3 repeats them at a neutral path) |
| T3 | `bash S/t3.sh`: old-entry variants through the linker; the old hook with and without `shfmt` (temp dir) | 0 | 14:01 | `S/t3.out.txt` |
| T4 | `bash S/t4.sh`: payloads piped to the guard (temp dir) | 0 | 14:01 | `S/t4.out.txt` |
| P1 | `bash go.sh`: the branch's `rerun.sh.txt` on a checkout of 105c7dc8 (`S/rr`) | 0 | 13:57 to 14:02 | `S/rr/res/rerun.txt` |
| P2 | `bash extra.sh` (`S/rr`) | 0 | 14:02 | `S/extra.out.txt` |
| P3 | `bash cdsub.sh`, `bash cdsub2.sh` (`S/rr`) | 0 | 14:03, 14:04 | `S/cdsub.out.txt`, `S/cdsub2.out.txt` |
| P4 | `bash last.sh` (`S/rr`) | 0 | 14:04 | `S/last.out.txt` |

---

## Claim 1: "elan is fetched from its GitHub release at a pinned version, like git-delta above, and verified against per-arch SHA-256 digests pinned as build ARGs"

**Location:** `devcontainer-config/Dockerfile:421-423`
**Type:** Configuration / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the elan layer, the git-delta comparison and leftover references to the removed layer; does not establish that the image builds (not built).
**Legibility-target:** for-author

`echo "${ELAN_SHA}  elan.tar.gz" | sha256sum -c - && \` (in the elan `RUN`, read to its end at `elan --version`) uses `ELAN_SHA256_AMD64` or `ELAN_SHA256_ARM64`. git-delta is pinned by `ARG GIT_DELTA_VERSION=0.18.2` (`:89`). No `shfmt` or `SHFMT_` is left in `devcontainer-config/`, `scripts/`, `test/` or `skills/` (paraphrased — no quote available because the claim covers absence: no search hits).

**Evidence:** `devcontainer-config/Dockerfile:89-93`, `devcontainer-config/Dockerfile:421-450`

---

## Claim 2: "the release publishes no checksum asset to `sha256sum -c` against"

**Location:** `devcontainer-config/Dockerfile:422-423`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only whether this can be confirmed here; does not suggest that it is false.
**Legibility-target:** for-author

It is a fact about the elan v4.2.4 release page, which needs the network. The branch reworded the sentence and did not add the claim. Repository records agree with it: Q-012 collected the digests by hashing the downloads, `curl -sL "https://github.com/leanprover/elan/releases/download/$V/elan-$t.tar.gz" | sha256sum` (`docs/working/questions-archive.md:841`).

**Evidence:** `docs/working/questions-archive.md:827-845`

---

## Claim 3: Amendment C: "deep equality" and "Editing `wiring.json` strands the old entry" are history "since FP-161's fix (2026-09-12)"

**Location:** `docs/decisions/023-wire-hooks-from-the-image.md:176-182`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers hook groups, the fix's date and that both phrases stand in the older text; does not cover permission rules, which are still matched by text (claim 7).
**Legibility-target:** for-author

FP-161 reads `symptom:wiring-merge-by-deep-equality-leaves-stale-group-beside-new … ref:95f5a86` (`docs/failure-patterns.md:304`), and 95f5a86 is dated 2026-09-12. The merge tests `contains($dir + "/hooks/")` for every command of a group (`hooks/lib/wiring-merge.jq`, the `.hooks[$ev]` reduce; whole program read). T1: with deep-equality subtraction put back, the stale-group and retirement cases both fail.

**Evidence:** `docs/failure-patterns.md:304`, `docs/decisions/023-wire-hooks-from-the-image.md:97-99`, `hooks/lib/wiring-merge.jq`, `S/t1.out.txt`

---

## Claim 4: Row 97's figures: "8 of 65,154 shell commands, and all 8 run without it", "600 real commands … saved none", "0.1 to 0.2 s", "about 1,800 lines", added in July

**Location:** `docs/decisions/log.md:120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cited research and git history; does not re-measure the transcript counts or the 600-command replay, whose scripts were not kept.
**Legibility-target:** for-author

The research says "It approved 8 of 65,154 commands … all 8 run", "0 of 600 replayed with this project's rules", and "0.16 s as installed, 0.23 s as on main" (`docs/working/research-2026-12-23-auto-approve-widening.md`, section 2). The two files are 1,073 and 759 lines at 105c7dc8, 1,832 together. The hook was added in 6818d3515, 2026-07-09.

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md`, `docs/decisions/log.md:120`

---

## Claim 5: "No hook approves a command any more"; `shfmt`, "which nothing else in this repo used"

**Location:** `docs/decisions/log.md:120`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this repo's hooks and tracked files; does not cover hooks from plugins or a user's own settings.
**Legibility-target:** for-author

The only `permissionDecision` producer left in `hooks/` is the guard, whose `emit(` calls pass `"deny"` or `"ask"` (`hooks/guard-trusted-writes.py:321-331`, `:726`, `:778`, `:786`). At 105c7dc8, `git grep -il shfmt` lists the hook, `README.md`, the Dockerfile, decision records, old records and run data (paraphrased — no quote available because it is a file list).

**Evidence:** `hooks/guard-trusted-writes.py:210-215`, `hooks/guard-trusted-writes.py:321-331`

---

## Claim 6: README and other live text no longer describe the hook, or a hook count, as present

**Location:** `README.md:155-163`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers README, AGENTS.md, guides, workflows, skills, scripts, hooks, the global instructions and the tests; does not cover the records the brief puts out of scope, or the roadmap and watch entries the research doc lists for the cycle.
**Legibility-target:** for-orchestrator-synthesis

The remaining live mentions are the guide's removal notice, the retirement test, and the guard's comment `# "deny" wins over any auto-approve hook's "allow"` (`hooks/guard-trusted-writes.py:719`), which speaks of any such hook. No live text gives a number of hooks (paraphrased — no quote available because the claim covers absence: no search hits). Decision-log row 23's "nine hooks" is history.

**Evidence:** `README.md:155-163`, `hooks/guard-trusted-writes.py:719`

---

## Claim 7: "a group that runs only files under the config dir's hooks/ is replaced … Permission rules are matched by their text, so one edited or removed below stays there"

**Location:** `hooks/wiring.json:25-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers events the wiring still carries, reruns, and a removed permission rule; does not cover an event the wiring drops altogether (the text limits itself to "each event below") or the legacy spellings the merge also prunes, for which the text points to the merge program.
**Legibility-target:** for-author

T2: settings made by the old wiring go from 9 hook commands to 8 and stay at 8 on a rerun. An added `Bash(foo)` deny was still there after it left the wiring. T3: a plain old entry goes from 1 to 0.

**Evidence:** `hooks/lib/wiring-merge.jq`, `S/t2.out.txt`, `S/t3.out.txt`

---

## Claim 8: "Every hook here is non-blocking EXCEPT guard-trusted-writes.py … and live-verify-gate.sh"

**Location:** `hooks/wiring.json:32-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether a wired hook can stop a tool call; does not cover the correctness of what the two hooks block.
**Legibility-target:** for-author

`live-verify-gate.sh` ends in `exit 2` (`:253`) and the guard emits `deny`. The one other `exit 2` is in `claude-config-audit.sh:121`, wired under `PostToolUse`, so it reports after the edit. The other hooks hold no `exit 2` and no decision output (paraphrased — no quote available because the claim covers absence: no search hits). The opt-out is `if [ "${CC_SKIP_HOOK_WIRING:-}" = "1" ]` in `devcontainer-config/link-claude-home.sh`; T3 shows that it leaves the settings alone.

**Evidence:** `hooks/live-verify-gate.sh:253`, `hooks/claude-config-audit.sh:121`, `S/t3.out.txt`

---

## Claim 9: issue #39344 "reported that a hook 'ask' overrides permissions.deny (it did not in headless runs on 2.1.347 to 2.1.354 …)"

**Location:** `hooks/wiring.json:39-45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three versions measured (2.1.347, 2.1.348, 2.1.354); does not cover the versions between them, the interactive screen or the issue's own text.
**Legibility-target:** for-author

2.1.347: "on 2.1.347 a hook `ask` does not override a deny rule" (`docs/working/research-2026-12-15-permission-premises-retest.md`, P1). 2.1.348: "DENIED with either hook" (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:49`). 2.1.354: the stored verdicts hold probe P1 for that version. The guard still defers: `# DO NOT "ask": that would override your permissions.deny (#39344).` (`hooks/guard-trusted-writes.py:757`).

**Evidence:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:49`, `hooks/guard-trusted-writes.py:757`

---

## Claim 10: the credentials passage: `Read()` does not cover every shell read; the `Bash` rule refuses a command that names the file, even after a hook's allow; a glob gets past it

**Location:** `hooks/wiring.json:47-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these spellings on 2.1.358 against stand-in files with the same rule shapes; does not cover the real login file or every reader.
**Legibility-target:** for-author

P2, with an allow-all hook and a `Bash(*.qppcredentials.json*)` deny: `curl -d @$HOME/.qpp/.qppcredentials.json …` DENIED, `cat ~/.qpp/.qppcredentials.json` DENIED, `cat ~/.qpp/.qppc*` RAN. With only a `Read(...)` deny: `cat` and `head` DENIED, both `curl -d @…` spellings RAN.

**Evidence:** `S/extra.out.txt`, `hooks/wiring.json:47-52`

---

## Claim 11: the guide: "`cat`, not `curl -d @FILE`"; "`ln -sf` onto a denied path runs (Claude Code 2.1.354), and the guard does not catch it"

**Location:** `guides/bare-host-hook-wiring.md:212-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an allow-listed `ln` with an `Edit` deny, and the guard outside a web-tainted session; does not cover other writers.
**Legibility-target:** for-author

P2: `ln -sf a ~/.qpp/settings.json` RAN under `Edit(~/.qpp/**)`, while `cp a ~/.qpp/settings.json` was DENIED. T4: the guard printed nothing for `ln -sf` onto the config dir's settings file and `deny` for the same `cp`. So the 2.1.354 result also holds on 2.1.358. For `cat` and `curl`, see claim 10.

**Evidence:** `S/extra.out.txt`, `S/t4.out.txt`

---

## Claim 12: "In other modes some commands it approved ask again although your rules allow every part, such as `cd DIR && git log`, or `ls /tmp` and `cd /tmp; ls`"; in `auto` mode its 8 commands run without it

**Location:** `guides/bare-host-hook-wiring.md:219-225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named commands in default mode and the two command forms the 8 took; does not replay the 8 originals or cover other permission modes.
**Legibility-target:** for-author

P4: the old hook answers `allow` for all three. P2 and P3: with no hook, all three are PROMPTED under rules that allow each part, while `git log | head -5` and `ls && git status` RAN. P2, in a session that reported `"permissionMode": "auto"`: `git -C /workspace branch -d foo` and `git -C /workspace show HEAD` RAN by rule.

**Evidence:** `S/last.out.txt`, `S/extra.out.txt`, `S/cdsub.out.txt`

---

## Claim 13: "`install.sh` unwires it (its review shows an `UNWIRE hook:` line)", the reasons an old entry can stay, and what each leaves

**Location:** `guides/bare-host-hook-wiring.md:226-230`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the by-name program, each listed reason, and that a missing hook file does not block; does not cover a full `install.sh` run or how the error looks on the interactive screen (the headless output showed none).
**Legibility-target:** for-author

T2: the program from `install.sh:1071-1086` prints `UNWIRE hook: "PreToolUse [Bash] bash …/hooks/auto-approve-allowed-commands.sh"`. T3: the entry stays when it shares a group with a user's hook, is spelled `$HOME/...`, names another config dir, or the merge is skipped. `bash MISSING` exits 127 (T2); with such a hook wired, `ls` RAN and `touch x` PROMPTED (P2), so it neither blocks nor approves. An old copy goes on approving while `shfmt` is present (T3).

**Evidence:** `devcontainer-config/install.sh:1071-1086`, `S/t2.out.txt`, `S/t3.out.txt`, `S/extra.out.txt`

---

## Claim 14: "a stale version of one of our groups is replaced, not duplicated", and its comments

**Location:** `test/link-claude-home-wiring.bats:185-211`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the case passes at HEAD and fails without the behaviour it names; does not cover groups that share a file with a user's hook.
**Legibility-target:** for-author

T1: all 18 cases pass at HEAD. With deep-equality subtraction in the merge program, this case fails, as its comment says. The `UserPromptSubmit` group holds two hooks in `hooks/wiring.json`, and the case checks that before it runs the linker.

**Evidence:** `test/link-claude-home-wiring.bats:185-211`, `S/t1.out.txt`

---

## Claim 15: "the retired auto-approve hook leaves already-merged settings; the user's own Bash hook stays", and the reworded credentials comment

**Location:** `test/link-claude-home-wiring.bats:213-243`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the entry's removal, the user's hook, the gate and the guard, and the credentials case at `:304`; does not cover an entry in a mixed group.
**Legibility-target:** for-author

T1: the retirement case fails with the old wiring, with deep-equality subtraction, with a merge that drops foreign groups (`not wired exactly once: bash /user/own.sh`), and with the gate taken out of the wiring (`not wired exactly once: …live-verify-gate.sh`). The credentials case fails when the wiring lacks the `Bash` rule. The fixture's Bash group has the same two commands, in the same order, as the old wiring.

**Evidence:** `test/link-claude-home-wiring.bats:213-243`, `test/link-claude-home-wiring.bats:304-314`, `S/t1.out.txt`

---

## Claim 16: the corpus table: 6, 128, 71, 16, 0 and 2 of 223 calls, 15 records left out, on 2.1.358

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:27-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded corpus in default mode, headless, on 2.1.358; does not prove the result for commands outside the corpus.
**Legibility-target:** for-orchestrator-synthesis

P1 repeated the whole procedure from the doc's own instructions. Its output differs from `rerun.out.txt` in the work folder's name only: the same counts, the same 16 commands, and "not RAN with the hook, RAN without it: 0". The rows add up to 223.

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt`, `S/rr/res/rerun.txt`

---

## Claim 17a: "`rerun.out.txt` lists the 16. They include …"; "`ls /tmp` … and `cd sub && git log` ask, while `cd ./sub && ls` runs"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these commands on 2.1.358 in default mode; does not cover `cd sub && ls`, which is claim 17b.
**Legibility-target:** for-author

The six examples are all in the recorded list of 16. P3 gave the same verdicts for `ls /tmp`, `cd sub && git log` and `cd ./sub && ls` under every rule set tried.

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt`, `S/cdsub.out.txt`, `S/cdsub2.out.txt`

---

## Claim 17b: "The review's live probes on the same version found more, every part allowed: … `cd sub && ls` … ask"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `cd sub && ls` on 2.1.358, headless, default mode; does not establish which kinds of `Read(...)` rule matter beyond the two sets tried, or why.
**Legibility-target:** for-author

`cd sub && ls` asks only when the settings hold a `Read(...)` deny rule. P3 ran it with `cd` and `ls` allowed:

| Other rules in the settings | `cd sub && ls` | `cd ./sub && ls` |
|---|---|---|
| None | RAN | RAN |
| `Edit(...)` deny, `Bash(rm:*)` deny, or `Bash(rm:*)` ask | RAN | RAN |
| `Read(~/.qpp/cred.json)` deny | **PROMPTED** | RAN |
| A deny set shaped like `hooks/wiring.json`'s | **PROMPTED** | RAN |

It also RAN with no rules at all, with `sub` present or absent, with `CDPATH` set, and outside a git repository. The wiring always ships `Read(...)` denies (`"Read(/{{CLAUDE_DIR}}/.credentials.json)"`, `hooks/wiring.json`), so the sentence holds for settings this repo wires. The precise version adds "with a `Read(...)` deny rule in the settings, as this repo's wiring has". The guide does not use this example.

**Evidence** (verbatim, `:38`): "The review's live probes on the same version found more, every part allowed: `ls /tmp`, `cd sub && ls` and `cd sub && git log` ask, while `cd ./sub && ls` runs." Also `S/cdsub.out.txt`, `S/cdsub2.out.txt`

---

## Claim 18: "129 pairs over seven probes. 53 go from running to asking, 0 the other way. That run used the hook from before its narrowing"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a recount of the stored file; does not re-run those probes.
**Legibility-target:** for-author

Recounted: P3 8, P4a 1, P4b 1, P8 9, P9 40, P10 35 and P10 with the absolute deny 35, which is 129. 53 run to ask, 39 denied both ways, 28 run both ways, 9 ask both ways, none from ask or denied to run. On the hook's version: "When `fix/auto-approve-narrowing` lands, about 50 of those rows should move from RAN to PROMPTED" (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:193`).

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:193`

---

## Claim 19: the nine pre-mortem rows

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:60-68`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's factual statement about code or records; does not cover its predictions about people (row 5) or that the image builds (row 6 says it was not built).
**Legibility-target:** for-orchestrator-synthesis

- Row 1: "It never emits "ask", "deny" or "defer"" (the old hook's header, ROLE, at 105c7dc8), and claim 16.
- Rows 2 and 4: claim 15.
- Rows 3 and 8: claim 13. Without `shfmt` on `PATH`, the old hook gives no answer and exits 0 (T3).
- Row 6: the diff removes one whole `RUN` layer with its comment and three `ARG`s; claim 1.
- Rows 5 and 9: row 97 names the sign, and says "first re-run its tests and trust probes on the Claude Code version then installed" (`docs/decisions/log.md:120`).
- Row 7 follows from row 1.

**Evidence:** `S/t1.out.txt`, `S/t3.out.txt`, `S/extra.out.txt`, `docs/decisions/log.md:120`

---

## Claim 20: the remaining research statements: size and cap, "With the old `hooks/wiring.json` the first case fails, as does the existing case", and the steps to run the corpus again

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:78-98`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated numbers, quotes and commands; does not judge whether Q-475's wording amounts to a waiver.
**Legibility-target:** for-author

The size-gate command gives 2,024, so 192 besides the 1,832. T1 with the old wiring fails exactly two cases: the retirement case and "every command in wiring.json points at a hook that exists". The quoted Q-475 option text matches `docs/working/questions-archive.md:18377`. P1 followed the re-run steps as written and they work.

**Evidence:** `workflows/pr-prep.md:86-96`, `docs/working/questions-archive.md:18377`, `S/t1.out.txt`, `S/rr/res/rerun.txt`

---

## Claim 21: "For the dev cycle": the check command prints 1 before the release and 0 after; the cache, Q-492, roadmap, row 53 and #39344 bullets

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:100-118`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command on this container's settings and on merged copies, and each cited entry; does not cover the released image.
**Legibility-target:** for-orchestrator-synthesis

- The command prints `1` on this container's settings today, and `0` after the new merge, also beside a hook with no `command` field (T3).
- `CLAUDE_CODE_VERSION` is `latest` (`devcontainer-config/devcontainer.json:29`), its install sits below the removed layer (`devcontainer-config/Dockerfile:380`), and the mod check runs at `:524` and `:531`.
- Q-492 asks for `trust-matrix.sh.txt` and `live-check.sh.txt` (`docs/working/watching.md:353`). The three roadmap ideas are at `docs/roadmap.md:110`, `:352` and `:356`.
- Row 53 holds "Revisit if the hook is ever relied on", which the digest greps for (`scripts/dev-cycle.sh:394`).
- #39344 stands as fact at `hooks/guard-trusted-writes.py:757`, `test/hooks/guard-trusted-writes.bats:16` and `test/link-claude-home-wiring.bats:282`. The guard build's brief does not mention it.

**Evidence:** `S/t3.out.txt`, `docs/working/watching.md:353`, `docs/roadmap.md:110`, `scripts/dev-cycle.sh:394`, `devcontainer-config/Dockerfile:380`

---

## Claim 22: the three commit messages

**Location:** commits 71f3b57f, 5e026a41, ba461461
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the factual statements about code, counts and files; does not cover the known size figure in 5e026a41 ("about 2,010", really 2,024) or what the earlier passes found.
**Legibility-target:** for-author

- 71f3b57f: 0 of 223 start running and 16 ask again (claim 16); 1,832 deleted lines; `shfmt` had no other user (claim 5).
- 5e026a41: its diff adds pre-mortem rows 8 and 9, and changes the amendment, the guide, the wiring comment and row 97 as it says.
- ba461461: 2,024 lines by the size-gate command; two pre-mortem rows (3 and 8) changed; the check command gained `// ""`; the test's search text became `auto-approve-allowed-commands`. The path clash it describes is real: this check's own temp path, named after the branch, inflated a search for `auto-approve` (T2).

**Evidence:** `S/t2.out.txt`, `S/rr/res/rerun.txt`, `docs/reviews/override-log.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 17b** (`docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`): `cd sub && ls` asks only when the settings hold a `Read(...)` deny rule, as this repo's wiring does; with allow rules alone it runs. Add that condition or drop the example.

### Unverifiable
- **Claim 2** (`devcontainer-config/Dockerfile:422-423`): that the elan release publishes no checksum asset needs a look at the release page. The claim is older than the branch.

## Goal-Alignment Note

- **Success criterion:** A report saved at the report path below, structured per the code-fact-check skill.
- **Answered:** All seven items of the brief and the three commit messages. The corpus run was repeated in full and matches the record.
- **Out of scope:** Building the image, a full `install.sh` run, the interactive screen, and re-measuring the 30-day transcript counts.
- **Escalate:** Nothing blocks. Claim 17b is a one-clause correction in a working doc.
