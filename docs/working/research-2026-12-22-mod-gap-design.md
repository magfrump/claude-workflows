# Research and design: closing the mod gap in cc-isolated

- **Goal**: Choose how cc-isolated stops a planted mod (a plugin or skill hooks module that Claude Code loads at session start) from getting around the deny rules and this repo's hooks, and cut the choice into build units.
- **Problem framing**: A loaded mod answers a tool call before the deny rules and PreToolUse hooks see it, so the mod has to be kept from loading. Considered and discarded: "stop the mod from being written" (a script or an account sync writes files no hook sees, and the write is harmless if the mod never loads).
- **Project state**: design and probe results only, no hook, image or settings change · feeds the roadmap Now item "close the mod gap the probe confirmed" · not blocked (cite: docs/working/briefs/2026-12-22-mod-gap-design.md)
- **Task status**: complete

## Summary

1. **The pick: a root-owned `/etc/claude-code/managed-settings.json` in the image that sets `allowManagedModsOnly` as an option of Claude Code's built-in policy plugin.** The image build plants four mods, one per load path, and fails if any loads. The launcher repeats that check at every launch, because the container updates its own Claude Code.
2. **The file route is now measured, not inferred.** A small tracer made an unmodified Claude Code 2.1.354 read a stand-in for the file. The file stopped the mod on five load paths, and the 564 stored permission verdicts came out the same with a both-ids version of it in place.
3. **The file needs the policy plugin's long id.** `cc-plugin-sec-default@builtin` works. The short id `sec-default@builtin`, which the last probe doc recommends for the file, works through the launch flag and **does nothing in the file**. A file written as recommended would have done nothing; the build check planned with it would have caught that.
4. **No version pin, no root-owned engine and no host paste are needed.** Nothing here needs the owner.
5. **The build must reinstall Claude Code in the same change.** Docker reuses the cached install layer, and the image's version was last reported as 2.1.316, older than the first version whose changelog names the option (2.1.328).

## The threat (criterion 1)

In scope, within constraint S1 (`docs/constraints.md`: gates defend against honest slips by a same-uid loop, not a deliberately hostile one): a session or build loop installs or writes something that carries a mod without meaning to weaken the guards, or text from an outside party (a web page, another repo's file, a plugin's own update) leads a session to do so. From the next session start that mod can answer calls the deny rules and the write guard would refuse, and nobody is told. Out of scope: a loop that sets out to defeat the control, by replacing the `claude` program, putting another one earlier on `PATH`, or starting an older copy. Such a loop runs as the same user and has easier routes than a mod.

The mod-gap doc (`docs/working/research-2026-12-15-mod-gap-probe.md`, "What a follow-up unit would change") lists ten bypass families:

| Family | In scope? | What the pick does |
|---|---|---|
| A mod planted by a Bash or script write | Yes | It is written but does not load (measured) |
| A symlink swapped for a real directory (`skills`, `hooks`, `scripts`, …) | Yes for `skills`; the `hooks` swap is a different gap | A mod in the user skills folder does not load (measured). A swapped `hooks` link replaces the guard's own code and needs no mod: see "For the dev cycle" |
| A synced account plugin | Yes | Expected refused: the policy judges every user-tier module (inferred; needs a login to probe) |
| A plugin cache rewrite, or a new `installed_plugins.json` entry | Yes | Does not load (measured, with an emulated install record) |
| The project skills folder | Yes | Does not load in a trusted project (measured) |
| `--plugin-dir` or `--plugin-url` in our own headless calls | Yes | Neither loads (both measured) |
| The dev-mods auto-enable | Yes | Expected refused, same tier (inferred; needs a live session) |
| A Claude Code install that is replaced or patched, or that updates itself | The self-update only | The launch check repeats the test on the version that will run. Replacing or patching it is deliberate: out |
| A `claude` or `python3` in a node-writable `PATH` directory | No | Deliberate, and it needs no mod |
| A mod committed under `.claude/` and arriving by merge | No (`.gitignore` covers it; needs a force-add) | Would not load anyway (project skills row) |

So criterion 5's question is answered: this threat does not need a root-owned engine or a reordered `PATH`, and neither is proposed.

## What exists

- `devcontainer-config/Dockerfile`: installs `@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` (`latest`) as `node`, copies the repo's payload to `/opt/claude-workflows/` and makes it root-owned, then writes small root-owned files under `/etc` with `printf`. It ends as `USER node`. Nothing creates `/etc/claude-code`. [observed]
- `devcontainer-config/cc-isolated.sh`: `probe_boundary` runs checks inside the container with `devcontainer exec`, adds up failures, and refuses to start Claude Code on any. `rebuild_hint` prints the commands that recreate the container from the image. `main` runs the probe at every launch (if it fails, it re-asserts the firewall and probes once more), then `devcontainer exec … claude`. [observed]
- `install.sh` copies the repo's `scripts/` into the payload, so a new script there reaches the image at `/opt/claude-workflows/scripts/`, root-owned and executable, with no change to `install.sh` or the manifest list. [observed]
- The container updates Claude Code by itself; a recreated container starts again from the image's version (`guides/devcontainer-setup.md`, "Image lifecycle"). [observed in the guide]

## Evidence: the file route, measured in the sandbox

**Method.** The sandbox cannot write `/etc`. `tools/etcredir.c` runs a command under ptrace and, whenever a traced process opens, stats or checks a path under `/etc/claude-code`, points that one argument at a stand-in directory. Claude Code itself is unmodified. Mods, load paths and the liveness hook are the stored 2.1.354 harness's. Every session was logged out or on the fake API, with `HOME` and `CLAUDE_CONFIG_DIR` in a temp dir. Paths starting `results/`, `tools/` or `etc/` are under `runs/mod-gap-design-2026-12-22/`; in stored outputs `S` is this run's scratch directory. The version was 2.1.354 at the start and end of each phase set.

"Mods" is the four paths of the earlier probes: `--plugin-dir`, user skills folder, trusted project's skills folder, plugin cache. (`results/managed-file.txt`, `results/managed-file-2.txt`.)

| Stand-in `/etc/claude-code` | Mods | Ordinary hooks (from a `--settings` file, and a plugin's command hook) |
|---|---|---|
| empty (control) | all load | run |
| option under the **short** id | **all load** | run |
| option under the **long** id | none load | run |
| option under both ids | none load | run |
| top-level `allowManagedModsOnly` | all load | run |
| no file, short id through `--managed-settings` (the last run's result, repeated) | none load | run |
| long id in a drop-in file, `managed-settings.d/10-mods.json` | none load | run |
| long id plus a managed SessionStart hook | none load | run, and so does the managed one |
| `allowManagedHooksOnly` | none load | **do not run** |
| `allowManagedHooksOnly` plus a managed hook | none load | do not run; the managed one runs |

Attempts to undo the long-id file from a source that is not managed. The mods stayed out in all of them:

- the option set to `false` under both ids, in a `--settings` file or through the `--managed-settings` flag (itself a managed source, but the file won);
- the user's own `settings.json` setting the option to `false` under both ids and at the top level, and turning the policy plugin off (`results/mod-check-cases.txt`);
- the policy plugin turned off under `enabledPlugins`;
- `claude plugin disable`, which now refuses ("This plugin is managed by your organization");
- the environment variable `CLAUDE_CODE_MANAGED_SETTINGS_PATH`, a name found in the program, pointed at an empty directory or a missing file. It had no effect from the environment, nor (empty directory only) from a settings `env` block.

Other results:

- **The bypass itself closes** (`results/deny-file-both.txt` against `results/deny-file-empty.txt`): with the file, the deny rule and the hook both refuse the reads the mods had answered. With `allowManagedHooksOnly` (`results/deny-file-hooksonly.txt`) the two files only a hook protects were read.
- **`--plugin-url`** loaded a mod without the file and not with it. A skills folder under an `--add-dir` root loaded none either way.
- **How a bad file fails:** malformed JSON stops Claude Code from starting (exit 1). An invalid neighbouring key is reported and the option still holds. **A file the user cannot read fails open**: a warning on stderr, and every mod loads. So the file's mode matters.
- **No network is needed:** with every `connect()` to an IP address made to fail, results were the same, and no such call was attempted.

**What stays inferred.** The stand-in was owned by `node` and read through the tracer. That the same bytes, root-owned and mode 0444 at the real path, behave the same is a short step (the process reads them as `node` either way), and the image build checks it. Not tried: a logged-in session with the file, synced plugins, dev-mods, and feature flags the server sends to a logged-in account. Hooks from the user's and the project's own settings files were not planted; that they keep running is inferred from the `--settings` and plugin hooks. **What "does not load" means here:** a refused mod's module is still read and its `register()` still runs; the policy then leaves its hooks out. That code gets very little (`results/refused-code.txt`): importing `node:fs` is rejected ("imports its own files by relative path and "claude-code", nothing else"), and `process`, `require`, `fetch`, `Bun` and six other globals do not exist. Answering a tool call needs a hook. What the `claude-code` import offers a refused mod was not listed.

## What the pick costs (criterion 6)

Measured with the file against the control (`results/managed-file.txt`, `init` and plugin-list lines):

- **Built-in plugins:** the seven listed when logged out include one new entry with the file, `cc-plugin-sec-default` ("required by your org"); the other six stay enabled.
- **Installed plugins:** three of the four installed ones (claude-md-management, code-simplifier, frontend-design) were loaded from copies, and their entries and skills stayed listed. The fourth, skill-creator, was not loaded; the mod-gap doc found no hooks module in any of the four.
- **Skills:** the session's skill list is identical. A plugin holding both a module and a skill loses only the module.
- **Permission behaviour:** 564 of 564 stored verdicts unchanged (`results/retest-under-file.txt`), and so was the comparison over the hook corpus. That run used the file with both ids; the pick has the long one alone, and the two behaved the same in every phase that tried both.
- **What stops working:** any mod the user installs or writes, inside cc-isolated. That should include trying one out with the plugin-authoring skill (inferred: that path needs a live session). The host is not affected.
- **Time:** one check took 0.5 to 0.9 seconds in the sandbox (untraced runs, five of them in `results/mod-check-cases.txt`); a reviewer saw one of 2.0. Time through `devcontainer exec`, and with a cold disk cache, is not measured.

## Design choice 1: the control (criterion 2)

Prior pruning grep: no relevant matches for managed, plugin, root-owned, launch flag (over the `Pruned candidates` sections of `docs/decisions/*.md`; the hits concerned installs and repo splits).

**Constraints.** Hard:

- **C1**: a planted mod does not load. success: no planted mod leaves its marker file, and one does without the control.
- **C2** (repo H1): the control is not editable by the session. success: its file is root-owned, in the image or on the host.
- **C3** (repo H2): it fails closed and loudly. success: a build or launch where a mod loads, or where the check has no positive verdict on every mod, exits non-zero and says which.
- **C4** (repo H3): it can be tested in the sandbox. success: bats cases with a stub `claude` cover each exit.
- **C5**: this repo's hooks and the deny rules keep working. success: the control reads s3 and s4 of the deny probe are still refused.
- **C6**: skills, and plugins without a module, keep working. success: the session's skill list is the same with and without it.

Soft: S1 (proportionate), S3 (reuse), S8 (small), S10 (no owner chores), and covering sessions the launcher does not start (nested `claude -p`).

**Candidates.** M = measured, I = inferred.

| # | Candidate | C1 | C2 | C3 | C4 | C5 | C6 | Evidence |
|---|---|---|---|---|---|---|---|---|
| 0 | Do nothing | ⚠ | – | ⚠ | – | ⚠ | ✓ | M: mods answer refused reads |
| 1 | Root-owned managed file with the policy option | ✓ | ✓ | ✓ with a check | ✓ | ✓ | ✓ | M through the stand-in; root ownership I |
| 2 | Same option, passed by the launcher as `--managed-settings` | ~ | ✓ | ✗ | ✓ | ✓ | ✓ | M for the flag. A nested `claude -p` starts without it (I). A bad value is only a debug-log warning (M, last run) |
| 3 | `allowManagedHooksOnly`, with the guards wired as managed hooks | ✓ | ✓ | ✓ with a check | ✓ | ~ | ~ | M: mods out, managed hook runs, `--settings` and plugin hooks stop. I: so do the user's and the project's own. The check sketch would refuse this setup, since the log says "admitted" |
| 4 | Guard hard rules and `Edit(...)` denies for the plugin and skills folders | ✗ | ✓ | ✗ | ✓ | ✓ | ~ | Read in the guard's code: it has no opinion on a script run by path. Account sync and `--plugin-url` never meet it (I) |
| 5 | A scan that reports mods | ✗ | ✓ | ✗ | ✓ | ✓ | ✓ | I: a session hook runs beneath the mod it looks for (type declarations) |
| 6 | Root-owned, pinned engine and reordered `PATH` | ✗ | ✓ | ~ | ~ | ✓ | ✓ | I: does not stop a mod by itself; also needs a pin |
| 7 | Our own managed mod that judges `plugin.register` | ~ | ✓ | ✗ | ~ | ✓ | ✓ | I: a judge that throws lets the module in (type declarations) |
| 8 | A `claude` wrapper that always adds `--safe-mode` | ✓ | ~ | ~ | ✓ | ⚠ | ⚠ | M: drops the user's hooks and skills |
| 9 | Mount the plugin and skills folders read-only | ~ | ✓ | ~ | ✗ | ✓ | ⚠ | I: plugin installs and updates break; needs a real container |
| 10 | 1, plus the guards also wired as managed hooks | ✓ | ✓ | ✓ with a check | ✓ | ✓ | ✓ | M that both hold in one file |
| 11 | A Team plan with server-managed settings | ~ | ✓ | ? | ✗ | ✓ | ✓ | I: a paid plan and the owner's account |

Pruned: 0, 8 and 9 on a ⚠; 4, 5, 6 and 7 because they do not stop the mod or fail open; 2 on C3; 11 on C4 and cost. Survivors: 1, 3, 10.

| Approach | Effort | Risk | Core coverage | Key downside |
|---|---|---|---|---|
| **[1]** file with the option | ● one small unit | ● one revert undoes it | ● 6 of 6 | depends on an option whose spelling has already caught us twice |
| **[3]** managed hooks only | ○ rewires every hook | ○ every other project's hooks stop | ◐ 4 of 6 | a repo's own hooks silently stop running |
| **[10]** 1 plus managed guards | ◐ two wirings to keep in step | ◐ guards run twice unless the user wiring goes | ● 6 of 6 | solves the `hooks` symlink swap, a different gap |

Hypotheses:

- **[1]**: if chosen, the first image build after release prints "refused all four planted mods", and so does every launch for the next 60 days. Counter-evidence: a build or launch where a planted mod loads.
- **[3]**: if chosen, no mod loads and the guards still log refusals. Counter-evidence: a project hook that used to run and no longer does.
- **[10]**: if chosen, a swapped `hooks` link no longer disables the guard. Counter-evidence: double prompts, or the two wirings drifting apart.

Stress tests:

- *Boring alternative*: is there something simpler than [1]? Candidate 2 is one launcher line, but does not cover nested sessions and fails without a visible message. No change.
- *Invert the thesis*: the best case against [1] is that it rests on an option of someone else's plugin, whose top-level spelling and short id both turned out inert. That is an argument for a behavioural check, not for another control. **Mitigation: the check plants mods and reads what Claude Code did with each; it never reads the setting or a version number.**
- *Push to extreme*: what if an update drops the option? Then every candidate built on Claude Code's own enforcement fails together, and only the launch check notices. That is design choice 2.

**Decision (Path A, one approach dominates): [1].** It meets every hard constraint, is the smallest, and leaves the hooks alone. [10] adds only the `hooks`-swap fix, which should be weighed on its own.

**Pruned candidates and why.** Each entry is `[candidate]: one-line reason`.
`[0 nothing]: the bypass is measured. [2 launch flag]: misses nested sessions, fails quietly. [3 managed hooks only]: stops every project's and plugin's own hooks. [4 guard rules]: a script write passes. [5 scan]: runs beneath the mod. [6 root engine]: does not stop a mod; needs a pin. [7 judge mod]: fails open. [8 safe-mode wrapper]: drops our hooks and skills. [9 read-only mounts]: breaks plugin installs. [10 managed guards too]: a separate gap. [11 Team plan]: cost, untestable here.`

**One-line choices.**
- *Which id in the file:* the long one alone. The short id has no effect there, and "both" adds a line whose loss no check would notice. The last probe doc found help text calling the short id "the id every release reads", so an older version might ignore the long one. The build check settles that for the version in the image, and the launch check for later ones.
- *`managed-settings.json` or a drop-in:* the main file. Both work; one file is simpler.
- *Where the check script lives:* `scripts/`, because that folder already reaches the image root-owned. `devcontainer-config/` would mean editing two file lists.
- *Does it join `GATE_CODE`* (the list in `scripts/lib/dev-cycle-read.sh` of files a loop may not self-merge)? H1's success line asks that of a new gate. Not in these units. This script gates a launch, not a change, as `cc-isolated.sh` does, and that is not on the list either. The copy that runs is root-owned and reaches a host only through a release the owner reviews. Adding it means editing `dev-cycle-read.sh`, which the floor refuses to a self-merge unit, so it would be a separate change the owner merges. It is listed under "For the dev cycle".

## Design choice 2: holding after an update (criterion 4)

The file survives an update: it is outside the npm prefix, and `node` cannot write it. What can change is whether a new version still honours it. The build check covers only the version in the image.

| # | Option | Covers the updated version | Fails closed | Needs the owner |
|---|---|---|---|---|
| a | Build check only | ✗ | ✗ | no |
| b | **Launcher check at every launch, refusing** | ✓ | ✓ | only if it ever fires |
| c | The same, but only a warning | ✓ | ✗ (H2) | has to notice it |
| d | A check in `postStartCommand` | ~ skipped when the container is already running | ✓ | no |
| e | A managed SessionStart hook that runs the check | ✓ | ✗ cannot stop the session | has to notice it |
| f | A dev-cycle step | ~ this repo only | ✗ | no |
| g | Turn auto-update off in the container | ✓ | ✓ | **yes**: it changes Q-455 [3], the owner's choice to stay on `latest` |
| h | Pin a version | ✓ | ✓ | **yes**, the same |

**Decision (Path A): b.** It is the only option that covers the version about to run, refuses, and leaves the owner's version choice alone. It runs right after `probe_boundary`, which already refuses a launch on other failed checks. Hypothesis: it adds under 5 seconds to a launch and never fires without a real change in Claude Code. Counter-evidence: a refusal that goes away on a retry.

- **The way forward it prints** (H2 asks for one that keeps the sandbox): `rebuild_hint`'s commands. A recreated container starts from the image's version, which passed the build check. Two cases need more, and unit 1's guide text should give both:
  - *Auto-update keeps bringing the bad version back.* Set `"DISABLE_AUTOUPDATER": "1"` in `containerEnv`. The install layer stays cached, so the image keeps its good version (inferred from the layer order). The refusal message names this edit.
  - *The image build itself refuses,* because the newest version is bad. No container starts, so only the build output and the guide can help. Set `CLAUDE_CODE_VERSION` to a version that is known to work, and turn auto-update off as well. The guide should name 2.1.354 as the version measured here.
  - *Where the edits go.* Both settings are in `devcontainer-config/devcontainer.json`. Commit the edit and run `devcontainer-config/install.sh`, which installs and blesses it; `cc-isolated --bless` alone would re-bless the unchanged installed copy.
  - *When to undo them.* When a build with a new refresh date passes both check steps on `latest`. Otherwise the container quietly stays off `latest`, which is the owner's choice to make.
- **What it does not cover:** a session that updates Claude Code and then starts a nested `claude -p` runs the new version unchecked until the next launch. Accepted: the window is one session, and the refusal comes at the next launch.
- **Pruned:** `[a]: blind to updates. [c][e]: rely on the user noticing. [d]: skipped on a running container. [f]: one repo. [g][h]: work, but are the owner's call and are not needed.`

So the marker carries no question about a pin.

## The check, and the open question it settles (criterion 3)

`tools/cc-mod-check.sh.txt` is a working sketch. It plants four harmless mods in a temp config (`--plugin-dir`, the user skills folder, a trusted project's skills folder, the plugin cache) and starts one logged-out `claude -p`. For each mod it reads two things: the marker file the mod writes when it runs, and the line Claude Code's debug log holds about it, `plugin.register: NAME … : admitted` or `… hooks module left out by …`.

- **Exit 0:** the log says "left out" for all four, never "admitted", and there is no marker (or, with `--control`, every marker is there and the log says "admitted" for all four).
- **Exit 1:** not used by the script, so that an ordinary error, its own or `devcontainer exec`'s, cannot pass for a verdict.
- **Exit 2:** an unknown argument, so that a misspelled `--control` cannot run the other mode.
- **Exit 3:** the opposite, for at least one mod: a marker, or with `--control` a refusal.
- **Exit 4:** it cannot tell: no session, out of time (one 60-second limit for the whole check), a mod with no verdict it can read, or one that was admitted but left no marker.

Codes 3 and 4 mean "found" and "could not finish", as they do in `cc-isolated`. **"Refused" covers a logged-out session with feature flags off.** A flag the server sends to a logged-in account could change the answer unseen, and synced plugins and dev-mods exist only on that side. See the Q-474 item under "For the dev cycle".

The log line is there because a missing marker proves little. Review broke two earlier versions of the sketch that relied on the marker: one called a stalled session "refused", and one did the same for mods that loaded but could not write their marker. The cost is that the script depends on the wording of a debug line. If an update rewords it, the check says it cannot tell and the build or launch stops, although the control may still hold. That is the direction H2 asks for, and the fix is a change to a line or two of the script and its test stub.

| Case (`results/mod-check-cases.txt`) | Exit |
|---|---|
| No file, `--control` | 0 |
| No file | 3 |
| Long id, or both ids | 0 |
| Long id, `--control` | 3 |
| Short id, or top-level key | 3 |
| Malformed file | 4 |
| Long id, all network connections failing | 0, none attempted |
| Long id, and a user `settings.json` that tries to undo it | 0 |
| The mods' write call renamed: no file / no file, `--control` / long id | 4 / 4 / 0 |
| The log line renamed: no file / no file, `--control` / long id | 3 / 4 / 4 |
| `claude` missing; a stub that does nothing, hangs, or is killed | 4 |
| A stub that logs four refusals, then ends / then hangs | 0 / 4 |
| A stub with no verdict on one mod / one mod admitted / both verdicts, in either order | 4 / 4 / 4 |
| Unknown, empty or extra argument; a time limit that is not a number | 2 |

**In the Dockerfile** (a sketch, to go after the payload is made root-owned, which is where the file ends today):

```dockerfile
USER node
RUN /opt/claude-workflows/scripts/cc-mod-check.sh --control
USER root
RUN mkdir -p /etc/claude-code && \
  printf '%s\n' '{"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}' > /etc/claude-code/managed-settings.json && \
  chmod 0755 /etc/claude-code && chmod 0444 /etc/claude-code/managed-settings.json
USER node
RUN /opt/claude-workflows/scripts/cc-mod-check.sh
```

- **`--network none` and logged out:** both should work; no image was built here. The check strips the environment, has no key or login, and attempted no connection. The build has a network, so no `RUN --network` flag is needed.
- **Fails closed:** a `RUN` step that exits non-zero fails a Docker build, so no image without a working control is made. Both steps run as `node`, so a file `node` cannot read, which fails open, is caught too.
- **Why the control step:** it shows that the probe mods load, and run, on the version in the image when there is no file. So a refusal in the second step is the file's work.
- **The install layer must be refreshed in the same commit.** Docker otherwise reuses the cached one. Add `ARG CLAUDE_CODE_REFRESH=<date>` directly above the install `RUN` (higher up it would also rebuild the Android, Rust and .NET layers), use it in that command (`: "$CLAUDE_CODE_REFRESH" && npm install …`), and say in a comment that a new date fetches the current `latest`. The next refresh is then a one-word edit, which also re-runs the small elan (Lean) layer below. The owner's own run of the Q-474 paste (the host check of the managed file) shows the image at 2.1.316, where the list of built-in plugins came out empty. So that version probably lacks the policy plugin, and the build check would refuse it.

## Pre-mortem (criterion 6)

> No upstream what-if analysis: the stories come from the design and the probes.

1. **The first release does not build.** The Dockerfile change left the `npm install` line alone, so Docker reused the layer holding Claude Code 2.1.316. The planted mods loaded, the build stopped, and because the config hash had changed, every project's next launch tried to rebuild and failed. The owner could not start a session until the release was reverted. Likely without a fix, and severe. `Mitigation: unit 1 adds the refresh argument in the same commit, and a bats case asserts that the install RUN uses it.`
2. **An update moves the option.** Claude Code 2.1.4xx read the option under a new id. Auto-update installed it mid-session, and the next launch refused with "LOADED planted mods". The owner recreated the container, worked for a day, was updated again, and was refused again. Moderately likely over a year, and annoying rather than unsafe. `Mitigation: unit 2's message names the edit that stops the loop (auto-update off) and how to install it, along with the rebuild command.`
3. **The check goes quiet.** An update renamed the call the probe mods use to write their markers, or made a logged-out `claude -p` exit before the session starts. A check that looked only for the marker files would have passed for months while mods loaded. `Mitigation: "refused" needs Claude Code's own "left out" line for every mod, so either change ends in exit 4, which refuses; unit 1's tests cover both.` The reverse, a reworded log line that stops every launch while the control still holds, is likelier. It is loud, and the message says that the verdict could not be read.
4. **The file is right and the guard is gone anyway.** A session told to "fix the broken skills link" replaced `~/.claude/hooks` with a real directory holding an old copy of the guard. No mod was involved, and the mod check stayed green. Unlikely, and severe. `Revisit trigger: any ~/.claude entry that link-claude-home.sh reports as "exists and is not a symlink". This is a separate gap: see "For the dev cycle".`

The bypass families the coding rules ask for are the table under "The threat".

## Build plan (criterion 7)

Order: `[unit 1] → [unit 2]`. Unit 2 calls a script that only an image with unit 1 has.

**Unit 1: the file and the build check.** About 250 lines.

| Path | Change |
|---|---|
| `scripts/cc-mod-check.sh` | new, from the sketch |
| `devcontainer-config/Dockerfile` | the three steps above, and the refresh argument on the install line |
| `test/scripts/cc-mod-check.bats` | new |
| `guides/devcontainer-setup.md` | mods do not load in cc-isolated; what a failed build check means, in the "Reading a failure" list; how to refresh the image's Claude Code; the two recovery cases of design choice 2 |

Tests, with a stub `claude` in the bats file's own `PATH`: every exit in the check table, with stub log lines copied from a real 2.1.354 log (`CC_MOD_CHECK_TIMEOUT` shortens the wait); the temp dir is removed; Ctrl-C ends a stalled check. A case that runs an edited copy of the script must first assert that the edit changed it. Static cases on the Dockerfile: its JSON parses and holds the long id; the control step comes before the file and the check after it; both run as `node`; the install `RUN` uses the refresh argument. The stub shows the script's logic. That Claude Code honours the file is shown by this doc's traced runs, and again by each build.

**Unit 2: the launch check.** About 160 lines.

| Path | Change |
|---|---|
| `devcontainer-config/cc-isolated.sh` | `probe_mods` runs the check. One small function calls it, then `record_verified_live`, then prints the "passed" and "Recorded" lines, which name the new check. All three leave the end of `probe_boundary`. `main` calls that function from two places: the `--probe-only` branch, which exits on its own, and the launch path after its last `probe_boundary`. About 25 lines. The header, the comment on `record_verified_live` and the "NOT been verified" note describe the old order and change too |
| `test/cc-isolated-functions.bats` | New cases, on a launch and on `--probe-only`: pass; mod loaded; cannot tell; script missing. The last three refuse, print the way forward, record nothing, and never call `init-firewall.sh`. The existing case "probe_boundary passes and writes the receipt …" asserts the receipt from `probe_boundary` alone, so it changes. `smart_devcontainer_stub` gets an arm that matches the full path `/opt/claude-workflows/scripts/cc-mod-check.sh`: its default arm exits 0, which would pass a call to the wrong path |
| `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md` | the three sentences that say "seven" checks (drop the number); the places that say what writes the receipt; `PROBE FAIL (mods)` in both failure lists |

What `probe_mods` does:

- **It stays out of `probe_boundary`.** When that function fails, `main` runs `init-firewall.sh` again and re-probes. A mod refusal cannot be mended that way, and the re-run flushes the live firewall rules, which could interrupt another session in the same container.
- **Any non-zero exit refuses.** It returns its status explicitly, since `set -e` is off inside an `if`. The label is `PROBE FAIL (mods)`, then the script's own output, captured and passed through `scan_vis` (the launcher's filter for control characters), then the way forward and a "not starting Claude Code" line. Exit 3 is the only one worded as "a mod loaded". A missing script (126 or 127) means that the blessed payload lacks it, since an older container has already been caught by the config-hash check; the way forward there is `install.sh`.
- **It prints one line before it starts,** because a stalled check takes up to 65 seconds. On success it passes on the script's line, which gives the time taken, so the 5-second hypothesis above can be checked on real launches.
- **What the receipt then means:** the config passed as built. It does not cover a Claude Code that updated itself later, and the guide should say so.

`cc-isolated.sh` is over 1,000 lines, and S8 asks for no growth of such files. S3 (reuse) ranks higher where the two conflict, and a separate launcher step in another file would be worse than 25 lines.

**Policy, per path.** The self-merge floor refuses none of these paths (checked with two of its rules, the read-as-truth list and the gate-code list in `scripts/lib/dev-cycle-read.sh`; the import walk was not run, and no instruction file is touched), and the never line lists only `workflows/`. So both units can be self-merge. Nothing reaches a host until the owner's next release, whose diff they review anyway. A decision-log row would be refused by the floor, so the units should not add one.

**Commit rules.** `Dockerfile` and `cc-isolated.sh` are enforcement files, so their commits need a `Live-verified:` trailer. `scripts/cc-mod-check.sh` is not on that hook's list, so later edits to it alone need none; its bats file and the next image build are what test them. A loop has no Docker, so it writes `Live-verified: no`, with the reason that the first image build runs the check and stops on failure. Both plans can cite the pre-mortem above.

**Against the waiting branches.**
- **Q-487** (the owner's merge entry for the git exec-state check, branch `feat/git-exec-state-answer-filter`) changes `cc-exit-scan.sh`, `install.sh`, several files in `scripts/`, the dev-cycle skill, and tests, including three spots in `test/cc-isolated-functions.bats`. Unit 1 shares no file with it. Unit 2 shares the bats file only, so its cases should go at the end; its new stub arm is not near that branch's three spots. Either order works.
- **Q-490** (the merge entry for the write guard's fail-closed fix, branch `fix/guard-taint-check-fail-closed`) changes `hooks/guard-trusted-writes.py`, its tests and one guide. Neither unit shares a file with it.

**Not planned:** guard rules for the plugin folders (candidate 4). They would add prompts to ordinary plugin work to stop a write that no longer has an effect.

## Consequences and revisit triggers

Easier: a plugin update or a stray script can no longer change what the guards see. Harder: trying a mod means using the host.

Each entry is an observable condition that should reopen this decision. `cc-mod-check exits 3 or 4 on a build or launch. The owner wants a mod inside cc-isolated. A plugin we install starts to ship a hooks module. A changelog names allowManagedModsOnly or the policy plugin. Other people's branches start to run in cc-isolated (expected 2027Q1), which widens the threat.`

## Invariants

- The real home, its config directory and `/etc` were never written, and no probe reached a model. [observed: temp `HOME` and config in every script; logged out or fake API]
- The hooks keep running with the file in place. [observed: liveness hook in every phase with the option except `--safe-mode`, which turns hooks off by itself, and the malformed file, where no session starts; 564 verdicts]
- The owner's choice to stay on `latest` stands. [observed: nothing here changes the version]

## Prior art

`probe_boundary`'s other checks (behavioural, refusing, with a way forward) are the pattern for unit 2. The `/etc/cc-egress-profile` lines are the pattern for writing a root-owned file in the Dockerfile. The Q-474 host paste is the ancestor of the check script.

## Gotchas

- Failure-pattern grep: FP-017, FP-120, FP-150, FP-162, FP-163 (see Prior failures section)
- The tracer's stand-in path must be absolute. A relative one resolved against Claude Code's own directory, found nothing, and looked like "the file does not work". `etcredir` now refuses it.
- An `LD_PRELOAD` shim was tried first and was not enough: Claude Code makes some file calls without going through libc.
- The write guard refuses Bash commands that name a managed settings file near a `.claude` path, even for scratch files. The fixtures were written with the Write tool.
- `managed-file.sh` was written after a first draft whose override cases used the short id. Those cases proved nothing, and were redone with the long one.

### Prior failures

- **FP-017** (one dead domain stopped the firewall from starting): a boundary check that can fail for outside reasons needs a way forward. Hence unit 2's message.
- **FP-120** (an empty observation judged ok) and **FP-162** (a probe that could never pass): hence the need for a "left out" line, exit 4 and the control step.
- **FP-150** (a probe ran with its subject missing): each phase set here has a control that comes out the other way.
- **FP-163** (every test moved the subject, so the real default was untested): the traced runs do move it. Only the build check and the launch check use the real path, so neither can be dropped as redundant.

## For the dev cycle

- **Needs the owner: nothing.** File units 1 and 2 as two self-merge briefs, in that order.
- **Q-474 (the host paste for the managed file):** the owner has run it. The output is in `docs/human-author/answers-12-15-26.txt` in the main checkout, not yet committed. On the image's version 2.1.316, a root-owned file with the top-level `allowManagedModsOnly` key left all four probe mods loaded. That answers the paste as written, and agrees with this doc's top-level row. It does not test the option under the policy plugin's long id, which no root-owned file has been seen to honour yet. So record the answer, ask for no second paste, and file that remainder in `docs/working/watching.md` as a trigger. It is met by two observations: the first image build with unit 1 prints "refused all four planted mods", and a logged-in session in that image, started with a harmless planted mod and `--debug-file`, logs "left out" for it. The second covers feature flags and the login, which the check cannot. A loop inside the container can make it, so it needs no owner step.
- **Correct the short-id advice.** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md` ("For the dev cycle", the Q-474 bullet and the design-pass bullet) says to use the short id in the file. The brief for this design repeats that form in its Motive. Both describe the flag correctly. Whoever builds unit 1 should follow this doc. The correction belongs in the dev cycle's own record step, since the floor refuses edits to another unit's working doc.
- **A headless `claude -p` caller to list:** the repo's own instruction file names the live ones, and unit 1 adds `scripts/cc-mod-check.sh`. The floor refuses that edit to a unit.
- **A small change for the owner to merge, if wanted:** add `scripts/cc-mod-check.sh` to `GATE_CODE` in `scripts/lib/dev-cycle-read.sh`, so that a build loop cannot self-merge an edit to it. Design choice 1 says why the units do not. The Q-487 branch (the git exec-state check) touches that file too, so do it after that one merges.
- **A separate gap for the roadmap: the `hooks` symlink.** `~/.claude/hooks` is a link `node` owns, and the user settings run the guard through it. Replacing it swaps the guard's code for later sessions, with no mod involved (an H1 gap: a gate should run from a copy no session can edit). The managed file could carry the guard wiring with absolute `/opt/claude-workflows/hooks/…` paths: a managed hook runs alongside the option (measured above). Design question: how to avoid running each guard twice.
- **Watch Q-492 (the container's Claude Code moving past the measured version)** matters less for mods once unit 2 ships, since each launch then tests the running version. It still matters for the permission probes.
- **`etcredir` can answer other managed-settings questions** without a host paste, so the roadmap idea of making a version re-probe one script should take in the tracer and these load paths. To re-run: compile `tools/etcredir.c.txt` to `SCRATCH/etcredir`; put each `etc/NAME.json.txt` at `SCRATCH/etc/NAME/managed-settings.json` (`dropin2` goes at `SCRATCH/etc/dropin2/managed-settings.d/10-mods.json`) and make an empty `SCRATCH/etc/empty`; optionally copy installed plugins to `SCRATCH/real/`; then run `managed-file.sh SCRATCH`, `managed-file-2.sh SCRATCH`, `mod-check-cases.sh SCRATCH` or `refused-code.sh SCRATCH` (the last two want `cc-mod-check.sh` in `SCRATCH/tools/`). x86-64 Linux with gcc only. Two results come from the last run's scripts, in `runs/probe-rerun-2-1-354-2026-12-22/tools/`, started under `etcredir ETC_DIR LOG`: `deny-file-*` from `modgap-deny-fake.sh`, and the 564 verdicts from `rerun-retest.sh`, each with its `BASE` line changed to the scratch folder.

## Files read

Last verified: 2026-12-22

docs/working/briefs/2026-12-22-mod-gap-design.md
docs/working/research-2026-12-15-mod-gap-probe.md
docs/working/research-2026-12-22-probe-rerun-2-1-354.md
docs/working/questions.md
docs/working/watching.md
docs/failure-patterns.md
devcontainer-config/Dockerfile
devcontainer-config/devcontainer.json
devcontainer-config/cc-isolated.sh
devcontainer-config/install.sh
devcontainer-config/link-claude-home.sh
guides/devcontainer-setup.md
guides/cc-isolated-usage.md
hooks/live-verify-gate.sh
hooks/wiring.json
scripts/lib/dev-cycle-read.sh
test/cc-isolated-functions.bats
runs/probe-rerun-2-1-354-2026-12-22/
