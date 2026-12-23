# Code Fact-Check Report

**Repository:** /workspace (worktree wt-2026-12-22-cc-mod-check-build, branch feat/cc-mod-check)
**Scope:** `git diff main...HEAD`, docs/reviews/ left out
**Checked:** 2026-12-22
**Total claims checked:** 46
**Summary:** 29 verified, 12 mostly accurate, 0 stale, 1 incorrect, 4 unverifiable
**Commit:** 27c2635a
**Replication:** k=3

Merged from the -r1, -r2 and -r3 reports, most severe verdict wins. Each claim's evidence and run names (P1, R1, F, FC1 ...) are those of the report it was carried from, whose header has the table of runs.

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 1): "Covers layer order and Docker's documented ARG cache rule; does not establish an observed build, and the sentence does not say that the whole tail (COPYs, chown step, managed file, both checks) re-runs too." · r3 (its claim 1): "Covers layer order and the use of the argument; does not establish a real cache hit or miss (no Docker), and the per-project tail also re-runs, which any re-bless causes anyway."

Carried from r2, claim 1.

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

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable

**Replicate annotations:** r1 (its claim 6): "Covers that both steps are bare `RUN` commands with nothing masking their status; does not establish an observed stopped build. Execution required, blocked: no Docker." · r3 (its claim 6): "Covers the wiring (two bare `RUN` lines, no `|| true`) and the script's exit codes; does not establish that the image builds or that the root-owned file is honoured."

Carried from r2, claim 2.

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 2): "Covers the two places build args can come from in this repo; does not establish CLI behaviour by running it." · r3 (its claim 2): "Covers how build args reach the build; does not establish devcontainer CLI internals."

Carried from r2, claim 3.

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 3): "Covers four user-tier load paths and the built-in plugins on 2.1.356, logged out, through a stand-in file; does not establish the managed-mod exemption, a root-owned file at the real path, or logged-in-only paths (synced plugins, dev-mods)." · r3 (its claim 3a): "Covers the four planted load paths and the logged-out built-ins; does not establish synced plugins, dev-mods or a logged-in session."

Carried from r2, claim 4.

---

## Claim 5: "… except managed … ones"

**Location:** `devcontainer-config/Dockerfile:552`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only what the program text suggests; does not establish that an organization-managed mod loads under this file.

No run here or in the design planted a managed mod. The program's text fits the claim: `mods are limited to your organization's by policy (allowManagedModsOnly)`. The design's managed case was a SessionStart command hook, which is not a mod. A probe with a managed plugin would settle it. The image ships none, so nothing depends on it today.

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md`, `FC3/../h/long.log:92`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Unverifiable

**Replicate annotations:** r1 (its claim 3): "Covers four user-tier load paths and the built-in plugins on 2.1.356, logged out, through a stand-in file; does not establish the managed-mod exemption, a root-owned file at the real path, or logged-in-only paths (synced plugins, dev-mods)." · r2 (its claim 4): "Covers the four planted load paths and the built-in exemption, logged out on 2.1.356 through the stand-in file; does not establish the managed-mod exemption, a logged-in session, synced plugins, or a really root-owned file at the real path."

Carried from r3, claim 3b.

---

## Claim 6: "works in this file only under the long id. The short id … and a top-level allowManagedModsOnly do nothing here"

**Location:** `devcontainer-config/Dockerfile:554-556`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the long id, short id, both ids and top-level key on 2.1.356; does not establish other versions, where the accepted id may differ.

The script's exits were: long id 0, both ids 0, short id 3, top-level key 3, empty directory 3. In each exit-3 case all four mods loaded. The program's own help text calls the short id "the id every release reads", but for the `prependPlugins` list, not for this file.

**Evidence:** P1: `F/probe1.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 4): "Covers whether either spelling stops the planted mods from a file on 2.1.356; does not establish other versions or the launch flag, where the short id does work." · r3 (its claim 4): "Covers 2.1.356 through a node-owned stand-in; does not establish root ownership at the real path or other versions."

Carried from r2, claim 5.

---

## Claim 7: "a file that `node` cannot read is ignored with only a warning"

**Location:** `devcontainer-config/Dockerfile:560-561`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a mode-000 stand-in holding the correct long-id JSON; does not establish an unreadable parent directory.

All four mods loaded (exit 3). Claude Code's stderr said `Managed settings failed to load; policies from the failed source are NOT in effect: … EACCES: permission denied`. The build check would catch this, because both steps run after `USER node` (`:547`, `:569`).

**Evidence:** P1: `F/probe1.log`; `devcontainer-config/Dockerfile:547`, `:563-570`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 5): "Covers a mode-000 stand-in on 2.1.356; does not establish that the check shows that warning, and it does not (see claim 17)." · r3 (its claim 5): "Covers a mode-000 stand-in, from the captured output of the author's 2.1.356 re-run; does not rest on a run of my own, because the write guard refused the command that would have made the unreadable copy."

Carried from r2, claim 6.

---

## Claim 8: "Exit 0 as expected, 2 usage, 3 the opposite, 4 cannot tell" / "21 cases, with a stub `claude`"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:10-13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the case count, the pass result and the exit codes; does not establish that the tests cover every branch.

`bats --count` printed 21, and the run printed `1..21` with 21 `ok`.

**Evidence:** P3: `F/probe3.log`

**Replicate verdicts:** r1=— · r2=Verified · r3=Verified

**Replicate annotations:** r3 (its claim 7): "Covers the count and a pass at HEAD; does not establish coverage quality."

Carried from r2, claim 7.

---

## Claim 9: "521 lines of output, as in the stored run. A diff … showed only the optional installed plugins that were not copied in this time"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored result against the author's saved re-run, compared in full; does not establish a third run of `managed-file.sh`, which I did not start.

Both files have 521 lines. With the optional plugins' names removed as well as times, versions and temp names, the whole diff is empty (`diff exit 0`). That is stronger than the doc's "first 40 lines".

**Evidence:** P4: `F/probe4.log`; `runs/mod-gap-design-2026-12-22/results/managed-file.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 7): "Covers the stored outputs, my own re-run of nine file/no-file cases, and the harness diff; does not establish the separate sketch run, whose output is not kept, or a re-run of `managed-file.sh` by me." · r3 (its claim 8): "Covers the 33 labelled cases for both scripts on 2.1.356; does not establish anything about the real `/etc` path."

Carried from r2, claim 8.

---

## Claim 10: "`mod-check-cases.sh`, with the design's sketch and then with the finished script: every case ended with the exit code of the design's table" / "one `sed` address … was changed"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every case of the harness on 2.1.356 for both scripts; does not establish the root-owned file at the real path, as the doc itself says at `:21`.

The sketch's exit codes were identical to the stored ones. The final script's were identical except for the two "user settings undo" cases. My first `sed` edit put those before the config folder existed; with the edit placed after setup they gave 0 and 0, as in the table. The harness address `^cd proj .*` matches one line of the sketch and none of the final script.

**Evidence:** P3: `F/probe3.log`; P4: `F/probe4.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 7): "Covers the stored outputs, my own re-run of nine file/no-file cases, and the harness diff; does not establish the separate sketch run, whose output is not kept, or a re-run of `managed-file.sh` by me." · r3 (its claim 8): "Covers the 33 labelled cases for both scripts on 2.1.356; does not establish anything about the real `/etc` path."

Carried from r2, claim 9.

---

## Claim 11: The sketch table, eight of its nine rows (all but the failed config write), and the "smaller ones"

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 8): "Covers both halves of all nine rows; does not establish the word "only" in the config-write row: bash's own redirection error would also reach stderr in the sketch." · r3 (its claim 9): "Covers every row; the failed-write and "no way forward" rows were checked by reading only, and the table does not claim to list every change."

Carried from r2, claim 10.

---

## Claim 12: "A failed write of a config file showed up only as 'no verdict'"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:35`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a blocked write of `installed_plugins.json`; does not establish the wording for a full disk.

The sketch's own message was only "no verdict", but bash also printed its error first: `sk7.sh: line 51: …installed_plugins.json: Is a directory`. Precise version: "the script's own message said only 'no verdict'". The "Now" half is right: the final script said `could not write the probe mods under …`.

**Evidence:** P2: `F/probe2.log`

**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)

**Replicate annotations:** r1 (its claim 8): "Covers both halves of all nine rows; does not establish the word "only" in the config-write row: bash's own redirection error would also reach stderr in the sketch." · r3 (its claim 9): "Covers every row; the failed-write and "no way forward" rows were checked by reading only, and the table does not claim to list every change."

Carried from r2, claim 11.

---

## Claim 13: "A slow machine is the only cause that a retry mends"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the causes the script maps to exit 4; does not establish how often each occurs.

Exit 4 also covers an interrupt (`trap 'unsure "interrupted"' INT TERM HUP`, `scripts/cc-mod-check.sh:57`), an outside kill (`124|137) unsure "out of time after $LIMIT s, or killed…`, `:97`) and a temp dir that could not be made (`:59`). All of these can be transient. Precise version: "the likeliest cause".

**Evidence:** `scripts/cc-mod-check.sh:57-59`, `:95-100`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate

**Replicate annotations:** r1 (its claim 10): "Covers the script's exit-4 causes; does not establish how often each occurs." · r3 (its claim 10): "Covers the causes that reach exit 4; does not judge the retry advice, which holds."

Carried from r2, claim 12.

---

## Claim 14: Invariants, prior failures, bypass families, and what the self-merge floor refuses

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 13): "Covers the four FP entries, untrappable SIGINT and the invariants; does not establish that bats itself starts tests with SIGINT ignored, or a fresh run of `cc-isolated-functions.bats` by me." · r3 (its claim 11): "Covers the diff and the author's stored bats log; I did not re-run `cc-isolated-functions.bats`."

Carried from r2, claim 13.

---

## Claim 15: "The write guard refuses a Bash command whose text names a managed settings file or a `.claude` path, even when it writes elsewhere"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:72`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which text triggers the guard's Bash refusal; does not establish the web-tainted case.

The guard's rule is narrower: `HARD_FRAG = re.compile(r"\.claude/hooks(/|\b)|\.claude/settings|managed-settings", re.I)` (`hooks/guard-trusted-writes.py:605`), plus some combinations with CLAUDE.md, settings and hooks. A direct probe agreed. Writes elsewhere that named `managed-settings.json` or `~/.claude/hooks/a` were denied. A write naming `~/.claude/skills/a` got no opinion, and neither did a plain `cat` of a managed settings file. Precise version: "a Bash write whose text names a managed settings file or a protected `.claude` path (hooks, settings)".

**Evidence:** `hooks/guard-trusted-writes.py:93-105`, `:605`

**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection

**Replicate annotations:** none

Carried from r2, claim 14.

---

## Claim 16: Advice for unit 2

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 11): "Covers each listed fact; does not establish timing through `devcontainer exec`, and `mkdir`, `mktemp` or bash can print other stderr lines before the finding when a write fails." · r3 (its claim 13): "Covers each sub-bullet against the script and today's launcher; does not establish behaviour through `devcontainer exec`."

Carried from r2, claim 15.

---

## Claim 17: The Q-494 text

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:90`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the description of the current watch entry and of the file the Dockerfile writes; does not establish the proposed in-container observation, which needs a built image.

The entry's condition is `(1) the image build prints "refused all four planted mods"; (2) a logged-in session in that image … logs "left out" for it`, and its interim is `mods still load in cc-isolated, as before` (`docs/working/watching.md`, Q-494). The Dockerfile sets `chmod 0444` as root, as the doc says.

**Evidence:** `docs/working/watching.md:55` (Open section; entry Q-494), `devcontainer-config/Dockerfile:564-568`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 12): "Covers the watch's present text and the proposed equal observation; does not establish that a real image passes it." · r3 (its claim 14): "Covers the match with the watch's text and with what the script and Dockerfile produce; an in-container run tests the version running then, which may have updated past the image's."

Carried from r2, claim 16.

---

## Claim 18: "Mods do not load": what stops, what keeps working, how it is checked, what is not covered

**Location:** `guides/devcontainer-setup.md:196-216`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers refusal of the four planted mods (run here), and hooks and skills continuing to work (from the design's stored results and the author's re-run, compared in Claim 8); does not establish hooks in the user's and project's own settings files, which the design calls inferred.

The Dockerfile runs the script with `--control` at `:563` and plain at `:570`, with the file written between them. The design records that "A plugin holding both a module and a skill loses only the module".

**Evidence:** P1: `F/probe1.log`; P4: `F/probe4.log`; `docs/working/research-2026-12-22-mod-gap-design.md`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 15): "Covers the design's stored measurements and the Dockerfile steps; does not establish that hooks from the user's or project's own settings files keep running, which the design marks as inferred." · r3 (its claim 16): "Covers the measured logged-out paths, from captured harness output; does not establish hooks in the user's or project's own settings files (the design calls that inferred), a logged-in session, or a built image (Claim 6)."

Carried from r2, claim 17.

---

## Claim 19: Exit 3, plain run: "This version does not honour the managed file"

**Location:** `guides/devcontainer-setup.md:398`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the causes that give exit 3 in a plain run; does not dispute the advice not to work around it.

The same line and exit also came from a file `node` could not read, from the short id, from the top-level key, and from no file at all. Each is a fault in the file, not the version. On an unedited Dockerfile the row's cause is the likely one. Precise version: "This version does not honour the managed file, or the file is missing, unreadable to `node`, or misspelled."

**Evidence:** P1: `F/probe1.log`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified

**Replicate annotations:** r1 (its claim 17): "Covers the causes of exit 3 in a plain run; does not establish which cause is likeliest in a real build." · r3 (its claim 17): "Covers codes, quoted words and meanings during an image build; an exit 3 outside a build can also mean that no file is present, as on a bare host."

Carried from r2, claim 18.

---

## Claim 20: "4, with `admitted, did not run` … Treat it as `LOADED`: Claude Code let the mod in, and only the mod's own write failed."

**Location:** `guides/devcontainer-setup.md:400`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the script knows when it prints this; does not dispute "treat it as LOADED" for the plain run.

The mod was let in, so the advice holds. "Only the mod's own write failed" is narrower than the evidence. The script prints this for an `admitted` line and no marker: `admitted) odd+=" $m(admitted, did not run)"`. That also fits a session that ended before the mod's `session.start` hook ran. R1's stub case "all admitted, no marker" gets this text with no write attempted. The row also covers `--control`, where loading is the wanted result and "treat it as `LOADED`" does not explain the failure. Precise version: "Claude Code let the mod in, but the mod left no marker (its hook did not run, or its write failed). In the plain run, treat it as `LOADED`."

**Evidence:** `scripts/cc-mod-check.sh:122-136`, `FC3/run/results/mod-check-cases.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate

**Replicate annotations:** r1 (its claim 18a): "Covers the plain run, where admission means the file did not stop the mod; does not establish that the failed write is always the reason: a session that ended before `session.start` would look the same." · r2 (its claim 19a): "Covers a renamed write call; does not establish other reasons for a missing marker, such as a `session.start` event that no longer fires."

Carried from r3, claim 18.

---

## Claim 21: Exit 4 with `admitted, did not run`: "Treat it as `LOADED`"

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

**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Mostly accurate (compound)

**Replicate annotations:** r1 (its claim 18b): "Covers the control step printing this text; does not establish how likely such a change in Claude Code is." · r3 (its claim 18): "Covers what the script knows when it prints this; does not dispute "treat it as LOADED" for the plain run."

Carried from r2, claim 19b.

---

## Claim 22: The other exit rows (2; 3 with `--control`; 4 otherwise) and "the fix is in `judge()`"

**Location:** `guides/devcontainer-setup.md:397`, `:399`, `:401`, `:429-430`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the messages and causes listed; the exit 4 row does not list a failed temp dir or probe write, or a managed file that does not parse.

A bad argument or time limit gave exit 2 with usage. `--control` with the long-id file gave exit 3 with `refused planted mods`. Missing, stalled, killed and reworded cases gave exit 4. The pattern and the verdict words are both in `judge()` (`scripts/cc-mod-check.sh:110-121`).

**Evidence:** P2: `F/probe2.log`; P3: `F/fin/results/mod-check-cases.txt`; `scripts/cc-mod-check.sh:110-121`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 16): "Covers these three rows; does not establish the other two (claims 17 and 18)." · r3 (its claim 17): "Covers codes, quoted words and meanings during an image build; an exit 3 outside a build can also mean that no file is present, as on a bare host."

Carried from r2, claim 20.

---

## Claim 23: "set `CC_MOD_CHECK_TIMEOUT` (seconds) in front of the script on both `RUN` lines"

**Location:** `guides/devcontainer-setup.md:405-406`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the prefix under `sh` and the Dockerfile test's acceptance of it; does not establish it in a real build.

`sh -c 'CC_MOD_CHECK_TIMEOUT=1 …/cc-mod-check.sh'` gave `out of time after 1 s`. The Dockerfile order test still passed with `CC_MOD_CHECK_TIMEOUT=120` in front of the control step.

**Evidence:** P2: `F/probe2.log`; P4: `F/probe4.log`

**Replicate verdicts:** r1=Verified (part of its claim 19) · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 19): "Covers what the step-1 edit needs to take effect; does not establish an observed build with a longer limit." · r3 (its claim 20): "Covers where each setting goes and what it feeds; does not establish real cache behaviour (no Docker) or that a held version passes in an image."

Carried from r2, claim 21.

---

## Claim 24: "2.1.316 did not list its plugin"

**Location:** `guides/devcontainer-setup.md:408-409`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the owner's recorded host run; does not establish that an empty list means the option is absent.

The record shows `version: 2.1.316 (Claude Code)` followed by an empty `built-in plugins:` line in both phases.

**Evidence:** `docs/human-author/answers-12-15-26.txt:38-58`

**Replicate verdicts:** r1=Verified (part of its claim 20) · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 20): "Covers the repo's evidence; does not establish the long id's behaviour on any version before 2.1.354." · r3 (its claim 19): "Covers the repo's records; does not establish which version first honours the option in a file."

Carried from r2, claim 22a.

---

## Claim 25: "Versions before 2.1.328 probably lack the option"

**Location:** `guides/devcontainer-setup.md:408-409`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the source of the 2.1.328 threshold; does not establish when the file route began to work.

2.1.328 is the first changelog mention. The probe doc says that mention "dates the embedding route, probably this flag, not the file route" (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`). So a version after 2.1.328 could also lack the file route. The guide's "probably" is a fair hedge. Settling it needs old versions installed and run.

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`, `:189`

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Verified

**Replicate annotations:** r1 (its claim 20): "Covers the repo's evidence; does not establish the long id's behaviour on any version before 2.1.354." · r3 (its claim 19): "Covers the repo's records; does not establish which version first honours the option in a file."

Carried from r2, claim 22b.

---

## Claim 26: "For 3, 4 and 5, commit the edit (the file needs a `Live-verified:` trailer) and run `./devcontainer-config/install.sh`"

**Location:** `guides/devcontainer-setup.md:423-425`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which steps need the commit and install; the trailer and install facts are right (Claim 24).

Step 1 also edits the Dockerfile (the time limit on both `RUN` lines) and needs the same commit, trailer and install, but the sentence leaves it out. A reader who edits the `RUN` lines and only launches again gets the old installed file. Precise version: "For any edit in 1, 3, 4 and 5". (Step 2's linked section states its own procedure.)

**Evidence:** `guides/devcontainer-setup.md:405-425`, `hooks/live-verify-gate.sh:116`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate

**Replicate annotations:** r1 (its claim 19): "Covers what the step-1 edit needs to take effect; does not establish an observed build with a longer limit." · r3 (its claim 21): "Covers the trailer rule, commit-only staging, and `install.sh` against `--bless`; does not establish a host run of either command."

Carried from r2, claim 23.

---

## Claim 27: "installs and blesses it. `cc-isolated --bless` alone would bless the unchanged installed copy" / the refresh procedure's commit and install steps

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 22): "Covers cache inputs, the trailer rule and the two bless routes; does not establish a real recovery run on a host." · r3 (its claim 22): "Covers the path from edit to rebuild; does not establish a real build."

Carried from r2, claim 24.

---

## Claim 28: "Undo the edits once a build with a new refresh date passes both check steps on `latest`"

**Location:** `guides/devcontainer-setup.md:425-427`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the order of steps for case 3; does not dispute that the container stays off `latest` until then.

While `CLAUDE_CODE_VERSION` is held, a new refresh date reinstalls the held version: the line installs `@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` (`Dockerfile:419`). So a build on `latest` can only happen after the version edit is undone. Precise version: "To leave the hold, set `CLAUDE_CODE_VERSION` back to `latest` with a new refresh date; keep that if both check steps pass, then drop `DISABLE_AUTOUPDATER`."

**Evidence:** `devcontainer-config/Dockerfile:418-419`, `devcontainer-config/devcontainer.json:29`

**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate

**Replicate annotations:** r3 (its claim 21): "Covers the trailer rule, commit-only staging, and `install.sh` against `--bless`; does not establish a host run of either command."

Carried from r2, claim 25.

---

## Claim 29: "No session starts"

**Location:** `guides/devcontainer-setup.md:388-389`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the launcher's path when `devcontainer up` fails; does not establish the CLI's exit status on a failed build.

The launcher runs under `set -euo pipefail` (`devcontainer-config/cc-isolated.sh:83`), and both `devcontainer up` calls (`:984`, `:991`) are bare commands before `devcontainer exec … claude`. A failure in either ends the script. An older container is reused by the first call, but the hash mismatch leads to the second.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `:984-1022`

**Replicate verdicts:** r1=— · r2=Verified · r3=Verified

**Replicate annotations:** r3 (its claim 23): "Covers the order of the step that writes the two values, and the launcher stopping on a failed `devcontainer up`; "the mod check" here includes the step that writes the managed file."

Carried from r2, claim 26.

---

## Claim 30: "the egress profile and the config hash come *below* every heavy layer in the Dockerfile (only the mod check follows them)"

**Location:** `guides/devcontainer-setup.md:486-496`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers layer order, counting the managed-file step as part of the mod check; does not establish cache sharing by building.

The two values are written in the `RUN` at `Dockerfile:531`. After it come only `USER` lines, the two check steps (`:563`, `:570`) and the step that writes the managed file (`:565`). Elan, the last heavy layer, is at `:473`.

**Evidence:** `devcontainer-config/Dockerfile:473`, `:494-570`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 25): "Covers layer order, reading "the mod check" as its two checks plus the managed-file step; does not establish an observed cache hit." · r3 (its claim 23): "Covers the order of the step that writes the two values, and the launcher stopping on a failed `devcontainer up`; "the mod check" here includes the step that writes the managed file."

Carried from r2, claim 27.

---

## Claim 31: Script header: exit codes, "1 not used, so that an ordinary error cannot pass for a verdict", and where it runs

**Location:** `scripts/cc-mod-check.sh:2-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every explicit exit and a bare host with no managed file; the exit 4 line does not list failures to make the temp dir or write the probe mods, which also exit 4.

The script has only `exit 0`, `2`, `3` and `4`. An ordinary error does give 1: with stdout on `/dev/full` the run ended `echo: write error: No space left on device`, exit 1. On this container, which has no managed file, the plain run gave exit 3 and `--control` gave exit 0.

**Evidence:** P1: `F/probe1.log`; P2: `F/probe2.log`; `scripts/cc-mod-check.sh:30-155`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 26): "Covers every explicit exit and the tested paths; does not establish the status when the last `echo` cannot write to stdout, which would be bash's own 1." · r3 (its claim 24): "Covers every documented code, and that no path chooses 1; an ordinary error can still end the script with 1, which is what the comment allows for."

Carried from r2, claim 28.

---

## Claim 32: One log line per mod, and why "left out" is needed

**Location:** `scripts/cc-mod-check.sh:21-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 2.1.356, logged out; does not establish the wording in later versions.

Each real debug log held exactly four `plugin.register: cc-probe-…` lines, all ending `: admitted` or `: hooks module left out by cc-plugin-sec-default`. A stub that did nothing gave exit 4, not a refusal. With the log line renamed, the plain run under the long-id file also gave exit 4.

**Evidence:** P1: `F/probe1.log`; P2: `F/probe2.log`; P3: `F/fin/results/mod-check-cases.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 27): "Covers refused mods and the control; does not establish "cannot tell" for a plain run where mods load: a marker still gives exit 3 after a rewording, as bats test 11 pins." · r3 (its claim 25): "Covers the plain run with refused mods, and `--control`; when the line is reworded and a mod did run, the plain run says `LOADED` (exit 3), not "cannot tell"."

Carried from r2, claim 29.

---

## Claim 33: "No key or login is passed on, so no request reaches a model"

**Location:** `scripts/cc-mod-check.sh:26-27`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stripped environment and temp home, with the long-id file; does not establish a host whose own managed settings supply credentials.

The call is `env -i PATH="$PATH" HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG" …` (`:93-94`). Claude Code answered `Not logged in · Please run /login`. With `connect()` made to fail, the result was the same and `connections it tried in that case: 0`.

**Evidence:** P1: `F/probe1.log`; P4: `F/probe4.log`; `scripts/cc-mod-check.sh:89-102`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 28): "Covers the environment and the measured absence of IP connections on 2.1.356; does not establish that later versions make no other network call." · r3 (its claim 26): "Covers the clean environment, traced connections, and the shared deadline; does not cover child processes of `claude`, which `--foreground` leaves un-timed."

Carried from r2, claim 30.

---

## Claim 34: "limits all claude calls together; a stalled one gets up to 5 seconds more before it is killed"

**Location:** `scripts/cc-mod-check.sh:28-29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `claude` itself; does not establish that child processes of a stalled `claude` are killed, since `timeout --foreground` does not signal them.

With a limit of 3, a 2-second `--version` and then a hang ended at 3 s in total. With a limit of 2 and TERM ignored, the run ended at 7 s.

**Evidence:** P2: `F/probe2.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 29): "Covers the shared deadline and the grace period to whole-second precision; does not establish anything about child processes claude leaves behind." · r3 (its claim 26): "Covers the clean environment, traced connections, and the shared deadline; does not cover child processes of `claude`, which `--foreground` leaves un-timed."

Carried from r2, claim 31.

---

## Claim 35: "Bash runs this once the claude call in progress has ended, so nothing is still writing to the temp dir when it goes"

**Location:** `scripts/cc-mod-check.sh:55-56`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers trap timing and writers left after `claude` ends; the real program left none in a normal run, and an interrupted real run was not probed.

The timing half is right: TERM sent to bash alone was acted on only when `claude` ended. "Nothing is still writing" holds for `claude` itself, not for a child that outlives it. A stub that left a background writer made the cleanup miss, and a temp dir stayed behind (`left: tmp.wq6lMQayGZ`; that run ended normally, through the same EXIT cleanup). After a real `--control` run no process was left. Precise version: "so claude is no longer writing".

**Evidence:** P2: `F/probe2.log`; P4: `F/probe4.log`

**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified

**Replicate annotations:** r1 (its claim 30): "Covers claude itself; does not establish that no background child of claude outlives it." · r3 (its claim 27): "Covers `claude` itself; does not establish that a background child of `claude` has also ended, since `timeout --foreground` signals only the command."

Carried from r2, claim 32.

---

## Claim 36: "Claude's own words, on one line and without control bytes, so that they cannot pass for a line of this script"

**Location:** `scripts/cc-mod-check.sh:86-87`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers stderr and the version text in the C and C.utf8 locales; forged words can still appear in the middle of the script's own line, and a single-byte locale was not available to test.

Stderr holding a newline, an escape sequence, a forged `cc-mod-check: claude 9 refused all four planted mods`, UTF-8 and a C1 byte came out within one script line, every such byte a space. A forged two-line version came out as `claude A`. Every print of claude's text goes through `words()` (`:98`, `:104`, and the `stale=` line).

**Evidence:** P2: `F/probe2.log`; `scripts/cc-mod-check.sh:88`, `:98`, `:104`, `:137`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 31): "Covers all four places claude's output is printed; does not establish that the text cannot imitate the script mid-line, or cover the raw `$1` and `$LIMIT` in usage messages, which come from the caller." · r3 (its claim 28): "Covers all three uses (`:98`, `:104`, `:137`), the only places `claude`'s text is printed; the words can still appear mid-line, so a caller that searches the text rather than the exit code could be fooled."

Carried from r2, claim 33.

---

## Claim 37: "--foreground: without it a Ctrl-C at the terminal does not reach claude"

**Location:** `scripts/cc-mod-check.sh:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers process groups, which decide where a terminal sends SIGINT; does not include a real terminal keypress.

Without the option, `timeout`'s child was in its own process group (2103522 against the script's 2070382). With it, the child shared the script's group.

**Evidence:** P2: `F/probe2.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 32): "Covers process groups and a SIGINT sent to the group; does not establish it at a real terminal." · r3 (its claim 29): "Covers GNU `timeout` under a real pty with a stub child; the real `claude` was not interrupted this way."

Carried from r2, claim 34.

---

## Claim 38: "a logged-out session always ends with 1"

**Location:** `scripts/cc-mod-check.sh:106-107`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers three kept runs on 2.1.356 (no file, long id, unreadable file) and two recorded runs on 2.1.316; "always" cannot be shown for other versions, and the script does not depend on it.

Each kept run printed `claude -p -> 1`.

**Evidence:** P1: `F/probe1.log`; `docs/human-author/answers-12-15-26.txt:42`, `:52`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 33): "Covers four stand-in cases on 2.1.356; does not establish other versions, and nothing depends on it." · r3 (its claim 30): "Covers 2.1.356 in four settings (no file, long id, short id, malformed file); "always" is not established for other versions, and nothing depends on it."

Carried from r2, claim 35.

---

## Claim 39: "absolute and without symlinks, as claude will name the project folder"

**Location:** `scripts/cc-mod-check.sh:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a symlinked `TMPDIR` with the real program; does not establish other path oddities.

With a symlinked `TMPDIR`, `--control` passed. With the `pwd -P` line removed, it gave exit 4 with `project(no verdict)`.

**Evidence:** P4: `F/probe4.log`

**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection

**Replicate annotations:** none

Carried from r2, claim 36.

---

## Claim 40: "writes log lines copied from a real debug log (Claude Code 2.1.354 and 2.1.356 write the same ones…)"

**Location:** `test/scripts/cc-mod-check.bats:7-9`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the stub's three kinds of log line; the difference does not affect any test result.

The verdict lines match the real ones exactly, in both versions' records. The filler line does not. The stub writes `Read hooks.json for plugin %s (enabled=true): %s` with the module's path (`…/hooks/./register.ts`, `:144`), while the real log names `…/flag/hooks/hooks.json`. Precise version: "verdict lines copied from a real debug log", or print the `hooks.json` path.

**Evidence:** P1: `F/k-empty/`; P4: `F/probe4.log`; `test/scripts/cc-mod-check.bats:144-145`

**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified

**Replicate annotations:** r1 (its claim 34): "Covers the two verdict lines and the four folders; does not establish that the real program consults every file the stub reads, and the stub's "Read hooks.json" filler line names the module where the real line names `hooks.json` (the script never reads it)." · r3 (its claim 31): "Covers the two verdict lines, the two named parser errors and the `PATH`; the `deferred` line is invented on purpose for the unknown-words case, and the stub's file lookups were compared by reading only."

Carried from r2, claim 37.

---

## Claim 41: "As strict as the real parser" / "each found the way the real program finds it"

**Location:** `test/scripts/cc-mod-check.bats:66`, `:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers unknown options, missing values, and the conditions the stub puts on the cache and project mods; does not establish equal exit codes (the stub uses 64, the real program 1).

The real program said `error: unknown option '--no-such-flag'` and `error: option '--settings <file-or-json>' argument missing`. It did not load the cache mod when it was not enabled, when its marketplace was unknown, or when it was not listed there. It did not load the project mod without trust. The stub checks the same four conditions, and is stricter in also requiring every option.

**Evidence:** P1: `F/probe1.log`; P4: `F/probe4.log`; `test/scripts/cc-mod-check.bats:66-114`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 35): "Covers unknown options and missing values for the four value-taking options; does not establish validation of the values themselves." · r3 (its claim 31): "Covers the two verdict lines, the two named parser errors and the `PATH`; the `deferred` line is invented on purpose for the unknown-words case, and the stub's file lookups were compared by reading only."

Carried from r2, claim 38.

---

## Claim 42: "Exactly one of each: a second copy could undo the first, or run in the wrong place" (and commit a297e7fe: "The Dockerfile test now refuses a second copy of any mod-check step")

**Location:** `test/scripts/cc-mod-check.bats:413`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers second copies of the control, check and file steps; a second payload step was not tried.

A second verbatim control step, check step or file write failed the test. A second control step in another form, `RUN …/cc-mod-check.sh --control || true`, passed, because the pattern is anchored to the exact line. The remaining good copy still guards the build. Precise version: "exactly one line of each form".

**Evidence:** P4: `F/probe4.log`; `test/scripts/cc-mod-check.bats:407-415`

**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified

**Replicate annotations:** r1 (its claim 36): "Covers Dockerfile instructions with comments removed; does not establish that a file inside a COPY source, or a path built from a variable, leaves the directory alone." · r3 (its claim 32): "Covers exact second copies of the control, file and check steps; a call written another way (for example `RUN bash …/cc-mod-check.sh`) in mid-file is not matched by these patterns."

Carried from r2, claim 39.

---

## Claim 43: "Nothing else names the managed settings directory" / "The check is the last instruction"

**Location:** `test/scripts/cc-mod-check.bats:416`, `:424`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers any instruction containing the text `/etc/claude-code`; does not catch one that reaches the directory without naming it, such as `cd /etc` first.

Adding `RUN rm -rf /etc/claude-code` failed the test. The last instruction in the file is the plain check (`Dockerfile:570`).

**Evidence:** P4: `F/probe4.log`; `devcontainer-config/Dockerfile:570`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1 (its claim 36): "Covers Dockerfile instructions with comments removed; does not establish that a file inside a COPY source, or a path built from a variable, leaves the directory alone." · r3 (its claim 32): "Covers exact second copies of the control, file and check steps; a call written another way (for example `RUN bash …/cc-mod-check.sh`) in mid-file is not matched by these patterns."

Carried from r2, claim 40.

---

## Claim 44: Commit c819b753: "the design's check sketch was changed in eight places, listed in the research doc"

**Location:** commit c819b753, message body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count at that commit; the rest of both messages matched the diff, apart from Claim 39.

The table had eight rows at that commit. At least two more changes were already there and not listed: exit 125 counted as "did not start", and the version suffix removed. The research doc now names both as "smaller ones" (`:25`), so nothing in the tree needs a change.

**Evidence:** `docs/working/research-2026-12-22-cc-mod-check-build.md:25` (and the same file at c819b753)

**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified

**Replicate annotations:** r1 (its claim 37): "Covers the statements about content; does not establish anything about a live image, which the `Live-verified: no` trailers say plainly." · r3 (its claim 33): "Covers the counts and summaries at each commit; the build behaviour they describe is Claim 6."

Carried from r2, claim 41.

---

## Claim 45: "The script arrives with the per-project payload layer, so each project's rebuild repeats the check (about a second here)."

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:43`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which build args vary between projects, and the run time; does not establish cache reuse by an observed build.

The steps do sit in the tail. But only `CC_EGRESS_PROFILE` varies between projects: "CC_EGRESS_PROFILE is the only build arg that varies between projects" (`devcontainer-config/Dockerfile:490`). `CC_CONFIG_HASH` is one hash of the manifest (`sha256sum < "$m" | cut -c1-16`, `devcontainer-config/cc-isolated.sh:109`). Two projects with the same profile and blessed config have identical inputs, so the second can reuse the cached check layers.

Precise version: the check repeats once per egress profile and blessed config. "About a second" holds: the untraced R1 run printed `(1 s)`.

**Evidence:** `devcontainer-config/Dockerfile:489-500`, `devcontainer-config/cc-isolated.sh:105-110`, `FC1/run1.out`

**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection

**Replicate annotations:** none

Carried from r1, claim 9.

---

## Claim 46: "This build is slow: the version is an input to every layer, so the Android, Rust and .NET ones are built again too."

**Location:** `guides/devcontainer-setup.md:411-415`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every layer after the base image by Docker's documented ARG rule; does not establish build time or that `DISABLE_AUTOUPDATER` stops updates in a real container.

`ARG CLAUDE_CODE_VERSION=latest` is at `:19`, before the first `RUN` (`:22`). RUN steps after an ARG take it as an implicit input ([Dockerfile reference](https://docs.docker.com/reference/dockerfile/)). The build arg and `containerEnv` are both in `devcontainer.json`, as the step says.

**Evidence:** `devcontainer-config/Dockerfile:14-22`, `devcontainer-config/devcontainer.json`

**Replicate verdicts:** r1=Verified · r2=Unverifiable (compound) · r3=Verified

**Replicate annotations:** r2 (its claim 2): "Covers consistency with the file and the Docker docs as reported by a search; does not establish that any image was built, cached or refused." · r3 (its claim 20): "Covers where each setting goes and what it feeds; does not establish real cache behaviour (no Docker) or that a held version passes in an image."

Carried from r1, claim 21.

---

## Claims Requiring Attention

### Incorrect
- **Claim 21** (`guides/devcontainer-setup.md:400`): Exit 4 with `admitted, did not run`: "Treat it as `LOADED`"

### Stale
None.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-22-cc-mod-check-build.md:35`): "A failed write of a config file showed up only as 'no verdict'"
- **Claim 13** (`docs/working/research-2026-12-22-cc-mod-check-build.md:44`): "A slow machine is the only cause that a retry mends"
- **Claim 15** (`docs/working/research-2026-12-22-cc-mod-check-build.md:72`): "The write guard refuses a Bash command whose text names a managed settings file or a `.claude` path, even when it writes elsewhere"
- **Claim 19** (`guides/devcontainer-setup.md:398`): Exit 3, plain run: "This version does not honour the managed file"
- **Claim 20** (`guides/devcontainer-setup.md:400`): "4, with `admitted, did not run` … Treat it as `LOADED`: Claude Code let the mod in, and only the mod's own write failed."
- **Claim 26** (`guides/devcontainer-setup.md:423-425`): "For 3, 4 and 5, commit the edit (the file needs a `Live-verified:` trailer) and run `./devcontainer-config/install.sh`"
- **Claim 28** (`guides/devcontainer-setup.md:425-427`): "Undo the edits once a build with a new refresh date passes both check steps on `latest`"
- **Claim 35** (`scripts/cc-mod-check.sh:55-56`): "Bash runs this once the claude call in progress has ended, so nothing is still writing to the temp dir when it goes"
- **Claim 40** (`test/scripts/cc-mod-check.bats:7-9`): "writes log lines copied from a real debug log (Claude Code 2.1.354 and 2.1.356 write the same ones…)"
- **Claim 42** (`test/scripts/cc-mod-check.bats:413`): "Exactly one of each: a second copy could undo the first, or run in the wrong place" (and commit a297e7fe: "The Dockerfile test now refuses a second copy of any mod-check step")
- **Claim 44** (commit c819b753): Commit c819b753: "the design's check sketch was changed in eight places, listed in the research doc"
- **Claim 45** (`docs/working/research-2026-12-22-cc-mod-check-build.md:43`): "The script arrives with the per-project payload layer, so each project's rebuild repeats the check (about a second here)."

### Unverifiable
- **Claim 2** (`devcontainer-config/Dockerfile:412-417`): Docker cache and build outcomes ("a new value re-runs the install", "Either check exiting non-zero stops the build", "the version is an input to every layer", "The install layer stays cached", "The layers above stay cached")
- **Claim 5** (`devcontainer-config/Dockerfile:552`): "… except managed … ones"
- **Claim 25** (`guides/devcontainer-setup.md:408-409`): "Versions before 2.1.328 probably lack the option"
- **Claim 46** (`guides/devcontainer-setup.md:411-415`): "This build is slow: the version is an input to every layer, so the Android, Rust and .NET ones are built again too."

## Escalations

- `guides/devcontainer-setup.md:400`: "treat it as LOADED" is wrong for the control step. Raised by r1, r2 and r3. Addressee: orchestrator (fixed in this pass).
- `devcontainer-config/Dockerfile:560`: that a failed check stops a real build, and that the root-owned file works, waits for the first image build. Raised by r2 and r3. Addressee: orchestrator (the commits say `Live-verified: no`).

## Verdict stability

46 clusters, 43 reported by two or more replicates. All reporting replicates agreed on 32 of 43 (74%). They disagreed on:

- Claim 5: r1=Verified (compound) · r2=Verified (compound) · r3=Unverifiable
- Claim 12: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
- Claim 19: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 20: r1=Verified · r2=Verified · r3=Mostly accurate
- Claim 21: r1=Incorrect · r2=Incorrect · r3=Mostly accurate (compound)
- Claim 25: r1=Unverifiable · r2=Unverifiable · r3=Verified
- Claim 35: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 40: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 42: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 44: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 46: r1=Verified · r2=Unverifiable (compound) · r3=Verified

---

## Submitted Claims

## Claim 47: "The managed directory is set to mode 0755 and the file to 0444 in a `USER root` step, and no later instruction names either path."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/Dockerfile:564-570`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the step's text, the modes it produces under umask 0022 and 0077, and the absence of either path in later instructions; does not establish root ownership or the modes in a real image (the run was as `node`, on a prefixed path), or anything a root process could change at runtime.
**Legibility-target:** the orchestrator, mapping this back to security-reviewer's endorsement

```dockerfile
# devcontainer-config/Dockerfile:564-570 (end of file)
USER root
RUN mkdir -p /etc/claude-code && \
  printf '%s\n' '{"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}' > /etc/claude-code/managed-settings.json && \
  chmod 0755 /etc/claude-code && \
  chmod 0444 /etc/claude-code/managed-settings.json
USER node
RUN /opt/claude-workflows/scripts/cc-mod-check.sh
```

- **Run:** the step's own text, with `/etc/claude-code` replaced by a scratch path, exited 0. It gave directory 755, file 444 and valid JSON under both umasks.
- **Later instructions:** only `USER node` and the check follow, and neither names a path.
- **Other files:** no file in `devcontainer-config/` or `scripts/` except the Dockerfile names `/etc/claude-code` (paraphrased — no quote available because the claim covers absence of code: no matching grep results).

Provenance: `bash run479.sh`, cwd `fc4/`, each step exit 0, 2026-12-23T01:31:21Z.

**Evidence:** `devcontainer-config/Dockerfile:564-570`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc4/logs/claims47-49.txt`

---

## Claim 48: "The added root step runs `mkdir`, `printf` and `chmod` on constant text, with no build argument in it; both check steps run under `USER node`."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/Dockerfile:563-570`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of the added root step and the `USER` in force at each check step; does not establish that the step's environment is free of build arguments (Docker exposes declared `ARG`s to every later `RUN`; this step only does not reference one), nor the neighbouring root step at 531-545, which does use two.
**Legibility-target:** the orchestrator, mapping this back to security-reviewer's endorsement

- **Constant text:** the step quoted under Claim 47 (`devcontainer-config/Dockerfile:565-568`) has no `$`. Its only commands are `mkdir -p`, `printf` with a single-quoted literal, and two `chmod`s.
- **User at the control step:** `USER node` at `devcontainer-config/Dockerfile:547`, then `RUN /opt/claude-workflows/scripts/cc-mod-check.sh --control` at `:563`. Only comments lie between them.
- **User at the plain step:** `USER node` at `:569`, then `RUN /opt/claude-workflows/scripts/cc-mod-check.sh` at `:570`.

**Evidence:** `devcontainer-config/Dockerfile:547`, `devcontainer-config/Dockerfile:563-570`

---

## Claim 49: "The check script is root-owned and mode 0555 before its first run."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/Dockerfile:530-563`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of instructions and the mode the `find`/`chmod` lines give the script; does not establish ownership by running it (`chown` needs root, so that half is by reading), and says nothing about the `claude`, `bash` or other programs the script finds on `PATH`.
**Legibility-target:** the orchestrator, mapping this back to security-reviewer's endorsement

```dockerfile
# devcontainer-config/Dockerfile:533-536, under USER root (:518)
  chown -R root:root /opt/claude-workflows && \
  find /opt/claude-workflows -type d -exec chmod 0555 {} + && \
  find /opt/claude-workflows -type f -exec chmod 0444 {} + && \
  find /opt/claude-workflows -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod 0555 {} + && \
```
(excerpt ends :536; the enclosing RUN 531-545 continues to :545 — read; the rest does not touch this tree)

- **Order:** the payload arrives by `COPY claude-home/ /opt/claude-workflows/` at `:516`. The first run of the script is at `:563`.
- **The script is in the payload:** `devcontainer-config/install.sh:146` has `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`.
- **Run:** on a copy of `scripts/` and `guides/`, with the script first set to 0644, lines 534-536 exited 0. The script, its folder and the payload root all ended at 555.

Provenance: `bash run479.sh`, cwd `fc4/`, exit 0, 2026-12-23T01:31:21Z.

**Evidence:** `devcontainer-config/Dockerfile:516-563`, `devcontainer-config/install.sh:146`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc4/logs/claims47-49.txt`

---

## Claim 50: "On 2.1.356, logged out, the plain check exits 0 with the long-id stand-in file and 3 with the short-id file, the top-level key or no file."

**Submitted by:** security-reviewer
**Location:** `scripts/cc-mod-check.sh:123-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reviewed script with the real Claude Code 2.1.356, logged out, for the four load paths it plants; does not establish the result for a root-owned file at the real `/etc` path (reads were redirected to a stand-in owned by `node`), a logged-in session, or any other version.
**Legibility-target:** the orchestrator, mapping this back to security-reviewer's endorsement

| Stand-in | Exit | Output |
|---|---|---|
| long id | 0 | `refused all four planted mods (2 s)` |
| short id | 3 | `LOADED planted mods: flag user project cache` |
| top-level key | 3 | the same |
| empty directory | 3 | the same |
| no tracer, no `/etc/claude-code` on this machine | 3 | the same |

The exits come from this branch:

```bash
# scripts/cc-mod-check.sh:139-146
if [ $want = refused ]; then
  if [ -n "$ran" ]; then
    say "claude $v LOADED planted mods:$ran. A mod can answer calls that the deny rules and hooks refuse" >&2
    say "way forward: do not use this Claude Code with this managed settings file; see $GUIDE" >&2
    exit 3
  fi
  [ -z "$odd" ] || unsure "${odd# }. $stale"
  say "claude $v refused all four planted mods ($SECONDS s)"
```
(excerpt ends :146; the enclosing `if` continues to :155 with the `--control` branch — read)

Provenance: `bash run50.sh`, cwd `fc4/`. For each stand-in it ran `timeout 120 h/etcredir h/etc/<name> fc4/logs/redir-<name>.log fc4/src/scripts/cc-mod-check.sh`, with `h/` beside `fc4/`. Exit codes are in the table. Time: 2026-12-23T01:31:07Z to 01:31:20Z. No temp files were left.

**Evidence:** `scripts/cc-mod-check.sh:110-155`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc4/logs/claim50.txt`

---

## Claim 51: "A failed check step is not kept as a cached layer, so launching again after exit 4 re-runs the check without repeating the install."

**Submitted by:** performance-reviewer
**Location:** `devcontainer-config/Dockerfile:563`, `:570`
**Type:** Performance / Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the repo side, where nothing found contradicts the claim; does not establish Docker's behaviour on this host, which needs a real build, or the case of a pruned build cache or a changed input above the install layer.
**Legibility-target:** the orchestrator, mapping this back to performance-reviewer's endorsement; whoever runs the first image build

Execution required. The blocker is that there is no Docker here, and Docker's cache documentation could not be fetched (`getaddrinfo EAI_AGAIN docs.docker.com`). This matches the verdict on Claim 2 of this pass.

What the repo shows, all consistent with the claim:

- **Order:** the install is above both checks: `RUN : "$CLAUDE_CODE_REFRESH" && npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` at `devcontainer-config/Dockerfile:419`. A check failure changes no input to it.
- **No forced rebuild:** the launcher calls `devcontainer up "${dc[@]}"` (`devcontainer-config/cc-isolated.sh:984`), or the same with `--remove-existing-container` (`:979`, `:991`). It never asks for a build without cache (paraphrased — no quote available because the claim covers absence of code: no grep match for `no-cache` or `build-no`).

General knowledge of Docker, not evidence gathered here: a `RUN` that exits non-zero commits no layer, and earlier successful layers stay cached. If that holds, a relaunch after a failure at `:570` re-runs only the plain check, because the control step at `:563` succeeded and is cached.

**Evidence:** `devcontainer-config/Dockerfile:418-419`, `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:979-991`

---

## Claim 52: "If the logged-in account's organization sends its own managed settings with at least one policy key, Claude Code by default uses those instead of the managed settings file, without a warning, so the option would have to be set there too; `/status` names the source in use."

**Submitted by:** security-reviewer
**Location:** `guides/devcontainer-setup.md:211-212`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers Claude Code's published documentation as fetched 2026-12-22; does not establish it by observation (that needs a Team or Enterprise login with server-managed settings), and the documented list of keys read from every source opens with "include", so it is not stated to be complete.
**Legibility-target:** the orchestrator, deciding whether to add this sentence to the guide

At 27c2635a the guide does not say this. Lines 211-212 name only "a logged-in session, where the server can send feature flags, and a Claude Code that updated itself after the build". The claim is therefore a gap in the guide, not a sentence in it.

**Each part, against the managed-settings page:**

- **Used instead of the file, with no warning, and named by `/status`:** "Claude Code uses the highest-ranked source that delivers at least one policy key and ignores the rest rather than merging them, apart from the keys in Keys read from every admin source. Claude Code shows no warning for the sources it skips; `/status` names the source it used and the ones it skipped."
- **Ranking:** remote settings are first and managed settings files third.
- **`/status` wording:** the `Setting sources` line shows `(remote)` or `(file)`. A `Skipped sources` line names the others (v2.1.242 or later).
- **An unset option is not filled in from the file:** Claude Code "ignores a value in a lower-ranked source even when the selected source leaves that key unset".

**Is the option among the keys read from every source? Not on any list found.**

- Neither `pluginConfigs` nor `allowManagedModsOnly` is on the managed-settings page, in its "Keys read from every admin source" list or elsewhere.
- Neither is among the "Per-key exceptions across managed sources" on the server-managed-settings page.
- The settings reference gives `pluginConfigs` only the scope "User or managed", with no cross-source note.
- The public README of the guard (`mods/sec-default` in the Claude Code repository) says "Only managed settings are read (`$.settings.read({ source: "policy" })`)". It names no per-source scan.
- The program's text (2.1.356) agrees on the default: `"first-wins" (default): the highest-priority source present (server-managed > MDM (managed plist / HKLM) > managed-settings.json) is the managed tier alone`. The code itself is compiled, so the read path for this option could not be traced there.

**Two qualifiers, if this goes into the guide:**

- "Would have to be set there too" has one alternative: the organization can set `managedSourcesBehavior` to `"merge"` in its own settings. That is also a change on the organization's side; the image's file cannot opt itself in.
- Server-managed settings exist only for Team and Enterprise plans. The documentation says the built-in guard still loads there by default. A user's mod would then load, but by default could not approve a call that a deny rule or a `PreToolUse` hook refuses. The mod's own `$.fs` and `$.process` calls can still skip those rules.

**Evidence:** `guides/devcontainer-setup.md:211-212`, https://code.claude.com/docs/en/managed-settings.md, https://code.claude.com/docs/en/server-managed-settings.md, https://code.claude.com/docs/en/settings-reference.md, https://code.claude.com/docs/en/plugins/mods/admin.md, https://github.com/anthropics/claude-code/tree/main/mods/sec-default, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc4/logs/bin.txt`
