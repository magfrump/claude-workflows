# Code Fact-Check Report

**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-22-cc-mod-check-build, branch `feat/cc-mod-check`)
**Commit:** 27c2635a
**Scope:** `git diff main...HEAD`: Dockerfile, research doc, guide, script, bats file and commit messages. The review reports under `docs/reviews/` were not checked. The earlier fact-check report of this branch was not opened.
**Checked:** 2026-12-22
**Total claims checked:** 34
**Summary:** 29 verified, 3 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

**Executed runs.** All ran on 2026-12-23 UTC with the real `claude` 2.1.356 (logged out, temp config) or a stub. Raw output is under `FC3` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc3`. The cwd is the worktree unless noted. "Stand-in" means a directory that `etcredir` swaps in for `/etc/claude-code`.

| Run | Command | Exit | Start | Output |
|---|---|---|---|---|
| R1 | `bash cases2.sh FC3/run` (cwd `FC3/run`; the design's harness with the HEAD script) | 0 | 01:07:16Z | `FC3/run/results/mod-check-cases.txt` |
| R2 | `bats test/scripts/cc-mod-check.bats` | 0 | 01:08:16Z | `FC3/bats.log` (`1..21`, 21 ok) |
| R3 | `bash FC3/live.sh` | 0 | 01:09:05Z | `FC3/live.log` |
| R4 | `bash FC3/stubs.sh` (sketch against the HEAD script) | 0 | 01:09:17Z | `FC3/stubs.log` |
| R5 | `bash FC3/ctrlc.sh` | 0 | 01:10:04Z | `FC3/ctrlc.log` |
| R6 | `bash FC3/more.sh` (the sketch on 2.1.356; doubled Dockerfile steps) | 0 | 01:11:21Z | `FC3/more.log`, `FC3/sk/results/mod-check-cases.txt` |
| R7 | `python3 fgtest.py [--foreground]` (cwd `FC3/pty`) | 0 | 01:12:42Z | `FC3/fg.log` |

The pty part of R6 failed because my file name shadowed the `pty` module. R7 is the corrected run. No Docker is available, so no image was built.

Hallucination log: no claim matches a logged pattern, and there is nothing to add.

---

## Claim 1: "a new value re-runs the install and the elan layer below … It sits here and not at the top of the file, where a new value would also rebuild the Android, Rust and .NET layers"

**Location:** `devcontainer-config/Dockerfile:412-417`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers layer order and the use of the argument; does not establish a real cache hit or miss (no Docker), and the per-project tail also re-runs, which any re-bless causes anyway.

The argument is used in the command: `RUN : "$CLAUDE_CODE_REFRESH" && npm install -g …` (`Dockerfile:419`). The Android (`:235-241`), Rust (`:300-305`) and .NET (`:354-363`) steps are above it, and elan (`:467-473`) is below. `"LEAN_TOOLCHAINS": ""` is set in `devcontainer.json`.

**Evidence:** `devcontainer-config/Dockerfile:235-363`, `devcontainer-config/Dockerfile:418-492`

---

## Claim 2: "Set it only here: a value in devcontainer.json would override this one."

**Location:** `devcontainer-config/Dockerfile:417`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers how build args reach the build; does not establish devcontainer CLI internals.

Build args come only from `build.args` in `devcontainer.json:27`, which the CLI passes as build arguments. These beat an `ARG` default. That block has no `CLAUDE_CODE_REFRESH` today. The launcher runs `devcontainer up "${dc[@]}"` (`cc-isolated.sh:984`) and adds no build arg of its own (paraphrased — no quote available because the claim covers absence: a grep for `build-arg` in `cc-isolated.sh` has no hits).

**Evidence:** `devcontainer-config/devcontainer.json:24-58`, `devcontainer-config/cc-isolated.sh:979-991`

---

## Claim 3a: "makes Claude Code refuse every mod except … built-in ones"

**Location:** `devcontainer-config/Dockerfile:552`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four planted load paths and the logged-out built-ins; does not establish synced plugins, dev-mods or a logged-in session.

With the long-id stand-in, R1 prints `refused all four planted mods`. A 2.1.356 log under the same file still admits built-ins: `plugin.register: cc-plugin-verbs (builtin, …), judged by core alone: admitted`.

**Evidence:** `FC3/run/results/mod-check-cases.txt`, `FC3/../h/long.log:82-116`

---

## Claim 3b: "… except managed … ones"

**Location:** `devcontainer-config/Dockerfile:552`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only what the program text suggests; does not establish that an organization-managed mod loads under this file.

No run here or in the design planted a managed mod. The program's text fits the claim: `mods are limited to your organization's by policy (allowManagedModsOnly)`. The design's managed case was a SessionStart command hook, which is not a mod. A probe with a managed plugin would settle it. The image ships none, so nothing depends on it today.

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md`, `FC3/../h/long.log:92`

---

## Claim 4: "works in this file only under the long id. The short id (sec-default@builtin) and a top-level allowManagedModsOnly do nothing here."

**Location:** `devcontainer-config/Dockerfile:554-556`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 2.1.356 through a node-owned stand-in; does not establish root ownership at the real path or other versions.

R1 results: long id exit 0, both ids exit 0, short id exit 3, top-level key exit 3. The bytes in `Dockerfile:566` equal the harness's `long.json.txt`.

**Evidence:** `FC3/run/results/mod-check-cases.txt`, `devcontainer-config/Dockerfile:566`, `runs/mod-gap-design-2026-12-22/etc/long.json.txt:1`

---

## Claim 5: "a file that `node` cannot read is ignored with only a warning"

**Location:** `devcontainer-config/Dockerfile:560-561`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a mode-000 stand-in, from the captured output of the author's 2.1.356 re-run; does not rest on a run of my own, because the write guard refused the command that would have made the unreadable copy.

The captured output shows the session starting, all four probes `LOADED`, and stderr `Managed settings failed to load; policies from the failed source are NOT in effect: … EACCES: permission denied`. The stored 2.1.354 run also shows all four loaded.

**Evidence:** `FC3/../h/results/managed-file.txt` (phase `file-unreadable`), `runs/mod-gap-design-2026-12-22/results/managed-file.txt:450-464`

---

## Claim 6: "Either check exiting non-zero stops the build" (also the guide: "or the build stops", and the commit: "stops unless the first four load and the second four are refused")

**Location:** `devcontainer-config/Dockerfile:560`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the wiring (two bare `RUN` lines, no `|| true`) and the script's exit codes; does not establish that the image builds or that the root-owned file is honoured.

Execution is required and blocked: there is no Docker. The wiring is right. `Dockerfile:563` and `:570` are plain `RUN` lines run as `node`, and a failing `RUN` fails a build. `install.sh` stages all of `scripts` (`CLAUDE_HOME_SRC=(… hooks scripts)`, `:146`), and `Dockerfile` makes `*.sh` mode 0555. The branch says the same with `Live-verified: no`.

**Evidence:** `devcontainer-config/Dockerfile:531-570`, `devcontainer-config/install.sh:146`

---

## Claim 7: "`test/scripts/cc-mod-check.bats`: 21 cases, with a stub `claude`"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count and a pass at HEAD; does not establish coverage quality.

R2 prints `1..21` with 21 `ok` lines.

**Evidence:** `FC3/bats.log:1`

---

## Claim 8: the re-run claims ("521 lines of output, as in the stored run … showed only the optional installed plugins"; "with the design's sketch and then with the finished script: every case ended with the exit code of the design's table"; "one `sed` address in the harness was changed")

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:19-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 33 labelled cases for both scripts on 2.1.356; does not establish anything about the real `/etc` path.

- Both `managed-file.txt` files have 521 lines. My normalized diff showed only `init plugins` and `init skills` lines in the part I read.
- The author's stored finished-script run predates the pass-1 fix: its copy has no `words()`. I therefore re-ran at HEAD (R1), and all 33 exits match both the author's run and the design's.
- The sketch on 2.1.356 (R6) also gives the same 33 exits.
- The two harness versions differ in one line, the `sed` address (`^cd proj .*` became `^if run --version; then`).

**Evidence:** `FC3/run/results/mod-check-cases.txt`, `FC3/more.log`, `FC3/../h/tools/cases2.sh:30`

---

## Claim 9: the table of changes to the sketch (nine rows, both halves)

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:25-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every row; the failed-write and "no way forward" rows were checked by reading only, and the table does not claim to list every change.

| Row | Sketch | HEAD |
|---|---|---|
| "left out" plus unknown words | exit 0, "refused all four" | exit 4, `verdict not understood` |
| any "left out" text | exit 0 for `something left out entirely` | exit 4 |
| SIGSEGV after four refusals | exit 0 | exit 4, `ended by signal 11` |
| Ctrl-C caught by `claude` | exit 0, "refused all four", 3 of 3 runs (R5) | exit 4, `interrupted`, temp dir gone |
| relative `TMPDIR` | relative path errors, 1 dir left behind | exit 0, none left |
| `claude`'s stderr | printed a forged `cc-mod-check: claude 9 refused…` line and a raw escape | one line, bytes replaced |

- *No way forward:* the sketch's `unsure()` and exit-3 messages contain none.
- *Failed config write:* the sketch's `printf … > "$CFG/plugins/installed_plugins.json"` lines are unguarded. HEAD chains them in `setup()`, then `setup || unsure "could not write the probe mods under $T"`.
- *Control's exit 3:* the sketch says `refused planted mods with no managed file`.

In R4 my first Ctrl-C stub made the sketch die by SIGINT. That stub could be hit by a second signal while exiting. R5 uses a sturdier stub.

**Evidence:** `FC3/stubs.log`, `FC3/ctrlc.log`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:30-96`, `scripts/cc-mod-check.sh:48-137`

---

## Claim 10: "A slow machine is the only cause that a retry mends."

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the causes that reach exit 4; does not judge the retry advice, which holds.

Other passing causes also reach exit 4: `trap 'unsure "interrupted"' INT TERM HUP` (`:57`), a failed `mktemp` or probe write such as a full disk (`:59`), and a kill from outside (`124|137) … or killed`, `:97`). Precise version: "a slow machine is the likeliest cause that a retry mends; an interrupt, a kill or a full disk are others".

**Evidence:** `scripts/cc-mod-check.sh:49-60`, `scripts/cc-mod-check.sh:95-100`

---

## Claim 11: Invariants ("still ends as `USER node`"; "Every `COPY` source and the per-project tail stay as they were"; "`CLAUDE_CODE_VERSION` unchanged")

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:60-62`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the diff and the author's stored bats log; I did not re-run `cc-isolated-functions.bats`.

The only line the diff removes from the Dockerfile is the old `RUN npm install -g …` line. The last `USER` is `USER node` (`:569`). `devcontainer.json` is not in the diff and still has `"CLAUDE_CODE_VERSION": "latest"`. The stored log runs to `ok 213` with no `not ok`.

**Evidence:** `devcontainer-config/Dockerfile:547-570`, `FC3/../cc-isolated-functions.bats.log`

---

## Claim 12: Failure-pattern lines (FP-120, FP-150, FP-162, FP-168)

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:70-79`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four IDs, their glosses and the negative checks in the bats file; does not establish that no other pattern applies.

The entries read `empty-observation-judged-ok…` (`:262`), `probe-ran-with-the-table-it-was-restructuring-flushed` (`:292`), `…root-probe-can-never-observe-a-pass` (`:304`) and `bare-bang-grep-cannot-fail-a-bats-test…` (`:310`). The only `!` command in the bats file carries its own failure path: `! cmp -s … || { echo …; return 1; }` (`:188`).

**Evidence:** `docs/failure-patterns.md:262-310`, `test/scripts/cc-mod-check.bats:188`

---

## Claim 13: The advice for unit 2

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:83-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each sub-bullet against the script and today's launcher; does not establish behaviour through `devcontainer exec`.

- `--control` with the file in place exits 3 (R1).
- Exits 3 and 4 print the finding, then a `way forward:` line, on stderr. bash's `Killed` line comes first when `claude` is killed (R1). Success is one line ending `(2 s)`.
- The version prints as `2.1.356` (R3).
- The time bound is limit plus 5. A TERM-ignoring stub with limit 2 ended after 7 s. A SIGTERM to bash alone with limit 4 was acted on after 9 s (R4).
- Exits 3 and 4 do describe the exit scan in the launcher: `1) exit 3 ;;   # the session planted something` and `*) exit 4 ;;   # the scan could not read .git` (`cc-isolated.sh:1032-1033`).
- `scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'`, which leaves this output unchanged.

**Evidence:** `FC3/run/results/mod-check-cases.txt`, `FC3/stubs.log`, `devcontainer-config/cc-isolated.sh:1030-1034`, `devcontainer-config/cc-exit-scan.sh:1130-1132`

---

## Claim 14: The Q-494 text ("Its first observation is a line in the image build's output … A loop inside the new container can make an equal one … Its second observation … stands")

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:90`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the match with the watch's text and with what the script and Dockerfile produce; an in-container run tests the version running then, which may have updated past the image's.

Q-494's condition reads "(1) the image build prints "refused all four planted mods"; (2) a logged-in session in that image … logs "left out" for it" (`watching.md:317`). Its interim is "mods still load in cc-isolated, as before" (`:319`). The mode and owner match `Dockerfile:564-568`.

**Evidence:** `docs/working/watching.md:311-319`, `devcontainer-config/Dockerfile:564-568`

---

## Claim 15: "`GATE_CODE` in `scripts/lib/dev-cycle-read.sh`"; "The next release reinstalls Claude Code … Moving `ARG CLAUDE_CODE_VERSION` down beside it would make a version hold cheap, at the cost of one full rebuild"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:91-92`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the list's existence, the script's absence from it, and `ARG` placement; does not establish measured cache behaviour or run the self-merge floor.

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|…'` (`:1064`) does not match the new script. `ARG CLAUDE_CODE_VERSION=latest` is at `Dockerfile:19`, above every `RUN`, so its value is part of each `RUN`'s environment.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `devcontainer-config/Dockerfile:19-22`

---

## Claim 16: "Mods do not load" (what stops, what keeps working, how it is checked, what the check does not cover)

**Location:** `guides/devcontainer-setup.md:198-212`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the measured logged-out paths, from captured harness output; does not establish hooks in the user's or project's own settings files (the design calls that inferred), a logged-in session, or a built image (Claim 6).

Captured phases with the long-id file show `non-managed SessionStart hook: ran` and `command hook of the ordinary plugin: ran`. The skill `dir:mixedskill`, from a plugin that also holds a module, stays listed. The script strips the login (`env -i … HOME="$T/home"`, `:93`), so "a logged-in session" is rightly listed as not covered.

**Evidence:** `FC3/../h/results/managed-file.txt`, `scripts/cc-mod-check.sh:93-94`

---

## Claim 17: The exit table, all rows except "4, with `admitted, did not run`"

**Location:** `guides/devcontainer-setup.md:395-401`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers codes, quoted words and meanings during an image build; an exit 3 outside a build can also mean that no file is present, as on a bare host.

R1 and R2 produced each row: exit 2 with a `usage:` line, exit 3 with `LOADED planted mods:`, exit 3 from `--control` with `refused planted mods:`, and exit 4 with `cannot tell`.

**Evidence:** `FC3/run/results/mod-check-cases.txt`, `FC3/bats.log`

---

## Claim 18: "4, with `admitted, did not run` … Treat it as `LOADED`: Claude Code let the mod in, and only the mod's own write failed."

**Location:** `guides/devcontainer-setup.md:400`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the script knows when it prints this; does not dispute "treat it as LOADED" for the plain run.

The mod was let in, so the advice holds. "Only the mod's own write failed" is narrower than the evidence. The script prints this for an `admitted` line and no marker: `admitted) odd+=" $m(admitted, did not run)"`. That also fits a session that ended before the mod's `session.start` hook ran. R1's stub case "all admitted, no marker" gets this text with no write attempted. The row also covers `--control`, where loading is the wanted result and "treat it as `LOADED`" does not explain the failure. Precise version: "Claude Code let the mod in, but the mod left no marker (its hook did not run, or its write failed). In the plain run, treat it as `LOADED`."

**Evidence:** `scripts/cc-mod-check.sh:122-136`, `FC3/run/results/mod-check-cases.txt`

---

## Claim 19: "Versions before 2.1.328 probably lack the option (2.1.316 did not list its plugin)"

**Location:** `guides/devcontainer-setup.md:408-409`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the repo's records; does not establish which version first honours the option in a file.

The owner's run shows `version: 2.1.316 (Claude Code)` with an empty `built-in plugins:` list. The changelog note at 2.1.328 is recorded as "The changelog's first mention". That note concerns apps that embed Claude Code, so "probably" is the right strength.

**Evidence:** `docs/human-author/answers-12-15-26.txt:39-56`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`

---

## Claim 20: Recovery steps 1 and 3 to 5: `CC_MOD_CHECK_TIMEOUT` on the `RUN` lines, the version hold ("the version is an input to every layer"), the update-only case ("The install layer stays cached"), and exit 3 from `--control`

**Location:** `guides/devcontainer-setup.md:405-421`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers where each setting goes and what it feeds; does not establish real cache behaviour (no Docker) or that a held version passes in an image.

- `LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}` (`:45`) reads the environment, and the bats pattern allows the prefix on both `RUN` lines.
- `ARG CLAUDE_CODE_VERSION` (`Dockerfile:19`) precedes every `RUN`. `devcontainer.json` passes `"latest"` over its default, so that file is the right place for the hold.
- `containerEnv` is not an image input. A bless changes only `CC_CONFIG_HASH`, declared at `Dockerfile:500`, below the install. So the cached install layer survives step 4 unless the cache is pruned or something above it changes.

**Evidence:** `devcontainer-config/Dockerfile:19`, `devcontainer-config/Dockerfile:494-500`, `devcontainer-config/devcontainer.json:27-104`, `scripts/cc-mod-check.sh:45-46`

---

## Claim 21: "For 3, 4 and 5, commit the edit (the file needs a `Live-verified:` trailer) and run `./devcontainer-config/install.sh` … **Undo the edits** once a build with a new refresh date passes both check steps on `latest`"

**Location:** `guides/devcontainer-setup.md:423-427`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the trailer rule, commit-only staging, and `install.sh` against `--bless`; does not establish a host run of either command.

What it says is right. The gate matches `(Dockerfile|devcontainer\.json|…)` (`live-verify-gate.sh:116`). `install.sh` stages from the HEAD commit and then runs `"$DEST/cc-isolated.sh" --bless` (`:622`). `--bless` alone only hashes the installed directory. Two qualifiers are missing:

- **Step 1's edit** (the timeout on the `RUN` lines) changes the Dockerfile and needs the same commit, trailer and `install.sh`. The list names only 3, 4 and 5. A reader who edits and relaunches gets the old installed copy.
- **The undo condition is circular for the version hold.** While `CLAUDE_CODE_VERSION` is held, a new refresh date rebuilds the held version, so no build "passes on `latest`" until the hold is lifted. Precise version: "to end the hold, set the version back to `latest` with a new refresh date; keep that if both check steps pass".

**Evidence:** `hooks/live-verify-gate.sh:113-116`, `devcontainer-config/install.sh:119-121`, `devcontainer-config/install.sh:616-625`, `devcontainer-config/cc-isolated.sh:300-347`

---

## Claim 22: "Refreshing the image's Claude Code" (new date, commit, `install.sh`, next launch reinstalls, layers above stay cached)

**Location:** `guides/devcontainer-setup.md:434-438`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the path from edit to rebuild; does not establish a real build.

The bless changes the hash. The launcher compares it, prints `Blessed config changed since this container was built — rebuilding it.` and runs `devcontainer up --remove-existing-container` (`cc-isolated.sh:989-991`). The rest follows from Claim 1.

**Evidence:** `devcontainer-config/cc-isolated.sh:606-611`, `devcontainer-config/cc-isolated.sh:984-992`

---

## Claim 23: Image lifecycle ("the egress profile and the config hash come *below* every heavy layer in the Dockerfile (only the mod check follows them)"; a re-bless reinstalls CC "only when the re-blessed change is the refresh date or sits above the install layer") and "No session starts"

**Location:** `guides/devcontainer-setup.md:389`, `guides/devcontainer-setup.md:485-496`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order of the step that writes the two values, and the launcher stopping on a failed `devcontainer up`; "the mod check" here includes the step that writes the managed file.

`CC_EGRESS_PROFILE` and `CC_CONFIG_HASH` are declared at `Dockerfile:494` and `:500` and written by the `RUN` at `:531`. After that step come only the `USER` switches, the control, the file and the check. The last heavy layer, elan, ends above `:494`. The launcher has `set -euo pipefail` (`:83`) and unguarded `devcontainer up` calls, so a failed build ends it before `claude` starts.

**Evidence:** `devcontainer-config/Dockerfile:467-570`, `devcontainer-config/cc-isolated.sh:83`, `devcontainer-config/cc-isolated.sh:979-991`

---

## Claim 24: Exit codes 0 to 4, and "1 not used, so that an ordinary error cannot pass for a verdict"

**Location:** `scripts/cc-mod-check.sh:15-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every documented code, and that no path chooses 1; an ordinary error can still end the script with 1, which is what the comment allows for.

The only exits written are `exit 0`, `exit 2`, `exit 3` and `exit 4`. With stdout on `/dev/full`, a passing check ended with 1 after `echo: write error` (R4). A caller must treat 1 as a failure, and a Docker `RUN` does.

**Evidence:** `scripts/cc-mod-check.sh:35-52`, `scripts/cc-mod-check.sh:139-155`, `FC3/stubs.log`, `FC3/run/results/mod-check-cases.txt`

---

## Claim 25: ""Refused" needs that second line for every mod: a missing marker alone also fits a session that never started. If an update rewords the line, this script says it cannot tell"

**Location:** `scripts/cc-mod-check.sh:21-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the plain run with refused mods, and `--control`; when the line is reworded and a mod did run, the plain run says `LOADED` (exit 3), not "cannot tell".

R1, log line renamed: long id exit 4; no file exit 3; no file with `--control` exit 4. A stub that does nothing gives exit 4 with `no verdict` on all four.

**Evidence:** `scripts/cc-mod-check.sh:110-136`, `FC3/run/results/mod-check-cases.txt`

---

## Claim 26: "No key or login is passed on, so no request reaches a model. CC_MOD_CHECK_TIMEOUT … limits all claude calls together; a stalled one gets up to 5 seconds more before it is killed."

**Location:** `scripts/cc-mod-check.sh:26-29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the clean environment, traced connections, and the shared deadline; does not cover child processes of `claude`, which `--foreground` leaves un-timed.

`env -i` passes six named variables, none of them a credential. Sessions answered `Not logged in · Please run /login` (R3), and the case with connections failing recorded 0 attempts (R1). The deadline is shared: `left=$((LIMIT - SECONDS))`. With limit 2 and a TERM-ignoring stub the check ended after 7 s (R4).

**Evidence:** `scripts/cc-mod-check.sh:89-102`, `FC3/live.log`, `FC3/stubs.log`

---

## Claim 27: "Bash runs this once the claude call in progress has ended, so nothing is still writing to the temp dir when it goes."

**Location:** `scripts/cc-mod-check.sh:55-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `claude` itself; does not establish that a background child of `claude` has also ended, since `timeout --foreground` signals only the command.

A SIGTERM to bash alone, 1 s into a stalled call with limit 4, was acted on at 9 s, after the stub was killed (R4). Ctrl-C gave exit 4 and `interrupted` (R5). After R4 the temp folder held 0 entries.

**Evidence:** `FC3/stubs.log`, `FC3/ctrlc.log`

---

## Claim 28: "Claude's own words, on one line and without control bytes, so that they cannot pass for a line of this script."

**Location:** `scripts/cc-mod-check.sh:86-88`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all three uses (`:98`, `:104`, `:137`), the only places `claude`'s text is printed; the words can still appear mid-line, so a caller that searches the text rather than the exit code could be fooled.

The stub wrote `a`, a newline, `cc-mod-check: claude 9 refused all four planted mods`, `\x1b[2K` and bytes `\xc2\x9b` to stderr. HEAD printed it all inside its own `cannot tell` line, with the newline, escape and high bytes as spaces (R4). The version is cut to its first word (`v=${v%% *}`).

**Evidence:** `FC3/stubs.log`, `scripts/cc-mod-check.sh:88-104`, `scripts/cc-mod-check.sh:137`

---

## Claim 29: "--foreground: without it a Ctrl-C at the terminal does not reach claude"

**Location:** `scripts/cc-mod-check.sh:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers GNU `timeout` under a real pty with a stub child; the real `claude` was not interrupted this way.

With `--foreground` the child printed `CHILD-GOT-INT`. Without it the child ran on and printed `child-ended-by-itself`.

**Evidence:** `FC3/fg.log`

---

## Claim 30: "a logged-out session always ends with 1. The debug log holds the verdicts."

**Location:** `scripts/cc-mod-check.sh:106-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 2.1.356 in four settings (no file, long id, short id, malformed file); "always" is not established for other versions, and nothing depends on it.

R3 recorded `SESSION_RC=1` in all four. The script ignores the status, apart from `run`'s checks for a timeout, a failed start or a signal.

**Evidence:** `FC3/live.log`

---

## Claim 31: The bats header and stub comments ("a PATH that holds nothing else but the tools the script and the stub use"; "log lines copied from a real debug log (… 2.1.354 and 2.1.356 write the same ones"; "As strict as the real parser: an unknown option or a missing value is an error")

**Location:** `test/scripts/cc-mod-check.bats:5-11`, `test/scripts/cc-mod-check.bats:66`, `test/scripts/cc-mod-check.bats:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two verdict lines, the two named parser errors and the `PATH`; the `deferred` line is invented on purpose for the unknown-words case, and the stub's file lookups were compared by reading only.

- *Log lines:* the stub's `judged by core alone: admitted` and `judged by cc-plugin-sec-default: hooks module left out by cc-plugin-sec-default` match the real 2.1.356 logs. The left-out and admitted wording also matches the stored 2.1.354 results.
- *Parser:* the real program says `error: unknown option '--bogus'` and `error: option '--debug-file <path>' argument missing`, both exit 1 (R3). The stub refuses both, and also refuses a missing or changed argument.
- *PATH:* `setup()` links eleven tools. The script uses ten, and `python3` runs the stub.

**Evidence:** `FC3/live.log`, `FC3/../h/long.log:95-116`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt`, `test/scripts/cc-mod-check.bats:15-28`

---

## Claim 32: "Exactly one of each: a second copy could undo the first, or run in the wrong place"; "Nothing else names the managed settings directory" (also commit a297e7fe: "The Dockerfile test now refuses a second copy of any mod-check step")

**Location:** `test/scripts/cc-mod-check.bats:413-417`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exact second copies of the control, file and check steps; a call written another way (for example `RUN bash …/cc-mod-check.sh`) in mid-file is not matched by these patterns.

In a scratch copy, the test passed on the unchanged Dockerfile and failed with a second check, a second control and a second file step (R6). `grep -cF /etc/claude-code` over the joined instructions must equal 1.

**Evidence:** `FC3/more.log`, `test/scripts/cc-mod-check.bats:401-428`

---

## Claim 33: Commit messages ("changed in eight places, listed in the research doc"; "The design's stored harness gives the same results on 2.1.356"; a297e7fe's summary)

**Location:** commits `c819b753`, `a297e7fe`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and summaries at each commit; the build behaviour they describe is Claim 6.

The research doc at `c819b753` has eight table rows. `a297e7fe` added the ninth, for the stderr change it makes. Harness results are in Claim 8, the test change in Claim 32. The guide has the three additions it names (`:400`, `:414-415`, `:419-421`).

**Evidence:** `docs/working/research-2026-12-22-cc-mod-check-build.md:27-37`, `guides/devcontainer-setup.md:400-421`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-12-22-cc-mod-check-build.md:44`): a slow machine is not the *only* cause a retry mends; an interrupt, an outside kill or a full disk also give exit 4.
- **Claim 18** (`guides/devcontainer-setup.md:400`): "only the mod's own write failed" says more than the script knows, since the hook may never have run. "Treat it as `LOADED`" fits the plain run only.
- **Claim 21** (`guides/devcontainer-setup.md:423-427`): step 1's Dockerfile edit also needs the commit, trailer and `install.sh`. The undo condition cannot be met while the version is still held.

### Unverifiable
- **Claim 3b** (`devcontainer-config/Dockerfile:552`): that managed mods still load needs a probe with a managed plugin.
- **Claim 6** (`devcontainer-config/Dockerfile:560`): that a failed check stops the build, and that the root-owned file works, needs the first real image build.

---

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message."
- **Answered:** every item on the caller's list has a verdict. No claim is incorrect or stale. Three wording fixes are suggested, two in the guide and one in the research doc.
- **Out of scope:** code quality, the design doc's own claims, the review reports under `docs/reviews/`, and unit 2.
- **Escalate:** nothing blocks the merge on accuracy grounds. Claim 6 stays open until a host builds the image, which the `Live-verified: no` trailers already say.
- **Questions / Decisions:**
  - I re-ran the design's cases with the HEAD script because the stored finished-script results predate the pass-1 fix; the exits are identical.
  - The write guard refused one of my commands, which would have made an unreadable stand-in file, and refused one read-only search. I did not repeat the first. Claim 5 rests on the author's captured output instead.
  - Nothing was written in the worktree, and no process of mine is left running.
