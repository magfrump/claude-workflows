Commit: 5949d959

# Code Fact-Check Report

**Commit:** 5949d959cf7d4b5b664a8fb1def6bbdedb8453ee
**Repository:** /workspace/.worktrees/wt-2026-12-22-auto-approve-narrowing
**Scope:** `git diff main...HEAD` (hook, bats file, research doc, runs/ evidence, 3 commit messages). docs/reviews/*2026-12-22-auto-approve-narrowing.md not read.
**Checked:** 2026-12-21
**Total claims checked:** 26
**Summary:** 19 verified, 4 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

**Main result:** No command went from silent to allowed. All three over-approvals are closed on every normal path. One false sentence needs attention, claims 3 and 16a: "What the hook cannot tell is untrusted". When git itself fails, the hook treats the folder as "outside a repository" and trusts that folder's own key.

**Execution provenance.** `F3` = /tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/f3. Old hook = 48f27327 as `F3/old.sh`. Tools: jq 1.6, shfmt 3.13.1, bash 5.2.15, git 2.39.5.

| Run | Command (cwd) | Exit, time (-08:00) | Output |
|---|---|---|---|
| R1 | `bats test/auto-approve-allowed-commands.bats` (worktree) | 0, 17:24:52 | F3/bats.out (47 ok) |
| R2 | `timeout 400 python3 -I probe.py 2500` (F3) | 124, 17:33:45. Sections A-D complete except the last D row; the timeout cut the rest, re-run as R3 | F3/probe.out |
| R3 | `timeout 165 python3 -I diff.py 1500` (F3; sections E and F of the same script) | 0, 17:38:24 | F3/diff.out |
| R4 | `timeout 300 bash mut.sh` (F3; old hook and 5 mutants against the P4a, P4b and Edit-deny cases) | 0, 17:36:57 | F3/mut.out |
| R5 | `python3 rp/replay.py old.sh <HEAD hook> trusted` and `untrusted` (F3) | 0, 17:39:39 and 17:39:38 | F3/rp/trusted.txt, F3/rp/untrusted.txt |

Everything I started has exited. The worktree is clean. Unless a claim says otherwise, its Legibility-target is for-orchestrator-synthesis.

---

## Claim 1: "each failed on the unmodified hook because it answered `allow`" (three reproductions)

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:17-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's answers for the three cases and the recorded native answers; does not establish the order in which the tests were written.

- With the old hook in place, R4 fails the P4a case, six P4b cases and two Edit-deny cases.
- The native column matches `compare.out.txt:36` (`ALLOW|PROMPTED|g03|'bats test/foo.bats'`) and `writes-before.txt:8` (`PROMPTED |RAN      |RAN      |'cp a.txt ${HOME}/.qpp/settings.json'`).

**Evidence:** F3/mut.out, `runs/auto-approve-narrowing-2026-12-22/compare.out.txt:36`, `runs/auto-approve-narrowing-2026-12-22/writes-before.txt:8`

---

## Claim 2: P4b trust table ("[observed, all rows]")

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:27-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between each table row and the recorded output; does not re-run Claude Code or cover fixtures the script never used (GIT_* variables, dubious ownership, a bare repository named `.git`).

Every row has a matching case in `trust-matrix.out.txt` (paraphrased — no quote available because the match spans about 30 blocks). Two examples:
- `subfolder-own-key` gives `PROMPTED  hook=- | 'rmdir c'`.
- `untrusted-local-committed-then-unindexed` gives `RAN ... 'mkdir b'`, which fits "unless git tracks it (or has it staged)".

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt:1`

---

## Claim 3: "Anything it cannot tell counts as untrusted."

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:40`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High on the hook's behaviour; Medium on Claude Code's answer in the same environment
**Verification mode:** executed
**Scope:** Covers the case where git gives no answer inside a real repository; does not establish how Claude Code finds the root under those conditions, which was not measured.
**Legibility-target:** for-author

Same defect and evidence as claim 16a.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:203-206`, F3/probe.out (section D)

---

## Claim 4: "It approves less than Claude Code would in these cases" (five bullets)

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:40-46`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed case (all are silent) and one omission; does not establish that the list is otherwise complete.
**Legibility-target:** for-author

- All five listed cases behave as stated (R2 section D).
- **Omitted: a session that moved.** With the start folder `proj` trusted and the cwd now a worktree or another trusted folder, R2 gives `start proj, moved to worktree, trusted   touch:A/S` (old allow, new silent).
- The doc's own row says `CLAUDE_PROJECT_DIR` "keeps naming the starting folder while the hook's own directory changes" (`:38`). `EnterWorktree` therefore turns project-rule help off.
- The design-choice line at `:76` mentions not reading the starting folder's file, but this list does not.
- Precise version: add "a session that moved to another repository or worktree".

**Evidence:** `hooks/auto-approve-allowed-commands.sh:218-219`, F3/probe.out

---

## Claim 5: Write-target groups, and "All 57 write-target rows now match what Claude Code answers with no hook, except `sed -n 1p $HOME/…`"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:54-58`, `:146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded rows; does not establish answers for spellings outside those 57.

- I joined `writes-before.txt` (57 rows) to `live-check.out.txt` (57 rows) by command. The only mismatch is `'sed -n 1p $HOME/.qpp/settings.json'`: native PROMPTED, with the hook RAN.
- The three groups match the table. `install` and `ln -sf` on literal or `$HOME` paths are `RAN` with no hook.
- "First measured here" holds. The 2.1.348 report's hook-free `$HOME` row is only `echo x > $HOME/...`, and its line 127 says "no run had a `Bash(cp:*)` allow rule with no hook".

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/writes-before.txt:1-58`, `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`

---

## Claim 6: Corpus 41/5/122 trusted and 36/10/122 untrusted, with the named differences

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:80-91` (also `:50`, "same five counts")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 168 distinct calls at HEAD; does not cover commands outside the corpus.

- R5 reproduced both files byte for byte, using the unit's own `calls.jsonl` and `plan.json`.
- The five P4a and five P4b calls are as listed.
- The one call whose old answer differs from its record (`167` of 168) fits the relative-config-dir note.
- The five counts 30/13/2/97/26 equal row R12 of the 2.1.348 report.

**Evidence:** F3/rp/trusted.txt, F3/rp/untrusted.txt, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`

---

## Claim 7: "adds one `git` call, and one `jq` call when the project has a settings file"; "+40 and -3 ms"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:93`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers process counts when `CLAUDE_PROJECT_DIR` is usable, and the arithmetic; does not establish the real cost on an idle machine or the quoted load average.

- The new calls are `git -C "$pdir" rev-parse` (`:203`) and the `jq -en` in `workspace_trusted` (`:180`), which is gated by the `-e` tests at `:216`.
- `timing.out.txt` reads 136/176 and 187/184 ms, so +40 and -3.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:180`, `:203`, `:216-217`, `runs/auto-approve-narrowing-2026-12-22/timing.out.txt:1-4`

---

## Claim 8: Invariants and the pre-mortem "Closed by" column

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:97-99`, `:117-130`
**Type:** Invariant / Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the closures named and the listed leftovers; does not establish that "None known" is complete, and the "Wrong workspace" row omits the git-failure case in claim 16a.

- R1 and R2 confirm: output is allow or empty, malformed files fail closed, and exact trust key and value are required.
- The hand-made `.git` leftover is real by the lookup logic at `:203-211`. My row for it was in the F fixtures only and I did not isolate it.

**Evidence:** F3/bats.out, F3/probe.out, `hooks/auto-approve-allowed-commands.sh:203-211`

---

## Claim 9: Live-check table, and "P0 to P7 gave the same verdicts on 2.1.354 as on 2.1.348"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:134-148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the recorded output and that the recorded hook is HEAD's; does not re-run the real binary (forbidden for this pass).

- All seven session rows match `live-check.out.txt`.
- Its recorded hash `9982b85a922224bd` equals the first 16 characters of HEAD's hook sha256.
- A diff of `run-all.txt` against the 2.1.348 run shows only temp-path text, version lines and the absent P8 section.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt:1-2`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt`

---

## Claim 10: "For the dev cycle", tests and size claims

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:115`, `:150-161`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited lines, recorded probes, lint and size; does not probe `Bash(...)` ask rules, which the doc says it did not either.

- `guides/bare-host-hook-wiring.md:210` reads "and it does not read deny rules". The shape list is at `:202-208`.
- `README.md:163` is the hook's entry, with the two conditions named.
- The guard's write regex holds `\b(cp|mv|install|rsync)\b`, and its TODO lists `ln -sf` as unrecognised.
- `exact-rule.out.txt` gives `RAN 'touch'` and `PROMPTED 'touch x'`. `ask-edit.out.txt` shows the literal `cp` prompting natively and running with the hook.
- Bats and the hermeticity lint pass. `confine-tests.sh --probe` exits 3 with the quoted message.
- 339 + 51 = 390 changed lines at 31367427.

**Evidence:** `guides/bare-host-hook-wiring.md:202-210`, `README.md:163`, `hooks/guard-trusted-writes.py:459`, `:470`, `runs/auto-approve-narrowing-2026-12-22/exact-rule.out.txt:1-2`, `runs/auto-approve-narrowing-2026-12-22/ask-edit.out.txt`, F3/bats.out

---

## Claim 11: "exit 0 on any input Claude Code sends, 4 or 5 on stdin that is not a JSON object, never 2"

**Location:** `hooks/auto-approve-allowed-commands.sh:52-54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 12 stdin shapes on jq 1.6; does not cover other jq versions.
**Legibility-target:** for-author

- `{` exits 4. `[]`, `5`, `"x"` and `true` exit 5.
- `null` and empty stdin are not JSON objects either, and both exit 0 silently. No input approved anything.
- This text predates the branch and the old hook behaves the same.
- Precise version: "4 or 5 on most stdin that is not a JSON object (`null` and empty give 0)".

**Evidence:** F3/probe.out (section B), `hooks/auto-approve-allowed-commands.sh:405-415`

---

## Claim 12: ROLE and DENY RULES version statements

**Location:** `hooks/auto-approve-allowed-commands.sh:51-65`, `:67-84`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers headless runs on 2.1.347, 2.1.348 and 2.1.354; does not establish interactive behaviour.

- `run-all.txt` shows `p1-ask-deny` and `p1-allow-deny` DENIED, and all nine `p2-allow` spellings DENIED on 2.1.354.
- The 2.1.348 output is identical. The 2.1.347 report says "Deny wins, for Bash at both tiers."
- "The hook reads one deny rule, Edit, and only to approve less" matches the jq program (`:267`) and its only consumer (`:778-781`).

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/run-all.txt`, `docs/working/research-2026-12-15-permission-premises-retest.md:110`, `hooks/auto-approve-allowed-commands.sh:267`, `:778-781`

---

## Claim 13: WRITE TARGETS, including its residuals

**Location:** `hooks/auto-approve-allowed-commands.sh:86-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 98 shapes under a global `Edit(~/.qpp/**)` deny; does not cover zsh-only expansions, `CDPATH`, or a symlink inside the project (the research doc lists the symlink at `:128`, the header does not).

- **Silent at HEAD:**
  - variables, `${#X}`, globs, `~+`, `~-`, `~1`, `~u`, `x=~+/t`, `x=b:~+/t`, `$'x'`, `$"x"`, `{$X,y}`;
  - `/bin/cp`, `\cp`, `'cp'`;
  - `cd -`, `cd -- -`, `cd -P -`, `cd "-"`, and a `cd` after the write.
- **sed, silent:** `-i`, `-ni`, `-zi`, `-si`, `-ui`, `-ri`, `-Ei`, `-bi`, `-ie`, `-i.bak`, `--in-place[=x]`, `--in`, `--i`, `-l 5 -i`, `-i` after the file. The installed sed does accept `--i` and `--in` as in-place, so covering them matters.
- **sed, still approved, correctly:** `-ei`, `-fi`, `-li`, `-l5i`. The `i` there is an option argument; `-l5i` was run and did not edit.
- **Residuals confirmed approved:** `dd of=$X`, `rsync a $X`, `sed $X p f`, `sed -n 'w f' $X`. `gsed -i` is also approved and falls under "other writers".
- "2.1.354 itself runs … `install` or `ln -sf`" matches `writes-before.txt`.

**Evidence:** F3/probe.out (section A), `hooks/auto-approve-allowed-commands.sh:717-736`, `:776-782`

---

## Claim 14: FAILS CLOSED

**Location:** `hooks/auto-approve-allowed-commands.sh:97-108`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 18 file contents in an untrusted project's `settings.json`, read from the cwd and from the start folder only; does not cover a dangling symlink, which `-e` treats as absent.

- Silent for: empty, `{`, `{}{}`, `[]`, `null`, bad `permissions`, null or false arrays, a NUL, a byte-order mark, a directory, an unreadable file.
- Still approving, as the header says: a non-string entry and `{"x":NaN}`.
- The same results hold when the bad file is only in the session's start folder.

**Evidence:** F3/probe.out (section C), `hooks/auto-approve-allowed-commands.sh:250-302`, `:343-347`

---

## Claim 15: SETTINGS SOURCES

**Location:** `hooks/auto-approve-allowed-commands.sh:110-118`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which folders are read and for what; does not establish coverage of a main checkout the hook cannot name (a worktree of a bare repository not named `.git` leaves `key` empty).

- An Edit deny only in the start subfolder, only in its repository root, or only in the main checkout each silenced `cp a $X` from an unrelated cwd.
- A deny in a folder that is neither (cwd in `sub`, start in `proj`) is not read, consistent with the text.
- The extra folders are always emitted as `deny-only` (`:230-231`).

**Evidence:** F3/diff.out (section E), `hooks/auto-approve-allowed-commands.sh:222-233`

---

## Claim 16a: "What the hook cannot tell is untrusted"

**Location:** `hooks/auto-approve-allowed-commands.sh:127-129` (also the comments at `:188-189` and `:200-202`)
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High on the hook's behaviour; Medium that Claude Code would prompt in the same environment
**Verification mode:** executed
**Scope:** Covers git failing inside a real repository, for a session started in a subfolder whose own path is recorded as trusted; does not establish Claude Code's root detection under these conditions, or how often such a record exists.
**Legibility-target:** for-author

Any git failure takes the "outside a repository" branch:

```bash
# hooks/auto-approve-allowed-commands.sh:203-206
    mapfile -t info < <(git -C "$pdir" rev-parse --path-format=absolute \
      --show-toplevel --git-dir --git-common-dir 2>/dev/null)
    case ${#info[@]} in
      0) proot=$pdir key=$pdir ;;
```
(excerpt ends :206; settings_files() continues to :234 — read)

`root` falls back to `pwd -P` in the same situation (`:196`), so both roots match and the subfolder's files become `allow`.

Reproduced in R2: start and cwd are `proj/sub`, and the only trusted key is `proj/sub`. Columns are old/new; `rmdir` is sub's shared rule and `chmod` its local one.

| Condition | rmdir | chmod |
|---|---|---|
| git works | S/S | S/S |
| `GIT_CEILING_DIRECTORIES=proj` | A/A | A/A |
| git reports dubious ownership (simulated with `GIT_TEST_ASSUME_DIFFERENT_OWNER=1`) | A/A | A/A |
| no git on PATH | A/A | A/A |

- Where git works, Claude Code prompts for that rule with that record: `subfolder-own-key … PROMPTED  hook=- | 'rmdir c'` in `trust-matrix.out.txt`.
- This is not a regression, since the old hook approved it too. It is a remaining corner of P4b.
- **Precondition:** the record holds `true` for a subfolder. Claude Code 2.1.354 uses the repository root as key, so such an entry would have to come from elsewhere, for example from before the parent became a repository.
- **Fix options:** treat "git gave no answer" as untrusted unless no parent folder holds a `.git`, or narrow the sentence to name this case.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:196`, `:203-206`, `:215-220`, F3/probe.out (section D), `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`

---

## Claim 16b: The rest of PROJECT RULES NEED TRUST (record, key, exact value, parent, GIT_DIR, bare worktree, which file counts from where)

**Location:** `hooks/auto-approve-allowed-commands.sh:120-129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cases where git answers; does not cover claim 16a's git-failure case or whether Claude Code agrees for a bare repository named `.git` (the research doc marks that unchecked).

- Root key, symlinked start, linked worktree and no-repository folder approve with the right key only.
- A parent key and a worktree's own key are silent.
- `GIT_DIR`, `GIT_WORK_TREE` and `GIT_COMMON_DIR` each give silence, set or empty.
- A bare `x.git` worktree is silent under all three keys tried. A bare `.git` worktree approves only under its parent folder.

**Evidence:** F3/probe.out (section D), `hooks/auto-approve-allowed-commands.sh:177-221`

---

## Claim 16c: "It approves less than Claude Code would there; in a session started in a subfolder … or a worktree …; and in an untrusted project with a settings.local.json git does not track."

**Location:** `hooks/auto-approve-allowed-commands.sh:129-134`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed cases and the moved-session omission; does not establish that the list is otherwise complete.
**Legibility-target:** for-author

Each listed case is real, but the list omits a session that moved to another repository or worktree (see claim 4). "Counts only from the folder the session started in" lets a careful reader infer it. The sentence reads as the full list.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:218-219`, F3/probe.out

---

## Claim 17: RULE SYNTAX, and the is_command_allowed comment

**Location:** `hooks/auto-approve-allowed-commands.sh:136-146`, `:357-369`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule table and the `a b/x` answer on three versions; does not cover other rule syntaxes Claude Code may accept.

- The match is `"$full_command" == "$allowed" || "$full_command" == "$allowed "*` (`:370`).
- Bats cases 24-27 and 34 pass.
- The corpus gives `PROMPTED` for all path-under-prefix calls on 2.1.347, 2.1.348 and 2.1.354. `Bash(touch)` is exact natively per `exact-rule.out.txt`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:370`, F3/bats.out, `runs/auto-approve-narrowing-2026-12-22/exact-rule.out.txt:1-2`

---

## Claim 18: Comments on workspace_trusted, SETTINGS_RULES_JQ, read_settings_rules, load_rules

**Location:** `hooks/auto-approve-allowed-commands.sh:173-176`, `:194-195`, `:236-249`, `:272-273`, `:329-333`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers record shapes, `.config.json` precedence, record format and failure handling; does not cover the settings_files key comment, which claim 16a refutes for git failures.

- `workspace_trusted` needs `length == 1` and `== true` (`:181`). Bats case 38 runs 14 bad records.
- Allow records come only from `"allow"` files (`:266`), `E` from any file (`:267`).
- On failure `load_rules` returns before reading any record (`:344-347`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:177-183`, `:250-270`, `:334-355`, F3/bats.out

---

## Claim 19: SHAPE_FILTER helper comments (unresolved, cmd_name, writer)

**Location:** `hooks/auto-approve-allowed-commands.sh:717-719`, `:682-685`, `:730-732`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word forms in claim 13; does not claim `unresolved` handles shapes refused earlier (extended globs, literal brace expansion, `$(...)`), which are silent by the shape list instead.

- `~` and `~/x` stay literal, and `x=~+/t` and `b:~+/t` do not, as the comment says.
- "After e, f or l the rest of a cluster is that option's argument" was confirmed with the installed sed for `-l5i`.
- The command-name rule strips a path and backslashes (`:728`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:720-736`, F3/probe.out

---

## Claim 20: New and changed bats tests prove what their names say (all except case 43)

**Location:** `test/auto-approve-allowed-commands.bats:467-706`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cases 34 and 38-47 except 43, against the old hook and targeted mutants; does not establish that every guard has a test that fails without it.

- With the old hook, every case fails except 44 (newline folder) and 46 (the "still approved" control). Case 46 should pass.
- Case 44 also passes on the old hook, and passes when the root newline handling (`:194-197`) is removed. The `CLAUDE_PROJECT_DIR` newline check at `:198` alone satisfies it. Its name is true, but it does not test the `printf .` code.
- Case 47 fails when the extra deny folders, or only the main checkout, are dropped.
- "Claude Code prompts for all of the above": `ls/x` is `SILENT|PROMPTED|g16` in the 2.1.348 run.

**Evidence:** F3/mut.out, F3/bats.out, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/compare-all.out.txt:167`

---

## Claim 21: "P4b: git variables in the environment make the workspace untrusted"

**Location:** `test/auto-approve-allowed-commands.bats:617` (approximate line; bats case 43)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test exercises; does not question the hook, which handles all three variables correctly (claim 16b).
**Legibility-target:** for-author

- The test sets only `GIT_DIR`: `GIT_DIR="$PROJECT/.git/worktrees/wt" run run_hook 'touch x'`.
- It fails when the whole guard is removed. It still passes when the guard is cut to `${GIT_DIR+x}` alone (R4 `only-gitdir-guard`: all pass).
- `GIT_WORK_TREE` and `GIT_COMMON_DIR` are therefore untested, though the name is plural.

**Evidence:** F3/mut.out, `hooks/auto-approve-allowed-commands.sh:215`

---

## Claim 22: "without adding any approval"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:3`, `:91`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers old hook against HEAD on this machine's tool versions; does not prove absence for every environment.

- R3: 1500 random combinations of command, settings, trust record, start folder, cwd, `CLAUDE_CONFIG_DIR` and GIT_* gave 1261 silent/silent, 106 allow/silent, 133 allow/allow and **0 silent/allow**.
- R2's hand-picked cases and the 168-call corpus also have none.
- By reading: allow records are a subset of the old ones, the prefix test lost a branch, the shape filter gained only a refusal, and the old three files are still all shape-checked (paraphrased — no quote available because this is inferred from the whole diff).

**Evidence:** F3/diff.out (section F), F3/probe.out, F3/rp/trusted.txt, F3/rp/untrusted.txt

---

## Claim 23a: "fix(auto-approve): approve nothing Claude Code's own matching would not"

**Location:** commit 31367427 (subject)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the subject line only; already corrected in the branch, so no action beyond the merge message.

- `Bash(touch)` with `touch x`, and `ask` rules, are still approved past Claude Code's prompt (`exact-rule.out.txt:2`, `ask-edit.out.txt`).
- Commit 5949d959 says so: "The subject of 31367427 says more than the branch does".
- The first commit's note that an untracked `settings.local.json` "still counts without trust" was also superseded by 5949d959, which says so.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/exact-rule.out.txt:2`, `runs/auto-approve-narrowing-2026-12-22/ask-edit.out.txt`

---

## Claim 23b: The remaining commit-message claims, including the Live-verified trailers

**Location:** commits 31367427, 629b62ed, 5949d959 (bodies)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bodies and trailers against code and recorded output; does not independently witness the live runs.

- The 5949d959 trailer names hook sha `9982b85a922224bd`, which is HEAD's hook.
- At 629b62ed, `live-check.out.txt` recorded `c58a5c0adc4d93de`, which is the hook at 31367427.
- "Same counts as before" was reproduced (R5).
- The five listed fixes are all present in the code.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt:2`, F3/rp/trusted.txt, F3/rp/untrusted.txt

---

## Claims Requiring Attention

### Incorrect
- **Claim 16a** (`hooks/auto-approve-allowed-commands.sh:127-129`, code at `:203-206`): a git failure (dubious ownership, ceiling variable, no git) counts as "outside a repository", so a subfolder's own trusted key is honoured. Close it or narrow the sentence. It predates the branch.
- **Claim 3** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:40`): the same statement in the research doc.
- **Claim 23a** (commit 31367427 subject): overstated; already corrected by 5949d959.

### Stale
- None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:40-46`) and **Claim 16c** (`hooks/auto-approve-allowed-commands.sh:129-134`): the "approves less" lists omit a session that moved to another repository or worktree.
- **Claim 11** (`hooks/auto-approve-allowed-commands.sh:52-54`): `null` and empty stdin exit 0, not 4 or 5. Predates the branch.
- **Claim 21** (`test/auto-approve-allowed-commands.bats`, case 43): tests `GIT_DIR` only.

### Unverifiable
- None.

No entry for hallucination-patterns.md: none of the incorrect claims is a fabricated symbol.

## Goal-Alignment Note
- **Success criterion:** "A markdown code fact-check report in the skill's format, every claim with verdict, evidence, verification mode and Scope line."
- **Answered:** yes.
- **Out of scope:** live Claude Code runs (forbidden for this pass); zsh-only expansions; the recorded fourth over-approval and `ask` rules.
- **Escalate:** claim 16a, as a choice between a small code fix and a wording fix.
- **Questions I would have asked:** does Claude Code find the repository root without git (dubious ownership, no git on PATH)? That decides whether 16a is a real over-approval or only a false sentence.
- **Decisions I made:** gave 16a "Incorrect" because the stated invariant is refuted by execution, even though the precondition is unusual.
