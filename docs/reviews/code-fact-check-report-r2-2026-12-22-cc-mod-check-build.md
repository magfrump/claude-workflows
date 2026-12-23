# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-cc-mod-check-build (claude-workflows)
**Commit:** 27c2635a
**Scope:** `git diff main...HEAD` on feat/cc-mod-check: Dockerfile, research doc, guide, script, bats file, commit messages (docs/reviews/ left out)
**Checked:** 2026-12-22
**Total claims checked:** 41
**Summary:** 28 verified, 9 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable (split claims counted per part)

**The one that matters:** Claim 19b. The guide's "admitted, did not run → treat it as `LOADED`" row is wrong for the `--control` run, and that is where an image build would nearly always show it.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none qualifies as a new one. I did not read earlier fact-check reports of this branch.

**Execution provenance.** `F` = /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc2. `cwd` is F unless stated. Times are 2026-12-22, -08:00. The real Claude Code was 2.1.356.

| Run | Command | Exit | Started | Output |
|---|---|---|---|---|
| P1 | `timeout 400 bash probe1.sh` (real claude, untraced and under `etcredir`) | 0 | 17:07:55 | F/probe1.log |
| P2 | `timeout 300 bash probe2.sh` (stub claudes; sketch against final script) | 0 | 17:08:25 | F/probe2.log |
| P3 | `timeout 590 bash probe3.sh` (stored case harness twice, long-run diff, bats file) | 0 | 17:08:47 | F/probe3.log, F/sk/results/, F/fin/results/ |
| P4 | `timeout 500 bash probe4.sh` (variants, Dockerfile mutations, leftovers) | 0 | 17:11:58 | F/probe4.log |
| P5 | `timeout 580 bats test/cc-isolated-functions.bats` (cwd: worktree) | 0, 213 of 213 | 17:12:36 | F/cif.log |

One further probe fed JSON to `hooks/guard-trusted-writes.py`. Its output was not saved to a file, so Claim 14 is marked static.

---

## Claim 1: "It sits here and not at the top of the file, where a new value would also rebuild the Android, Rust and .NET layers" / "the elan layer below (small while LEAN_TOOLCHAINS is empty)"

**Location:** `devcontainer-config/Dockerfile:412-417`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order of the layers and what the elan layer installs; does not establish cache behaviour (Claim 2), and the comment does not say that the per-project tail and mod-check steps below also re-run.

`ARG CLAUDE_CODE_REFRESH=2026-12-22` is at `:418`. The Android, Rust and .NET `RUN` steps start at `:241`, `:305` and `:363`, above it. Elan is at `:473`, below. With an empty list, `for tc in ${LEAN_TOOLCHAINS}; do elan toolchain install "$tc"; done` installs nothing (excerpt from the elan `RUN` at `:473`; the rest of that step was read).

**Evidence:** `devcontainer-config/Dockerfile:241`, `:305`, `:363`, `:418-419`, `:467-487`

---

## Claim 2: Docker cache and build outcomes ("a new value re-runs the install", "Either check exiting non-zero stops the build", "the version is an input to every layer", "The install layer stays cached", "The layers above stay cached")

**Location:** `devcontainer-config/Dockerfile:412-417`, `devcontainer-config/Dockerfile:560`, `guides/devcontainer-setup.md:410-418`, `guides/devcontainer-setup.md:434-438`, `docs/working/research-2026-12-22-cc-mod-check-build.md:92`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with the file and the Docker docs as reported by a search; does not establish that any image was built, cached or refused.

Execution is required and blocked: there is no Docker here. Everything I could read supports the claims:
- `ARG CLAUDE_CODE_VERSION=latest` is at `:19`, above every `RUN`.
- The install line uses the refresh value: `RUN : "$CLAUDE_CODE_REFRESH" && npm install -g …` (`:419`).
- `containerEnv` is outside `build.args` in `devcontainer.json:82`.
- A web search summary of the Docker reference says that every `RUN` after an `ARG` receives it as an environment variable and so can miss the cache. The same summary also says that a `RUN` ignoring the variable does not miss. The page itself could not be fetched (no egress), so "every layer" is the weakest part.

To settle it: one real build, then one with `CLAUDE_CODE_VERSION` changed. Source: [Dockerfile reference](https://docs.docker.com/reference/dockerfile/)

**Evidence:** `devcontainer-config/Dockerfile:19`, `:418-419`, `:563-570`, `devcontainer-config/devcontainer.json:24-56`, `:82`

---

## Claim 3: "Set it only here: a value in devcontainer.json would override this one"

**Location:** `devcontainer-config/Dockerfile:417`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the route build args take in this repo and Docker's documented rule that a build arg overrides an `ARG` default; does not establish the devcontainer CLI's behaviour by running it.

Build args come only from `"args": {` in `devcontainer-config/devcontainer.json:27`, which has no `CLAUDE_CODE_REFRESH` today. `cc-isolated.sh` runs `devcontainer up "${dc[@]}"` (`:984`), where `dc` holds only `--workspace-folder`, `--override-config` and `--id-label`. No `--build-arg` appears in `devcontainer-config/*.sh` (paraphrased — no quote available because the claim covers absence of matching grep results).

**Evidence:** `devcontainer-config/devcontainer.json:24-56`, `devcontainer-config/cc-isolated.sh:927-929`, `:979-991`

---

## Claim 4: "The root-owned file below makes Claude Code refuse every mod except managed and built-in ones"

**Location:** `devcontainer-config/Dockerfile:552`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four planted load paths and the built-in exemption, logged out on 2.1.356 through the stand-in file; does not establish the managed-mod exemption, a logged-in session, synced plugins, or a really root-owned file at the real path.

With the long-id file, all four probe lines end `hooks module left out by cc-plugin-sec-default`. In the same log a built-in reads `plugin.register: cc-plugin-agents-md (builtin, cc-plugin-agents-md@builtin), judged by core alone: admitted`. No managed mod was planted.

**Evidence:** P1: `F/probe1.log`, `F/k-long/`; `devcontainer-config/Dockerfile:565-568`

---

## Claim 5: "works in this file only under the long id. The short id … and a top-level allowManagedModsOnly do nothing here"

**Location:** `devcontainer-config/Dockerfile:554-556`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the long id, short id, both ids and top-level key on 2.1.356; does not establish other versions, where the accepted id may differ.

The script's exits were: long id 0, both ids 0, short id 3, top-level key 3, empty directory 3. In each exit-3 case all four mods loaded. The program's own help text calls the short id "the id every release reads", but for the `prependPlugins` list, not for this file.

**Evidence:** P1: `F/probe1.log`

---

## Claim 6: "a file that `node` cannot read is ignored with only a warning"

**Location:** `devcontainer-config/Dockerfile:560-561`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a mode-000 stand-in holding the correct long-id JSON; does not establish an unreadable parent directory.

All four mods loaded (exit 3). Claude Code's stderr said `Managed settings failed to load; policies from the failed source are NOT in effect: … EACCES: permission denied`. The build check would catch this, because both steps run after `USER node` (`:547`, `:569`).

**Evidence:** P1: `F/probe1.log`; `devcontainer-config/Dockerfile:547`, `:563-570`

---

## Claim 7: "Exit 0 as expected, 2 usage, 3 the opposite, 4 cannot tell" / "21 cases, with a stub `claude`"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:10-13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the case count, the pass result and the exit codes; does not establish that the tests cover every branch.

`bats --count` printed 21, and the run printed `1..21` with 21 `ok`.

**Evidence:** P3: `F/probe3.log`

---

## Claim 8: "521 lines of output, as in the stored run. A diff … showed only the optional installed plugins that were not copied in this time"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored result against the author's saved re-run, compared in full; does not establish a third run of `managed-file.sh`, which I did not start.

Both files have 521 lines. With the optional plugins' names removed as well as times, versions and temp names, the whole diff is empty (`diff exit 0`). That is stronger than the doc's "first 40 lines".

**Evidence:** P4: `F/probe4.log`; `runs/mod-gap-design-2026-12-22/results/managed-file.txt`

---

## Claim 9: "`mod-check-cases.sh`, with the design's sketch and then with the finished script: every case ended with the exit code of the design's table" / "one `sed` address … was changed"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every case of the harness on 2.1.356 for both scripts; does not establish the root-owned file at the real path, as the doc itself says at `:21`.

The sketch's exit codes were identical to the stored ones. The final script's were identical except for the two "user settings undo" cases. My first `sed` edit put those before the config folder existed; with the edit placed after setup they gave 0 and 0, as in the table. The harness address `^cd proj .*` matches one line of the sketch and none of the final script.

**Evidence:** P3: `F/probe3.log`; P4: `F/probe4.log`

---

## Claim 10: The sketch table, eight of its nine rows (all but the failed config write), and the "smaller ones"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:25-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both halves of each row against `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt` and the final script; does not establish that the list of changes is complete.

| Row | Sketch | Now |
|---|---|---|
| Left out plus unknown words | exit 0 | exit 4 |
| Any line containing "left out" | exit 0 | exit 4 |
| SIGSEGV after four refusals | exit 0 | exit 4 |
| SIGINT caught by `claude` | exit 0 | exit 4, `interrupted` |
| Relative `TMPDIR` | temp dir left behind | exit 0, nothing left |
| Forged stderr line and escape byte | printed raw | one line, bytes replaced |
| `timeout` exits 125 | "no verdict" | "claude did not start" |

The other two rows were read in the text. The sketch's messages contain no way forward, and its line 90 says `refused planted mods with no managed file:$out`.

**Evidence:** P2: `F/probe2.log`; `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:57-93`

---

## Claim 11: "A failed write of a config file showed up only as 'no verdict'"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:35`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a blocked write of `installed_plugins.json`; does not establish the wording for a full disk.

The sketch's own message was only "no verdict", but bash also printed its error first: `sk7.sh: line 51: …installed_plugins.json: Is a directory`. Precise version: "the script's own message said only 'no verdict'". The "Now" half is right: the final script said `could not write the probe mods under …`.

**Evidence:** P2: `F/probe2.log`

---

## Claim 12: "A slow machine is the only cause that a retry mends"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the causes the script maps to exit 4; does not establish how often each occurs.

Exit 4 also covers an interrupt (`trap 'unsure "interrupted"' INT TERM HUP`, `scripts/cc-mod-check.sh:57`), an outside kill (`124|137) unsure "out of time after $LIMIT s, or killed…`, `:97`) and a temp dir that could not be made (`:59`). All of these can be transient. Precise version: "the likeliest cause".

**Evidence:** `scripts/cc-mod-check.sh:57-59`, `:95-100`

---

## Claim 13: Invariants, prior failures, bypass families, and what the self-merge floor refuses

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:52-79`, `:91`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited FP entries, the ten families, the `USER node` ending, the unchanged `COPY` lines and the `GATE_CODE` refusal; does not establish the inferred rows (synced plugins, dev-mods), which the doc labels as inferred.

- FP-120, FP-150, FP-162 and FP-168 exist in `docs/failure-patterns.md` with matching symptoms.
- `test/cc-isolated-functions.bats` passes, 213 of 213.
- `GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1064`) contains `^scripts/lib/`, so a self-merge edit to that file is refused.
- The families match the design's table (paraphrased — no quote available because the comparison spans two ten-item lists).

**Evidence:** P5: `F/cif.log`; `docs/failure-patterns.md:262`, `:292`, `:304`, `:310`; `scripts/lib/dev-cycle-read.sh:1064`, `:1096`

---

## Claim 14: "The write guard refuses a Bash command whose text names a managed settings file or a `.claude` path, even when it writes elsewhere"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:72`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which text triggers the guard's Bash refusal; does not establish the web-tainted case.

The guard's rule is narrower: `HARD_FRAG = re.compile(r"\.claude/hooks(/|\b)|\.claude/settings|managed-settings", re.I)` (`hooks/guard-trusted-writes.py:605`), plus some combinations with CLAUDE.md, settings and hooks. A direct probe agreed. Writes elsewhere that named `managed-settings.json` or `~/.claude/hooks/a` were denied. A write naming `~/.claude/skills/a` got no opinion, and neither did a plain `cat` of a managed settings file. Precise version: "a Bash write whose text names a managed settings file or a protected `.claude` path (hooks, settings)".

**Evidence:** `hooks/guard-trusted-writes.py:93-105`, `:605`

---

## Claim 15: Advice for unit 2

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:83-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the script's exits, streams, timing and filtering when run directly; does not establish behaviour through `devcontainer exec`, or a single-byte locale (only C, C.utf8 and POSIX exist here).

- `--control` with the long-id file exits 3.
- A `claude` that ignores TERM under a limit of 2 ended after 7 s, so 60 gives 65.
- SIGTERM sent to bash alone gave exit 4 about 2 s later, once `claude` ended.
- Escape, newline, UTF-8 and C1 bytes all became spaces.
- The launcher does use 3 and 4 for the exit scan: `1) exit 3 ;;` and `*) exit 4 ;;` (`devcontainer-config/cc-isolated.sh:1032-1033`).
- `scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'` (`devcontainer-config/cc-exit-scan.sh:1131`), which leaves such text unchanged.
- bash's own line also appears for other fatal signals (`Segmentation fault`), not only `Killed`.

"Exit 4 with `admitted, did not run` means that a mod got in, so word it like exit 3" is right here, because unit 2 makes only the plain run.

**Evidence:** P2: `F/probe2.log`; P3: `F/fin/results/mod-check-cases.txt`; `devcontainer-config/cc-isolated.sh:1026-1034`

---

## Claim 16: The Q-494 text

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:90`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the description of the current watch entry and of the file the Dockerfile writes; does not establish the proposed in-container observation, which needs a built image.

The entry's condition is `(1) the image build prints "refused all four planted mods"; (2) a logged-in session in that image … logs "left out" for it`, and its interim is `mods still load in cc-isolated, as before` (`docs/working/watching.md`, Q-494). The Dockerfile sets `chmod 0444` as root, as the doc says.

**Evidence:** `docs/working/watching.md:55` (Open section; entry Q-494), `devcontainer-config/Dockerfile:564-568`

---

## Claim 17: "Mods do not load": what stops, what keeps working, how it is checked, what is not covered

**Location:** `guides/devcontainer-setup.md:196-216`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers refusal of the four planted mods (run here), and hooks and skills continuing to work (from the design's stored results and the author's re-run, compared in Claim 8); does not establish hooks in the user's and project's own settings files, which the design calls inferred.

The Dockerfile runs the script with `--control` at `:563` and plain at `:570`, with the file written between them. The design records that "A plugin holding both a module and a skill loses only the module".

**Evidence:** P1: `F/probe1.log`; P4: `F/probe4.log`; `docs/working/research-2026-12-22-mod-gap-design.md`

---

## Claim 18: Exit 3, plain run: "This version does not honour the managed file"

**Location:** `guides/devcontainer-setup.md:398`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the causes that give exit 3 in a plain run; does not dispute the advice not to work around it.

The same line and exit also came from a file `node` could not read, from the short id, from the top-level key, and from no file at all. Each is a fault in the file, not the version. On an unedited Dockerfile the row's cause is the likely one. Precise version: "This version does not honour the managed file, or the file is missing, unreadable to `node`, or misspelled."

**Evidence:** P1: `F/probe1.log`

---

## Claim 19a: "Claude Code let the mod in, and only the mod's own write failed"

**Location:** `guides/devcontainer-setup.md:400`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a renamed write call; does not establish other reasons for a missing marker, such as a `session.start` event that no longer fires.

With `fs.write` renamed, every mod was `admitted, did not run`, and stderr said `session.start hook skipped: threw TypeError: $.fs.writeRenamed is not a function`.

**Evidence:** P3: `F/fin/results/mod-check-cases.txt:36-39`

---

## Claim 19b: Exit 4 with `admitted, did not run`: "Treat it as `LOADED`"

**Location:** `guides/devcontainer-setup.md:400`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the `--control` run, which the row does not exclude; for the plain run the advice is right.

The exit 3 rows name their run; this one does not. `--control` gives the same text: `no file, --control: exit 4 … control: flag(admitted, did not run) …`. In that run admission is the expected result, because no managed file exists yet. The fault is that the probe mods could not write their markers. "Treat it as `LOADED`" sends the reader to the row that says "This version does not honour the managed file", which the control step cannot show.

This is the likely case in an image build. The control runs first (`Dockerfile:563`) and needs every marker, so a changed write call stops the build there and the plain check never runs.

The guide also leaves this case without a fix. `:429` covers only "no mod was admitted", while the repair would be the write call in `plant()`. Fix: limit the row to the plain run, and add one for `--control` saying that the probe mods no longer fit this version.

**Evidence:** P3: `F/fin/results/mod-check-cases.txt:38-39`; `devcontainer-config/Dockerfile:563-570`; `guides/devcontainer-setup.md:396-401`, `:429-430`

---

## Claim 20: The other exit rows (2; 3 with `--control`; 4 otherwise) and "the fix is in `judge()`"

**Location:** `guides/devcontainer-setup.md:397`, `:399`, `:401`, `:429-430`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the messages and causes listed; the exit 4 row does not list a failed temp dir or probe write, or a managed file that does not parse.

A bad argument or time limit gave exit 2 with usage. `--control` with the long-id file gave exit 3 with `refused planted mods`. Missing, stalled, killed and reworded cases gave exit 4. The pattern and the verdict words are both in `judge()` (`scripts/cc-mod-check.sh:110-121`).

**Evidence:** P2: `F/probe2.log`; P3: `F/fin/results/mod-check-cases.txt`; `scripts/cc-mod-check.sh:110-121`

---

## Claim 21: "set `CC_MOD_CHECK_TIMEOUT` (seconds) in front of the script on both `RUN` lines"

**Location:** `guides/devcontainer-setup.md:405-406`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the prefix under `sh` and the Dockerfile test's acceptance of it; does not establish it in a real build.

`sh -c 'CC_MOD_CHECK_TIMEOUT=1 …/cc-mod-check.sh'` gave `out of time after 1 s`. The Dockerfile order test still passed with `CC_MOD_CHECK_TIMEOUT=120` in front of the control step.

**Evidence:** P2: `F/probe2.log`; P4: `F/probe4.log`

---

## Claim 22a: "2.1.316 did not list its plugin"

**Location:** `guides/devcontainer-setup.md:408-409`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the owner's recorded host run; does not establish that an empty list means the option is absent.

The record shows `version: 2.1.316 (Claude Code)` followed by an empty `built-in plugins:` line in both phases.

**Evidence:** `docs/human-author/answers-12-15-26.txt:38-58`

---

## Claim 22b: "Versions before 2.1.328 probably lack the option"

**Location:** `guides/devcontainer-setup.md:408-409`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the source of the 2.1.328 threshold; does not establish when the file route began to work.

2.1.328 is the first changelog mention. The probe doc says that mention "dates the embedding route, probably this flag, not the file route" (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`). So a version after 2.1.328 could also lack the file route. The guide's "probably" is a fair hedge. Settling it needs old versions installed and run.

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`, `:189`

---

## Claim 23: "For 3, 4 and 5, commit the edit (the file needs a `Live-verified:` trailer) and run `./devcontainer-config/install.sh`"

**Location:** `guides/devcontainer-setup.md:423-425`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which steps need the commit and install; the trailer and install facts are right (Claim 24).

Step 1 also edits the Dockerfile (the time limit on both `RUN` lines) and needs the same commit, trailer and install, but the sentence leaves it out. A reader who edits the `RUN` lines and only launches again gets the old installed file. Precise version: "For any edit in 1, 3, 4 and 5". (Step 2's linked section states its own procedure.)

**Evidence:** `guides/devcontainer-setup.md:405-425`, `hooks/live-verify-gate.sh:116`

---

## Claim 24: "installs and blesses it. `cc-isolated --bless` alone would bless the unchanged installed copy" / the refresh procedure's commit and install steps

**Location:** `guides/devcontainer-setup.md:423-425`, `:434-438`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the trailer gate, committed-content install, bless and the rebuild on a changed hash; does not establish the build itself (Claim 2).

- The gate's list includes `Dockerfile|devcontainer\.json` (`hooks/live-verify-gate.sh:116`).
- `install.sh` stages content from HEAD, then runs `CLAUDE_DEVC_CONFIG_DIR="$DEST" "$DEST/cc-isolated.sh" --bless`.
- `--bless` hashes the files in the installed config folder (paraphrased — no quote available because the behaviour spans `bless_manifest` and its helpers).
- The next launch sees a different hash and runs `devcontainer up --remove-existing-container "${dc[@]}"` (`devcontainer-config/cc-isolated.sh:991`).

**Evidence:** `hooks/live-verify-gate.sh:116`, `devcontainer-config/install.sh:622`, `devcontainer-config/cc-isolated.sh:300-334`, `:984-992`

---

## Claim 25: "Undo the edits once a build with a new refresh date passes both check steps on `latest`"

**Location:** `guides/devcontainer-setup.md:425-427`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the order of steps for case 3; does not dispute that the container stays off `latest` until then.

While `CLAUDE_CODE_VERSION` is held, a new refresh date reinstalls the held version: the line installs `@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` (`Dockerfile:419`). So a build on `latest` can only happen after the version edit is undone. Precise version: "To leave the hold, set `CLAUDE_CODE_VERSION` back to `latest` with a new refresh date; keep that if both check steps pass, then drop `DISABLE_AUTOUPDATER`."

**Evidence:** `devcontainer-config/Dockerfile:418-419`, `devcontainer-config/devcontainer.json:29`

---

## Claim 26: "No session starts"

**Location:** `guides/devcontainer-setup.md:388-389`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the launcher's path when `devcontainer up` fails; does not establish the CLI's exit status on a failed build.

The launcher runs under `set -euo pipefail` (`devcontainer-config/cc-isolated.sh:83`), and both `devcontainer up` calls (`:984`, `:991`) are bare commands before `devcontainer exec … claude`. A failure in either ends the script. An older container is reused by the first call, but the hash mismatch leads to the second.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `:984-1022`

---

## Claim 27: "the egress profile and the config hash come *below* every heavy layer in the Dockerfile (only the mod check follows them)"

**Location:** `guides/devcontainer-setup.md:486-496`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers layer order, counting the managed-file step as part of the mod check; does not establish cache sharing by building.

The two values are written in the `RUN` at `Dockerfile:531`. After it come only `USER` lines, the two check steps (`:563`, `:570`) and the step that writes the managed file (`:565`). Elan, the last heavy layer, is at `:473`.

**Evidence:** `devcontainer-config/Dockerfile:473`, `:494-570`

---

## Claim 28: Script header: exit codes, "1 not used, so that an ordinary error cannot pass for a verdict", and where it runs

**Location:** `scripts/cc-mod-check.sh:2-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every explicit exit and a bare host with no managed file; the exit 4 line does not list failures to make the temp dir or write the probe mods, which also exit 4.

The script has only `exit 0`, `2`, `3` and `4`. An ordinary error does give 1: with stdout on `/dev/full` the run ended `echo: write error: No space left on device`, exit 1. On this container, which has no managed file, the plain run gave exit 3 and `--control` gave exit 0.

**Evidence:** P1: `F/probe1.log`; P2: `F/probe2.log`; `scripts/cc-mod-check.sh:30-155`

---

## Claim 29: One log line per mod, and why "left out" is needed

**Location:** `scripts/cc-mod-check.sh:21-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 2.1.356, logged out; does not establish the wording in later versions.

Each real debug log held exactly four `plugin.register: cc-probe-…` lines, all ending `: admitted` or `: hooks module left out by cc-plugin-sec-default`. A stub that did nothing gave exit 4, not a refusal. With the log line renamed, the plain run under the long-id file also gave exit 4.

**Evidence:** P1: `F/probe1.log`; P2: `F/probe2.log`; P3: `F/fin/results/mod-check-cases.txt`

---

## Claim 30: "No key or login is passed on, so no request reaches a model"

**Location:** `scripts/cc-mod-check.sh:26-27`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stripped environment and temp home, with the long-id file; does not establish a host whose own managed settings supply credentials.

The call is `env -i PATH="$PATH" HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG" …` (`:93-94`). Claude Code answered `Not logged in · Please run /login`. With `connect()` made to fail, the result was the same and `connections it tried in that case: 0`.

**Evidence:** P1: `F/probe1.log`; P4: `F/probe4.log`; `scripts/cc-mod-check.sh:89-102`

---

## Claim 31: "limits all claude calls together; a stalled one gets up to 5 seconds more before it is killed"

**Location:** `scripts/cc-mod-check.sh:28-29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `claude` itself; does not establish that child processes of a stalled `claude` are killed, since `timeout --foreground` does not signal them.

With a limit of 3, a 2-second `--version` and then a hang ended at 3 s in total. With a limit of 2 and TERM ignored, the run ended at 7 s.

**Evidence:** P2: `F/probe2.log`

---

## Claim 32: "Bash runs this once the claude call in progress has ended, so nothing is still writing to the temp dir when it goes"

**Location:** `scripts/cc-mod-check.sh:55-56`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers trap timing and writers left after `claude` ends; the real program left none in a normal run, and an interrupted real run was not probed.

The timing half is right: TERM sent to bash alone was acted on only when `claude` ended. "Nothing is still writing" holds for `claude` itself, not for a child that outlives it. A stub that left a background writer made the cleanup miss, and a temp dir stayed behind (`left: tmp.wq6lMQayGZ`; that run ended normally, through the same EXIT cleanup). After a real `--control` run no process was left. Precise version: "so claude is no longer writing".

**Evidence:** P2: `F/probe2.log`; P4: `F/probe4.log`

---

## Claim 33: "Claude's own words, on one line and without control bytes, so that they cannot pass for a line of this script"

**Location:** `scripts/cc-mod-check.sh:86-87`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers stderr and the version text in the C and C.utf8 locales; forged words can still appear in the middle of the script's own line, and a single-byte locale was not available to test.

Stderr holding a newline, an escape sequence, a forged `cc-mod-check: claude 9 refused all four planted mods`, UTF-8 and a C1 byte came out within one script line, every such byte a space. A forged two-line version came out as `claude A`. Every print of claude's text goes through `words()` (`:98`, `:104`, and the `stale=` line).

**Evidence:** P2: `F/probe2.log`; `scripts/cc-mod-check.sh:88`, `:98`, `:104`, `:137`

---

## Claim 34: "--foreground: without it a Ctrl-C at the terminal does not reach claude"

**Location:** `scripts/cc-mod-check.sh:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers process groups, which decide where a terminal sends SIGINT; does not include a real terminal keypress.

Without the option, `timeout`'s child was in its own process group (2103522 against the script's 2070382). With it, the child shared the script's group.

**Evidence:** P2: `F/probe2.log`

---

## Claim 35: "a logged-out session always ends with 1"

**Location:** `scripts/cc-mod-check.sh:106-107`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers three kept runs on 2.1.356 (no file, long id, unreadable file) and two recorded runs on 2.1.316; "always" cannot be shown for other versions, and the script does not depend on it.

Each kept run printed `claude -p -> 1`.

**Evidence:** P1: `F/probe1.log`; `docs/human-author/answers-12-15-26.txt:42`, `:52`

---

## Claim 36: "absolute and without symlinks, as claude will name the project folder"

**Location:** `scripts/cc-mod-check.sh:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a symlinked `TMPDIR` with the real program; does not establish other path oddities.

With a symlinked `TMPDIR`, `--control` passed. With the `pwd -P` line removed, it gave exit 4 with `project(no verdict)`.

**Evidence:** P4: `F/probe4.log`

---

## Claim 37: "writes log lines copied from a real debug log (Claude Code 2.1.354 and 2.1.356 write the same ones…)"

**Location:** `test/scripts/cc-mod-check.bats:7-9`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the stub's three kinds of log line; the difference does not affect any test result.

The verdict lines match the real ones exactly, in both versions' records. The filler line does not. The stub writes `Read hooks.json for plugin %s (enabled=true): %s` with the module's path (`…/hooks/./register.ts`, `:144`), while the real log names `…/flag/hooks/hooks.json`. Precise version: "verdict lines copied from a real debug log", or print the `hooks.json` path.

**Evidence:** P1: `F/k-empty/`; P4: `F/probe4.log`; `test/scripts/cc-mod-check.bats:144-145`

---

## Claim 38: "As strict as the real parser" / "each found the way the real program finds it"

**Location:** `test/scripts/cc-mod-check.bats:66`, `:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers unknown options, missing values, and the conditions the stub puts on the cache and project mods; does not establish equal exit codes (the stub uses 64, the real program 1).

The real program said `error: unknown option '--no-such-flag'` and `error: option '--settings <file-or-json>' argument missing`. It did not load the cache mod when it was not enabled, when its marketplace was unknown, or when it was not listed there. It did not load the project mod without trust. The stub checks the same four conditions, and is stricter in also requiring every option.

**Evidence:** P1: `F/probe1.log`; P4: `F/probe4.log`; `test/scripts/cc-mod-check.bats:66-114`

---

## Claim 39: "Exactly one of each: a second copy could undo the first, or run in the wrong place" (and commit a297e7fe: "The Dockerfile test now refuses a second copy of any mod-check step")

**Location:** `test/scripts/cc-mod-check.bats:413`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers second copies of the control, check and file steps; a second payload step was not tried.

A second verbatim control step, check step or file write failed the test. A second control step in another form, `RUN …/cc-mod-check.sh --control || true`, passed, because the pattern is anchored to the exact line. The remaining good copy still guards the build. Precise version: "exactly one line of each form".

**Evidence:** P4: `F/probe4.log`; `test/scripts/cc-mod-check.bats:407-415`

---

## Claim 40: "Nothing else names the managed settings directory" / "The check is the last instruction"

**Location:** `test/scripts/cc-mod-check.bats:416`, `:424`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers any instruction containing the text `/etc/claude-code`; does not catch one that reaches the directory without naming it, such as `cd /etc` first.

Adding `RUN rm -rf /etc/claude-code` failed the test. The last instruction in the file is the plain check (`Dockerfile:570`).

**Evidence:** P4: `F/probe4.log`; `devcontainer-config/Dockerfile:570`

---

## Claim 41: Commit c819b753: "the design's check sketch was changed in eight places, listed in the research doc"

**Location:** commit c819b753, message body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count at that commit; the rest of both messages matched the diff, apart from Claim 39.

The table had eight rows at that commit. At least two more changes were already there and not listed: exit 125 counted as "did not start", and the version suffix removed. The research doc now names both as "smaller ones" (`:25`), so nothing in the tree needs a change.

**Evidence:** `docs/working/research-2026-12-22-cc-mod-check-build.md:25` (and the same file at c819b753)

---

## Claims Requiring Attention

### Incorrect
- **Claim 19b** (`guides/devcontainer-setup.md:400`): "Treat it as `LOADED`" is wrong for `--control`, where admission is expected and the probe mods are what broke. Limit the row to the plain run, and add a `--control` row that points to the write call in `plant()`.

### Mostly Accurate
- **Claim 23** (`guides/devcontainer-setup.md:423`): step 1's edit also needs the commit, trailer and `install.sh`.
- **Claim 25** (`guides/devcontainer-setup.md:425`): with the version held, no build can run on `latest` until that edit is undone; reorder the instruction.
- **Claim 18** (`guides/devcontainer-setup.md:398`): exit 3 also means a missing, unreadable or misspelled file.
- **Claim 32** (`scripts/cc-mod-check.sh:55`): only `claude` itself is known to have stopped writing, not a child that outlives it.
- **Claim 37** (`test/scripts/cc-mod-check.bats:7`): the "Read hooks.json" filler line names the module, not `hooks.json`.
- **Claim 39** (`test/scripts/cc-mod-check.bats:413`): a second control step in another form passes the test.
- **Claim 11** (`docs/working/research-2026-12-22-cc-mod-check-build.md:35`): bash's own error was also printed.
- **Claim 12** (`docs/working/research-2026-12-22-cc-mod-check-build.md:44`): interrupts, outside kills and temp-dir faults can also clear on a retry.
- **Claim 14** (`docs/working/research-2026-12-22-cc-mod-check-build.md:72`): the guard stops writes naming hooks, settings or managed settings, not every `.claude` path.
- **Claim 41** (commit c819b753): at least two smaller changes were not in the listed eight; the doc now has them.

### Unverifiable
- **Claim 2** (`devcontainer-config/Dockerfile:412`, `guides/devcontainer-setup.md:410`): needs a real Docker build, then one with the version changed.
- **Claim 22b** (`guides/devcontainer-setup.md:408`): needs older Claude Code versions run with the long-id file.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message."
- **Answered:** Every claim group named in the task has a verdict. The script, sketch table, case harness and both bats files were run, not only read.
- **Out of scope:** Code quality, the design's choice of control, unit 2's code, and the earlier review reports.
- **Escalate:** Claim 19b before the merge. Claims 23 and 25 are in the same recovery steps and can be fixed in the same edit. All Docker build behaviour stays unproven until the first image build, as the commits' `Live-verified: no` trailers say.
- **Questions / Decisions:** I did not change `docs/reviews/hallucination-patterns.md`: the rules forbid writes in the worktree, and nothing qualified. The worktree was clean after my runs and no process of mine is left.
