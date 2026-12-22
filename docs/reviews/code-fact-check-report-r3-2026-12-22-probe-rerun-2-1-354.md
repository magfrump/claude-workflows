Commit: 9b05f309

# Code Fact-Check Report

**Repository:** /workspace, worktree `/workspace/.worktrees/wt-2026-12-22-probe-rerun-2-1-354` (branch research/probe-rerun-2-1-354)
**Scope:** `git diff main...HEAD` at 9b05f309 (68 added files); `docs/reviews/` read as context only
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 31
**Summary:** 24 verified, 6 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Paths:
- `DOC` = `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`
- `N` = `runs/probe-rerun-2-1-354-2026-12-22`
- `O` = `runs/probe-rerun-2-1-348-2026-12-15`
- `F` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-probe-rerun-2-1-354/review-fc-final.U33rqY`

Execution provenance. All three ran with cwd `F`, bash and python3 only, no `claude`:

| ID | What ran | Time (UTC) | Output |
|---|---|---|---|
| X1 | Inline zsh block: `verdicts.py`, `matrix.py`, `cmp` and `diff` of both runs' stored outputs, `diff-verdicts.sh`, `compare-editdeny.sh` | 2026-12-22 01:12:51 | `F/log.txt` |
| X2 | `timeout 120 bash F/t.sh`: exit codes on good and bad input, recipe step 2 | 01:13:18 | `F/t.log` |
| X3 | `bash F/u.sh`: flip count, deny-form comparison, second-pass comparison | 01:14:29 | `F/u.log` |

Notes on the runs:
- Wrapper exit was 0 for X1 and X2. X3 was piped to `tee`, so its own status was not captured. Per-command exit codes are in the logs.
- In X1 the "bad [...]" lines and the empty `rc=` values are artefacts of zsh word splitting. X2 re-ran those cases under bash; use X2 for exit codes.
- The shared brief did not exist at my first read. It appeared moments later and I read it in full before checking anything.
- No logged hallucination pattern matched. I started no lasting process.

---

## Claim 1: Comparison table, every "Held", and the "2.1.348 result" wording

**Location:** `DOC:53-83`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers stored outputs of both runs for R0-R10, R12-R15, E1-E21, M1-M5, M7, M9 and W2-W5, plus R11 from the scratch `init` tool lists. Does not establish that a fresh run reproduces them, nor E22, M6, M8 or W1, which were not run.

- **R rows:** the 144 P0-P8 verdicts are identical (`F/log.txt`: "same"). `compare-all.out`, `compare.out`, `corpus-bats` and `corpus-plan.json` are byte-identical.
- **R9:** the corrected "Six calls DENIED" matches the `p6-rules` rows. The bats file has 35 `ok`.
- **E rows:** "914", "72" and "159" lines, "differ at full width: 0".
- **M2:** two built-ins added, `cc-plugin-flag-gate` and `cc-plugin-flag`.
- **W rows:** 107350 − 105685 = 1665, and 106756 − 105091 = 1665.
- **R11:** no `MultiEdit` in any scratch session. The tool lists are not among the stored outputs.

**Evidence:** `F/log.txt`, `F/u.log`, `N/results/which-code-review/fake-api-paths.txt`, `O/results/which-code-review/fake-api-paths.txt`

---

## Claim 2: P9 table, all cells including the real-hook column, and its controls

**Location:** `DOC:87-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 40 commands under seven variants, as stored. Does not establish 2.1.348 behaviour, which the doc says itself, nor interactive sessions.

`matrix.py` on the stored `run-all.txt` reproduces `p9-matrix.md.txt`, and each table row and control sentence matches it. The "no 2.1.348 run covered them" sentence also holds: `O/harness/p8-cmds.json.txt:7` has only `"echo x > $HOME/.qpp/target.json"` for `$HOME`.

**Evidence:** `F/log.txt`, `N/results/retest/p9-matrix.md.txt`

---

## Claim 3a: P10 table cells, and "The results were the same" for the two deny forms

**Location:** `DOC:100-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 35 commands under four variants. Does not establish `mv` for globs or `~user` (not in P10; the doc does not claim it), nor variables other than the three tried.

`F/u.log` prints "deny forms differ: []". Every cell matches `p10-matrix.md.txt`.

**Evidence:** `F/u.log`, `N/results/retest/p10-matrix.md.txt`

---

## Claim 3b: "`Edit(//**/.qpp/**)`, the absolute form most shipped `Edit` denies use"

**Location:** `DOC:100`; the same wording is in `N/harness/run-all.sh.txt` (P10 comment, "the form three of the four shipped denies use") and is relied on at `DOC:182`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the pattern shape against `hooks/wiring.json`. Does not claim that a rooted pattern would behave differently.

Three of the four shipped denies do start with `//`: `hooks/wiring.json:142` is `"Edit(/{{CLAUDE_DIR}}/settings*.json)"`, and lines 143 and 144 have the same prefix. They are rooted at a literal directory. The probed pattern is `"Edit(//**/.qpp/**)"` (`N/harness/p10-absdeny.json.txt`), which starts with a `**` wildcard that no shipped rule has. The shared part is the `//` prefix, not the whole form.

Precise version: "an absolute `//` pattern, the prefix three of the four shipped `Edit` denies use; theirs name a literal directory where this one has `**`".

**Evidence:** `hooks/wiring.json:142-145`, `N/harness/p10-absdeny.json.txt`

---

## Claim 3c: P10 rows `$D/…` and `~node/…` as "other spellings" of a denied path

**Location:** `DOC:100-106`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which P10 targets the deny rule actually covers. Does not dispute any verdict, or the conclusion, which `${HOME}`, `$CLAUDE_CONFIG_DIR/..` and `~/.qpp/targ*.json` carry alone.

Two target rows do not point at the denied path under the main deny form:
- **`$D` is never set.** The session environment is `env -i` with a fixed list (`run-probe.sh`, rebuilt from the re-test doc) that holds no `D`. A real shell would therefore write `/target.json`, which neither deny covers.
- **`~node` is the real home**, `/home/node` (`getent passwd node`), not the temp `HOME`. `Edit(~/.qpp/**)` does not cover it. Only the `//**/` form does.

This matters because `cp a.txt ~/other.json`, a literal path outside the project with no deny, also PROMPTS. So for `~node` under the `~/` deny, PROMPTED does not by itself show that Claude Code failed to resolve the target. The `//**/` run does show it.

Fix: one sentence saying `$D` was unset, and that `~node` is covered only by the absolute form.

**Evidence:** `F/h/run-probe.sh`, `N/harness/p10-cmds.json.txt`, `N/results/retest/p9-matrix.md.txt`

---

## Claim 4: Summary items 2 and 3 (what narrowing the hook closes)

**Location:** `DOC:14-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the spellings probed. "Any other variable" is a generalisation from `$CLAUDE_CONFIG_DIR` and an unset `$D`, plus `$D` and `$S` in the parallel branch. Variables such as `$PWD` were not tried.

- PROMPTED with no hook and with the silent hook, RAN under the real hook, for `${HOME}` with all six writers.
- For globs and `~user` that is limited to `cp`, `sed -i` and `tee`, exactly as the summary says.
- `install` and `ln -sf` RAN with no hook on the four resolvable spellings, on globs and on `~node`, but PROMPTED on variables. "On a spelling that already runs with no hook" is therefore correctly bounded.
- `$HOME/other.json` goes from RAN to PROMPTED under the silent hook.

**Evidence:** `N/results/retest/p9-matrix.md.txt`, `N/results/retest/p10-matrix.md.txt`

---

## Claim 5: Summary items 4 and 5 (`allowManagedModsOnly`; the Q-474 paste)

**Location:** `DOC:20-21`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the flag route on 2.1.354. Does not establish the file route; the "may well" hedge is needed and present.

All four mods are "not loaded" with the plugin option, and all are LOADED with the top-level key. The paste writes `printf '{"allowManagedModsOnly": true}\n'` (`docs/working/questions.md:169`).

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`, `docs/working/questions.md:169`

---

## Claim 6: Version table and method paragraph

**Location:** `DOC:22-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers version lines in the outputs that have them (`2a-builtins.txt` and `2b-guard.txt` carry none), `HOME` and `CLAUDE_CONFIG_DIR` handling in every script, and command and variant counts (40×7, 35×4, five 2c variants). Does not independently establish the end-of-run `ps` check.

Both stated exceptions are right: `N/tools/modgap-load.sh.txt:39` sets only `HOME="$W"`, and `N/tools/modgap-guard.py.txt:29` uses `dict(os.environ, …)`.

**Evidence:** `N/tools/modgap-load.sh.txt:23-39`, `N/tools/modgap-guard.py.txt:15-29`

---

## Claim 7: "ran twice, with identical verdicts"; the first 424 verdicts unchanged

**Location:** `DOC:41`, `N/results/retest/second-pass.txt`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the scratch copies of both passes. The repo itself stores only the summary of the second pass.

- Both scratch `run-all.txt` files print "564 verdicts, all as expected".
- `edit-deny` and `editdeny-pass2` are byte-identical.
- The first 424 rows equal the file at 34b2a527.

**Evidence:** `F/u.log`, `F/log.txt`

---

## Claim 8: "Changes to the carried scripts beyond the `BASE=` line and the 2c argument"

**Location:** `DOC:44-47`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers a full `diff -r` of the two `tools/` directories. Does not claim that the omission affects any verdict.

Every listed change is real, but `tools/assemble.sh` also changed behaviour and is not listed, so the fix for rubric row A1 is incomplete:
- It no longer stores the `p8-*` inputs or `fakeapi-log.py`. The removed lines are `for f in run-all.sh p8-ask.json …` and `cp -- "$S/crfake/fakeapi-log.py" …`.
- It now stores the `p9-*` and `p10-*` inputs (`N/tools/assemble.sh.txt:18`).
- It now stores the expected file (`N/tools/assemble.sh.txt:22`).

Fix: add one bullet for `assemble.sh`.

**Evidence:** `O/tools/assemble.sh.txt`, `N/tools/assemble.sh.txt:18-22`

---

## Claim 9: F0-F8 rows and the log-line quotes

**Location:** `DOC:110-128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every phase in `2e-managed-flag.txt` and all six 2c files. The 2c "bypass closed" result was measured with the long plugin id only; the short id was measured on load paths only.

- **F2:** the policy plugin is seated and all four mods are admitted.
- **F3-F5:** as tabled.
- **F6:** 2c shows s1 denied, and s2 and s4 read, with the hook log empty.
- **F7:** both ids were set `false`, and nothing loaded.
- **F8:** "✔ Successfully disabled plugin: cc-plugin-sec-default", then nothing loaded.
- **`flag-hooksonly-with-hook`:** no "hook passed through --managed-settings ran" line, as the doc says.
- The F1 and F3 log quotes are verbatim.
- **Managed deny:** s1 is still `MOD-ANSWERED`. The mod-gap doc had only inferred this from the type declarations.

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`, `N/results/mod-gap/2c-deny-fakeapi*.txt`

---

## Claim 10: "What this proves" and "What it does not prove"

**Location:** `DOC:130-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fit between the two paragraphs and F0-F8. Does not establish anything about the file route.

The limits match the evidence: only a `--settings` file was tried for the option, and the user's own settings file is excluded explicitly. The log does show the engine looking for `/etc/claude-code/managed-settings.json` at start.

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`

---

## Claim 11: Flag facts (unlisted, inline JSON only, misspelt flag refused, second `--settings` replaces the first)

**Location:** `DOC:110`, `DOC:173-174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored outputs. The `--settings` result was shown for hooks only, not for other keys.

- "lines naming managed-settings: 0".
- `--managed-settings ignored: invalid JSON object`.
- "error: unknown option '--managed-settingz'".
- Both `--settings` orders ran only the last file's hook.

**Evidence:** `N/results/mod-gap/2f-cli-checks.txt`, `N/results/mod-gap/2e-managed-flag.txt`

---

## Claim 12: Changelog quote, and "first mention (2.1.328)"

**Location:** `DOC:127`, `DOC:186`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cached changelog. Does not establish when the option first worked.

The quote is verbatim at `/home/node/.claude/cache/changelog.md:2798`, under `## 2.1.328` (line 2791). It is the file's only mention of the option.

**Evidence:** `/home/node/.claude/cache/changelog.md:2791-2798`

---

## Claim 13: "the id every release reads"

**Location:** `DOC:185`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the installed binary's text. Does not establish that an older release ignores the long id under `pluginConfigs`; the doc says "may".

The binary says "Name it there as sec-default@builtin, the id every release reads, for as long as any machine in the organization may run a release from before its rename". The surrounding text is help for a different setting (a plugin order list), as the doc says.

**Evidence:** `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe` (byte offset 101469462)

---

## Claim 14a: Quotes under "Who cites what changed", and the Q-490 basis

**Location:** `DOC:138-149`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted lines and the Q-490 basis. Completeness of the list is Claim 14b.

- Quotes match `docs/roadmap.md:42` and `:50`, both briefs, Q-474, and `docs/working/research-2026-12-15-mod-gap-probe.md:210` and `:295`.
- The guard branch's research doc cites the Edit-deny probes, and its pre-mortem item 7 reads "A later Claude Code stops folding `..`".

**Evidence:** `docs/roadmap.md:42,50`, `docs/working/questions.md:117,169`, `docs/working/research-2026-12-15-mod-gap-probe.md:210,295`

---

## Claim 14b: "these places cite them" (completeness)

**Location:** `DOC:136-147`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `git grep` over `docs/`, `hooks/` and `guides/` on main. Brief criterion 4 requires a full citer list only for changed rows, and none changed.

Places not listed:
- **(b)** `docs/working/feedback/claude-workflows harness audit vs native Claude Code Duet.md:31` states the top-level form as a recommendation: "Adding a root-owned `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true` costs nothing you rely on". Line 9 recommends it too.
- **(a)** `docs/working/research-2026-12-15-permission-premises-retest.md:21`: "Still not covered: a `$HOME` spelling". Line 254: "It does not cover `$HOME` spellings (they prompt)". Line 275 repeats it as a reason for the guard's Bash tier. These still hold for `>` redirects, but on 2.1.354 not for `cp`, `mv`, `sed -i` or `tee`.

Fix: add them, or write "the main places".

**Evidence:** the cited lines

---

## Claim 15: Statements about `fix/auto-approve-narrowing`

**Location:** `DOC:180-181`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that branch's research doc at 629b62ed. The list of what it adds is partial: it also has `$"…"` and `cd` to an unresolvable target.

- That doc says "new since 2.1.348's report, plain `$HOME` for `cp`, `mv`, `sed -i` and `tee`", and has the same three-way split.
- It also says "`Bash(X)` with no `:*` is a fourth over-approval".

**Evidence:** `fix/auto-approve-narrowing:docs/working/research-2026-12-22-auto-approve-narrowing.md` (sections "Write targets" and "For the dev cycle")

---

## Claim 16: Statements about criterion 4 of the narrowing brief

**Location:** `DOC:141`, `DOC:180-181`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quote and its logical reach. `DOC:180`'s "for globs and `~user`" omits the limit to `cp`, `sed -i` and `tee` that `DOC:19` states.

The quote is verbatim. The criterion is conditioned on "when any `Edit(...)` deny rule exists" and on a target it "cannot resolve to a literal path". So `~/other.json` falls outside it, and `$HOME/other.json` falls inside only when such a deny exists, as stated.

**Evidence:** `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:24`

---

## Claim 17: `install` and `ln` are outside the `Edit` deny; no shipped settings file has such a rule

**Location:** `DOC:182`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers tracked JSON, shell and Python files, and the stored guard probe. "Probably opens any" remains an inference, worded as one. The `//` form has the shape caveat of Claim 3b.

- `git grep` finds no `Bash(install…)` or `Bash(ln…)` rule.
- `profiles/interview/settings.json:29` is `"Bash(tee:*)"`.
- The guard probe shows `ln -sf x $HOME/.claude/settings.json => none`, and `deny` for `install`.
- `ln -sf` is listed in TODO(A8) in `hooks/guard-trusted-writes.py`.

**Evidence:** `O/review/guard-tier-probe.txt`, `hooks/guard-trusted-writes.py:450-515`, `profiles/interview/settings.json:29`

---

## Claim 18: Q-474 replacement line, and the mod-gap design advice

**Location:** `DOC:183-187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the short id stopping all four load paths (`flag-pluginopt-short`). The denied-Read case and F4, F7 and F8 ran with the long id only, so "worked here as the long one did" is shown for load paths.

F6 mods are refused by the engine itself: "hooks module dir@inline not loaded: only managed plugins and built-in plugins run". The image's 2.1.316 is recorded in `docs/working/questions.md:121`.

**Evidence:** `N/results/mod-gap/2e-managed-flag.txt`, `docs/working/questions.md:121`

---

## Claim 19: Expected file has 564 verdicts for P0-P10; `diff-verdicts.sh` exit codes

**Location:** `DOC:189`, `N/tools/diff-verdicts.sh.txt:2-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one match, two mismatches and eight bad inputs. Does not cover a run-all file truncated in mid-line.

- Exit 0 on a match ("564 verdicts, all as expected").
- Exit 1 on one mutated verdict, and on the 2.1.348 run.
- Exit 2 on no arguments, one argument, a missing or empty file on either side, or the wrong file type on either side.

**Evidence:** `F/t.log`, `F/log.txt`

---

## Claim 20: `compare-editdeny.sh` exits 1 on a difference, with the same result on the stored outputs

**Location:** `DOC:47`, `N/tools/compare-editdeny.sh.txt:2-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the good case, a missing last line, a missing directory and no arguments. Bad input also exits 1, so it is not distinguished from a difference; the header does not claim otherwise.

Exit 0 on the stored outputs. Exit 1 with "old=72 new=71" once the last line was removed.

**Evidence:** `F/t.log`

---

## Claim 21: "129 rows are `*-realhook` rows"; "about 50" should flip

**Location:** `DOC:190`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The 129 and the native comparison were computed. The flips themselves were derived by reading the branch's hook, not by running it.

- The count is 129.
- 53 of those rows are RAN with the hook and PROMPTED without it. All but `cp a.txt ~/other.json` meet the new hook's conditions, giving 52.
- One of the 52, `$HOME/other.json`, is a spelling Claude Code can resolve, so it falls outside the doc's parenthetical. "About 50" still holds.

**Evidence:** `F/u.log`, `F/log.txt`, `fix/auto-approve-narrowing:hooks/auto-approve-allowed-commands.sh` (`unresolved`, `writer`, `$edit_deny`)

---

## Claim 22: Timing ("about 90 seconds together"; "about three minutes on a loaded one")

**Location:** `DOC:191`, `N/results/retest/second-pass.txt`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored timestamps. The machine load (20-40) is asserted, not stored. The 90-second figure predates P10.

16:43:48 to 16:45:18 is 90 s. The loaded passes took 194 s and 159 s.

**Evidence:** `N/results/retest/second-pass.txt`

---

## Claim 23a: Re-run recipe steps 1 and 2

**Location:** `DOC:193-194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers rebuilding the harness and corpus. Does not cover running `claude`.

`extract.py` exits 0. After both overlays, `run-all.sh` matches the stored one, every probe input it names exists, and `fakeapi-log.py` is present.

**Evidence:** `F/t.log`

---

## Claim 23b: Re-run recipe step 3, "Arguments are on each `# usage:` line"

**Location:** `DOC:193-195`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers following the steps literally from an empty SCRATCH. The missing-directory shell behaviour was reproduced ad hoc and not saved to a log; no probe was launched.

The order and arguments are right, but three gaps remain, so the fix for rubric row A13 is incomplete:
- **The results directories are never said to need creating.** The `cr-*` scripts write with `} > "$OUTF" 2>&1` (`N/tools/cr-fake.sh.txt:98`, `N/tools/cr-registry.sh.txt:59`) and do not create the parent. If `results/which-code-review` is missing, the redirect fails, the whole probe block is skipped, and the script goes on to `echo "workdir: $T"`, its last command, so it exits 0. The other wrappers stop instead when `SCRATCH/results` itself is missing.
- **`modgap-guard.py` prints to stdout only** (`print(…)`, `N/tools/modgap-guard.py.txt:46-52`). The recipe does not say to redirect it to `results/mod-gap/2b-guard.txt`.
- **`assemble.sh` is not in the recipe.** It needs `SCRATCH/retest/harness` and `SCRATCH/expected/retest-verdicts.tsv` (`N/tools/assemble.sh.txt:18-22`), and its usage line does not say so.

Fix: add `mkdir -p SCRATCH/tmp SCRATCH/results/{retest,edit-deny,mod-gap,which-code-review}` to step 1, plus a clause for the other two.

**Evidence:** `N/tools/cr-fake.sh.txt:76-99`, `N/tools/cr-registry.sh.txt:32-60`, `N/tools/modgap-guard.py.txt:46-52`, `N/tools/assemble.sh.txt:18-22`

---

## Claim 24: Invariants, base-commit and path-length statements

**Location:** `DOC:8`, `DOC:163`, `DOC:175`, `DOC:197`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git state and the `BASE=` paths. Does not re-verify the canary at run time.

- `hooks/` and the bats file are unchanged from cc4e280f to 48f27327.
- Only the doc, `docs/reviews/` and `N` changed on the branch.
- The two `BASE=` paths have equal length.
- There is no `fix(` commit.

**Evidence:** `git diff --name-only 48f27327 9b05f309`, `O/tools/rerun-retest.sh.txt:7`, `N/tools/rerun-retest.sh.txt:10`

---

## Claim 25: `matrix.py`, "one column per p9 variant"

**Location:** `N/tools/matrix.py.txt:2-3`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the docstring only; the output is correct for both blocks.

The docstring says "Print one block (p9 or p10) … one column per p9 variant". The code takes columns from whichever block is named: `if probe.startswith(sys.argv[2] + "-")` (`:12`). Fix: "one column per variant of that block".

**Evidence:** `N/tools/matrix.py.txt:2-12`

---

## Claim 26: `assemble.sh`, "every file with a .txt suffix"

**Location:** `N/tools/assemble.sh.txt:2-3`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the header sentence. The missing suffix breaks nothing.

The last line copies `"$D/expected/retest-verdicts.tsv"` (`:22`) with no `.txt`. Fix: "every file but the expected-verdict .tsv".

**Evidence:** `N/tools/assemble.sh.txt:2-22`

---

## Claim 27: Header comments of the other changed or new scripts

**Location:** `N/tools/{rerun-retest,rerun-editdeny,modgap-managed-flag,modgap-deny-managed,modgap-deny-fake,cli-checks,cr-fake}.sh.txt`, `N/tools/{verdicts,normalize}.py.txt`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers headers against whole script bodies. Does not re-run any that start `claude`.

The managed-flag header now names every phase in the body. "P8 to P10" is right in `rerun-retest.sh`.

**Evidence:** the files named above, read in full

---

## Claim 28: Commit messages 34b2a527, 180611e7 and 9b05f309

**Location:** commits 34b2a527, 180611e7, 9b05f309
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the factual sentences. "All fixed" was checked as the rubric's own status; Claims 8, 14b and 23b say where the fixes for A1, A9 and A13 are incomplete.

- "its first 424 verdicts equal the earlier run's" was reproduced with `cmp`.
- "two phases", "two command line checks" and "14 amber" match.

**Evidence:** `F/log.txt`, `docs/reviews/code-review-rubric-2026-12-22-probe-rerun-2-1-354.md`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 25** (`N/tools/matrix.py.txt:2-3`): the docstring says "one column per p9 variant", but the script serves p10 too.

### Mostly Accurate
- **Claim 3b** (`DOC:100`): the shipped denies share only the `//` prefix with the probed `//**/.qpp/**`; theirs name a literal directory.
- **Claim 3c** (`DOC:100-106`): `$D` was unset, and `~node` is the real home, so under the `~/` deny neither is a denied path. The conclusion stands on the other rows.
- **Claim 8** (`DOC:44-47`): the change list omits `assemble.sh`.
- **Claim 14b** (`DOC:136-147`): missed citers are the Duet audit (`:9`, `:31`) and the re-test doc (`:21`, `:254`, `:275`).
- **Claim 23b** (`DOC:193-195`): the recipe never creates the results directories, and the `cr-*` scripts then skip their probe and still exit 0. `modgap-guard.py`'s stdout and `assemble.sh`'s inputs are also unmentioned.
- **Claim 26** (`N/tools/assemble.sh.txt:2-3`): the `.tsv` is stored without `.txt`.

### Unverifiable
- None. Residues are named in the Scope lines of Claims 6 (`ps` at the end) and 22 (machine load).

## Goal-Alignment Note

- **Success criterion:** a fact-check report in the code-fact-check skill's format, with a verdict per claim, returned as the final message.
- **Answered:** all 11 listed items. No verdict cell, count, quote or exit code in the doc was wrong. All seven items needing attention are wording or completeness fixes, and none changes a conclusion the dev cycle would act on.
- **Out of scope:** running `claude`, the host file route for managed settings, code quality, and the `docs/reviews/` files as review targets. I wrote no report file and did not touch the hallucination log; no fabrication was found.
- **Escalate:** nothing blocks. If only one fix is made, make it Claim 23b, because a literal re-run can lose the `cr-*` results while still exiting 0. Claims 8, 14b and 23b are incomplete fixes of rubric rows A1, A9 and A13, so they are not re-files of settled rows.
