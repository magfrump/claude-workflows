Commit: 629b62ed

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-auto-approve-narrowing
**Scope:** `git diff main...HEAD` (hook, bats file, research doc, `runs/auto-approve-narrowing-2026-12-22/`), the two commit messages, and `README.md` / `guides/bare-host-hook-wiring.md` where they describe the hook
**Checked:** 2026-12-21
**Commit:** 629b62edca5ca13853e4fda58ee689dd4019ed04
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 35 (32 numbered, three of them split into a/b)
**Summary:** 23 verified, 7 mostly accurate, 1 stale, 4 incorrect, 0 unverifiable

**Most important results**
- **Claim 19a:** `sed -bi s/a/b/ $X` is still approved under an Edit deny, although GNU sed writes in place for it.
- **Claim 1:** one very contrived setup goes from silent to `allow`. The session folder's name ends in a newline and it sits outside a repository.
- **Claim 7b:** the research doc says 2.1.348's report has `$HOME` rows for `cp`, `mv`, `sed -i` and `tee`. It has none.
- **Claim 30:** a bats comment still states the premise this branch corrects in the header.
- **Claim 31:** the commit subject is wider than what the branch does.

### Execution provenance (cited below as E1 to E7)

`FC` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/fc1`. `W` = the worktree. `FC/old.sh` is `git show 48f27327:hooks/auto-approve-allowed-commands.sh`; `FC/new.sh` is a copy of HEAD's hook. Tools: jq 1.6, shfmt 3.13.1, bash 5.2.15, GNU sed 4.9. Nothing I started is still running. Nothing in the worktree was edited.

| ID | Command | cwd | Exit | Time (2026-12-21, -08:00) | Output |
|---|---|---|---|---|---|
| E1 | `bats test/auto-approve-allowed-commands.bats`, HEAD hook, then the same file against the old hook | `W`, then `FC/oldtree` | 0 (45/45 ok); 1 (8 not ok) | from 16:54:22 | `FC/bats-new.txt`, `FC/bats-old.txt` |
| E2 | `python3 probe.py`: about 110 command spellings, old and new hook, with and without an Edit deny | `FC` | 0 | from 16:56:54 | `FC/probe.txt` |
| E3 | `bash sedt.sh`: what bash and GNU sed do with the odd spellings | `FC` | not captured separately; all lines printed | just before 16:56:54 | tool output only, quoted in claims 19a, 19b and 28; rerun `FC/sedt.sh` to reproduce |
| E4 | `python3 scen.py`: 2652 folder × project dir × trust × command cases, settings shapes, stdin, rule table | `FC` | 0 | 16:58:44 to 17:03:13 | `FC/scen.txt` |
| E5 | `python3 rp/replay.py old.sh new.sh trusted`, then `untrusted`, on the author's corpus files | `FC` | 0, 0 | done 17:04:57 | `FC/rp-trusted.txt`, `FC/rp-untrusted.txt` |
| E6 | `python3 extra.py` (guard verdicts, other writers); `python3 rows.py` (57-row comparison) | `W` | 0, 0 | 17:05:30, 17:06:03 | `FC/extra.txt`, `FC/rows.txt` |
| E7 | `scripts/hermeticity-lint --root .`; `scripts/confine-tests.sh --probe` | `W` | 0; 3 | after E1, before 16:56 | `FC/lint.txt`, `FC/confine.txt` |

Recorded real-binary results (2.1.354) are read from the branch's `runs/` files. I did not run `claude`, as the brief requires.

---

## Claim 1: "without adding any approval"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:3`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers old against new over E2, E4 and E5, with one counterexample; does not establish what Claude Code itself does in that folder, or that no other exotic case exists.
**Legibility-target:** for-orchestrator-synthesis

No widening appeared in the 2652-case matrix, the spelling probe or the corpus. The matrix gave `('ALLOW','silent'): 789, ('ALLOW','ALLOW'): 251, ('silent','silent'): 1612`.

One contrived case did widen: a session folder whose name ends in a newline, outside any repository, beside a trusted folder of the same name without it (`FC/scen.txt`):

```
trailing-newline folder, no repo: touch x old/new ['silent', 'ALLOW']
  same, malformed settings there: ls old/new ['silent', 'ALLOW']
```

`$(...)` strips the trailing newline at `hooks/auto-approve-allowed-commands.sh:199` and `:203`:

```bash
root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$(pwd -P)
```
```bash
&& pdir=$(cd -- "$CLAUDE_PROJECT_DIR" 2>/dev/null && pwd -P); then
```
(excerpts from `settings_files()`, `:196-228`, read whole)

So the hook reads `foo`'s rules and trust while running in `foo\n`. The old code used `"${root:-.}/.claude/settings.json"`, relative to the real folder. The second line shows a malformed file in the real folder no longer failing closed. The trigger is very unlikely in practice.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:196-228`, `FC/scen.txt`

---

## Claim 2: "each failed on the unmodified hook because it answered `allow`"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:17-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cases failing on the old hook; does not establish the order they were written in. The "Claude Code alone" column rests on recorded output.
**Legibility-target:** for-automated-gate

The HEAD bats file against the old hook fails tests 34, 38 to 43 and 45. All stop at `silent` or `not_approved`, for example `# approved: cp a $HOME/.qpp/t`. E2 shows `ALLOW   silent  'cp a ${X}/t'`. The native column matches `PROMPTED  hook=- | 'bats test/foo.bats'` (`exact-rule.out.txt:6`) and `PROMPTED |RAN      |RAN      |'cp a.txt ${HOME}/.qpp/settings.json'` (`writes-before.txt`).

**Evidence:** `FC/bats-old.txt`, `FC/probe.txt`, `runs/auto-approve-narrowing-2026-12-22/writes-before.txt`

---

## Claim 3: P4b table: which file, key and value; parent folder; both settings files; moved session

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:29-36`, `:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of each row (except `:37`, claim 4) with `trust-matrix.out.txt`; does not establish the `.config.json` rule when `CLAUDE_CONFIG_DIR` is unset, which was only probed with it set.
**Legibility-target:** for-orchestrator-synthesis

Each row has a matching session:
- `older-record-empty` and `older-record-trusts`
- `value-false`, `value-"true"`, `value-1`
- `parent-key`, `trailing-slash-key`
- `submodule-own-key`, `bare-common-dir-key`, `no-repo-key`, `symlink-real-key`
- `untrusted-local-tracked`, `-staged`, `-local-symlink`, `-claude-dir-symlink`

For the moved session: `touch q3 input.cwd=@T@/proj/.claude/worktrees/zz ... CLAUDE_PROJECT_DIR=@T@/proj`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`, `runs/auto-approve-narrowing-2026-12-22/trust-matrix.sh.txt`

---

## Claim 4: "Started in a subfolder | Uses the subfolder's `settings.json`, not the root's; uses the root's `settings.local.json`"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:37`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded subfolder and worktree sessions; does not establish precedence between the two local files.
**Legibility-target:** for-author

What it says is right, but it omits that the subfolder's own `settings.local.json` also counts. Session `untrusted-subfolder-local` shows `RAN hook=- | 'mkdir b'` (root's local file) and `RAN hook=- | 'chmod 644 d'` (the subfolder's). `untrusted-worktree-local` likewise shows a worktree using both its own and the main checkout's local file.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`, `runs/auto-approve-narrowing-2026-12-22/trust-probe.sh.txt` (`sub-local`, `wt-local`)

---

## Claim 5: "It knowingly approves less than Claude Code would in two cases: a worktree of a bare repository, and local rules in an untrusted folder outside a repository."

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:40`; same statement at `hooks/auto-approve-allowed-commands.sh:125-127`; related row at research doc `:118`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the list is complete and whether the bare case is always refused; does not establish which key Claude Code uses for a bare repository named `.git`.
**Legibility-target:** for-author

Both cases exist, but there are more in which Claude Code uses a rule and the hook does not:
- **Launched in a subfolder:** the subfolder's `settings.json` (`subfolder-root-key`: `RAN 'rmdir c'`) and its local file. The hook reads only `$root/.claude/...`. In E4, `rmdir x` in `proj/sub` is never approved.
- **Linked worktree:** the main checkout's local file (`worktree-main-key`: `RAN 'mkdir b'`). The doc's own live table shows `PROMPTED` there.

The bare case is also not always "treated as untrusted" (`:118`). For a bare repository in a directory named `.git`, `[[ "${info[2]}" == /*/.git ]] && key=${info[2]%/.git}` (`hooks/auto-approve-allowed-commands.sh:214`) yields the parent folder as the key. E4 approved `touch x` in such a worktree when every folder, that parent included, was trusted: `new allows: ('b/w2', 'b/w2', 'all', 'touch x')`. The old hook approved it too.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:196-228`, `runs/auto-approve-narrowing-2026-12-22/trust-matrix.out.txt`, `FC/scen.txt`

---

## Claim 6: P4a: "same five counts as on 2.1.347 and 2.1.348"; Claude Code prompts for the three path cases; "The hook's `prefix/` form is gone"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:44`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 2.1.354 and 2.1.348 comparison files and the hook's new behavior; the 2.1.347 counts were not separately recomputed.
**Legibility-target:** for-automated-gate

`compare.out.txt` is identical to the 2.1.348 run's file (2/13/30/97/26). `ALLOW|PROMPTED` lists all three commands. The match is now `"$full_command" == "$allowed" || "$full_command" == "$allowed "*` (`hooks/auto-approve-allowed-commands.sh:364`). E4: `'a b/x': 'ALLOW/silent', 'a b x': 'ALLOW/ALLOW'`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/compare.out.txt`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/compare.out.txt`, `FC/scen.txt`

---

## Claim 7a: The three write-target groups (denied; prompts but a hook `allow` runs it; runs with no hook)

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:48-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rows in `writes-before.txt`; does not establish spellings not probed there, such as `sed -bi` or `x=~+/t`.
**Legibility-target:** for-orchestrator-synthesis

Examples: `DENIED   |DENIED   |DENIED   |'cp a.txt $HOME/.qpp/settings.json'`; `PROMPTED |RAN      |RAN      |'cp a.txt ~+/../home/.qpp/settings.json'`; `RAN      |RAN      |RAN      |'ln -sf a.txt ~/.qpp/settings.json'`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/writes-before.txt`

---

## Claim 7b: "new since 2.1.348's report, plain `$HOME` for `cp`, `mv`, `sed -i` and `tee`" / "the parallel re-run brief should find those rows changed from 2.1.348's report"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:50`, `:148`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the 2.1.348 report and its stored outputs contain; does not establish how 2.1.348 would have behaved. The 2.1.354 half (these are denied) is verified in 7a.
**Legibility-target:** for-author

The 2.1.348 report has no native rows for these commands. It says so: "That last step was not probed: no run had a `Bash(cp:*)` allow rule with no hook, so Claude Code's own matching might already run it" (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`). Its only native `$HOME` row is the redirect `echo x > $HOME/.qpp/target.json`, PROMPTED. That row is unchanged on 2.1.354 (`run-all.txt`, p6-rules: `PROMPTED  hook=- | 'echo x > $HOME/.qpp/target.json'`).

The parallel brief calls these "the missing rows" (`docs/working/briefs/2026-12-22-probe-rerun-2-1-354.md:18`). Accurate wording: first measured on 2.1.354; no earlier row to compare with. This resembles the logged pattern of citing a value from an artifact that does not hold it.

**Evidence:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:102`, `:135`, `docs/working/briefs/2026-12-22-probe-rerun-2-1-354.md:18`

---

## Claim 8: Option (2) "matches Claude Code's prompts in every row probed" and "costs no prompt Claude Code would not raise itself"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:61`, `:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the probed writer and `cd` rows, plus the structural point that silence leaves the decision to Claude Code; does not establish behavior for unprobed spellings.
**Legibility-target:** for-orchestrator-synthesis

Every writer row that is PROMPTED natively is PROMPTED in the live check, including `cp *.txt out/` and `cp $S a.txt`. The hook only adds or withholds an `allow`, so withholding cannot create a prompt beyond Claude Code's own (paraphrased — no quote available because this is inferred from `main()` as a whole, `:374-470`).

**Evidence:** `FC/rows.txt`, `hooks/auto-approve-allowed-commands.sh:374-470`

---

## Claim 9: Corpus tables 41/5/122 and 36/10/122, the listed calls, "nothing went from silent to allow"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:76-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 168-call corpus only; does not establish the absence of widening outside it (claim 1).
**Legibility-target:** for-automated-gate

I re-ran the committed `replay.py.txt`. Both outputs are byte-identical to `replay-trusted.txt` and `replay-untrusted.txt`. The 5 and 10 changed calls are the ones the doc lists.

**Evidence:** `FC/rp-trusted.txt`, `FC/rp-untrusted.txt`

---

## Claim 10: "the new hook adds a trust lookup (one `jq`, one `git`), only when the project has a settings file ... +11 and +69 ms"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:87`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the process count and the arithmetic; does not establish the load average of 19 or timing on an idle machine.
**Legibility-target:** for-author

The numbers match (250-239 = 11, 243-174 = 69), and the "no project files" branch skips the lookup (`:200-201`). The count is right for a trusted project. An untrusted one adds a second `git`: `elif [[ "$root" == "$proot" ]] && local_settings_untracked "$root"; then` (`hooks/auto-approve-allowed-commands.sh:221`), which runs `git ... ls-files`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/timing.out.txt`, `hooks/auto-approve-allowed-commands.sh:185-228`

---

## Claim 11: Invariants: stdout empty or exactly the decision; a malformed file means nothing approved; `parse_commands` still lists

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:91-93`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cases in E1 and E4; does not establish the malformed-file rule in the trailing-newline folder (claim 1).
**Legibility-target:** for-automated-gate

The case is `test/auto-approve-allowed-commands.bats:161`, "the hook's stdout is empty or exactly the allow decision". In E4 every run was silent, the exact decision, or an empty-stdout exit 4 or 5. Twelve malformed shapes plus an unreadable file and a directory, all in an untrusted project, each blocked an unrelated global `ls` rule. The extractor test at `:502` passes.

**Evidence:** `FC/bats-new.txt`, `FC/scen.txt`

---

## Claim 12: Live-check table, and "All 57 write-target rows now match ... except `sed -n 1p $HOME/…`"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:128-140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the table and rows against recorded output, and that the recorded hook is HEAD's; does not re-run the real binary.
**Legibility-target:** for-orchestrator-synthesis

The recorded hash `c58a5c0adc4d93de` equals the first 16 digits of HEAD's hook. All seven table rows match their sessions. `FC/rows.txt`: 57 and 57 rows, none unmatched, one difference: `'sed -n 1p $HOME/.qpp/settings.json' ['PROMPTED', 'RAN', 'RAN'] RAN`.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt`, `FC/rows.txt`

---

## Claim 13: "probes P0 to P7 gave the same verdicts on 2.1.354 as on 2.1.348 (`run-all.txt`)"

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two stored outputs; does not establish interactive-session behavior.
**Legibility-target:** for-automated-gate

A diff with temp paths and versions masked shows only two lines whose temp path is masked differently (same verdict). The 2.1.348 file additionally holds the P8 section.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/run-all.txt`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt`

---

## Claim 14: `Bash(X)` with no `:*` is a fourth over-approval; the guard refuses `install` but not `ln -sf`

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:146-147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one shipped-path spelling per command in the guard, and `touch x` in the hook; does not establish the guard's behavior on other spellings.
**Legibility-target:** for-orchestrator-synthesis

`exact-rule.out.txt`: `RAN 'touch'`, `PROMPTED 'touch x'`. E4: `rule Bash(touch) {'touch x': 'ALLOW/ALLOW'}`. E6 fed the guard directly: `install` got `"permissionDecision": "deny"`, `ln -sf` got no answer. The guard says so itself: "write primitives not recognised here ... `ln -sf`" (`hooks/guard-trusted-writes.py:458-459`).

**Evidence:** `FC/extra.txt`, `FC/scen.txt`, `hooks/guard-trusted-writes.py:458-471`

---

## Claim 15a: `guides/bare-host-hook-wiring.md:210` "it does not read deny rules" is now wrong; `:202-208` lacks trust and write targets

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:149`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that guide only; other docs were searched by hook name in `guides/`, `devcontainer-config/` and `docs/constraints.md`.
**Legibility-target:** for-orchestrator-synthesis

Guide `:210`: "It emits only `allow` or nothing, and it does not read deny rules". The hook now emits an `"E"` record for `test("^Edit(\\(|$)")` (`hooks/auto-approve-allowed-commands.sh:261`).

**Evidence:** `guides/bare-host-hook-wiring.md:202-210`, `hooks/auto-approve-allowed-commands.sh:261`

---

## Claim 15b: "`README.md:163` stays true."

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:149`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the README sentence's two stated conditions; does not judge whether the README should carry the detail.
**Legibility-target:** for-author

README says the hook auto-approves "when every component matches an allowlisted prefix and the command has only safe shapes (no substitutions, assignments, compound commands, interpreters or file redirects ...)". `cp a $X` under `Bash(cp:*)` meets both conditions, yet gets no answer when an Edit deny exists (E2: `ALLOW   silent  'cp a $X'`). A rule from an untrusted project does not count either. The sentence is still right as a summary, but no longer sufficient.

**Evidence:** `README.md:163`, `FC/probe.txt`

---

## Claim 16: Size under the 400-line cap; bats and lint pass; `confine-tests.sh --probe` exits 3 with the quoted line; FP-016 and FP-073

**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:101-102`, `:111`, `:154`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these checks in this container; does not establish confinement of the suite.
**Legibility-target:** for-automated-gate

`git diff --numstat`: 158+44 and 181+7 = 390. Bats prints `1..45`, all ok. Lint exits 0. Confine exits 3 with "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." Both failure patterns exist and match their glosses (`docs/failure-patterns.md:158`, `:215`).

**Evidence:** `FC/bats-new.txt`, `FC/lint.txt`, `FC/confine.txt`

---

## Claim 17: ROLE: only `allow` or nothing; "exit 0 on any input Claude Code sends, 4 or 5 on stdin that is not a JSON object, never 2"; `allow` and `ask` do not override a deny on the three versions

**Location:** `hooks/auto-approve-allowed-commands.sh:51-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ten stdin shapes under jq 1.6 and the recorded headless runs; does not establish exit codes under other jq versions or interactive sessions.
**Legibility-target:** for-automated-gate

E4: `garbage` gives 4; `"str"`, `[1]`, `5` and `{"tool_input":"x"}` give 5; `null` and empty input exit 0; none gives 2. `run-all.txt`, `p1-ask-deny` and `p1-allow-deny`: `DENIED`. The 2.1.347 and 2.1.348 runs agree (`docs/working/research-2026-12-15-permission-premises-retest.md:15` and claim 13).

**Evidence:** `FC/scen.txt`, `runs/auto-approve-narrowing-2026-12-22/run-all.txt`

---

## Claim 18: "Claude Code denies all nine of its spellings"; "The hook reads one deny rule, Edit, and only to approve less"

**Location:** `hooks/auto-approve-allowed-commands.sh:82-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-176's nine commands and the one use of the deny array; does not establish other quote or escape spellings.
**Legibility-target:** for-orchestrator-synthesis

`p2-allow` and `p2-silent` each list nine `DENIED` rows; the 2.1.348 run and the re-test's row 3 agree. `EDIT_DENY` is set at `:346` and used only as `--argjson edit_deny` (`:874`), where it can only produce a REFUSE.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/run-all.txt`, `hooks/auto-approve-allowed-commands.sh:255-261`, `:346`, `:769-781`, `:874`

---

## Claim 19a: "a line where cp, mv, install, ln, tee or sed -i, or a cd beside one, has any non-literal argument gets no answer" / "sed only with -i, alone or in a cluster, or --in-place"

**Location:** `hooks/auto-approve-allowed-commands.sh:88-91`, `:723-728`; also research doc `:122` ("Any non-literal argument")
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the spellings in E2; does not establish that Claude Code alone prompts for `sed -bi`, which was not probed (it does for `sed -i` with `${HOME}`).
**Legibility-target:** for-orchestrator-synthesis

`-i` in a cluster containing `b` is missed. The pattern is:

```jq
or ($n == "sed" and any(words; lit_word | test("^-([nErsuz]*[iI]|-i)")));
```

GNU sed accepts `-b` (`--binary`). E2 with an Edit deny in force:

```
deny ALLOW   ALLOW   'sed -bi s/a/b/ $X'
deny ALLOW   ALLOW   'sed -Ebi s/a/b/ $X'
deny ALLOW   silent  'sed -b -i s/a/b/ $X'
```

E3 confirms it writes in place: `sed -bi s/a/b/ $X -> b`.

These all correctly got no answer:
- **Expansions:** `$X`, `${X}`, `"${X}"`, `$1`, `"$@"`, `${#X}`, `{$X,b}`, globs, `$'x'`, `$"x"`, `~user`, `~+`, `~-/x`, `~1`. `${X:-y}`, substitutions, arithmetic, extglob, process substitution, brace lists and backslash-newline were already refused by the old hook.
- **`cd` forms:** `cd -`, `cd -- -`, `cd -P -`, `cd "-"`, `cd --  "$X"`, `cd *`. `pushd` is refused as a builtin.
- **sed forms:** `-ni`, `-Ei`, `-ri`, `-si`, `-ui`, `-zi`, `-i.bak`, `-i~`, `-ibak`, `--in-place=.bak`, `--in-pl`, `--i`, `-s -i`, trailing `-i`, quoted `-i`, `$'-i'`.
- **Writer names:** `"cp"`, `/bin/cp`, `./cp`, `../bin/cp`, `~/bin/cp`, `\cp`, `c\p`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:721-728`, `:768-773`, `FC/probe.txt`, `FC/sedt.sh`

---

## Claim 19b: The write-target RESIDUALS list

**Location:** `hooks/auto-approve-allowed-commands.sh:91-94`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed residual and extra ones found; does not establish that the list is now complete.
**Legibility-target:** for-author

The residuals are real: `dd if=a of=$X`, `rsync a $X` and `sed $X s/a/b/ f` are all approved. Two points need tightening:
- **"a sed that gets -i from a variable"** also happens through a glob or a brace list. `sed -[i] s/a/b/ f`, `sed * f` and `sed {-i,$X} s/a/b/ f` are approved. E3 shows the first (with a file named `-i` present) and `sed {-i,$X} f` editing in place. sed's own `w` command (`sed -n "w $X" f`) is approved too.
- **"2.1.354 itself runs an allow-listed `install` or `ln -sf` onto an Edit-denied path, whatever this hook answers"** holds for a literal path or plain `$HOME`. For `${HOME}` the hook's answer matters: `PROMPTED |RAN      |RAN      |'install a.txt ${HOME}/.qpp/settings.json'`.

**Evidence:** `FC/probe.txt`, `FC/extra.txt`, `FC/sedt.sh`, `runs/auto-approve-narrowing-2026-12-22/writes-before.txt`

---

## Claim 20: FAILS CLOSED: any existing settings file that is unreadable, not one object, or wrongly shaped means no approval; "an untrusted project's too"

**Location:** `hooks/auto-approve-allowed-commands.sh:96-103`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 19 shapes plus an unreadable file and a directory at the project path; does not establish what Claude Code does with such files.
**Legibility-target:** for-author

All the listed malformations gave silence, and non-string entries were skipped as stated. A NaN entry passed, as the RESIDUAL says. A UTF-8 BOM did not: it failed closed here (jq 1.6), though the RESIDUAL lists a BOM as something "this check accepts".

The other exception is claim 1's second line: in a folder whose name ends in a newline, outside a repository, its malformed file is never looked at and `ls` is approved. The observer of failures is `if ! wait $!; then ... return 0` in `load_rules` (`:338-341`), which leaves no rules.

**Evidence:** `FC/scen.txt`, `hooks/auto-approve-allowed-commands.sh:244-296`, `:328-349`

---

## Claim 21: PROJECT RULES NEED TRUST: the meaning of trusted, the key, and when each project file counts

**Location:** `hooks/auto-approve-allowed-commands.sh:117-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 12 launch folders × 13 project dirs × 4 trust records; does not cover the final "approves less" sentence or bare repositories (claim 5).
**Legibility-target:** for-orchestrator-synthesis

In E4 the shared rule (`touch`) was approved only when the session's folder was the repository root (directly or through a symlink) and the key was trusted. The local rule was approved untrusted only inside a repository whose root is the session's. A session of another folder got nothing. With only the parent trusted, `touch` was never approved.

**Evidence:** `FC/scen.txt`, `hooks/auto-approve-allowed-commands.sh:196-228`

---

## Claim 22: RULE SYNTAX table

**Location:** `hooks/auto-approve-allowed-commands.sh:129-139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row of the table in the hook, and the Claude Code statements against recorded output; does not establish wildcard rules beyond `Bash(ls *)`.
**Legibility-target:** for-automated-gate

E4: `Bash(ls)` covers `ls` and `ls -la`, not `ls/x`. `Bash(rm:*)` does not cover `rmdir x`. `Bash(ls *)` covers `ls *` and `ls * -la`, not `ls -la`. A bare `Bash` and an unclosed `Bash(ls` approve nothing. The RESIDUAL matches `PROMPTED 'touch x'` (`exact-rule.out.txt:2`).

**Evidence:** `FC/scen.txt`, `runs/auto-approve-narrowing-2026-12-22/exact-rule.out.txt`

---

## Claim 23: `workspace_trusted`: anything but the exact record is untrusted; an older `.config.json` is read instead

**Location:** `hooks/auto-approve-allowed-commands.sh:166-169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 14 bad records, a parent key, a directory in the record's place, and the older file; does not establish Claude Code's use of the older file when `CLAUDE_CONFIG_DIR` is unset.
**Legibility-target:** for-automated-gate

The test is `length == 1 and .[0].projects[$key].hasTrustDialogAccepted == true` (`:174`). A jq error is a non-zero status, so untrusted. Bats tests 38 and 39 pass on HEAD and fail on the old hook.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:170-176`, `FC/bats-new.txt`

---

## Claim 24: `local_settings_untracked`: untracked, no symlink, any other git answer is "cannot tell"

**Location:** `hooks/auto-approve-allowed-commands.sh:178-182`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers untracked, tracked, symlinked-file and no-repository cases by running; the `.claude`-symlink, own-repository and case-insensitive cases by reading only.
**Legibility-target:** for-orchestrator-synthesis

Only exit status 1 counts: `[[ $st -eq 1 ]]` (`:188`). An error gives another status. E4 never approved the local rule in the untrusted non-repository folder. Test 42 covers symlinked, tracked and trusted.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:183-189`, `FC/bats-new.txt`, `FC/scen.txt`

---

## Claim 25: `settings_files`: three path pairs, "allow" only when Claude Code would use that file's rules; global path resolved as `link-claude-home.sh` does

**Location:** `hooks/auto-approve-allowed-commands.sh:191-195`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the "allow implies Claude Code would" direction for the probed layouts; does not establish it for a bare repository named `.git` or a folder name ending in a newline (claims 1 and 5).
**Legibility-target:** for-orchestrator-synthesis

Every "new allows" row in E4 with a counterpart in `trust-matrix.out.txt` agrees with it. `DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"` (`devcontainer-config/link-claude-home.sh:36`) is the same expression the hook uses at `:225`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:196-228`, `devcontainer-config/link-claude-home.sh:36`, `FC/scen.txt`

---

## Claim 26: `SETTINGS_RULES_JQ`: one document per file, "A" and "E" records, array and NUL checks, non-strings skipped

**Location:** `hooks/auto-approve-allowed-commands.sh:230-243`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers jq 1.6; does not establish behavior under other jq versions.
**Legibility-target:** for-automated-gate

E4: `''` and `{}{}` fail closed; `deny:null` and `ask:false` fail closed; NUL strings fail closed. `Edit`, `Edit(x)` and `Edit(x` set the Edit flag, while `EditX(x)`, `Write(x)` and ` Edit(x)` do not. "A" records come only from files marked `allow` (`:260`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:244-264`, `FC/scen.txt`

---

## Claim 27: `load_rules` and `is_command_allowed` comments

**Location:** `hooks/auto-approve-allowed-commands.sh:323-327`, `:351-363`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failure leaving no rules, `--permissions` replacing the files, and word-boundary matching; the bash-older-than-4.4 statement was not run.
**Legibility-target:** for-automated-gate

On failure `load_rules` returns before the loop that keeps records (`:338-341`). With `--permissions` the settings reader is not called, so `EDIT_DENY` stays false. Matching is as quoted in claim 6.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:328-372`, `FC/bats-new.txt`, `FC/scen.txt`

---

## Claim 28: `unresolved`: "a variable, a glob, $'...', $\"...\", or a tilde form other than ~ and ~/..."

**Location:** `hooks/auto-approve-allowed-commands.sh:711-712`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a tilde after `=`; does not establish Claude Code's own answer to that shape.
**Legibility-target:** for-author

Only a tilde that starts the word is tested: `(.Parts[0] | .Type == "Lit" and (.Value | test("^~[^/]")))` (`:720`). Outside POSIX mode bash also expands a tilde after `name=` in an argument. E3 printed `x=/…/t` and `x=/root/t` for `x=~+/t` and `x=~root/t`. `cp a x=~+/t` is still approved under an Edit deny. The effect is small, because the result is a path beginning `x=`; bash does not expand `--target-directory=~+/t`-style words.

The `cmd_name` helper and its comment (`:677-681`) hold for all eight writer spellings tried in claim 19a.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:711-722`, `FC/probe.txt`, `FC/extra.txt`, `FC/sedt.sh`

---

## Claim 29: New and changed bats tests prove what their names say

**Location:** `test/auto-approve-allowed-commands.bats:466-477`, `:510-670`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the P4a, P4b and Edit-deny tests for the cases they list; does not establish cases no test has (`sed -bi`, a symlinked `.claude`, a different-case tracked file, a bare-repository worktree).
**Legibility-target:** for-orchestrator-synthesis

Eight of these fail on the old hook at the intended assertion. The ninth, `:647`, is a "still approved" control and passes on both. `silent` requires status 0 and empty output (`:515`), so a crash cannot pass as a refusal.

"Claude Code prompts for all of the above and runs this one" (`:474`) matches `exact-rule.out.txt:7-9` and, for `ls/x`, `SILENT|PROMPTED|g16|'ls/x'` in the 2.1.348 corpus output. "without one nothing changes" (`:658`) is backed by one command, `cp a ${HOME}/t`. My wider no-deny pass in E2 found no change either.

**Evidence:** `FC/bats-new.txt`, `FC/bats-old.txt`, `FC/probe.txt`

---

## Claim 30: "the hook never emits "ask", the decision that does [override permissions.deny] (Claude Code #39344). So it no longer reads deny rules"

**Location:** `test/auto-approve-allowed-commands.bats:129-132`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this comment block, which the branch left unchanged; does not bear on the tests under it, which pass.
**Legibility-target:** for-author

Both halves are out of date after this branch. The header now says of an `ask`: "on those three versions it does not" (`hooks/auto-approve-allowed-commands.sh:58`). It also says "The hook reads one deny rule, Edit, and only to approve less" (`:83-84`). This is the same premise the branch set out to correct.

**Evidence:** `test/auto-approve-allowed-commands.bats:129-132`, `hooks/auto-approve-allowed-commands.sh:57-59`, `:83-84`

---

## Claim 31: "fix(auto-approve): approve nothing Claude Code's own matching would not"

**Location:** commit 31367427, subject; same phrase as a section comment at `test/auto-approve-allowed-commands.bats:510`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the subject read literally; does not affect the body, which names three specific cases (claim 32).
**Legibility-target:** for-author

The branch's own evidence shows the hook still approving commands Claude Code alone prompts for:
- `touch x` under `Bash(touch)` (research doc `:146`)
- `sed -n 1p $HOME/…` under an Edit deny (`:140`)
- `touch a 1>&-`, the live check's own liveness command, "Claude Code alone prompts for it, so RAN means the hook approved" (`:128`)

The other commit's Notes disclose the first ("a fourth over-approval ... is reported, not fixed"). An accurate subject would say it stops three over-approvals.

**Evidence:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:128`, `:140`, `:146`, `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt`

---

## Claim 32: Commit bodies: three over-approvals with failing bats cases; examples; `Live-verified:` trailer; Notes

**Location:** commits 31367427 and 629b62ed, bodies
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named examples (`cp a ${HOME}/x`, a glob, `cd -`), the trailer and the Notes; does not establish "reproduced first" as an order of work, or every spelling of the third case (claim 19a).
**Legibility-target:** for-automated-gate

All three examples go from ALLOW to silent in E2. The trailer's file opens with `2.1.354 (Claude Code)` and HEAD's hook hash, and shows the hook wired. Notes: `untrusted` with an untracked local file gives `RAN 'mkdir b 1>&-'`; project rules counted only for the session's own project in E4.

**Evidence:** `runs/auto-approve-narrowing-2026-12-22/live-check.out.txt`, `FC/bats-old.txt`, `FC/probe.txt`, `FC/scen.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:3`): one reproduced silent-to-allow case, a session folder whose name ends in a newline outside a repository. `$(pwd -P)` at hook `:199` and `:203` strips the newline.
- **Claim 7b** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:50`, `:148`): 2.1.348's report has no native `$HOME` rows for `cp`, `mv`, `sed -i` or `tee`. Say "first measured on 2.1.354".
- **Claim 19a** (`hooks/auto-approve-allowed-commands.sh:88-91`, `:723-728`): `sed -bi` and `sed -Ebi` with a variable target are still approved under an Edit deny. The cluster class `[nErsuz]` lacks `b`.
- **Claim 31** (commit 31367427 subject; `test/auto-approve-allowed-commands.bats:510`): "approve nothing ..." is contradicted by the branch's own recorded rows.

### Stale
- **Claim 30** (`test/auto-approve-allowed-commands.bats:129-132`): still says `ask` overrides a deny and that the hook reads no deny rules.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:37`): the subfolder's own `settings.local.json` also counts.
- **Claim 5** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:40`, `:118`; `hooks/auto-approve-allowed-commands.sh:125-127`): "two cases" omits subfolder launches and the main checkout's local file for a worktree. A bare repository named `.git` is not treated as untrusted.
- **Claim 10** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:87`): an untrusted project costs a second `git` call.
- **Claim 15b** (`docs/working/research-2026-12-22-auto-approve-narrowing.md:149`): README's two conditions are no longer sufficient for approval.
- **Claim 19b** (`hooks/auto-approve-allowed-commands.sh:91-94`): sed can also get `-i` from a glob or brace list. "Whatever this hook answers" is not true of `${HOME}` targets.
- **Claim 20** (`hooks/auto-approve-allowed-commands.sh:96-108`): a BOM fails closed under jq 1.6 rather than being accepted; the trailing-newline folder is an exception to failing closed.
- **Claim 28** (`hooks/auto-approve-allowed-commands.sh:711-712`): a tilde after `name=` is expanded by bash and not detected.

### Unverifiable
- None. Not checked: the load average of 19 (part of claim 10), and the order in which tests were written.

## Goal-Alignment Note

- **Success criterion:** "A markdown code fact-check report in the skill's format, every claim with verdict, evidence, verification mode and Scope line."
- **Answered:** yes
- **Out of scope:** running the real `claude`; whether Claude Code alone prompts for `sed -bi`, `x=~+/t`, or in the newline folder; the older header sections this branch did not change.
- **Escalate:** claim 19a is one of the three target cases still approved, and claim 1 is a command the old hook left silent. Both meet the brief's definition of a defect; claim 1's trigger is very contrived.
- **Decisions I made:** the write guard refused one probe command naming a settings path, so I wrote the probes with the Write tool, as the brief allows. I did not append to `docs/reviews/hallucination-patterns.md` because the brief forbids edits; claim 7b is a candidate entry.
