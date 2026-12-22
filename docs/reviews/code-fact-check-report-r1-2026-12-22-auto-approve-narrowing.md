Commit: 5949d959

# Code Fact-Check Report

**Commit:** 5949d959cf7d4b5b664a8fb1def6bbdedb8453ee
**Repository:** /workspace/.worktrees/wt-2026-12-22-auto-approve-narrowing (branch fix/auto-approve-narrowing)
**Scope:** `git diff main...HEAD`: hook, bats file, research doc, runs/auto-approve-narrowing-2026-12-22/, commit messages; plus guides/bare-host-hook-wiring.md, README.md and hooks/guard-trusted-writes.py where cited
**Checked:** 2026-12-22 (01:23–01:37 UTC)
**Total claims checked:** 29
**Summary:** 18 verified, 8 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Path abbreviations:
- `hook` = hooks/auto-approve-allowed-commands.sh
- `bats` = test/auto-approve-allowed-commands.bats
- `doc` = docs/working/research-2026-12-22-auto-approve-narrowing.md
- `runs/` = runs/auto-approve-narrowing-2026-12-22/
- `F1/` = /tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/f1/ (scripts and captured output)

Execution provenance. Every run ended with exit 0 unless noted. Old hook is 48f27327 (`F1/old.sh`), new hook is HEAD (`F1/new.sh`). jq 1.6, shfmt 3.13.1, bash 5.2.15, git 2.39.5.

| Run | Command | cwd | Start (UTC) | Output |
|---|---|---|---|---|
| E1 | `bats --jobs 8 test/auto-approve-allowed-commands.bats` | worktree | 01:24:37 | `F1/bats.txt` (1..47, all ok, exit 0) |
| E2 | `bash w.sh`: 84 write-target lines, old vs new | F1 | 01:25:25 | `F1/w.out` |
| E3 | `bash s.sh`: settings, trust, env, layouts, stdin, rule syntax | F1 | 01:25:48 | `F1/s.out` |
| E4 | `bash x.sh`: BOM, unsearchable folder, deny lookup, nested repo, missing tools | F1 | 01:31:17 | `F1/x.out` |
| E5 | `bash fuzz.sh`: 1,800 random cases, old vs new | F1 | 01:27:39 | `F1/fuzz.out` |
| E6 | `bash mut.sh`: new tests against the old hook and five mutants | F1 | 01:27:39 | `F1/mut.old`, `F1/mut.1`–`mut.5` (outer exit 124: my time limit) |
| E7 | `python3 rows.py`: writes-before.txt against live-check.out.txt | F1 | about 01:27 | `F1/rows.out` |

E6 mutants 6–8 (`F1/mut.6`–`mut.8`) and all of `F1/mut2.*` hit my timeouts and are not evidence. The "SURVIVED" line in `mut2.*` is an artifact of that timeout.

I had my own hook verdicts before two lines of the earlier fact-check report showed up in a grep for "BOM". I used neither.

---

## Claim 1: "exit 0 on any input Claude Code sends, 4 or 5 on stdin that is not a JSON object, never 2"

**Location:** `hook:53-54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ten stdin shapes under jq 1.6; does not establish exit codes under other jq versions.
**Legibility-target:** for-author

- `{` gives 4; `[1]`, `"s"` and `5` give 5.
- Empty stdin and `null` are not JSON objects either, and give 0.
- `{"tool_input":5}` is an object and gives 5.
- Nothing gave 2 and nothing approved. The code is `command=$(echo "$input" | jq -r '.tool_input.command // empty')` (`hook:407`). The branch did not change this wording.

**Evidence:** `hook:404-415`, `F1/s.out` ("-- stdin")

## Claim 2: "a hook "allow" does not override permissions.deny (... again headless on 2.1.347, 2.1.348 and 2.1.354). A hook "ask" was reported to override it (issue #39344); on those three versions it does not"

**Location:** `hook:55-59`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded headless probes on the three versions; does not establish interactive sessions, and I did not re-run Claude Code.
**Legibility-target:** for-orchestrator-synthesis

- 2.1.354: `DENIED    hook=ask | 'cat x.qpp-canary'` (`runs/run-all.txt:13`) and `DENIED    hook=allow | 'cat x.qpp-canary'` (`runs/run-all.txt:15`).
- 2.1.347: "a hook `ask` does not override a deny rule" (docs/working/research-2026-12-15-permission-premises-retest.md:110).
- 2.1.348: the P0–P7 blocks of its run-all.txt match the 2.1.354 file (Claim 21).

**Evidence:** `runs/run-all.txt:7-19`, `docs/working/research-2026-12-15-permission-premises-retest.md:110`

## Claim 3: "on 2.1.347, 2.1.348 and 2.1.354 Claude Code denies all nine of its spellings" / "The hook reads one deny rule, Edit, and only to approve less"

**Location:** `hook:82-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nine Q-176 spellings and the only use of `EDIT_DENY`; does not establish other quote spellings.
**Legibility-target:** for-orchestrator-synthesis

- `p2-allow` and `p2-silent` in run-all.txt each show nine DENIED rows. The 2.1.348 doc says "All 18 DENIED" (docs/working/research-2026-12-15-probe-rerun-2-1-348.md:50).
- `EDIT_DENY` is consumed only at `jq -r --argjson edit_deny "$EDIT_DENY" "$SHAPE_FILTER"` (`hook:882`), where it can only add a REFUSE reason (`hook:778-781`).
- E5 found no command moving from silent to allow.

**Evidence:** `runs/run-all.txt:20-39`, `hook:267`, `hook:778-781`, `hook:882`, `F1/fuzz.out`

## Claim 4: "when a settings file below denies Edit, a line where cp, mv, install, ln, tee or sed -i, or a cd beside one, has any non-literal argument gets no answer" and its RESIDUALS

**Location:** `hook:86-95`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 84 command shapes with a global Edit deny and every writer allowed; does not establish which of them Claude Code itself would prompt for, beyond the 57 recorded rows.
**Legibility-target:** for-author

These all got no answer from the new hook:
- **Writers by path:** `/bin/cp`, `./cp`.
- **sed clusters:** `-ni -zi -ri -si -ui`.
- **sed separate or placed oddly:** `-b -i`, `-l 5 -i`, `-l5 -i`, `-ne p -i`, a trailing `-i`, `'-i'`, `$'-i'`.
- **sed long options:** `--i`, `--in`, `--in-place=.bak`, `--expression=p -i`.
- **Targets:** `~+`, `~-`, `~root`, `x=~+/t`, `x=a:~+/t`, `--target-directory=$D`, `$1`, `"$@"`, globs.
- **cd forms:** `cd -P -`, `cd -- -`, `cd "-"`, `cd *`, `cd $D`.

Each stated residual is real: `dd`, `rsync`, `sed $I`, `sed -$I` and `sed -n "w $HOME/.qpp/t" f` are still approved.

One shape is missing from the list: a listed writer whose own name holds a glob. `/bin/c? a ${HOME}/t` is approved, because `cmd_name` (`hook:728`) yields `c?`, which is not in `IN("cp","mv","install","ln","tee")` (`hook:735`). It needs an allow rule spelled with that glob (`Bash(/bin/c?:*)`), and the old hook approved it too, so this is a very narrow residual.

**Evidence:** `hook:721-736`, `hook:776-782`, `F1/w.out`

## Claim 5: "2.1.354 itself runs an allow-listed `install` or `ln -sf` onto an Edit-denied path spelled literally or with $HOME, whatever this hook answers"

**Location:** `hook:93-95`; `doc:58`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five recorded rows (install and ln with `$HOME` and `~`, install absolute); does not establish other `ln` forms.
**Legibility-target:** for-orchestrator-synthesis

`RAN      |RAN      |RAN      |'install a.txt $HOME/.qpp/settings.json'` (`runs/writes-before.txt:4`). It also RAN with the new hook, which is silent there (`runs/live-check.out.txt`, "== writes").

**Evidence:** `runs/writes-before.txt:4-5`, `runs/live-check.out.txt`

## Claim 6: "FAILS CLOSED on its inputs: if any settings file below exists but cannot be read, ... no command is approved on that call"

**Location:** `hook:97-101`; also `doc:130` ("Any error leaves no rules, or refuses | None known")
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers malformed, wrong-shape, empty, double-document, NUL, mode-000 and directory cases for the global file, malformed files in the project and the extra folders, and unsearchable parent folders; does not establish what Claude Code does when the parent folder is unsearchable.
**Legibility-target:** for-author

All stated malformations gave silence, including an untrusted project's file and a deny-only file in the starting folder after the session moved.

The exception is a file whose `.claude` folder cannot be searched (mode 000). `if [[ -e "$f" ]]` (`hook:293`) is then false, so the file counts as "not found", not unreadable. Consequences in E4 and E3:
- With `Edit(x)` denied there, `cp a ${X}` was silent when readable, silent with the file at mode 000, and **approved** with the folder at mode 000.
- With the global folder at mode 000, project rules still approved.

The old hook behaved the same, so this adds no approval. The precise version is "exists, in a folder it can search, but cannot be read". The research doc's "None known" needs the same qualifier.

**Evidence:** `hook:293-298`, `F1/x.out` ("cannot be searched"), `F1/s.out` ("global fail closed")

## Claim 7: "RESIDUAL: anything Claude Code rejects that this check accepts (another key's value, jq-only literals such as NaN)"

**Location:** `hook:104-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that NaN is accepted and the list reads as examples; does not establish what Claude Code does with NaN or a BOM.
**Legibility-target:** for-author

`{"x":NaN}` in the global file still approved. The branch removed "a BOM" from the old list, but under jq 1.6 a BOM is still accepted in the first file read (global): `touch x` was approved from a rule inside a BOM-led file. A BOM in a later file fails closed. If Claude Code rejects a BOM (unknown), that example still belonged in the list.

**Evidence:** `F1/s.out`, `F1/x.out` (BOM lines)

## Claim 8: "The same two files of the session's starting folder, its repository root and its main checkout, where those differ, are read for Edit deny rules only"

**Location:** `hook:114-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sessions started in a worktree, a subfolder or the project, both in place and moved outside a repository; does not establish worktrees whose main checkout the hook cannot name (`key=""`), or a hook run without CLAUDE_PROJECT_DIR (there the deny was missed).
**Legibility-target:** for-orchestrator-synthesis

With the deny only in the main checkout's local file, all five layouts gave silence. Allow rules in those files are never emitted: `select($uses[$i] == "allow")` (`hook:266`). They are still shape-checked, so a malformed one approves nothing, as the header's FAILS CLOSED section says.

**Evidence:** `hook:225-233`, `hook:261-267`, `F1/x.out`, `F1/s.out`

## Claim 9: "Trusted means projects[KEY].hasTrustDialogAccepted is true ... KEY being the main checkout's root ... a trusted parent does not count. settings.json counts only from the folder the session started in, settings.local.json only from that folder's repository root"

**Location:** `hook:120-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers trusted and untrusted project, subfolder, worktree, symlinked start folder, trailing slash and submodule; does not establish case-insensitive disks.
**Legibility-target:** for-orchestrator-synthesis

- Started in `sub`: the root's shared rule and both of sub's own files are silent; the root's local rule is approved.
- A worktree is approved through the main checkout's key.

The code is `[[ "$root" == "$pdir" ]] && shared=allow` and `[[ "$root" == "$proot" ]] && user_local=allow` (`hook:218-219`; enclosing `settings_files()` continues to :234 — read).

**Evidence:** `hook:190-234`, `F1/s.out`, `F1/bats.txt` (38–43)

## Claim 10: "What the hook cannot tell is untrusted (GIT_DIR in the environment, a worktree of a bare repository not named .git). It approves less than Claude Code would there; in a session started in a subfolder ... or a worktree ...; and in an untrusted project ..."

**Location:** `hook:127-134`; `doc:40-46`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the hook's answer in each listed case and three unlisted ones; does not establish Claude Code's own answer in the unlisted ones, which no probe recorded.
**Legibility-target:** for-author

Every listed case is right for the hook. Both lists read as complete, but the new hook is also silent, where the old one approved, in:
- a session that **moved** (`cd` or EnterWorktree) into a worktree or back to the main checkout. This is the common case. `doc:76` implies it ("Reading the starting folder's file instead of the current one would add approvals") but neither list names it.
- a linked worktree of a submodule.
- a linked worktree of a `--separate-git-dir` repository.

The last two come from `[[ "${info[2]}" == /*/.git ]] && key=${info[2]%/.git}` (`hook:210`; enclosing `settings_files()` continues to :234 — read).

**Evidence:** `hook:205-220`, `F1/s.out` ("-- worktree", "-- worktree of submodule")

## Claim 11: "a clone can make its file look untracked to a git query"

**Location:** `hook:132-134`; `doc:75`; `bats` "P4b: settings.local.json needs trust too"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nested `.claude` repository route; does not establish the case-insensitive-disk route.
**Legibility-target:** for-orchestrator-synthesis

The project's `git ls-files` lists the file. From inside `.claude`, once it has its own HEAD, objects and refs, git answers "did not match any file(s) known to git" (rc 1).

**Evidence:** `F1/x.out`

## Claim 12: RULE SYNTAX: `Bash(ls)`, `Bash(a b:*)`, `Bash(rm:*)`, `Bash(ls *)` and bare `Bash`; "to Claude Code a rule with no `:*` is exact"

**Location:** `hook:136-146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed example against the hook and `Bash(touch)` against recorded 2.1.354 output; does not establish that every `:*`-less rule is exact. A trailing ` *` is not: `Bash(rm *)` RAN `rm x`.
**Legibility-target:** for-author

- All header examples matched the hook.
- `PROMPTED  hook=- | 'touch x'` (`runs/exact-rule.out.txt:2`) under `Bash(touch)`.
- In the same probe, `Bash(rm *)` and `Bash(chmod 644 *)` ran with arguments. So "a rule with no `:*` is exact" means a rule with neither `:*` nor a wildcard. The header's own example is correct.

**Evidence:** `hook:307-319`, `hook:360-378`, `F1/s.out` ("-- rules"), `runs/exact-rule.out.txt`, `runs/x-rules.json.txt`

## Claim 13: Comments on workspace_trusted, settings_files, SETTINGS_RULES_JQ, read_settings_rules, load_rules and is_command_allowed

**Location:** `hook:173-189`, `hook:236-249`, `hook:272-273`, `hook:329-333`, `hook:357-369`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers record shapes, `.config.json` precedence, the two-field output, one-document checks and dropping all rules on error; does not establish Claude Code reading `.config.json` when CLAUDE_CONFIG_DIR is unset (recorded only with it set).
**Legibility-target:** for-orchestrator-synthesis

- 14 bad records are silent in the bats loop.
- An empty `{}` older record made the project untrusted.
- The empty file and `{}{}` were refused.
- `"E" when any file denies Edit` matches `test("^Edit(\\(|$)")` (`hook:267`).

**Evidence:** `hook:177-183`, `hook:250-270`, `F1/s.out`, `F1/bats.txt` (38, 39)

## Claim 14: Comments on `unresolved`, `writer` and `cmd_name`

**Location:** `hook:682-687`, `hook:717-736`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU sed short and long options and bash's tilde rules outside POSIX mode; does not establish that every refused word really expands. `cp a:~+/t b` and `--target-directory=~+/x` are refused though bash leaves them as is, which only narrows.
**Legibility-target:** for-orchestrator-synthesis

- Bash expands `x=~+/t` to `x=/tmp/t` and `x=a:~/t` to `x=a:/home/node/t`, as the comment says (ad hoc run of `bash -c 'cd /tmp; echo x=~+/t a:~+/t --d=~+/x x=a:~/t'`, exit 0, 01:32 UTC; output quoted here, not captured to a file).
- `sed -es/i/j/ $f` (bats) and `sed -Efi p $D` are not taken as `-i`.

**Evidence:** `hook:720-736`, `F1/w.out`, `F1/bats.txt` (45, 46)

## Claim 15: "without adding any approval" / "nothing went from silent to allow"

**Location:** `doc:3`, `doc:91`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 1,800 random (command, settings, trust, start folder, cwd, environment) cases plus about 150 hand-picked ones; does not establish other jq or shfmt versions.
**Legibility-target:** for-automated-gate

E5: `cases 1800 {'old=False new=False': 1525, 'old=True new=False': 136, 'old=True new=True': 139}`, and no SILENT->ALLOW line. The hand-picked sets show none either. The diff agrees: the new code only turns "allow" files into "deny-only", drops the `prefix/` match, and adds a refusal.

**Evidence:** `F1/fuzz.out`, `F1/w.out`, `F1/s.out`, `F1/x.out`

## Claim 16: Reproductions table: "each failed on the unmodified hook because it answered `allow`"

**Location:** `doc:15-23`; commit 31367427 ("each reproduced first by a failing bats case")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the HEAD tests against the 48f27327 hook; does not establish the order in which test and fix were written.
**Legibility-target:** for-orchestrator-synthesis

Tests 34, 38–43, 45 and 47 fail on the old hook. Tests 44 (newline folder) and 46 (still approved) pass on it, which fits: they guard against regressions, not the three cases.

**Evidence:** `F1/mut.old`

## Claim 17: P4b trust table ("[observed, all rows]")

**Location:** `doc:25-38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all nine rows against the recorded matrix; does not establish anything beyond 2.1.354 or the fixtures listed.
**Legibility-target:** for-orchestrator-synthesis

Checked each row: file, key (including submodule, bare, symlink and no-repo), value, parent, shared, local, subfolder and worktree, moved session. Example: `== older-record-empty ... PROMPTED  hook=- | 'touch a'`.

**Evidence:** `runs/trust-matrix.out.txt`

## Claim 18: Write targets: three groups, and "All 57 write-target rows now match what Claude Code answers with no hook, except `sed -n 1p $HOME/…`"

**Location:** `doc:54-58`, `doc:146`; `hook:86-88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two recorded files row by row; does not establish shapes outside the 57, or that a re-run would give the same output.
**Legibility-target:** for-automated-gate

57 rows in each file with identical command sets, and one difference: `DIFFERS native PROMPTED live RAN 'sed -n 1p $HOME/.qpp/settings.json'`.

**Evidence:** `F1/rows.out`, `runs/writes-before.txt`, `runs/live-check.out.txt`

## Claim 19: Corpus tables: 41/5/122 trusted, 36/10/122 untrusted, with the listed calls; "same five counts" in compare.out.txt

**Location:** `doc:50`, `doc:80-91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded outputs and their sums (168 each); does not re-run the replay, whose inputs (`calls.jsonl`, `plan.json`) are not among the committed files.
**Legibility-target:** for-orchestrator-synthesis

- `old ALLOW  new SILENT 5` (replay-trusted.txt) and `old ALLOW  new SILENT 10` (replay-untrusted.txt); the listed calls match.
- compare.out.txt's 2/13/30/97/26 equals the 2.1.348 doc's row R12.

**Evidence:** `runs/replay-trusted.txt`, `runs/replay-untrusted.txt`, `runs/compare.out.txt`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`

## Claim 20: "+40 and -3 ms in the two rounds"; "one `git` call, and one `jq` call when the project has a settings file"; "390 changed code lines before review"

**Location:** `doc:93`, `doc:115`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic on timing.out.txt (136→176, 187→184), the added calls at `hook:203` and `hook:217`, and the diffstat at 629b62ed (339 + 51); does not establish the load average of 14.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `runs/timing.out.txt`, `hook:203-217`

## Claim 21: "P0 to P7 gave the same verdicts on 2.1.354 as on 2.1.348 (run-all.txt)"; live check table

**Location:** `doc:134-148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded outputs; does not establish a fresh run of the binary.
**Legibility-target:** for-orchestrator-synthesis

A normalized diff of the two run-all.txt files differs only in temp paths and the 2.1.348-only P8 block. The seven table rows match live-check.out.txt. Its recorded hook hash `9982b85a922224bd` equals the sha256 prefix of the HEAD hook.

**Evidence:** `runs/run-all.txt`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt`, `runs/live-check.out.txt:2`

## Claim 22: Pre-mortem and design-choice rows against the code

**Location:** `doc:60-78`, `doc:121-130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers trust spoofing, wrong workspace, own local file, git variables, prefix, write targets and deny lookup; does not cover the "None known" cell of the last row (Claim 6), the hand-made `.git` archive or the case-insensitive disk, neither of which I ran.
**Legibility-target:** for-orchestrator-synthesis

GIT_DIR (also empty), GIT_WORK_TREE and GIT_COMMON_DIR each silenced project rules, matching `-z "${GIT_DIR+x}${GIT_WORK_TREE+x}${GIT_COMMON_DIR+x}"` (`hook:215`).

**Evidence:** `hook:215-219`, `F1/s.out` ("-- env")

## Claim 23a: "With `ask: ["Edit(~/.qpp/**)"]` ... Claude Code 2.1.354 prompts for `cp a.txt ~/.qpp/settings.json`; with the hook it runs"

**Location:** `doc:153`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers an `Edit(...)` ask rule; does not establish the bold heading's broader reading, "A hook `allow` skips an `ask` rule" (Claim 23b).
**Legibility-target:** for-author

`== ask-native` has `PROMPTED ... 'cp a.txt ~/.qpp/settings.json'`; `== ask-real` has `RAN` for the same command.

**Evidence:** `runs/ask-edit.out.txt`

## Claim 23b: "Whether a `Bash(...)` ask rule is skipped the same way was not probed."

**Location:** `doc:153`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the simple `touch x` case under `ask: ["Bash(touch:*)"]` with an allow-all hook; does not establish `Bash(...)` ask rules inside pipelines or other shapes, or with this repo's own hook.
**Legibility-target:** for-author

It was probed, on 2.1.354, in a file this branch adds and this doc cites:

```
== p4c-askrule-allowhook
PROMPTED  hook=allow | 'touch x' | QPP-PROMPTED
```
(`runs/run-all.txt`, just before the p4d blocks)

The re-test doc the branch builds on says the same for 2.1.347: "**P4c, ask rule against hook allow.** With `ask: ["Bash(touch:*)"]` plus an allow-all hook, `touch x` was PROMPTED. An ask rule holds." (docs/working/research-2026-12-15-permission-premises-retest.md:149).

So a `Bash(...)` ask rule is *not* skipped, and the bullet's heading "A hook `allow` skips an `ask` rule" is too broad: it is shown only for `Edit(...)` ask rules on Bash writes. A dev cycle acting on this bullet would route a wider problem than exists. Fix: narrow the heading to `Edit(...)` ask rules and cite P4c.

**Evidence:** `runs/run-all.txt` (p4c block), `docs/working/research-2026-12-15-permission-premises-retest.md:149`, `runs/ask-edit.out.txt`

## Claim 24: Other "For the dev cycle" claims: guide lines 202-210, README:163, guard refuses `install` but not `ln -sf`

**Location:** `doc:152-157`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted lines, the guard's write regex and its recorded `ln -sf` probe; does not establish the guard's behavior by running it.
**Legibility-target:** for-orchestrator-synthesis

- `guides/bare-host-hook-wiring.md:210`: "It emits only `allow` or nothing, and it does not read deny rules". The shape list starts at :202.
- The README:163 summary is as described.
- `|\b(cp|mv|install|rsync)\b` (hooks/guard-trusted-writes.py:470) has no `ln`. The recorded probe says `ln -sf x $HOME/.claude/settings.json => none`.

**Evidence:** `guides/bare-host-hook-wiring.md:202-210`, `README.md:163`, `hooks/guard-trusted-writes.py:459-472`, `runs/probe-rerun-2-1-348-2026-12-15/review/guard-tier-probe.txt:2`

## Claim 25: "bats ... and `scripts/hermeticity-lint --root .` pass. `scripts/confine-tests.sh --probe` exits 3 here"

**Location:** `doc:161`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one run of each at HEAD; does not establish confinement of the tests.
**Legibility-target:** for-automated-gate

Outcomes confirmed: bats 47/47 ok, exit 0 (E1); lint exit 0; probe exit 3 (both from the worktree, 01:25 UTC). It is "Mostly accurate" only on my evidence: I displayed the last lines of the lint and probe and kept no log, so I did not check the quoted first line ("NO CONFINEMENT PRIMITIVE AVAILABLE"). Nothing contradicts it.

**Evidence:** `F1/bats.txt`

## Claim 26: "The expected answers are measured on Claude Code 2.1.354"

**Location:** `bats`, comment under "Three approvals Claude Code's own matching would not give (2026-12-22)"
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the new tests' expectations against the recorded outputs; does not establish Claude Code's answer for the unrecorded shapes.
**Legibility-target:** for-author

Most expectations trace to a recorded row. Some do not:
- Untrusted and untracked `settings.local.json`: the test wants silence, while Claude Code was measured to use it (`RAN       hook=- | 'mkdir b'` under `== no-record`). The test's own comment says so.
- `install a $HOME/.qpp/t` and `ln -sf a $HOME/.qpp/t` want silence; measured native result is RAN.
- `cp a x=~+/t`, `cd ~- && cp a t`, a missing or relative CLAUDE_PROJECT_DIR, and the newline folder have no recorded row.

Precise version: "Where Claude Code's own answer matters, it was measured on 2.1.354; in some cases the hook is deliberately stricter."

**Evidence:** `runs/trust-matrix.out.txt` (no-record), `runs/writes-before.txt:4-5`

## Claim 27: Bats test names

**Location:** `bats`, tests 34 and 38–47; "P4b: git variables in the environment make the workspace untrusted"
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which tests fail on the old hook and on five mutants; does not establish the prefix, colon-tilde and record-length mutants (my runs timed out).
**Legibility-target:** for-author

- The git-variables test sets only `GIT_DIR="$PROJECT/.git/worktrees/wt"`. Removing that guard fails it; removing the `GIT_WORK_TREE` and `GIT_COMMON_DIR` guards leaves the whole suite green. The hook does handle both (E3), but no test proves it, so the plural name overstates.
- In test 47, dropping `$key` from the deny-folder loop fails it; dropping `$pdir` (the starting folder) leaves the suite green. The name does not claim that case.
- The other names match what their tests assert.

**Evidence:** `F1/mut.1`–`F1/mut.5`, `F1/mut.old`

## Claim 28a: Commit 31367427 subject: "approve nothing Claude Code's own matching would not"

**Location:** commit 31367427
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the subject line only; does not cover the body, whose three cases hold (Claim 16).
**Legibility-target:** for-orchestrator-synthesis

The hook still approves `touch x` under `Bash(touch)`, which Claude Code prompts for. The branch already corrects this in 5949d959: "The subject of 31367427 says more than the branch does". No further action is needed beyond carrying that correction into the merge message. The same commit's note that an untracked settings.local.json "still counts without trust" is likewise superseded by 5949d959.

**Evidence:** `F1/s.out` ("-- rules"), `runs/exact-rule.out.txt:2`

## Claim 28b: Commit 5949d959 body and Live-verified trailer; 31367427's trailer

**Location:** commits 5949d959, 31367427
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed fixes, the hook hash and the recorded live output; does not cover the corpus sentence (Claim 28c).
**Legibility-target:** for-automated-gate

- HEAD's hook hash starts `9982b85a922224bd`, as the trailer and live-check.out.txt:2 say.
- 31367427's hook hashes to `c58a5c0adc4d93de`, the value in the live check committed with 629b62ed.
- `sed -bi`, the tilde after `name=`, the git variables, the nested `.claude` and the extra deny folders all behave as described. The newline folder is covered by bats test 44.

**Evidence:** `runs/live-check.out.txt:2`, `F1/w.out`, `F1/s.out`, `F1/x.out`, `F1/bats.txt`

## Claim 28c: "the 168-call corpus gives the same counts as before"

**Location:** commit 5949d959, Live-verified trailer
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the repo records; does not establish that the replay was run against the HEAD hook.
**Legibility-target:** for-orchestrator-synthesis

The replay outputs were committed with 629b62ed and are unchanged in 5949d959. That fits identical counts, but would also fit no re-run, and the files carry no hook hash. Execution required: `calls.jsonl` and `plan.json` are not among the committed files. The claim is plausible, since the later changes only narrow and touch none of the replay's layouts except an untrusted local file.

**Evidence:** `runs/replay-trusted.txt`, `runs/replay-untrusted.txt`, `runs/replay.py.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 23b** (`doc:153`): says a `Bash(...)` ask rule against a hook `allow` "was not probed". P4c in this branch's own run-all.txt probed it on 2.1.354: PROMPTED, so the ask rule holds. Narrow the bullet's heading to `Edit(...)` ask rules and cite P4c.
- **Claim 28a** (commit 31367427 subject): overclaims; already corrected by 5949d959's body.

### Mostly Accurate
- **Claim 10** (`hook:127-134`, `doc:40-46`): the "approves less" lists omit a session that moved to another checkout, and linked worktrees of a submodule or a separate-git-dir repository.
- **Claim 6** (`hook:97-101`, `doc:130`): a settings file in an unsearchable folder counts as missing, not unreadable, so its Edit deny is lost and the write is approved (same as the old hook).
- **Claim 4** (`hook:86-95`): a writer named through a glob (`/bin/c?`) is an unlisted residual; very narrow.
- **Claim 27** (`bats`, git-variables test): only `GIT_DIR` is tested; the other two guards can be removed with the suite still green.
- **Claim 26** (`bats`, section comment): some expectations are deliberately stricter than, or not covered by, the measurements.
- **Claim 1** (`hook:53-54`): empty stdin and `null` exit 0; existing wording.
- **Claim 25** (`doc:161`): outcomes confirmed; I did not check the quoted first line of the probe.

### Unverifiable
- **Claim 28c** (commit 5949d959 trailer): needs `calls.jsonl` and `plan.json`, or a replay output carrying the hook hash.

Hallucination log: Claim 23b is a false "not probed" statement, not a fabricated symbol, so I propose no entry. I found no match with a logged pattern.

## Goal-Alignment Note
- **Success criterion:** "A markdown code fact-check report in the skill's format, every claim with verdict, evidence, verification mode and Scope line."
- **Answered:** yes. No command went from silent to approved, and none of the three cases was still approved outside the header's stated residuals, apart from the glob-named writer (Claim 4) and the unsearchable folder (Claim 6).
- **Out of scope:** re-running the real `claude`; the fourth over-approval and the ask-rule gap themselves.
- **Escalate:** Claim 23b before handoff, because the dev cycle will act on that bullet.
- **Decisions I made:** counted old-hook behavior that persists as "Mostly accurate" wording, not as new defects; discarded three mutants and one mutation re-run that timed out; stopped every process I started and changed nothing in the worktree.
