# Research: the permission, tool and mod probes, re-run on Claude Code 2.1.354

- **Goal**: Say which no-quota permission, tool and mod probe results measured on Claude Code 2.1.348 still hold on the container's 2.1.354, and add the rows the last review asked for.
- **Problem framing**: Roadmap items rest on results measured on a version the container no longer runs. Considered and discarded: "read the changelog and re-run only what it names" (2.1.349 to 2.1.354 list many permission and hook changes, and the full re-run takes minutes).
- **Project state**: probe results only, no hook, settings or image change · feeds the roadmap items on the mod gap and the auto-approve hook · not blocked (cite: docs/working/briefs/2026-12-22-probe-rerun-2-1-354.md)
- **Task status**: complete

Last verified: 2026-12-22 (UTC), Claude Code 2.1.354 inside the container, worktree at 48f27327 (`hooks/` and the re-test's bats file are unchanged since cc4e280f, the base of the last run).
Relevant paths: runs/probe-rerun-2-1-354-2026-12-22/, runs/probe-rerun-2-1-348-2026-12-15/, runs/edit-deny-probe-2026-12-15/harness/, docs/working/research-2026-12-15-probe-rerun-2-1-348.md, hooks/auto-approve-allowed-commands.sh, hooks/guard-trusted-writes.py, test/auto-approve-allowed-commands.bats

## Summary

1. **Every row measured on 2.1.348 that could run again held on 2.1.354.** No verdict changed.
2. **`$HOME` writes: the last doc's inference was too broad.** With no hook, an `Edit(...)` deny and a matching `Bash(cmd:*)` allow rule:
   - `cp`, `mv`, `sed -i` and `tee` to `$HOME/...` (quoted or not) are **denied**, like the `~` spelling.
   - The same commands to `${HOME}/...` **prompt**. A hook that answers `allow`, the shipped auto-approve hook included, makes them **run**.
   - `install` and `ln -sf` **run with no hook at all**, for the literal `~` path too. Claude Code does not apply the `Edit` deny to them.
3. **So for a write to a denied path, narrowing the auto-approve hook closes every spelling Claude Code cannot resolve and so prompts for: `${HOME}`, any other variable, and, for `cp`, `sed -i` and `tee`, a glob or `~user`.** It must not be cut down to `${HOME}` alone. It cannot close `install` or `ln -sf` on a spelling that already runs with no hook, and for plain `$HOME` the other four are already denied natively. Refuse plain `$HOME` in the hook anyway: that native deny was measured on 2.1.354 only. A hook that stays silent also gives back the prompt for a write outside the project that no deny covers (`$HOME/other.json`).
4. **`allowManagedModsOnly` works, but not as the top-level key every doc here uses.** Passed through `--managed-settings` as an option of the built-in policy plugin, it stopped the planted mod on all four load paths, the deny-rule bypass closed, and ordinary hooks kept running. As a top-level key through the same flag it did nothing.
5. **The host paste in Q-474 (the owner check of a root-owned managed settings file) writes the top-level form**, so as written it may well print "all LOADED" whatever the version. The replacement line, and why that line alone is not enough, are under "For the dev cycle".

`claude --version`, printed from inside each probe's temp dir (acceptance criterion 1). Start and end agree everywhere, so every row ran on one version:

| Probe | Start | End |
|---|---|---|
| Permission re-test and corpus (`results/retest/run-all.txt`, first and last lines) | `2.1.354 (Claude Code)` | `2.1.354 (Claude Code)` |
| Edit-deny harness (`results/edit-deny/run-all.txt`, first and last lines) | `2.1.354 (Claude Code)` | `2.1.354 (Claude Code)` |
| Mod-gap load, side, 2c and managed-flag probes (`results/mod-gap/2*.txt`) | `2.1.354 (Claude Code)` | `2.1.354 (Claude Code)` |
| which-code-review stand-ins (`results/which-code-review/*.txt`) | `2.1.354 (Claude Code)` | `2.1.354 (Claude Code)` |

Paths starting `results/`, `tools/`, `harness/` or `expected/` are under `runs/probe-rerun-2-1-354-2026-12-22/`. In stored outputs `S` is this run's scratch directory.

## What exists, and the method

The last doc's "Re-running next time" steps were followed. The fake Messages API answers every request (or the session is logged out), so no model or quota was used, and no session had a key or login that a real service would accept (constraint H3, `docs/constraints.md`: behaviour is verifiable inside the sandbox). Each script that starts `claude` makes its temp dir and enters it, aborting if that fails, with `HOME` and `CLAUDE_CONFIG_DIR` inside. Two exceptions, neither a session: one `claude --version` read (`tools/modgap-load.sh.txt:39`) sets only `HOME`, and `tools/modgap-guard.py`, which runs the guard and not Claude Code, keeps the caller's `HOME` and writes only a marker inside its temp dir. `modgap-load.sh` also does not set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`; the sandbox has no egress, but a run elsewhere may make update or marketplace requests. A stub shell stands in for Bash, so no probed command ever ran; "RAN" means Claude Code handed it to the shell.

- **Permission re-test**: Appendix A and B rebuilt from the re-test doc at cc4e280f, plus the last run's P8, plus two new blocks (`harness/`): **P9**, 40 commands under seven settings variants, and **P10**, 35 commands under four.
- **Edit-deny harness**: unchanged, compared with the stored 2.1.348 output by `tools/compare-editdeny.sh`.
- **Mod-gap**: the load, side, guard and 2c probes unchanged; 2c gained an optional managed-settings argument (`tools/modgap-deny-managed.sh` runs six variants); `tools/modgap-managed-flag.sh` is new.
- **which-code-review**: only the two quota-free stand-ins. The `skilltool` probe, which spends quota, was not run.
- The re-test and the Edit-deny harness each ran twice, with identical verdicts; details and times in `results/retest/second-pass.txt`. The stored re-test output is a later run than the first one reviewed: P10 was added after review, and the first 424 verdicts came out the same. The managed-flag probe was run again for the same reason, with the short plugin id added, and every earlier phase came out the same.
- No process of this unit was left at the end (`ps`).

Changes to the carried scripts beyond the `BASE=` line and the 2c argument:
- `tools/normalize.py` masks any 2.1.x version and the stored `S/` prefix.
- `tools/rerun-retest.sh` and `tools/rerun-editdeny.sh` read `/dev/null` (see Gotchas), and the re-test's cap went from 600 to 1500 seconds.
- `tools/compare-editdeny.sh` takes the old results directory as its second argument, not a checkout. After the runs, review made it exit 1 on a difference and made `tools/diff-verdicts.sh` exit 2 on every bad input; both gave the same result on the stored outputs again. `tools/matrix.py` takes the block name. Some header comments were completed then too.
- `tools/assemble.sh`, which copies results and scripts here, also stores `expected/` and this run's harness files, not the last run's.

## Comparison table

"Held" means the same verdict for every call in the row. Row numbers are the 2.1.348 doc's.

| Probe | Case | 2.1.348 result | 2.1.354 result |
|---|---|---|---|
| R0 | Stub-shell canary | RAN, logged | Held |
| R1 | P1: hook `ask` or `allow` against a Bash deny | DENIED either way | Held |
| R2 | P2: nine quote and backslash spellings of denied commands | All 18 DENIED | Held |
| R3 | P3: the four constructs of decision-log row 53 | Native and real hook PROMPTED; allow-all hook: three of four RAN | Held |
| R4 | P4a: `bats test/foo.bats` under `Bash(bats test:*)` | Real hook RAN; native PROMPTED | Held |
| R5 | P4b: project allow rule, untrusted workspace | Real hook RAN; native PROMPTED | Held |
| R6 | P4c: `ask` rule against hook `allow` | PROMPTED | Held |
| R7 | P4d: Write against an `Edit` deny, any hook answer | DENIED | Held |
| R8 | P5: `Edit` and `Read` denies against Bash | Six writers, three readers DENIED; `$(…)` and variable PROMPTED; glob RAN | Held |
| R9 | P6: `Edit(~/.qpp/**)` against Bash | Six calls DENIED; `echo x > $HOME/…` PROMPTED; `python3 -c` RAN | Held |
| R10 | P7: `..`, `.`, `//` spellings, NotebookEdit | DENIED; control PROMPTED | Held |
| R11 | No MultiEdit tool | Absent | Held |
| R12 | Corpus: 168 distinct calls, hook answer against native verdict | allow/RAN 30, allow/PROMPTED 13, allow/refused 2, silent/PROMPTED 97, silent/RAN 26 | Held, byte for byte (`results/retest/compare-all.out.txt`) |
| R13 | Corpus bats with the recorder | 35 of 37 pass, the two that read the hook's source fail | Held |
| R14 | P8: `Edit` deny on a Bash write, hook `ask` | Literal spellings DENIED; `echo x > $HOME/…` PROMPTED | Held |
| R15 | P8: no hook, no deny, hook `allow`, real hook | As tabled there; `echo x > $HOME/…` RAN under hook `allow` | Held |
| E1-E21 | Edit-deny harness, 30 sessions | As tabled there | Held: 914, 72 and 159 lines, none differing (`results/edit-deny/compare-vs-2.1.348.txt`) |
| E22 | Interactive screen; auto mode's classifier | Could not run | Could not run (needs a person; needs a live model) |
| M1 | `/etc/claude-code/` absent, `/etc` not writable | Absent; not writable | Held |
| M2 | `cc-plugin-sec-default` loaded? | Not listed; five built-ins enabled | Held for the verdict. The list now has seven built-ins: `cc-plugin-flag-gate` and `cc-plugin-flag` are new |
| M3 | Mod load paths, untrusted project | User skills, plugin cache and `--plugin-dir` load; dev-mods and project skills do not | Held |
| M4 | Mod load paths, trusted project | As M3, and project skills load too | Held |
| M5 | Guard answers for seven mod targets | As tabled there | Held (the guard is unchanged) |
| M6 | Native plant probe | Could not run | Could not run (live model) |
| M7 | 2c: a mod answers a Read that a deny rule (s1) or a hook (s2) refuses | Both MOD-ANSWERED; the hook never ran for s2 | Held |
| M8 | 2d: root-owned managed file | Could not run | Could not run; the launch-flag stand-in is F1-F8 below |
| M9 | 2d side check: top-level key through `--settings` or user settings | Mod loaded | Held |
| W1 | `skilltool` probe | Not run | Not run (criterion 5) |
| W2-W5 | which-code-review stand-ins | Harness skill loads, typed and through the Skill tool; built-in under `--safe-mode`; one registry entry | Held (the expanded text is 1,665 characters longer) |

### New: `$HOME` writes under a matching allow rule (P9)

Settings: allow `Bash(cp:*)`, and the same for `mv`, `install`, `ln`, `sed`, `tee` and `echo`; deny `Edit(~/.qpp/**)`. The target is a stand-in under the temp `HOME`. "Silent hook" gives no answer, which is what a narrowed auto-approve hook would do. The first row of the P9 table covers both `tee` forms (`tee X < /dev/null` and `echo x | tee X`). All 40 commands under all seven variants are in `results/retest/p9-matrix.md.txt`.

| Command | Spelling of the denied path | No hook | Silent hook | Hook `allow` | Real auto-approve hook |
|---|---|---|---|---|---|
| `cp`, `mv`, `sed -i`, `tee` | `~/…`, `$HOME/…`, `"$HOME"/…`, `"$HOME/…"` | DENIED | DENIED | DENIED | DENIED |
| `install`, `ln -sf` | the same four | **RAN** | **RAN** | **RAN** | **RAN** |
| all six | `${HOME}/…` | PROMPTED | PROMPTED | **RAN** | **RAN** |
| `cp` (control: outside the project, no deny covers it) | `$HOME/other.json`, `~/other.json` | PROMPTED | PROMPTED | **RAN** | **RAN** |

Controls: without the deny rule the four writers in the first row PROMPT and `install`/`ln -sf` RUN, so the DENIED verdicts come from the `Edit` rule. Without the allow rules `install` and `ln -sf` PROMPT, so their RUN comes from the allow rule. `cp a.txt b.txt` inside the project RAN.

These are 2.1.354 results only. No 2.1.348 run covered them, so they do not show whether the version changed anything here.

**P10: other spellings, and the absolute deny form.** Same allow rules; `cp`, `sed -i`, `tee`, `install`, `ln -sf`. Each cell is "no hook → real auto-approve hook". The results were the same with the deny written `Edit(~/.qpp/**)` and written `Edit(//**/.qpp/**)`. Three of the four shipped `Edit` denies have the same `//` anchor, but name a literal directory after it; that exact shape was not tested against Bash writers. `$D` was unset in the probe, and `~node` is the account's real home, not the temp `HOME`, so only the `//` form covers the `~node` row; its verdicts were the same under both. All rows: `results/retest/p10-matrix.md.txt`.

| Target | `cp`, `sed -i`, `tee` | `install`, `ln -sf` |
|---|---|---|
| `~/…`, `$HOME/…` | DENIED → DENIED | RAN → RAN |
| `${HOME}/…`, `$CLAUDE_CONFIG_DIR/../…`, `$D/…` (any variable but plain `$HOME`) | PROMPTED → **RAN** | PROMPTED → **RAN** |
| `~/.qpp/targ*.json`, `~node/…` | PROMPTED → **RAN** | RAN → RAN |

### New: `allowManagedModsOnly` through the `--managed-settings` flag

The flag exists and is unlisted in `--help` (`results/mod-gap/2f-cli-checks.txt`); a misspelt flag is refused, this one is not. It takes **inline JSON, not a file path**: a path logs `--managed-settings ignored: invalid JSON object` and changes nothing. So the brief's literal question, a file holding `{"allowManagedModsOnly": true}`, answers "ignored". The inline forms (`results/mod-gap/2e-managed-flag.txt`; `2c` files for the last column):

| # | Inline JSON | Planted mod, four load paths | Ordinary (non-managed) hooks | Mod answers a denied Read (2c) |
|---|---|---|---|---|
| F0 | none (control) | all LOADED | run | yes |
| F1 | `{"allowManagedModsOnly": true}` | all LOADED | run | yes |
| F2 | F1 plus an unrelated deny rule, which seats the policy plugin | all LOADED | run | not run |
| F3 | `{"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}` | **all four not loaded** | **run** | **no: rule and hook both refuse** |
| F4 | F3, with the non-managed `--settings` file setting the option to `false` | all four not loaded | run | not run |
| F5 | an unrelated deny rule, with F3's option set only in the non-managed `--settings` file | all LOADED | run | not run |
| F6 | `{"allowManagedHooksOnly": true}` | all four not loaded | **do not run** | no for the deny rule, but **the files only a hook protects are read** |
| F7 | F3, with the policy plugin set to `false` under `enabledPlugins` in the non-managed `--settings` file | all four not loaded | run | not run |
| F8 | F3, after `claude plugin disable cc-plugin-sec-default@builtin` (which reported success) | all four not loaded | run | not run |

- F1's log line: `--managed-settings left out of the policy tier: nothing shuts it out, yet none of its keys was kept (unreadable, no restriction, or already set by an administrator)`.
- F3's log line, once per mod: `mods are limited to your organization's by policy (allowManagedModsOnly); dir was not loaded`. The short id `sec-default@builtin` gave the same results as the long one in F3, F4, F7, F8 and the 2c column (phases and files ending `-short`).
- With F6's key, a SessionStart hook in the same inline JSON did not run either (phase `flag-hooksonly-with-hook`). The flag keeps only restrictions, so this says nothing about hooks in a managed file.
- The changelog's first mention (2.1.328): "Added support for apps that embed Claude Code to switch on the policy plugin's `allowManagedModsOnly` option; an admin's managed settings still win". That dates the embedding route, probably this flag, not the file route.
- Two more 2c variants: any managed setting at all, and a managed deny rule on the file itself. In both, the mod still answered. So a managed deny rule does not bind a mod, which the mod-gap doc had only inferred.

**What this proves about a root-owned `/etc/claude-code/managed-settings.json`.** On 2.1.354 the engine enforces the option once it is in the managed tier, on all four load paths, and a file passed with `--settings` cannot switch it off (the option in the user's own settings file was not tried). Turning the policy plugin itself off, by `enabledPlugins` in that file or by `claude plugin disable`, did not switch it off either (F7, F8). The session log also shows the engine looking for that file at start.

**What it does not prove.** That a value read from that file lands in the same tier with the same effect: the flag passes through a filter that keeps only restrictions, and a file may be treated differently. For the same reason, F1 does not prove the top-level key is inert in the file. Nor does it test synced account plugins, `--plugin-url`, or a same-user process that starts a different `claude`.

## Who cites what changed

No measured row changed. Two statements built on the earlier results are now known to be wrong or unsafe. These places cite or repeat them (found by grep over `docs/`, `hooks/` and `guides/`):

**(a) "Native matching does not deny the `$HOME` form"** for `cp` and the others (2.1.348 doc, "For the dev cycle": "any other `Edit(...)` deny is open to every listed writer"):
- `docs/roadmap.md`, In flight item "narrow the auto-approve hook's two over-approvals": "fed directly, the hook answers allow for `cp`, `mv`, `install`, `ln -sf`, `sed -i` and `tee` writes to a `$HOME/...` spelling of a path an `Edit(...)` deny covers". True of the hook, but the deny still wins for four of the six.
- The same item's next clause: "only the trusted-writes guard's keyword match keeps the shipped denies closed". For those four commands the native deny probably does too: it did for the two deny forms tested, and the shipped patterns were not themselves probed against Bash writers.
- `docs/working/briefs/2026-12-22-auto-approve-narrowing.md`, its Motive (the same six commands, "to a `$HOME/...` or `${HOME}` spelling") and criterion 4: "when any `Edit(...)` deny rule exists, the hook gives no answer for a write by one of the listed commands whose target it cannot resolve to a literal path."
- `docs/working/research-2026-12-15-permission-premises-retest.md`, lines 21, 169, 254 and 275: a `$HOME` spelling "prompt[s] instead of being denied". Its probes used `$HOME` in redirects, which still prompt; for `cp`, `mv`, `sed -i` and `tee` it is too broad.

**(b) `allowManagedModsOnly` as a top-level key**:
- `docs/working/questions.md`, Q-474: "`/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true`", and the paste's `printf '{"allowManagedModsOnly": true}\n'`.
- `docs/roadmap.md`, Now item "close the mod gap the probe confirmed": "The design's first candidate is that managed file."
- `docs/working/research-2026-12-15-mod-gap-probe.md`, follow-up 1: "Bake a root-owned `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true` into the image." The original of the Q-474 paste, with the same `printf`, is in that doc too (line 295).
- `docs/working/feedback/claude-workflows harness audit vs native Claude Code Duet.md`, lines 9 and 31: names the key without saying it is a plugin option.
- As a question, not a claim: the roadmap's "probe the mod gap in cc-isolated" item and `docs/working/triage-2026-12-14-duet-audits.md`, item A1.

The guard branch in Q-490 (`fix/guard-taint-check-fail-closed`) rests on the Edit-deny probes (E1-E21) and on Claude Code folding `..` before a hook sees a path (R10). Both held.

## Plan and design choices

Plan: rebuild the harness, run it, add P9 and the flag probe, compare, store. Order: `[re-test, Edit-deny, mod-gap] → compare → store`. The probes are their own tests: each has a liveness check and a control that must come out the other way.

No choice had three viable options left after the constraints, so divergent design did not run. One line each:
- P9 includes a silent hook, because that is the exact behaviour of a narrowed hook; "no hook" alone would leave the equivalence assumed.
- The managed-flag probe went past the brief's file form to inline JSON and the plugin option, because the first result ("ignored") said nothing about the key.
- The 2c variants were added because "mod not loaded" is only a proxy for "the deny holds".
- The managed-flag probe passes its liveness hook through `--settings` instead of writing a settings file into the temp config dir, because the session's own write guard objects to scripts that write such files. The control still loads all four mods.

## Invariants

- Nothing outside the brief's paths and this branch's review files changed. The real home and its config directory were never a probe's `HOME`. [observed]
- The stub shell is what Claude Code runs: the P0 canary aborts the re-test otherwise. [observed]

## Gotchas

- Failure-pattern grep: FP-016, FP-150, FP-162
  - Command: `grep -inE 'probe|fake ?api|live-?llm|live model|version-bump|symlink-swap' docs/failure-patterns.md`.
  - FP-016 (a test made a live model call): every run here is on the fake API or logged out.
  - FP-150 (a probe ran after its state was flushed) and FP-162 (a probe that could never pass): why each load probe has a liveness hook and a control.
- **The re-test hangs if its stdin is open.** One corpus bats case gives the recorder no stdin, and its `cat` waits for ever. The first run was detached and passed; the second, in the foreground, stalled until stopped by PID. `tools/rerun-retest.sh` now reads `/dev/null`.
- A second `--settings` flag replaces the first instead of merging with it (`results/mod-gap/2f-cli-checks.txt`, both orders).
- `--managed-settings` fails quietly: a bad value is only a warning in the debug log, and the session starts unrestricted.
- The Edit-deny output still depends on the temp path's length (a 220-character cut). It matched exactly here because this run's scratch path is as long as the last one's.

## For the dev cycle

- **The four roadmap items that rest on these probes stand as filed**, apart from the two corrections above.
- **For the auto-approve narrowing (`fix/auto-approve-narrowing`, being built in parallel).** Its criterion 4 is worth keeping, and worth keeping general. The hook turns a prompt into a run for `${HOME}` and the other variables tried, with all six commands, and for globs and `~user` with `cp`, `sed -i` and `tee`. Keep plain `$HOME` in the refused set too, although the native deny holds there today: it was measured for these commands on 2.1.354 only. That branch's own research, on the same version, reached the same split and adds `~+`, `~-` and `$'…'`. Its benefit is smaller than its motive says: for `$HOME` the native deny already holds for `cp`, `mv`, `sed -i` and `tee`, and for `install` and `ln -sf` the write runs with or without the hook. That branch calls the `$HOME` denials "new since 2.1.348's report"; no 2.1.348 run covered them, so whether the version changed them is unknown.
- **Another over-approval, not in that brief** (that branch reports a different one, `Bash(X)` with no `:*`). Claude Code prompts for `cp a.txt ~/other.json`, a write outside the project, even under `Bash(cp:*)`. The hook's `allow` makes it run. No deny rule is involved, and the path is literal, so criterion 4 does not cover it. (It does cover `$HOME/other.json`, but only when some `Edit` deny exists.) Recommended: add it as a fact to Q-475 (the owner question on whether the hook stays), whose text now lists two over-approvals, and file an Idea only if the hook is kept.
- **`install` and `ln` are outside what an `Edit(...)` deny covers.** A `Bash(install:*)` or `Bash(ln:*)` allow rule therefore opened the `Edit` deny tested on 2.1.354, in both its `~/` and `//` forms, and probably opens any. No settings file this repo ships has one (`profiles/interview/settings.json` allows `tee`, which the deny does cover). For the shipped deny paths the trusted-writes guard refuses `install` and gives no answer for `ln -sf`, the gap its TODO A8 lists. That raises the value of closing A8. It is not a change this unit may make.
- **Q-474: recommended (a judgment, not a measurement): replace the owner paste with a check at image build time.** What is left to show is narrow, that the file form behaves like the flag form, and a build can show it without the owner. The mod-gap design pass can start on F3 now, with the file form as its open check. The file's content is
  `{"pluginConfigs": {"sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}`.
  Use the short id: it gave the same results here as the long one, and the 2.1.354 program's own help text for another setting calls it "the id every release reads", so an older release may silently ignore the long one. Whatever file ships needs a check that a planted mod is refused, on the version that will really run: the container updates its own Claude Code past the image's, so either pin the version in the same change or repeat the check after an update.
  If a paste is still wanted, changing its `printf` line is not enough. It runs the image's own Claude Code with `--network none`, so it cannot update. It should run the top-level form as a separate phase, on a current Claude Code: 2.1.328 is the first version whose changelog names the option, for apps that embed Claude Code, and whether the image's 2.1.316 reads it from a file is unknown.
- **For the mod-gap design pass:** F3, written with the short id as in the Q-474 bullet and checked as it says, is the candidate to beat. It stops the mods and leaves this repo's hooks running. `allowManagedHooksOnly` (F6) should be ruled out on its own: it also switches off every hook that is not managed, this repo's guards included, and the files only a hook protected were then read. With the guards wired as managed hooks in the same root-owned file (the mod-gap doc's items 1 and 5) it is untested and stays a candidate; there the engine itself refuses the mods, not the policy plugin. The candidate's other bounds, listed in the mod-gap doc (a node-owned engine, `PATH` order), are unchanged.
- **The `skilltool` probe (about $0.5 of quota) is not worth running.** No row changed, and the stand-ins still load the harness skill.
- **An expected-verdict file was cheap, and is stored:** `expected/retest-verdicts.tsv`, 564 verdicts for P0-P10. `tools/diff-verdicts.sh EXPECTED RUN-ALL.txt` exits 0 on a match, 1 with the differing lines, 2 on missing or unparsable input; all three were tried. The corpus needs no new file: `diff` its `compare-all.out` against the stored one. The mod-gap and `cr-*` outputs have no expected file: compare their verdict lines by eye.
- **The expected file depends on this repo's hook as well as on Claude Code.** 129 rows are `*-realhook` rows, and the corpus comes from the hook's bats file. When `fix/auto-approve-narrowing` lands, about 50 of those rows should move from RAN to PROMPTED (P4a, P4b, and the spellings Claude Code cannot resolve in P9 and P10). The Edit-deny and guard probes run this repo's guard, so the Q-490 guard branch (`fix/guard-taint-check-fail-closed`) may move their outputs too. To test a version change alone, use a checkout at 48f27327 (step 3).
- **The Idea "Make a version re-probe a script, not a loop" is only partly met.** What it waited for is answered: an expected-verdict file is cheap, and a re-run is short: the two big harnesses took about 90 seconds together before P10 was added, and the re-test with P10 about three minutes on a loaded machine. One harness under `scripts/` that the cycle can run is still to build. Until then a re-run is an agent's task, so the changelog check in watch Q-492 (the container's Claude Code moving past the version measured here) should decide whether to file one. That watch can take **2.1.354** as its version.
- **Re-running next time**:
  1. Make a scratch dir SCRATCH. Copy `tools/*.txt` here to `SCRATCH/tools/` without the `.txt`, and point each `BASE=` line at `SCRATCH/tmp`. Create `SCRATCH/tmp` and `SCRATCH/results/{retest,edit-deny,mod-gap,which-code-review}` first: the compare scripts expect that layout, and without the last one the `cr-*` scripts skip their probe and still exit 0.
  2. `tools/extract.py DOC HARNESS_DIR CORPUS_DIR` on the re-test doc at cc4e280f. Then copy over HARNESS_DIR, suffix dropped, first `runs/probe-rerun-2-1-348-2026-12-15/harness/*.txt` and then `harness/*.txt` here.
  3. Pass a checkout at 48f27327 as CHECKOUT, and its guard to `modgap-guard.py`, so that only Claude Code differs from the stored results. Run `rerun-retest.sh`, then `diff-verdicts.sh`; `rerun-editdeny.sh`, then `compare-editdeny.sh SCRATCH OLD_RESULTS`; `modgap-load.sh`, `modgap-guard.py` (it prints; send it to `SCRATCH/results/mod-gap/2b-guard.txt`), `modgap-deny-fake.sh`, `modgap-deny-managed.sh`, `modgap-managed-flag.sh`, `cli-checks.sh`; then the two `cr-*` scripts, with an absolute output path and HARNESS_DIR given again as CRFAKE_DIR (step 2 put `fakeapi-log.py` there). Arguments are on each `# usage:` line.
  4. If a run is stopped or a cap expires, check `ps` for a leftover `claude` or `fakeapi.py`: the outer `timeout` does not reach the nested one. The caps have no `-k`, so a `claude` that ignores TERM would outlast them.
  5. After a hook change lands, run once more on the new hooks with the same Claude Code, read the differences, and store the new `verdicts.py` output as the expected file. `assemble.sh SCRATCH DEST` copies everything into a new runs directory; it needs HARNESS_DIR to be `SCRATCH/retest/harness` and the expected file at `SCRATCH/expected/retest-verdicts.tsv`.
- No `fix(...)` commits on this branch, so there is no failure-pattern entry to add.

## Files read

Last verified: 2026-12-22
docs/working/briefs/2026-12-22-probe-rerun-2-1-354.md
docs/working/briefs/2026-12-22-auto-approve-narrowing.md
docs/working/research-2026-12-15-probe-rerun-2-1-348.md
docs/working/research-2026-12-15-permission-premises-retest.md
docs/working/research-2026-12-15-mod-gap-probe.md
docs/working/questions.md
docs/working/watching.md
docs/roadmap.md
docs/failure-patterns.md
runs/probe-rerun-2-1-348-2026-12-15/
runs/edit-deny-probe-2026-12-15/harness/
hooks/auto-approve-allowed-commands.sh
hooks/guard-trusted-writes.py
hooks/wiring.json
