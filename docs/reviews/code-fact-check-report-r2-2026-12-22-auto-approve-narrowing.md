Commit: 5949d959

# Code Fact-Check Report

**Commit:** 5949d959cf7d4b5b664a8fb1def6bbdedb8453ee
**Repository:** /workspace/.worktrees/wt-2026-12-22-auto-approve-narrowing
**Scope:** `git diff main...HEAD` (merge base 48f27327): hook, bats file, research doc, recorded runs, three commit messages
**Checked:** 2026-12-21, 17:23 to 17:40 PST
**Total claims checked:** 27
**Summary:** 18 verified, 8 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

`H` = `hooks/auto-approve-allowed-commands.sh`; `R` = `docs/working/research-2026-12-22-auto-approve-narrowing.md`; `T` = `test/auto-approve-allowed-commands.bats`; `RUN` = `runs/auto-approve-narrowing-2026-12-22/`.

**Execution provenance.** All executed claims ran on 2026-12-21 with cwd and logs under `F2` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/f2`. The bats, lint, confine, stdin and mutation logs carry no time of their own beyond the bats header. I made no `claude` run, so claims about Claude Code's own behaviour rest on the recorded output.

| Id | Command | Exit | Time | Log |
|---|---|---|---|---|
| E1 | `bats -j 8 test/auto-approve-allowed-commands.bats` (cwd worktree) | 0, 47 ok | ~17:25 | `logs/bats.txt` |
| E2 | `scripts/hermeticity-lint --root .` (cwd worktree) | 0 | ~17:25 | `logs/lint.txt` |
| E3 | `scripts/confine-tests.sh --probe` (cwd worktree) | 3 | ~17:25 | `logs/confine.txt` |
| E4 | `replay.py` old.sh against HEAD, trusted and untrusted, on the loop's `corpus/` inputs | 0, 0 | 17:26 | `logs/replay.txt` |
| E5 | `bash probe.sh`, about 135 old/new pairs | 0 | 17:28 | `logs/probe.txt` |
| E6 | `python3 fuzz.py 2000` (random settings, cwd, project dir, trust, GIT_DIR, config dir, command) | 0 | 17:35 | `logs/fuzz.txt` |
| E7 | the new bats file against 48f27327's hook, 31367427's hook and 7 mutants of HEAD | 1 where a case fails | ~17:33 to 17:39 | `logs/mut-*.txt` |
| E8 | bad stdin, exit codes | n/a | ~17:33 | `logs/stdin.txt` |

Ignore the `stdin` rows in `logs/probe.txt`: their rc is `basename`'s. E8 replaces them.

---

## Claim 1: "The hook emits one decision, "allow", or nothing ... exit 0 on any input Claude Code sends, 4 or 5 on stdin that is not a JSON object, never 2"

**Location:** `hooks/auto-approve-allowed-commands.sh:51-54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout and exit codes on jq 1.6; does not establish exit codes on other jq versions.
**Legibility-target:** for-author

The output half holds: all 4,000 fuzz answers were empty or exactly the allow JSON, exit 0. On the exit code, `[]`, `"x"` and `5` give 5, and `{` and `junk` give 4. But `null` and empty stdin, which are not JSON objects, give 0, because `command=$(echo "$input" | jq -r '.tool_input.command // empty')` (`H:407`) accepts them. This text predates the branch. The slip is harmless.
Precise version: "4 or 5 on most stdin that is not a JSON object".

**Evidence:** `H:404-415`, E6, E8

## Claim 2: "a hook "allow" does not override permissions.deny (... again headless on 2.1.347, 2.1.348 and 2.1.354). A hook "ask" ... on those three versions it does not"

**Location:** `hooks/auto-approve-allowed-commands.sh:55-59`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers headless Bash probes P1 and P2 on the three versions; does not establish the interactive screen, which no probe exercised.
**Legibility-target:** for-orchestrator-synthesis

On 2.1.354 the recorded rows are `== p1-ask-deny` / `DENIED hook=ask` and `== p1-allow-deny` / `DENIED hook=allow` (`RUN run-all.txt`). The 2.1.347 re-test says "**Obsolete in a headless run.** Deny wins" (`docs/working/research-2026-12-15-permission-premises-retest.md:15`), and the 2.1.348 re-run held.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/run-all.txt:1`, `docs/working/research-2026-12-15-permission-premises-retest.md:15-17`

## Claim 3: "on 2.1.347, 2.1.348 and 2.1.354 Claude Code denies all nine of its spellings"

**Location:** `hooks/auto-approve-allowed-commands.sh:82-83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-176's nine spellings; does not establish other split spellings.
**Legibility-target:** for-orchestrator-synthesis

`p2-allow` and `p2-silent` each hold nine rows, all `DENIED` (`RUN run-all.txt`). For 2.1.348: "All 18 DENIED | Held" (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:50`). For 2.1.347: "All nine Q-176 spellings are denied" (`...retest.md:17`).

**Evidence:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:50`, `runs/auto-approve-narrowing-2026-12-22/run-all.txt`

## Claim 4: "when a settings file below denies Edit, a line where cp, mv, install, ln, tee or sed -i, or a cd beside one, has any non-literal argument gets no answer"

**Location:** `hooks/auto-approve-allowed-commands.sh:86-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shapes listed here on GNU option spellings; does not establish that Claude Code can resolve every argument the hook calls literal (`"*"`, `'$X'`, `"~+/x"` and `x=~/t` are still approved, and only `"~/…"` was measured).
**Legibility-target:** for-author

With `Edit(~/.qpp/**)` denied and the writers allowed, these went from ALLOW to silent:
- `sed` with `-ni -zi -si -ui -ri -nEi.bak -I --in --i --in-place=.bak --in-place="$S"`, `-e … -i`, `$'-i'`, `'-Ei'`, and even `-[i]`
- `~+`, `~-`, `~user`, `x=~+/t`, `x:~-/t`, `--target-directory=~+/t`, `--target-directory="$D"`
- `[ab]`, `${#X}`, `$1`, `$?`, `$"x"`
- `cd -`, `cd -- -`, `cd -P -`, `cd "-"`, `cd ~-`, `cp a b && cd $X`, `cd $X | tee b`

`@(a|b)`, `{a,b}` and `\cp` were already refused. Writers named by path count too: `sub(".*/"; "")` (`H:728`). In E5, `/bin/cp` and `"cp"` were silent on both hooks only because no rule covered that spelling. `T` covers `"cp"`, and it passes for that same reason.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:721-736`, `:775-782`, E5

## Claim 5: the WRITE TARGETS residuals (other writers; sed with -i from an expansion or `w`; Edit denies not read here; native `install` and `ln -sf`)

**Location:** `hooks/auto-approve-allowed-commands.sh:91-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each residual named; does not establish whether a `Write(...)` deny also guards Bash writes in Claude Code (the hook ignores that spelling).
**Legibility-target:** for-orchestrator-synthesis

`dd of=$X`, `truncate -s0 $X`, `rm $X`, `sed $F s/a/b/ $X` and `sed -n "w $X" f` are all still approved (E5). For native `install` and `ln -sf`, literal and `$HOME`, `writes-before.txt` records `RAN |RAN |RAN`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/writes-before.txt`, E5

## Claim 6: "if any settings file below exists but cannot be read ... no command is approved on that call"

**Location:** `hooks/auto-approve-allowed-commands.sh:97-101`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mode 000, empty, malformed, wrong-shape and NUL files, including an untrusted project's; does not hold for a file inside a folder the hook cannot search.
**Legibility-target:** for-author

It holds for a mode-000 file, an empty file, malformed JSON in an untrusted project, and `null`, `false`, a string or a NUL entry under each of allow, deny and ask. One gap: the reader tests `if [[ -e "$f" ]]; then` (`H:293`; the unit continues to :302, read), which is false when `.claude/` itself is unsearchable. With `.claude` at mode 000 and an `Edit(x)` deny inside it, `ls` and `cp a $X` were both approved from the global rules. The old hook did the same.
Precise version: "exists and its folder can be searched".

**Evidence:** `hooks/auto-approve-allowed-commands.sh:284-302`, E5

## Claim 7: "Non-string entries are skipped, not refused ... RESIDUAL: ... jq-only literals such as NaN"

**Location:** `hooks/auto-approve-allowed-commands.sh:103-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the hook's side; does not establish what Claude Code does with a NaN or with a BOM, which the branch dropped from this list without a cited measurement.
**Legibility-target:** for-author

`[5]` under allow, deny or ask leaves the file usable, and `{"x":NaN}` is accepted. A BOM-led global file is also still accepted by the hook (E5: ALLOW). Dropping "a BOM" is therefore correct only if Claude Code accepts a BOM too, and I found no record of that in either re-test doc.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:261-267`, E5

## Claim 8: "The same two files of the session's starting folder, its repository root and its main checkout, where those differ, are read for Edit deny rules only"

**Location:** `hooks/auto-approve-allowed-commands.sh:114-116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ordinary sessions, worktrees and moved sessions; does not hold when git variables are set or the starting folder's path holds a newline.
**Legibility-target:** for-author

The normal cases work. Two exceptions are not in the header:
- The root comes from `git -C "$pdir" rev-parse` (`H:203`), which `GIT_DIR` redirects. Session started in `proj/sub`, `proj` holding the Edit deny: `cp a $X` is silent normally and approved with `GIT_DIR` pointing at another repository.
- A starting folder with a newline in its path is skipped (`"$CLAUDE_PROJECT_DIR" != *$'\n'*`, `H:198`). With the cwd elsewhere, its Edit deny is not seen and `cp a $X` is approved.

The old hook approved both, so neither is a widening.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:190-234`, E5

## Claim 9: "Trusted means projects[KEY].hasTrustDialogAccepted is true ... KEY being the main checkout's root ... or the session's folder outside a repository; a trusted parent does not count"

**Location:** `hooks/auto-approve-allowed-commands.sh:120-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers key, value and folder rules against the recorded matrix; does not cover the hand-made `.git` archive, which `R:126` discloses and the header does not.
**Legibility-target:** for-orchestrator-synthesis

The matrix rows root-key, parent-key, value-*, worktree-main-key, worktree-own-key and no-repo-key agree with the hook's key logic (`H:205-212`), and bats cases 38 to 41 pass.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`, `hooks/auto-approve-allowed-commands.sh:190-221`, E1

## Claim 10: the header's and research doc's lists of cases where the hook "approves less than Claude Code would"

**Location:** `hooks/auto-approve-allowed-commands.sh:127-134`, `docs/working/research-2026-12-22-auto-approve-narrowing.md:40-46`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Every listed case is true of the hook; the lists are not complete.
**Legibility-target:** for-author

Each listed case is silent as stated. One everyday case is missing: a trusted session that moves into another worktree (`EnterWorktree`) or out of the repository. Then neither `[[ "$root" == "$pdir" ]]` nor `[[ "$root" == "$proot" ]]` (`H:218-219`) holds, so no project rule counts. E5, "moved to own worktree zz (EnterWorktree): touch": old ALLOW, new silent. This is a new prompt compared with the old hook.

In the recorded `moved-session` run `touch q3` after `EnterWorktree` came back `OTHER`, not `PROMPTED`. That suggests Claude Code still applied the starting folder's rule there, but the row is not conclusive, hence medium confidence. `R:76` implies the behaviour without naming it as a cost.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:213-221`, `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`, E5

## Claim 11: RULE SYNTAX examples

**Location:** `hooks/auto-approve-allowed-commands.sh:136-146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every example in the block; does not establish Claude Code's reading beyond the recorded rows.
**Legibility-target:** for-orchestrator-synthesis

E5 matched each example: `ls/x`, `a b/x`, `rmdir`, `ls -la` under `Bash(ls *)`, bare `Bash`, and an unclosed paren are silent; the rest are approved. The exact-rule residual matches `PROMPTED hook=- | 'touch x'` (`RUN exact-rule.out.txt`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:307-319`, `:360-378`, E5

## Claim 12: comments on `workspace_trusted`

**Location:** `hooks/auto-approve-allowed-commands.sh:173-176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 14 bad records in the bats case, a directory as record, and `.config.json` precedence; the older file was measured only with CLAUDE_CONFIG_DIR set.
**Legibility-target:** for-orchestrator-synthesis

`'[inputs] | length == 1 and .[0].projects[$key].hasTrustDialogAccepted == true'` (`H:181`) gives false or an error for all of them.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:177-183`, `test/auto-approve-allowed-commands.bats:518-561`, E1

## Claim 13: comments on `settings_files`, `SETTINGS_RULES_JQ`, `read_settings_rules`, `load_rules`

**Location:** `hooks/auto-approve-allowed-commands.sh:185-189`, `:194-195`, `:236-249`, `:272-273`, `:329-333`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers record format, trust gating, and "no rule is kept on failure"; "only when Claude Code would use its allow rules" is one-directional (Claim 10).
**Legibility-target:** for-orchestrator-synthesis

The jq program emits `"A" + .` only where `$uses[$i] == "allow"`, and `"E"` for `test("^Edit(\\(|$)")` (`H:266-267`). In E5 `Edit`, `Edit(x)`, `Edit()` and `Edit(*)` count, and `EditX(x)` does not. On failure `load_rules` returns before the record loop (`H:344-347`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:190-355`, E5, E6

## Claim 14: comments on `is_command_allowed`, `unresolved`, `writer` and `cmd_name`

**Location:** `hooks/auto-approve-allowed-commands.sh:366-369`, `:682-687`, `:717-719`, `:730-732`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU sed clusters and the word forms in Claim 4; does not establish BSD sed.
**Legibility-target:** for-orchestrator-synthesis

"After e, f or l the rest of a cluster is that option's argument" matches `^-([^-efl]*[iI]|-i)` (`H:736`): `sed -es/i/j/ $f` and `sed -l5i …` are not treated as in-place, while `sed -l5 -i …` is.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:721-736`, E1, E5

## Claim 15: "without adding any approval" / "Every change only narrows"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:3`, `:91`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 2,000 random cases, about 135 hand-picked pairs, the 168-call corpus and a full read of the diff; does not prove absence, and only 169 fuzz cases were approved by the old hook.
**Legibility-target:** for-automated-gate

Fuzz tally: `('SILENT0','SILENT0'): 1831, ('ALLOW0','SILENT0'): 121, ('ALLOW0','ALLOW0'): 48`, with no silent-to-allow change. No silent-to-allow row in the hand-picked set either. By reading: the two settings files under the current root are still shape-checked, further files only add ways to refuse, and the prefix test drops one of its alternatives (paraphrased — no quote available because the argument spans the whole diff).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:370`, `:775-782`, E4, E5, E6

## Claim 16: the trust table

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:29-38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every row against the recorded matrix; does not re-measure on the real binary.
**Legibility-target:** for-orchestrator-synthesis

Examples: `untrusted-local-tracked`, `-staged`, `-local-symlink` and `-claude-dir-symlink` prompt for `mkdir b`, while `-ignored` and `-committed-then-unindexed` run it. `subfolder-root-key` runs `mkdir b` and `rmdir c` but prompts for `touch a`. `bare-common-dir-key` runs `touch a`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`

## Claim 17: P4a and the "same five counts"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the totals and the three named prompts; does not compare call by call across versions.
**Legibility-target:** for-orchestrator-synthesis

`compare.out.txt` gives 2, 13, 30, 97 and 26 (sum 168). The 2.1.348 re-run records "allow/RAN 30, allow/PROMPTED 13, allow/refused 2, silent/PROMPTED 97, silent/RAN 26 | Held" (`...probe-rerun-2-1-348.md:60`).

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/compare.out.txt:1-5`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`

## Claim 18: the three write-target groups, and "All 57 write-target rows now match ... except `sed -n 1p $HOME/…`"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:54-58`, `:146`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all 57 rows, joined by script; does not re-run them.
**Legibility-target:** for-orchestrator-synthesis

Both files hold the same 57 commands. The only difference is `sed -n 1p $HOME/.qpp/settings.json`: now `RAN`, natively `PROMPTED`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/writes-before.txt`, `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt`

## Claim 19: option (2) "matches Claude Code's prompts in every row probed"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:67`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 57 rows; the related "costs no prompt Claude Code would not raise itself" (`R:72`) holds for all of them but is not established beyond them.
**Legibility-target:** for-author

The doc's own live check names the exception: "except `sed -n 1p $HOME/…`, a read the hook still approves" (`R:146`).
Precise version: "in every write row probed".

**Evidence:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:146`, `runs/auto-approve-narrowing-2026-12-22/writes-before.txt`

## Claim 20: corpus cost 41/5/122 and 36/10/122, and the lists of changed calls

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:82-91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's hook, not only the hook the recorded files came from; relies on the loop's own `plan.json` and `calls.jsonl`, which are not committed.
**Legibility-target:** for-automated-gate

My replay at HEAD gives the same counts and the same 5 and 10 calls. This also confirms 5949d959's "the 168-call corpus gives the same counts as before", although that commit did not regenerate the replay files.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/replay-trusted.txt`, `runs/auto-approve-narrowing-2026-12-22/replay-untrusted.txt`, E4

## Claim 21: timing, "one `git` call, and one `jq` call when the project has a settings file", "+40 and -3 ms"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:93`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the process count and the recorded arithmetic; does not establish the true cost, as the doc itself says.
**Legibility-target:** for-orchestrator-synthesis

The recorded numbers are 136 to 176 and 187 to 184 ms. The added calls are `git -C "$pdir" rev-parse` (`H:203`) and `workspace_trusted`'s jq, which is reached only after the `-e` tests (`H:216-217`).

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/timing.out.txt`, `hooks/auto-approve-allowed-commands.sh:198-221`

## Claim 22: the pre-mortem table

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:121-130`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's "Closed by" and "What is left"; I did not build the hand-made `.git` archive case.
**Legibility-target:** for-author

Two "What is left" cells are incomplete:
- "The deny rule sits where the hook does not look | … | Managed settings and `--settings`" omits the git-variable and newline-path cases of Claim 8.
- "The hook fails and approves | Any error leaves no rules, or refuses | None known" omits the unsearchable `.claude/` of Claim 6, where a read failure is taken for a missing file and global rules still approve.

**Evidence:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:129-130`, `hooks/auto-approve-allowed-commands.sh:293`, E5

## Claim 23: the live-check table

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:134-148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all seven rows and the hook identity; does not re-run the binary.
**Legibility-target:** for-orchestrator-synthesis

All rows match `live-check.out.txt`. Its hash line `9982b85a922224bd` equals the start of HEAD's `sha256sum` for the hook, so the live check covers the current code.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt:1-40`

## Claim 24: "A hook `allow` skips an `ask` rule ... Whether a `Bash(...)` ask rule is skipped the same way was not probed."

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:153`
**Type:** Reference / Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "not probed" sentence and the general bold headline; the `Edit(...)` ask example itself is true (`ask-edit.out.txt`, `ask-real`: RAN).
**Legibility-target:** for-author

It was probed, on 2.1.354, in this branch's own evidence, and the answer is the opposite of the headline:

```
== p4c-askrule-allowhook
PROMPTED  hook=allow | 'touch x' | QPP-PROMPTED
```

(`RUN run-all.txt`.) The re-test describes that probe: "With `ask: ["Bash(touch:*)"]` plus an allow-all hook, `touch x` was PROMPTED. An ask rule holds." (`docs/working/research-2026-12-15-permission-premises-retest.md:149`). The 2.1.348 re-run held it (`...probe-rerun-2-1-348.md:54`).

This matters because the item is routed to the dev cycle, which would size the gap too widely. Correct version: a hook `allow` skips an `Edit(...)` ask rule for a Bash write, while a `Bash(...)` ask rule still prompts (P4c, all three versions).

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/run-all.txt`, `runs/auto-approve-narrowing-2026-12-22/ask-edit.out.txt`, `docs/working/research-2026-12-15-permission-premises-retest.md:149`

## Claim 25: the rest of "For the dev cycle" and "Tests" (guide `:210`, README `:163`, guard on `install` and `ln -sf`, confine exit 3, 390 lines)

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:115`, `:152-161`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the citations, the two gates and the line count; the guard's behaviour is taken from the recorded 2.1.348 probe.
**Legibility-target:** for-orchestrator-synthesis

- `guides/bare-host-hook-wiring.md:210` reads "It emits only `allow` or nothing, and it does not read deny rules".
- Guard probe: `ln -sf x $HOME/.claude/settings.json => none`, and `install -m644 a $HOME/.claude/CLAUDE.md` is denied.
- Confine exits 3 with the quoted line; bats and the lint exit 0.
- 158+44+181+7 = 390 changed lines at 31367427.

**Evidence:** `guides/bare-host-hook-wiring.md:210`, `README.md:163`, `runs/probe-rerun-2-1-348-2026-12-15/review/guard-tier-probe.txt`, E1, E2, E3

## Claim 26: the new and changed bats test names and comments

**Location:** `test/auto-approve-allowed-commands.bats:467-706`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether each name is proved, using the old hook and 7 mutants; does not cover the unchanged tests.
**Legibility-target:** for-author

Nine cases (34, 38 to 43, 45, 47) fail on the 48f27327 hook, as they should. Three names say more than the test proves:
- "the Edit deny counts from any settings file, **trusted or not**": it runs `rm "$TRUST"` near the top and never restores it, so only untrusted projects are tested. Removing `"$proot"` from the folder loop (`H:227`) also leaves the whole suite green, so the "repository root" lookup has no test.
- "**git variables** in the environment make the workspace untrusted": only `GIT_DIR` is tested. `GIT_WORK_TREE` and `GIT_COMMON_DIR` do work (E5).
- "a folder whose name ends in a newline …": true, but two guards each suffice. The case fails only when both are removed, so it pins neither one.

**Evidence:** `test/auto-approve-allowed-commands.bats:618-646`, `:680-706`, E5, E7

## Claim 27: the commit messages

**Location:** commits `31367427`, `629b62ed`, `5949d959`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three messages including the Live-verified trailers; does not establish the order in which tests and code were written.
**Legibility-target:** for-author

- 31367427's subject, "approve nothing Claude Code's own matching would not", is false as written. 5949d959 corrects it: "The subject of 31367427 says more than the branch does".
- 31367427's note "an untracked settings.local.json still counts without trust" was true then and is superseded by 5949d959.
- 5949d959's list is confirmed. Run against 31367427's hook, the new cases for the local file, git variables, newline folder, `sed -bi` and moved session (42 to 45, 47) all fail, and they pass at HEAD.
- Its trailer hash matches HEAD's hook, and its corpus statement holds (Claim 20).

**Evidence:** E4, E7, `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt:2`

---

## Claims Requiring Attention

### Incorrect
- **Claim 24** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:153`): says a `Bash(...)` ask rule against a hook `allow` was not probed. P4c in this branch's `run-all.txt` probed it and it PROMPTED. Fix that sentence and narrow the bold headline to `Edit(...)` ask rules.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`hooks/auto-approve-allowed-commands.sh:53`): `null` and empty stdin exit 0 (older text).
- **Claim 6** (`hooks/auto-approve-allowed-commands.sh:97`): a file in an unsearchable `.claude/` is taken as missing, and global rules still approve.
- **Claim 8** (`hooks/auto-approve-allowed-commands.sh:114`): the starting repository's root is not read with `GIT_DIR` set, nor a starting folder with a newline in its path.
- **Claim 10** (`hooks/auto-approve-allowed-commands.sh:129`, research doc `:40`): the lists omit a session that moved to another worktree or folder, a new silence compared with the old hook.
- **Claim 19** (research doc `:67`): "every row probed" should be "every write row probed".
- **Claim 22** (research doc `:129-130`): two "What is left" cells omit the cases in Claims 6 and 8.
- **Claim 26** (`test/auto-approve-allowed-commands.bats:618`, `:680`): "trusted or not" and "git variables" are only partly tested, and the repository-root deny lookup has no test.
- **Claim 27** (commit 31367427): the subject overclaims; already corrected in 5949d959.

### Unverifiable
None. Claude Code's handling of a BOM is unsourced (Claim 7).

No Incorrect verdict is a fabricated symbol or API, so there is nothing for `docs/reviews/hallucination-patterns.md`. No claim matched a logged pattern.

## Goal-Alignment Note

- **Success criterion:** "A markdown code fact-check report in the skill's format, every claim with verdict, evidence, verification mode and Scope line."
- **Answered:** yes.
- **Out of scope:** the fourth over-approval (`Bash(X)` exact) and ask-rule skipping as defects; I checked only what is said about them.
- **Escalate:** Claim 24, because it feeds a dev-cycle item. No silent-to-allow change was found.
- **Decisions I made:** I ran no real `claude`. I reused the loop's uncommitted corpus files for the replay. I did not open the `*2026-12-22-auto-approve-narrowing.md` reports in `docs/reviews/`.
- **Cleanup:** every probe ran under `timeout` in the foreground or was waited for. My final check for leftover processes printed none. I edited nothing in the worktree, and `git status` there was clean.
