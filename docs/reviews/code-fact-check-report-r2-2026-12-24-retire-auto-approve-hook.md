Commit: 5e026a41

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-24-retire-auto-approve-hook`)
**Scope:** `git diff main...HEAD` (merge base 105c7dc8, HEAD 5e026a41) and its two commit messages; `docs/reviews/` left out, per the brief
**Checked:** 2026-12-24
**Total claims checked:** 34
**Summary:** 29 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none is a fabrication, so that log is unchanged.

## Executed runs (provenance for every `executed` claim)

`S` is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f2`. All ran on copies (`git archive`) of the commit; the worktree was not touched.

| Run | Command | Working directory | Exit | Time (UTC) | Captured output |
|---|---|---|---|---|---|
| R1 | `bash S/live/run.sh`: real `claude` 2.1.358, fake API, stub shell, default mode, 22 commands with no hook and again with the hook of 105c7dc8, plus a wired hook whose file is missing | fresh dir under `S` | 0 | 21:35:11 to 21:36:08 | `S/live.out.txt` |
| R2 | `bash S/live/run2.sh`: as R1, no hook, with a real `sub/` folder in the project | fresh dir under `S` | 0 | 21:39:36 to 21:39:41 | `S/live2.out.txt` |
| R3 | `bash S/bats-mut.sh`: the wiring suite as committed, 7 mutations, merge probes, the installer's listing program, the guard, the old hook with and without `shfmt` | copy under `S` | 0 | 21:35:14 to 21:38:20 | `S/bats-mut.out.txt` |
| R4 | `python3 -I S/count.py runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv` | the worktree | 0 | 21:34:19 | `S/count.out.txt` |
| R5 | `timeout 160 bats -j 4 test/hooks/` | copy under `S` | 0 | 21:40:13 to 21:42:46 | `S/hooks-bats.out.txt` |

The live results are true of Claude Code 2.1.358, in headless sessions, on this date.

---

## Claim 1: the README's hook list, now without the auto-approve entry

**Location:** `README.md:154-162`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that every hook listed exists and is wired and that no wired hook is missing from the list; does not establish each entry's description beyond the two hooks run in R3 and R5.
**Legibility-target:** for-orchestrator-synthesis

The eight wired commands in `hooks/wiring.json` (`batch-feedback-routing-reminder.sh`, `dd-routing-reminder.sh`, `guard-trusted-writes.py`, `live-verify-gate.sh`, `log-usage.sh`, `claude-config-audit.sh`, `web-taint-mark.py`, `log-usage-post.sh`) are the ones the README lists (paraphrased — no quote available because the claim spans two lists).

**Evidence:** `README.md:154-162`, `hooks/wiring.json:54-129`

---

## Claim 2a: "elan is fetched from its GitHub release at a pinned version, like git-delta above, and verified against per-arch SHA-256 digests pinned as build ARGs"

**Location:** `devcontainer-config/Dockerfile:421`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pinned version, the digests and the check in the layer, and that no reference to the removed layer or its variables is left; does not establish that the image builds (no Docker here).
**Legibility-target:** for-orchestrator-synthesis

`ARG GIT_DELTA_VERSION=0.18.2` (`Dockerfile:89`) is above, and the elan layer runs `echo "${ELAN_SHA}  elan.tar.gz" | sha256sum -c -` (excerpt from the `RUN` at `Dockerfile:434`; the layer continues to `elan --version` — read). `rg -i shfmt` over `devcontainer-config/`, `scripts/`, `test/`, `skills/`, `workflows/`, `guides/` finds nothing (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `devcontainer-config/Dockerfile:89`, `devcontainer-config/Dockerfile:421-450`

---

## Claim 2b: "the release publishes no checksum asset to `sha256sum -c` against"

**Location:** `devcontainer-config/Dockerfile:422`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond that the statement was there before this branch in other words; does not establish what elan's v4.2.4 release holds.
**Legibility-target:** for-orchestrator-synthesis

It is a fact about a GitHub release page, and this pass may not fetch. The old text said the same: "the release publishes no checksum asset to `-c` against" (`Dockerfile:462` at 105c7dc8). The branch only reworded it. To verify: list the assets of elan v4.2.4.

**Evidence:** `devcontainer-config/Dockerfile:421-423`

---

## Claim 3: "So is "deep equality" in the merge's description and the consequence "Editing `wiring.json` strands the old entry": since FP-161's fix (2026-09-12) the merge matches our hook groups by where they live, which is why this removal reaches old settings by itself."

**Location:** `docs/decisions/023-wire-hooks-from-the-image.md:180`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers hook groups, the date and the effect on an old entry; does not cover permission rules, which are still matched by equal text (Claim 25), so "history" holds for the hook half of the merge only.
**Legibility-target:** for-orchestrator-synthesis

The entry reads `**FP-161** 2026-09-12 symptom:wiring-merge-by-deep-equality-leaves-stale-group-beside-new` with `ref:95f5a86` (`docs/failure-patterns.md:304`); that commit is dated 2026-09-12. The merge selects groups with `contains($dir + "/hooks/")` (`hooks/lib/wiring-merge.jq`; the whole file was read). In R3, settings merged from the old wiring held the entry once, and zero times after the new merge.

**Evidence:** `docs/failure-patterns.md:304`, `hooks/lib/wiring-merge.jq:35-46`, `S/bats-mut.out.txt`

---

## Claim 4: "The auto-approve hook is removed: [script, test file, wiring entry] and the image's `shfmt` layer, which nothing else in this repo used. No hook approves a command any more."

**Location:** `docs/decisions/log.md:120`
**Type:** Architectural / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hooks this repo wires; does not cover hooks a user or a plugin adds.
**Legibility-target:** for-orchestrator-synthesis

The only decisions any wired hook emits are the guard's `emit("deny", …)` and `emit("ask", …)` (`hooks/guard-trusted-writes.py:321-331`, `:726`, `:778`, `:786`) and the commit gate's `exit 2` (`hooks/live-verify-gate.sh:253`). The one `"allow"` in `hooks/` is in a comment: `# "deny" wins over any auto-approve hook's "allow" (deny > ... > allow).` (`hooks/guard-trusted-writes.py:719`). At 105c7dc8 no code but the hook used `shfmt` (paraphrased — no quote available because the claim covers absence of code; `git grep -il shfmt 105c7dc8`).

**Evidence:** `hooks/guard-trusted-writes.py:719`, `hooks/live-verify-gate.sh:253`, `hooks/wiring.json:54-129`

---

## Claim 5: "In 30 days here the hook approved 8 of 65,154 shell commands, and all 8 run without it; of 600 real commands replayed outside `auto` mode with this project's rules, it saved none. It took 0.1 to 0.2 s of run time on each shell command, and about 1,800 lines had to be kept matched"

**Location:** `docs/decisions/log.md:120`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the cited research and the line count; does not re-establish the transcript counts or the replay, whose scripts were not kept.
**Legibility-target:** for-orchestrator-synthesis

The research says "It approved 8 of 65,154 commands … Replayed with no hook and the same rules, all 8 run" (`docs/working/research-2026-12-23-auto-approve-widening.md:65`), "0 of 600 replayed with this project's rules" and "0.16 s as installed, 0.23 s as on main" (`:98`). 0.23 rounds to the row's 0.2. The two files are 1,073 and 759 lines, 1,832 together.

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:65`, `docs/working/research-2026-12-23-auto-approve-widening.md:98`

---

## Claim 6: Claude Code "now can" match piped and compound commands against allow rules; the credentials deny rule stays and "Claude Code applies it itself"; someone who allows `cd` and `git` "is asked about one-liners such as `cd DIR && git log`"

**Location:** `docs/decisions/log.md:120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these shapes in default mode on 2.1.358, with a stand-in name for the credentials file; does not establish every compound shape or the interactive screen.
**Legibility-target:** for-orchestrator-synthesis

With no hook, R1 gave RAN for `git log | wc -l` and `git log && ls`, PROMPTED for `cd sub && git log`, and DENIED for `curl -d @$HOME/x.q092-canary …` under the same-shaped rule `Bash(*.q092-canary*)`. The rule itself is at `hooks/wiring.json` in `permissions.deny`: `"Bash(*.credentials.json*)"`. The log's links to rows 23, 53, 64 and Q-475 [1] resolve.

**Evidence:** `S/live.out.txt`, `hooks/wiring.json:131-143`

---

## Claim 7: "A search of the whole tree for the name found only the hook, its README entry, the Dockerfile, decision records, and old records and run data."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:15`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tree at 105c7dc8; does not cover other repositories that use the image.
**Legibility-target:** for-orchestrator-synthesis

Outside `docs/reviews`, `docs/working`, `runs` and `archive`, `git grep -il shfmt 105c7dc8` lists `README.md`, `devcontainer-config/Dockerfile`, decision 023, `docs/decisions/log.md`, one owner answers file and the hook (paraphrased — no quote available because it is a file list). The other statements in "What exists" (`:12-14`) also hold: 1,073 and 759 lines, wired beside the commit gate, merged at each start.

**Evidence:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:12-15`

---

## Claim 8: the corpus table (6, 128, 71, 16, 0, 2) and "223 distinct calls where the earlier runs had 168"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the stored output, and that 11 of my own live rows moved the same way; does not repeat the 223-call run.
**Legibility-target:** for-orchestrator-synthesis

`rerun.out.txt` has `distinct calls: 223`, `DENIED    without DENIED    6`, `MISSING   without MISSING   2`, `PROMPTED  without PROMPTED  128`, `RAN       without PROMPTED  16`, `RAN       without RAN       71` and `not RAN with the hook, RAN without it: 0`. They add up to 223. The 2.1.354 record says "Corpus: 168 distinct calls" (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:68`). In R1 no command ran without the hook that did not run with it.

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt:5-11`, `S/live.out.txt`

---

## Claim 9: "The hook's own test file was recorded … and every command issued twice to the real `claude` 2.1.358"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the word "every"; does not question the table, which counts issued calls only.
**Legibility-target:** for-author

The run's own output says `groups: 28 calls: 285 distinct cmds: 223 skipped: 15`. The planner leaves out recorded calls with no command, calls to the hook's extractor, and calls whose settings a test made malformed (the harness's `plan.py`: `skipped.append({"test": c["test"], "cmd": cmd, "why": str(e)})`; excerpt ends inside the loop, the rest was read). Precise version: every distinct command was issued twice, except 15 recorded calls that hold no command or whose settings a test had broken on purpose. For the malformed-settings calls the old hook approved nothing by design, so the "0" is not in doubt.

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt:4`, `docs/working/research-2026-12-24-retire-auto-approve-hook.md:27`

---

## Claim 10: "The 16 are: a path outside the project, alone or after `cd` (`ls /tmp`, `cd /tmp; ls`), a folder change before a command that writes (`cd sub && mv a b`; before `git` too, by the fact-check's probe), a variable …"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the classes named against the 16 stored rows and against live probes; does not establish Claude Code's internal reason for each prompt.
**Legibility-target:** for-author

All 16 stored rows fall under a class the sentence names. Two details are off:

- **The folder-change class is wider than "a command that writes" or `git`.** With `cd`, `ls` and `cat` allowed and a real `sub/` folder, `cd sub && ls` and `cd sub && cat x` also asked in R2 (`PROMPTED  hook=- | 'cd sub && ls'`), while `ls sub` ran. In R1 the old hook approved `cd sub && ls`. No such read-only call is among the 16, so the list is right as a list, but the next section uses it as "the shapes above ask again" (`:44`), and there it leaves out the plainest shape. Precise version: a folder change before any other command.
- **`ls /tmp` alone is not one of the 16.** The stored row is `'ls -la\nls /tmp'`. Alone, it does ask (R1), so only the example is loose.

The guide's wording ("some commands it approved ask again … such as") does not have this problem.

**Evidence:** `runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt:12-29`, `S/live.out.txt`, `S/live2.out.txt`

---

## Claim 11: "129 pairs over seven probes. 53 go from running to asking, 0 the other way. That run used the hook from before its narrowing."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored file, paired by command; does not re-run those probes.
**Legibility-target:** for-orchestrator-synthesis

R4's recount: `pairs 129 {('PROMPTED', 'PROMPTED'): 9, ('RAN', 'RAN'): 28, ('RAN', 'PROMPTED'): 53, ('DENIED', 'DENIED'): 39}` over P3, P4a, P4b, P8, P9, P10 and P10-absdeny. The re-run's merge 0298a02f is an ancestor of the narrowing 54f4eb4c.

**Evidence:** `S/count.out.txt`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`

---

## Claim 12: pre-mortem rows 1, 2, 4, 5, 6, 7 and 9, and the invariants

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:60`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each row says of the code and tests; does not establish that the image builds, which row 6 itself says was not tried.
**Legibility-target:** for-orchestrator-synthesis

- **Row 1:** the removed hook's header says it "emits one decision, "allow", or nothing" (`hooks/auto-approve-allowed-commands.sh` at 105c7dc8, ROLE); the live and stored tables show 0 calls that start running.
- **Row 2:** with the commit gate taken out of the wiring, the new case fails (R3, M7).
- **Row 4:** the rule is in `hooks/wiring.json`; without it "the merged settings carry the Bash deny rule" fails (R3, M5).
- **Row 6:** the Dockerfile diff is one whole layer plus the elan comment.
- **Row 9:** row 97 says "first re-run its tests and trust probes on the Claude Code version then installed".
- **Invariants:** the diff does not touch `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh` or any deny rule, and the guard's comment reads "any auto-approve hook's "allow"" (`:719`).

Rows 5 and 7 are judgments with no false fact in them.

**Evidence:** `S/bats-mut.out.txt`, `hooks/guard-trusted-writes.py:719`, `docs/decisions/log.md:120`

---

## Claim 13: pre-mortem row 8, the hook goes on approving "Only for an entry under a former config dir or spelled another way (`$HOME/...`)"; row 3, the missing-file error "Happens where the user put their own hook into our group, or the merge did not run"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:67`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers which cause leads to which outcome; does not dispute that each listed entry stays, or that nothing is loosened.
**Legibility-target:** for-author

Each entry named does survive the merge (R3: shared group, `$HOME` spelling and other config dir each leave a count of 1). What is misplaced is `$HOME/...`. That entry points at the current config dir, where the old file is gone once the new payload is in place: in the container `hooks` is a link to the image's payload (`ln -sfn "$SRC/$name" "$target"`, `devcontainer-config/link-claude-home.sh:63`), and on a bare host the installer moves it away (`line="MOVE to backup (not in the repo): $f"`, `devcontainer-config/install.sh:980`). So it gives row 3's outcome, an error line, and row 3 does not list it. Only a former config dir, or a host where `install.sh` was not rerun, keeps the old file.

The rest of both rows holds: `bash MISSING` exits 127 (R3). A wired hook whose file is missing changed no verdict in R1: `ls -la` RAN, `touch x` PROMPTED, `cat private.txt` DENIED. Without `shfmt` the old hook gives no decision and exits 0 (R3; it does print a parse error on stderr, so "says nothing" means no answer).

The guide's last bullet has it right: it lists the reasons together, then says what happens with the file gone and with an old copy there.

**Evidence:** `S/bats-mut.out.txt`, `S/live.out.txt`, `devcontainer-config/link-claude-home.sh:60-71`, `devcontainer-config/install.sh:963-985`

---

## Claim 14: "Size: about 170 changed code lines, plus the 1,832 deleted with the two files."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:89`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count by the size gate's own command in `workflows/pr-prep.md` step 1a; does not bear on the cap, which is passed either way.
**Legibility-target:** for-author

The count is 2,008 at 71f3b57f and 2,024 at HEAD (paraphrased — no quote available because the numbers are command output, not source). Less 1,832, that is 176 at the first commit and 192 now. Precise version: about 190.

**Evidence:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:89`, `workflows/pr-prep.md:91`

---

## Claim 15: "With the old `hooks/wiring.json` the first case fails, as does the existing case that every wired hook exists."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wiring suite only.
**Legibility-target:** for-orchestrator-synthesis

R3, M1 printed exactly `not ok 7 every command in wiring.json points at a hook that exists` and `not ok 10 the retired auto-approve hook leaves already-merged settings; …`.

**Evidence:** `S/bats-mut.out.txt`

---

## Claim 16: the check command: "`0` means the entry is gone. Before the release the same command prints `1`."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:105`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's settings and merged fixtures; does not cover settings with a hook that has no `command` (a `prompt` hook), where the command prints a jq error and exits 5 instead of a number.
**Legibility-target:** for-orchestrator-synthesis

On this container's live settings it printed `1`. On a fixture merged with the old wiring it printed `1`, and after the new merge `0` (R3). Every hook in this container's settings has a `command`, so the jq error does not arise here. The `UNWIRE hook:` line also holds: the installer's own listing program printed `UNWIRE hook: "PreToolUse [Bash] bash /x/.claude/hooks/auto-approve-allowed-commands.sh"`.

**Evidence:** `S/bats-mut.out.txt`, `docs/working/research-2026-12-24-retire-auto-approve-hook.md:104-111`

---

## Claim 17: "The next image build redoes every layer below the removed one … it installs that day's Claude Code even though `CLAUDE_CODE_REFRESH` did not move, so a failure of the mod check there need not come from this change."

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:115`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the layer order and the version argument; does not establish a build's behaviour, since no Docker is available here.
**Legibility-target:** for-orchestrator-synthesis

The removed layer stood before `RUN : "$CLAUDE_CODE_REFRESH" && npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` (`Dockerfile:380`), the version is `ARG CLAUDE_CODE_VERSION=latest` (`:19`), and the mod check runs after it: `RUN /opt/claude-workflows/scripts/cc-mod-check.sh` (`:531`). The file itself says "Docker reuses this layer until something above it changes".

**Evidence:** `devcontainer-config/Dockerfile:19`, `devcontainer-config/Dockerfile:371-380`, `devcontainer-config/Dockerfile:524-531`

---

## Claim 18: Watch Q-098 can close; watch Q-492 "also asks for the hook's two trust probes"; "three roadmap ideas build on the hook"; row 53 "still says "Revisit if", so the digest prints it each cycle"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited entries; does not establish that no other roadmap line would need a change.
**Legibility-target:** for-orchestrator-synthesis

- **Q-098:** the roadmap says "When it merges, watch Q-098 (a global allow list) closes" (`docs/roadmap.md:52`).
- **Q-492:** "also re-run `trust-matrix.sh.txt` and `live-check.sh.txt`" (in its entry, `docs/working/watching.md:342`); both files exist under `runs/auto-approve-narrowing-2026-12-22/`.
- **Ideas:** `docs/roadmap.md:115`, `:357` and `:361`, with the titles quoted.
- **Row 53:** it holds "Revisit if the hook is ever relied on as a security control", and the digest prints each row's clause: `grep -oE 'Revisit[^|]*'` (`scripts/dev-cycle.sh:394`; the enclosing loop was read to its `echo "- log row $n ($d): > $text"`).

**Evidence:** `docs/roadmap.md:52`, `docs/working/watching.md:342-356`, `scripts/dev-cycle.sh:384-396`, `docs/decisions/log.md:76`

---

## Claim 19: the guard, its bats file "and one comment in `test/link-claude-home-wiring.bats` still state issue #39344 … as fact"

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:118`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live code, tests and guides; decision 023's amendment B and log row 53 state it too, as dated records.
**Legibility-target:** for-orchestrator-synthesis

For example "DO NOT "ask": that would override your permissions.deny (#39344)" (`hooks/guard-trusted-writes.py:757`) and "would override permissions.deny — Claude Code issue #39344" (`test/link-claude-home-wiring.bats:282`). The guide words it as a report and gives the newer result (`guides/bare-host-hook-wiring.md:93`).

**Evidence:** `hooks/guard-trusted-writes.py:17`, `hooks/guard-trusted-writes.py:757`, `test/hooks/guard-trusted-writes.bats:16`, `test/link-claude-home-wiring.bats:282`

---

## Claim 20: "The hook test suites cover the same ground offline: `bats test/hooks/`."

**Location:** `guides/bare-host-hook-wiring.md:190`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the command runs and passes without the deleted file; does not measure how much of section 4 the suites cover.
**Legibility-target:** for-orchestrator-synthesis

R5: 278 of 278 ok, exit 0. No test outside `test/link-claude-home-wiring.bats` names the removed hook (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `S/hooks-bats.out.txt`

---

## Claim 21: "The `Read(...)` rule stops only some shell reads (`cat`, not `curl -d @FILE`). Claude Code applies the deny even after a hook `allow` (host test Q-082). It is a string match, so a spelling without the literal name … gets past it."

**Location:** `guides/bare-host-hook-wiring.md:212`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `cat`, `<` and `curl -d @` under a `Read` deny, and literal and glob spellings under a `Bash(*…*)` deny; does not list every reader the `Read` rule misses.
**Legibility-target:** for-orchestrator-synthesis

R2, where the denied file existed: `cat < private.txt` DENIED, `curl -d @private.txt …` RAN; R1 gives DENIED for `cat private.txt`. R1: the glob `cat x.q092-c*nary` RAN and the literal name was DENIED. For the hook `allow`: `p1-allow-deny	DENIED	allow	'cat x.qpp-canary'` (`retest-verdicts.tsv:7`), and Q-082 records "a PreToolUse hook `allow` does **not** override a matching `permissions.deny` rule".

**Evidence:** `S/live.out.txt`, `S/live2.out.txt`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:7`, `docs/working/questions-archive.md:2042`

---

## Claim 22: "where an allow rule covers `ln`, `ln -sf` onto a denied path runs (Claude Code 2.1.354), and the guard does not catch it."

**Location:** `guides/bare-host-hook-wiring.md:217`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers literal and `$HOME` spellings; `install` also runs past the `Edit` deny, but the guard does deny that one on its own paths.
**Legibility-target:** for-orchestrator-synthesis

Stored on 2.1.354: `p10-nohook	RAN	-	'ln -sf a.txt ~/.qpp/target.json'` (`retest-verdicts.tsv:429`). On 2.1.358 it still RAN (R1). The guard printed nothing for `ln -sf` onto the settings file, and a deny for `cp` and `install` (R3). Its own list agrees: "write primitives not recognised here … `ln -sf`" (`hooks/guard-trusted-writes.py:624-625`).

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:429`, `S/live.out.txt`, `S/bats-mut.out.txt`, `hooks/guard-trusted-writes.py:624-640`

---

## Claim 23: "In other modes some commands it approved ask again although your rules allow every part, such as `cd DIR && git log`, or `ls /tmp` and `cd /tmp; ls` (a path outside the project)."

**Location:** `guides/bare-host-hook-wiring.md:222`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three examples in default mode, with user-tier rules; does not cover the other modes, and the list is not complete (`cd DIR && ls` asks too, Claim 10).
**Legibility-target:** for-orchestrator-synthesis

R1: all three PROMPTED with no hook and RAN with the old one. "In `auto` mode, all 8 commands it approved in 30 days run without it" agrees with the cited research, which replayed them; I did not.

**Evidence:** `S/live.out.txt`, `docs/working/research-2026-12-23-auto-approve-widening.md:65`

---

## Claim 24: "`install.sh` unwires it (its review shows an `UNWIRE hook:` line). An old entry can stay if the merge did not run, if it shares a group with a hook of your own, or if it names another config dir or spells the path differently … with the file gone it shows a non-blocking error on each shell command, and with an old copy of the file still there it goes on approving."

**Location:** `guides/bare-host-hook-wiring.md:225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each reason, the listing line and that a missing file blocks nothing; does not establish how the interactive screen shows the error.
**Legibility-target:** for-orchestrator-synthesis

R3 left the entry in place for the shared group, the `$HOME` spelling and another config dir, and removed it otherwise. The listing program printed the `UNWIRE hook:` line, and the installer suite asserts that line for a stale hook (`test/install-host.bats:1730`). In R1 a wired hook with no file changed no verdict.

**Evidence:** `S/bats-mut.out.txt`, `S/live.out.txt`, `devcontainer-config/install.sh:1066-1086`

---

## Claim 25: "for each event below, a group that runs only files under the config dir's hooks/ is replaced, so an edited or removed hook leaves an already-merged settings.json at the next run. Permission rules are matched by their text, so one edited or removed below stays there until pruned by hand."

**Location:** `hooks/wiring.json:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers groups wholly ours under a wired event, and ordinary permission rules; the merge does prune two legacy forms of our own rules, which the same comment says a few lines up, and a group of ours under an event the wiring no longer has stays.
**Legibility-target:** for-orchestrator-synthesis

R3: old wiring then new gives 0 entries; two deny rules the wiring does not carry stayed first in the list; an entry under `Stop` stayed. The program: `all((.command // "") | contains($dir + "/hooks/"))` for groups, and `(.permissions[$mode] // []) - $wiring.permissions[$mode]` for rules (`hooks/lib/wiring-merge.jq`; whole file read). Idempotence is case 2 of the suite, ok.

**Evidence:** `hooks/lib/wiring-merge.jq:29-69`, `S/bats-mut.out.txt`

---

## Claim 26: "Every hook here is non-blocking EXCEPT guard-trusted-writes.py … and live-verify-gate.sh"

**Location:** `hooks/wiring.json:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every wired hook's exits; does not mention that the guard also asks, on its soft tier.
**Legibility-target:** for-orchestrator-synthesis

The commit gate ends in `exit 2` (`hooks/live-verify-gate.sh:253`), and the guard denied `cp` onto the settings file in R3. Of the rest, only `claude-config-audit.sh` can exit 2 (`:121`), after the edit: "The edit itself has already happened; nothing is blocked" (`:16`). The other five exit 0 on every path (paraphrased — no quote available because it spans five files). The hook suites pass (R5).

**Evidence:** `hooks/live-verify-gate.sh:253`, `hooks/claude-config-audit.sh:13-19`, `hooks/claude-config-audit.sh:121`, `S/hooks-bats.out.txt`

---

## Claim 27: "Claude Code issue #39344 reported that a hook 'ask' overrides permissions.deny (it did not in headless runs on 2.1.347 to 2.1.354, but the guard still defers)."

**Location:** `hooks/wiring.json:40`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three versions measured in that range (2.1.347, 2.1.348, 2.1.354); does not establish the versions between, the interactive screen, or the issue's own text.
**Legibility-target:** for-orchestrator-synthesis

"Deny wins for Bash (project and user tier) and for the Write and Edit tools … The interactive TUI was not exercised" (`docs/working/research-2026-12-15-permission-premises-retest.md:15`, on 2.1.347); "DENIED with either hook" (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:49`); `p1-ask-deny	DENIED	ask` (`retest-verdicts.tsv:6`, on 2.1.354). The guard still defers: "DO NOT "ask"" (`hooks/guard-trusted-writes.py:757`).

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:15`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:49`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:6`

---

## Claim 28: "A Read() rule is not made to cover every shell read of the file … so this rule refuses any command that names it, such as `curl -d @$HOME/.claude/.credentials.json`. It holds even when a hook says allow (host test Q-082)."

**Location:** `hooks/wiring.json:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same command shape against a stand-in name; the real file name was not used in a probe, and spellings that never hold the name get past, as the comment says.
**Legibility-target:** for-orchestrator-synthesis

R1: `curl -d @$HOME/x.q092-canary …` DENIED under `Bash(*.q092-canary*)`, although `Bash(curl:*)` was allowed, while the same `curl` on a file only a `Read` rule covers RAN.

**Evidence:** `S/live.out.txt`, `hooks/wiring.json:46-51`

---

## Claim 29: "a stale version of one of our groups is replaced, not duplicated", its history comment and "Not vacuous"

**Location:** `test/link-claude-home-wiring.bats:185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the case fails without the behaviour it names; does not replay the 2026-09-12 incident.
**Legibility-target:** for-orchestrator-synthesis

With hook groups subtracted by value, as before FP-161, the case fails (R3, M2). With the wiring's group cut to one hook, the "not vacuous" line makes it fail (M4). As committed, all 18 cases pass.

**Evidence:** `S/bats-mut.out.txt`, `test/link-claude-home-wiring.bats:185-211`

---

## Claim 30: "the retired auto-approve hook leaves already-merged settings; the user's own Bash hook stays (Q-475)" and its comments

**Location:** `test/link-claude-home-wiring.bats:213`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a user hook in its own group; does not cover a user hook inside our group, where the entry stays (Claim 24).
**Legibility-target:** for-orchestrator-synthesis

The case fails with the old wiring (M1), with value matching (M2), when the merge drops foreign groups too (M3), when the hook file is back (M6) and when the commit gate is unwired (M7). The fixture's Bash group matches the one in `hooks/wiring.json` at 105c7dc8: the hook first, then `live-verify-gate.sh`.

**Evidence:** `S/bats-mut.out.txt`, `test/link-claude-home-wiring.bats:213-243`

---

## Claim 31: "Read(.credentials.json) is the only other rule on that file and it is not made to cover every shell read. Claude Code applies this one even after a hook says allow (host test Q-082)."

**Location:** `test/link-claude-home-wiring.bats:305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wired deny list; the case checks that the rule is merged once, not that Claude Code enforces it.
**Legibility-target:** for-orchestrator-synthesis

The list has two rules on that file: `"Read(/{{CLAUDE_DIR}}/.credentials.json)"` and `"Bash(*.credentials.json*)"`. The case fails without the second (R3, M5). For the behaviour, see Claims 21 and 28.

**Evidence:** `hooks/wiring.json:131-143`, `S/bats-mut.out.txt`

---

## Claim 32: commit 71f3b57f's message

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:27` (the same facts)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers its numbers, the bats case, `shfmt` and the wiring comment; its `Live-verified: no` trailer names later runs that have not happened.
**Legibility-target:** for-orchestrator-synthesis

"0 of 223 calls that start running and 16 that ask again" and "1,832 lines" match Claims 5 and 8. "a bats case shows it, with the hook file absent and a user's own Bash hook kept" matches Claim 30. Q-475's option reads "The hook, its tests and its wiring go: about 1,800 lines", at the cost "Reading one merge entry".

**Evidence:** `S/bats-mut.out.txt`, `docs/working/questions-archive.md:18353`

---

## Claim 33: commit 5e026a41's message: the fixes it lists, "Two pre-mortem families are added", "about 2,010 code lines against main", "rows C8 to C10 are not fixed; each has an override-log row"

**Location:** `docs/reviews/override-log.md` (last three rows)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's own diff; the exact count at this commit is 2,024, and 2,008 was the count one commit earlier.
**Legibility-target:** for-orchestrator-synthesis

The diff adds rows 8 and 9 to the pre-mortem, rewords #39344 in the wiring comment, and adds three override-log rows naming C8, C9 and C10 (paraphrased — no quote available because it spans a 13-file diff). "About 2,010" is within 1% of 2,024.

**Evidence:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:67-68`, `docs/reviews/override-log.md`

---

## Completeness search (brief item 7)

`rg -i 'shfmt|auto-approve'` over the tree, hidden files included, leaves these live places outside records and working docs: the removal notice in the guide, the new test's fixture, and one comment in the guard that speaks of any such hook (Claim 4). No live text gives a count of hooks that is now wrong: "eight" and "nine" hooks stand only in decisions 022 and 023 and log row 23, as dated records. `docs/roadmap.md:354` still says "auto-approve hook only" inside an Idea whose question that same entry marks as answered.

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-24-retire-auto-approve-hook.md:27`): "every command issued twice" leaves out 15 recorded calls the harness skipped.
- **Claim 10** (`docs/working/research-2026-12-24-retire-auto-approve-hook.md:38`): a folder change asks before any other command (`cd sub && ls` too), not only before one that writes or `git`; `ls /tmp` alone is not one of the 16.
- **Claim 13** (`docs/working/research-2026-12-24-retire-auto-approve-hook.md:62`, `:67`): a `$HOME/...` spelling belongs in row 3 (missing file, error line), not row 8 (goes on approving).
- **Claim 14** (`docs/working/research-2026-12-24-retire-auto-approve-hook.md:89`): about 190 changed code lines now, not about 170.

### Unverifiable
- **Claim 2b** (`devcontainer-config/Dockerfile:422`): whether elan's release has a checksum asset needs a look at the release page; the statement predates the branch.

## Goal-Alignment Note

- **Success criterion:** A report saved at the report path below, structured per the code-fact-check skill.
- **Answered:** all seven points of the brief and both commit messages; 34 claims, 20 of them by running something.
- **Out of scope:** the image build (no Docker), the transcript counts behind row 97 (scripts not kept), the interactive screen, and earlier review reports.
- **Escalate:** nothing blocks. The four "mostly accurate" claims are all in the research doc; no code, test, guide, wiring or decision text needs a change.
