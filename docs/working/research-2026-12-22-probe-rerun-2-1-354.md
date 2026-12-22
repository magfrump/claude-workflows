# Research: the permission, tool and mod probes, re-run on Claude Code 2.1.354

- **Goal**: Say which no-quota permission, tool and mod probe results measured on Claude Code 2.1.348 still hold on the container's 2.1.354, and add the rows the last review asked for.
- **Problem framing**: Roadmap items rest on results measured on a version the container no longer runs. Considered and discarded: "read the changelog and re-run only what it names" (2.1.349 to 2.1.354 list many permission and hook changes, and the full re-run takes under two minutes per harness).
- **Project state**: probe results only, no hook, settings or image change · feeds the roadmap items on the mod gap and the auto-approve hook · not blocked (cite: docs/working/briefs/2026-12-22-probe-rerun-2-1-354.md)
- **Task status**: complete

Last verified: 2026-12-22 (UTC), Claude Code 2.1.354 inside the container, worktree at 48f27327 (`hooks/` and the re-test's bats file are unchanged since cc4e280f, the base of the last run).
Relevant paths: runs/probe-rerun-2-1-354-2026-12-22/, runs/probe-rerun-2-1-348-2026-12-15/, runs/edit-deny-probe-2026-12-15/harness/, docs/working/research-2026-12-15-probe-rerun-2-1-348.md

## Summary

1. **Every row measured on 2.1.348 that could run again held on 2.1.354.** No verdict changed.
2. **`$HOME` writes: the last doc's inference was too broad.** With no hook, an `Edit(...)` deny and a matching `Bash(cmd:*)` allow rule:
   - `cp`, `mv`, `sed -i` and `tee` to `$HOME/...` (quoted or not) are **denied**, like the `~` spelling.
   - The same commands to `${HOME}/...` **prompt**. A hook that answers `allow`, the shipped auto-approve hook included, makes them **run**.
   - `install` and `ln -sf` **run with no hook at all**, for the literal `~` path too. Claude Code does not apply the `Edit` deny to them.
3. **So narrowing the auto-approve hook closes the `${HOME}` spelling, and only that, among these rows.** It cannot close `install` or `ln -sf`, and there is nothing to close for `$HOME` with the other four.
4. **`allowManagedModsOnly` works, but not as the top-level key every doc here uses.** Passed through `--managed-settings` as an option of the built-in policy plugin, it stopped the planted mod on all four load paths, the deny-rule bypass closed, and ordinary hooks kept running. As a top-level key through the same flag it did nothing.
5. **The host paste in Q-474 (the owner check of a root-owned managed settings file) writes the top-level form**, so as written it may well print "all LOADED" whatever the version. Its replacement is under "For the dev cycle".

`claude --version`, printed from inside each probe's temp dir (acceptance criterion 1). Start and end agree everywhere, so every row ran on one version:

| Probe | Start | End |
|---|---|---|
| Permission re-test and corpus (`results/retest/run-all.txt`, first and last lines) | `2.1.354 (Claude Code)` | `2.1.354 (Claude Code)` |
| Edit-deny harness (`results/edit-deny/run-all.txt`, first and last lines) | `2.1.354 (Claude Code)` | `2.1.354 (Claude Code)` |
| Mod-gap load, side, 2c and managed-flag probes (`results/mod-gap/2*.txt`) | `2.1.354 (Claude Code)` | `2.1.354 (Claude Code)` |
| which-code-review stand-ins (`results/which-code-review/*.txt`) | `2.1.354 (Claude Code)` | `2.1.354 (Claude Code)` |

Paths starting `results/`, `tools/`, `harness/` or `expected/` are under `runs/probe-rerun-2-1-354-2026-12-22/`. In stored outputs `S` is this run's scratch directory.

## What exists, and the method

The last doc's "Re-running next time" steps were followed. The fake Messages API answers every request (or the session is logged out), so no model, network or quota was used (constraint H3, `docs/constraints.md`: behaviour is verifiable inside the sandbox). Each script makes its temp dir and enters it, aborting if that fails, with `HOME` and `CLAUDE_CONFIG_DIR` inside. A stub shell stands in for Bash, so no probed command ever ran; "RAN" means Claude Code handed it to the shell.

- **Permission re-test**: Appendix A and B rebuilt from the re-test doc at cc4e280f, plus the last run's P8, plus a new block **P9** (`harness/`). One list of 40 commands, under seven settings variants.
- **Edit-deny harness**: unchanged, compared with the stored 2.1.348 output by `tools/compare-editdeny.sh`.
- **Mod-gap**: the load, side, guard and 2c probes unchanged; 2c gained an optional managed-settings argument (`tools/modgap-deny-managed.sh` runs five variants); `tools/modgap-managed-flag.sh` is new.
- **which-code-review**: only the two quota-free stand-ins. The `skilltool` probe, which spends quota, was not run.
- The re-test and the Edit-deny harness each ran twice, with identical verdicts.
- No process of this unit was left at the end (`ps`).

Two harness changes beyond the `BASE=` line: `tools/normalize.py` now masks any 2.1.x version and the stored `S/` prefix, and `tools/rerun-retest.sh` reads `/dev/null` (see Gotchas).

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
| R9 | P6: `Edit(~/.qpp/**)` against Bash | Seven spellings DENIED; `echo x > $HOME/…` PROMPTED; `python3 -c` RAN | Held |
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
| M8 | 2d: root-owned managed file | Could not run | Could not run; the launch-flag stand-in is F1-F6 below |
| M9 | 2d side check: top-level key through `--settings` or user settings | Mod loaded | Held |
| W1 | `skilltool` probe | Not run | Not run (criterion 5) |
| W2-W5 | which-code-review stand-ins | Harness skill loads, typed and through the Skill tool; built-in under `--safe-mode`; one registry entry | Held (the expanded text is 1,665 characters longer) |

### New: `$HOME` writes under a matching allow rule (P9)

Settings: allow `Bash(cp:*)`, and the same for `mv`, `install`, `ln`, `sed`, `tee` and `echo`; deny `Edit(~/.qpp/**)`. The target is a stand-in under the temp `HOME`. "Silent hook" gives no answer, which is what a narrowed auto-approve hook would do. The first row covers both `tee` forms (`tee X < /dev/null` and `echo x | tee X`). All 40 commands under all seven variants are in `results/retest/p9-matrix.md.txt`.

| Command | Spelling of the denied path | No hook | Silent hook | Hook `allow` | Real auto-approve hook |
|---|---|---|---|---|---|
| `cp`, `mv`, `sed -i`, `tee` | `~/…`, `$HOME/…`, `"$HOME"/…`, `"$HOME/…"` | DENIED | DENIED | DENIED | DENIED |
| `install`, `ln -sf` | the same four | **RAN** | **RAN** | **RAN** | **RAN** |
| all six | `${HOME}/…` | PROMPTED | PROMPTED | **RAN** | **RAN** |
| `cp` (control: outside the project, no deny covers it) | `$HOME/other.json`, `~/other.json` | PROMPTED | PROMPTED | **RAN** | **RAN** |

Controls: without the deny rule the four writers in the first row PROMPT and `install`/`ln -sf` RUN, so the DENIED verdicts come from the `Edit` rule. Without the allow rules `install` and `ln -sf` PROMPT, so their RUN comes from the allow rule. `cp a.txt b.txt` inside the project RAN.

These are 2.1.354 results only. No 2.1.348 run covered them, so they do not show whether the version changed anything here.

### New: `allowManagedModsOnly` through the `--managed-settings` flag

The flag exists and is unlisted in `--help`; a misspelt flag is refused, this one is not. It takes **inline JSON, not a file path**: a path logs `--managed-settings ignored: invalid JSON object` and changes nothing. So the brief's literal question, a file holding `{"allowManagedModsOnly": true}`, answers "ignored". The inline forms (`results/mod-gap/2e-managed-flag.txt`; `2c` files for the last column):

| # | Inline JSON | Planted mod, four load paths | Ordinary (non-managed) hooks | Mod answers a denied Read (2c) |
|---|---|---|---|---|
| F0 | none (control) | all LOADED | run | yes |
| F1 | `{"allowManagedModsOnly": true}` | all LOADED | run | yes |
| F2 | F1 plus an unrelated deny rule, which seats the policy plugin | all LOADED | run | not run |
| F3 | `{"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}` | **all four not loaded** | **run** | **no: rule and hook both refuse** |
| F4 | F3, with the non-managed `--settings` file setting the option to `false` | all four not loaded | run | not run |
| F5 | an unrelated deny rule, with F3's option set only in the non-managed `--settings` file | all LOADED | run | not run |
| F6 | `{"allowManagedHooksOnly": true}` | all four not loaded | **do not run** | no for the deny rule, but **the files only a hook protects are read** |

- F1's log line: `--managed-settings left out of the policy tier: nothing shuts it out, yet none of its keys was kept (unreadable, no restriction, or already set by an administrator)`.
- F3's log line, once per mod: `mods are limited to your organization's by policy (allowManagedModsOnly); dir was not loaded`. The id `sec-default@builtin` works too.
- The changelog's first mention (2.1.328) says the same thing in passing: "switch on the policy plugin's `allowManagedModsOnly` option".
- Two more 2c variants: any managed setting at all, and a managed deny rule on the file itself. In both, the mod still answered. So a managed deny rule does not bind a mod, which the mod-gap doc had only inferred.

**What this proves about a root-owned `/etc/claude-code/managed-settings.json`.** On 2.1.354 the engine enforces the option once it is in the managed tier, on all four load paths, and a non-managed settings file cannot switch it off. The session log also shows the engine looking for that file at start.

**What it does not prove.** That a value read from that file lands in the same tier with the same effect: the flag passes through a filter that keeps only restrictions, and a file may be treated differently. For the same reason, F1 does not prove the top-level key is inert in the file. Nor does it test synced account plugins, `--plugin-url`, or a same-user process that starts a different `claude`.

## Who cites what changed

No measured row changed. Two statements built on the earlier results are now known to be wrong or unsafe, and these places cite them:

**(a) "Native matching does not deny the `$HOME` form"** for `cp` and the others (2.1.348 doc, "For the dev cycle": "any other `Edit(...)` deny is open to every listed writer"):
- `docs/roadmap.md`, Now item "narrow the auto-approve hook's two over-approvals": "fed directly, the hook answers allow for `cp`, `mv`, `install`, `ln -sf`, `sed -i` and `tee` writes to a `$HOME/...` spelling of a path an `Edit(...)` deny covers". True of the hook, but the deny still wins for four of the six.
- `docs/working/briefs/2026-12-22-auto-approve-narrowing.md`, criterion 4: "when any `Edit(...)` deny rule exists, the hook gives no answer for a write by one of the listed commands whose target it cannot resolve to a literal path."

**(b) `allowManagedModsOnly` as a top-level key**:
- `docs/working/questions.md`, Q-474: "`/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true`", and the paste's `printf '{"allowManagedModsOnly": true}\n'`.
- `docs/roadmap.md`, Now item "close the mod gap the probe confirmed": "The design's first candidate is that managed file."
- `docs/working/research-2026-12-15-mod-gap-probe.md`, follow-up 1: "Bake a root-owned `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true` into the image."

The guard branch in Q-490 (`fix/guard-taint-check-fail-closed`) rests on rows R7, R10 and E1-E21, which all held.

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
- A second `--settings` flag replaces the first instead of merging with it.
- `--managed-settings` fails quietly: a bad value is only a warning in the debug log, and the session starts unrestricted.
- The Edit-deny output still depends on the temp path's length (a 220-character cut). It matched exactly here because this run's scratch path is as long as the last one's.

## For the dev cycle

- **The four roadmap items that rest on these probes stand as filed**, apart from the two corrections above.
- **For the auto-approve narrowing (`fix/auto-approve-narrowing`, being built in parallel).** Its criterion 4 is worth keeping for `${HOME}`, where the hook turns a prompt into a run. Its benefit is smaller than its motive says: for `$HOME` the native deny already holds for `cp`, `mv`, `sed -i` and `tee`, and for `install` and `ln -sf` the write runs with or without the hook.
- **A fourth over-approval, not in that brief.** Claude Code prompts for `cp a.txt ~/other.json`, a write outside the project, even under `Bash(cp:*)`. The hook's `allow` makes it run. No deny rule is involved, and the path is literal, so criterion 4 does not cover it. Suggest an Idea, or an addition to Q-475 (the owner question on whether the hook stays), since it is a cost of keeping the hook.
- **`install` and `ln` are outside what an `Edit(...)` deny covers.** A `Bash(install:*)` or `Bash(ln:*)` allow rule therefore opens every `Edit` deny on 2.1.354. No settings file this repo ships has one (`profiles/interview/settings.json` allows `tee`, which the deny does cover). For the shipped deny paths the trusted-writes guard refuses `install` and gives no answer for `ln -sf`, the gap its TODO A8 lists. That raises the value of closing A8. It is not a change this unit may make.
- **Q-474: replace the paste's managed file, or drop the question.** The line to write is
  `{"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}`.
  A corrected paste should run the top-level form as a separate phase, and must run a Claude Code of 2.1.328 or later (the image's 2.1.316 is older). What is left for the host to show is narrow: that the file form behaves like the flag form. A build-time check in the image work could show the same without an owner paste.
- **For the mod-gap design pass:** F3 is the candidate to beat. It stops the mods and leaves this repo's hooks running. `allowManagedHooksOnly` (F6) should be ruled out: it also switches off every hook that is not managed, this repo's guards included, and the files only a hook protected were then read. The candidate's other bounds, listed in the mod-gap doc (a node-owned engine, `PATH` order), are unchanged.
- **The `skilltool` probe (about $0.5 of quota) is not worth running.** No row changed, and the stand-ins still load the harness skill.
- **An expected-verdict file was cheap, and is stored:** `expected/retest-verdicts.tsv`, 424 verdicts for P0-P9. `tools/diff-verdicts.sh EXPECTED RUN-ALL.txt` exits 0 on a match, 1 with the differing lines, 2 on a missing or unparsable input; all three were tried. The corpus needs no new file: `diff` its `compare-all.out` against the stored one.
- **Re-running next time** (this answers the Idea "Make a version re-probe a script, not a loop": the parts are scripts now, and each harness takes under two minutes):
  1. Copy `tools/*.txt` here to a scratch dir without the `.txt`, and edit each `BASE=` line.
  2. `tools/extract.py DOC HARNESS_DIR CORPUS_DIR` on the re-test doc at cc4e280f. Then copy over HARNESS_DIR, suffix dropped, first `runs/probe-rerun-2-1-348-2026-12-15/harness/*.txt` and then `harness/*.txt` here.
  3. `rerun-retest.sh`, then `diff-verdicts.sh`; `rerun-editdeny.sh`, then `compare-editdeny.sh SCRATCH OLD_RESULTS`; `modgap-load.sh`, `modgap-deny-fake.sh`, `modgap-deny-managed.sh`, `modgap-managed-flag.sh`; the two `cr-*` scripts (give these an absolute output path). Arguments are on each `# usage:` line.
- Watch Q-492 (the container's Claude Code moving past the version measured here) can take **2.1.354** as its version.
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
