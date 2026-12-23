# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-22-cc-mod-check-build`)
**Scope:** branch diff `git diff main...HEAD` of `feat/cc-mod-check`, excluding `docs/reviews/`
**Checked:** 2026-12-22 (runs stamped 2026-12-23 UTC)
**Commit:** 27c2635a
**Total claims checked:** 38 (37 numbers; claim 18 is split)
**Summary:** 31 verified, 4 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

**Execution provenance.** `FC1` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc1`, `H` = the sibling folder `h`. Commands were started from `FC1`. Outputs are kept there because writing in the worktree was barred.

| Run | Command | Exit | Started (UTC) | Output |
|---|---|---|---|---|
| R1 | `timeout 500 bash run1.sh` (script under `etcredir` with 7 stand-in dirs plus an unreadable file; real claude 2.1.356, logged out) | 0 | 2026-12-23T01:08:16Z | `FC1/run1.out`, `FC1/kept.*` |
| R2 | `timeout 400 bash run2.sh` (real argument parser; then `bats test/scripts/cc-mod-check.bats` from the worktree) | 0 | 01:08:59Z | `FC1/run2.out` |
| R3 | `timeout 200 python3 run3.py` (signals and time limit, sketch against script) | 0 | 01:09:18Z | `FC1/run3.out` |
| R4 | `timeout 60 bash run4.sh` (`words()`, ignored SIGINT, relative TMPDIR) | 0 | 01:10:30Z | `FC1/run4.out` |
| R5 | normalized `diff` of the stored and re-run `managed-file.txt` | 1 (differences) | about 01:07Z | `FC1/mf.diff` |

There is no Docker here, so no image was built. The hallucination-pattern log was read, and no claim matches an entry. Earlier fact-check reports of this branch were not opened.

---

## Claim 1: "a new value re-runs the install and the elan layer below (small while LEAN_TOOLCHAINS is empty) ... where a new value would also rebuild the Android, Rust and .NET layers"

**Location:** `devcontainer-config/Dockerfile:413-417`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers layer order and Docker's documented ARG cache rule; does not establish an observed build, and the sentence does not say that the whole tail (COPYs, chown step, managed file, both checks) re-runs too.

`ARG CLAUDE_CODE_REFRESH=2026-12-22` is at `:418` and is used at `:419`: `RUN : "$CLAUDE_CODE_REFRESH" && npm install -g ...`. The Android, Rust and .NET `RUN`s are above it (`:241`, `:305`, `:363`) and elan's is below (`:473`). Docker's reference says that RUN instructions after an ARG use it implicitly, so a changed value misses the cache ([Dockerfile reference](https://docs.docker.com/reference/dockerfile/), [cache invalidation](https://docs.docker.com/build/cache/invalidation/)).

**Evidence:** `devcontainer-config/Dockerfile:235-376`, `devcontainer-config/Dockerfile:412-419`, `devcontainer-config/Dockerfile:467-485`

---

## Claim 2: "Set it only here: a value in devcontainer.json would override this one."

**Location:** `devcontainer-config/Dockerfile:417`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two places build args can come from in this repo; does not establish CLI behaviour by running it.

`devcontainer.json` passes `"args": { ... "CLAUDE_CODE_VERSION": "latest", ... }` and has no `CLAUDE_CODE_REFRESH`. A passed build arg replaces an ARG default. `cc-isolated.sh` passes no build args of its own: it only exports the variables that file reads (`export CC_CONFIG_HASH`, `devcontainer-config/cc-isolated.sh:925`; paraphrased — no quote available because the claim covers absence of `--build-arg` in grep results).

**Evidence:** `devcontainer-config/devcontainer.json` (`build.args`), `devcontainer-config/cc-isolated.sh:906-928`

---

## Claim 3: "The root-owned file below makes Claude Code refuse every mod except managed and built-in ones."

**Location:** `devcontainer-config/Dockerfile:552`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers four user-tier load paths and the built-in plugins on 2.1.356, logged out, through a stand-in file; does not establish the managed-mod exemption, a root-owned file at the real path, or logged-in-only paths (synced plugins, dev-mods).

R1 with the long id: `claude 2.1.356 refused all four planted mods (2 s)`, exit 0. The kept log shows built-ins still let in: `plugin.register: cc-plugin-agents-md (builtin, ...), judged by core alone: admitted`.

**Evidence:** `FC1/run1.out`, `FC1/kept.long.debug.log:82-116`

---

## Claim 4: "The short id (sec-default@builtin) and a top-level allowManagedModsOnly do nothing here."

**Location:** `devcontainer-config/Dockerfile:555-556`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether either spelling stops the planted mods from a file on 2.1.356; does not establish other versions or the launch flag, where the short id does work.

R1 with `etc/short` and with `etc/toplevel`: both print `LOADED planted mods: flag user project cache`, exit 3.

**Evidence:** `FC1/run1.out`

---

## Claim 5: "a file that `node` cannot read is ignored with only a warning"

**Location:** `devcontainer-config/Dockerfile:560-561`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a mode-000 stand-in on 2.1.356; does not establish that the check shows that warning, and it does not (see claim 17).

R1 with an unreadable long-id file: all four mods loaded, exit 3. Claude's stderr held `Managed settings failed to load; policies from the failed source are NOT in effect: ... EACCES: permission denied`.

**Evidence:** `FC1/run1.out`, `FC1/kept.unread.err`

---

## Claim 6: "Either check exiting non-zero stops the build."

**Location:** `devcontainer-config/Dockerfile:560`
**Type:** Error-handling
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that both steps are bare `RUN` commands with nothing masking their status; does not establish an observed stopped build. Execution required, blocked: no Docker.

`:563` is `RUN /opt/claude-workflows/scripts/cc-mod-check.sh --control` and `:570` is `RUN /opt/claude-workflows/scripts/cc-mod-check.sh`. Neither has `|| true` or a pipe. Docker fails a build on a non-zero `RUN`, so nothing suggests the claim is false. The first image build settles it.

**Evidence:** `devcontainer-config/Dockerfile:563-570`

---

## Claim 7: the re-run on 2.1.356 ("521 lines of output, as in the stored run ... only the optional installed plugins"; "every case ended with the exit code of the design's table"; "one `sed` address in the harness was changed")

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:19-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored outputs, my own re-run of nine file/no-file cases, and the harness diff; does not establish the separate sketch run, whose output is not kept, or a re-run of `managed-file.sh` by me.

Both `managed-file.txt` files have 521 lines. R5 covers the whole file, not just 40 lines. Every differing hunk I read is a one-line or two-line change at the `init plugins` / `init skills` lines, which lack claude-md-management, code-simplifier and frontend-design. The exit codes in `H/results/mod-check-cases.txt` match the design's table. `cases2.sh` differs from `mod-check-cases.sh` in one line: address `^cd proj .*` became `^if run --version; then`.

That stored run used a build of the script from before the review-pass-1 fixes (before `words()`). My R1 repeats the main cases on HEAD with the same exit codes.

**Evidence:** `FC1/mf.diff`, `FC1/run1.out`, `H/results/mod-check-cases.txt`, `H/tools/cases2.sh:30`

---

## Claim 8: the table of changes to the sketch, plus the two "smaller ones"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:27-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both halves of all nine rows; does not establish the word "only" in the config-write row: bash's own redirection error would also reach stderr in the sketch.

Sketch halves, from `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`:
- Unknown words, and any "left out": `elif [[ "$verdicts" == *"left out"* ]]; then out+=" $m"`.
- Crash passes: the `case $rc` handles only `124|137` and `126|127`, then `return $rc`.
- No way forward: `unsure()` prints one line and exits 4.
- Ctrl-C (R3): the sketch printed `refused all four planted mods`, rc 0. The script printed `interrupted`, rc 4.
- Relative `TMPDIR` (R4): the sketch left `tmp.7goRFzceOc` behind. The script left nothing.
- Config writes: plain `printf ... > file` lines with no status check. The script chains them with `&&` into `setup || unsure`.
- Raw stderr: `$(head -c 300 "$T/err")`.
- Control text: `refused planted mods with no managed file`.
- Smaller ones: 125 is absent from the sketch, and `v=$(head -n 1 "$T/out")` keeps the suffix.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`, `scripts/cc-mod-check.sh:41-155`, `FC1/run3.out`, `FC1/run4.out`

---

## Claim 9: "The script arrives with the per-project payload layer, so each project's rebuild repeats the check (about a second here)."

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

---

## Claim 10: "A slow machine is the only cause that a retry mends."

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the script's exit-4 causes; does not establish how often each occurs.

Exit 4 also comes from `trap 'unsure "interrupted"' INT TERM HUP` (`scripts/cc-mod-check.sh:57`), from a kill (`124|137) unsure "out of time after $LIMIT s, or killed`, `:97`), and from a temp dir that could not be made (`:59`). A retry can mend an interruption, a one-off kill or a full disk too. Precise version: "the main cause".

**Evidence:** `scripts/cc-mod-check.sh:49-61`, `scripts/cc-mod-check.sh:95-100`

---

## Claim 11: the advice for unit 2 (no argument, never `--control`; output streams; version form; 65 seconds; SIGTERM; 300 printable ASCII bytes; codes 3 and 4 clash with the exit scan)

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:84-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed fact; does not establish timing through `devcontainer exec`, and `mkdir`, `mktemp` or bash can print other stderr lines before the finding when a write fails.

- `--control` with the file in place: exit 3 (R1).
- Success is one stdout line ending `(2 s)`. The finding, then `way forward:`, go to stderr (`>&2` on each `say`).
- The version prints as `2.1.356`.
- With a limit of 3 and a `claude` that ignores SIGTERM, the script ended 8.2 s from start (R3): limit plus 5.
- SIGTERM to the script alone, limit 4: ended after 4.1 s, rc 4.
- `Killed` line: seen in the stored "is killed" case.
- The launcher's own statuses: `1) exit 3 ;;   # the session planted something` and `*) exit 4 ;;   # the scan could not read .git`.

**Evidence:** `FC1/run1.out`, `FC1/run3.out`, `H/results/mod-check-cases.txt`, `devcontainer-config/cc-isolated.sh:1030-1034`

---

## Claim 12: "Q-494 ... needs different words. Its first observation is a line in the image build's output ... Its second observation ... stands."

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:90`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the watch's present text and the proposed equal observation; does not establish that a real image passes it.

The watch says `(1) the image build prints "refused all four planted mods"; (2) a logged-in session in that image ... logs "left out" for it` and `**Interim:** mods still load in cc-isolated, as before.` The script prints the quoted line, and the Dockerfile sets mode 0444 as root.

**Evidence:** `docs/working/watching.md:311-319`, `devcontainer-config/Dockerfile:564-568`

---

## Claim 13: the failure-pattern lines, the SIGINT gotcha and the three invariants

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:60-79`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four FP entries, untrappable SIGINT and the invariants; does not establish that bats itself starts tests with SIGINT ignored, or a fresh run of `cc-isolated-functions.bats` by me.

- `docs/failure-patterns.md`: FP-120 `empty-observation-judged-ok`, FP-150 `probe-ran-with-the-table-it-was-restructuring-flushed`, FP-162 `root-probe-can-never-observe-a-pass`, FP-168 `bare-bang-grep-cannot-fail-a-bats-test`. The glosses fit.
- R4: with SIGINT ignored on entry the trap did not run (`'end\n'`). With the default it did.
- The one `!` check in the bats file ends in `|| { echo ...; return 1; }` (`:188`).
- The final user is `node`, and the test pins the check as the last instruction, run as `node`. No COPY line is in the diff. The stored log of `cc-isolated-functions.bats` has 213 ok and 0 not ok.

**Evidence:** `docs/failure-patterns.md:262-310`, `test/scripts/cc-mod-check.bats:188`, `FC1/run4.out`

---

## Claim 14: "Wanted, and refused ... `GATE_CODE` in `scripts/lib/dev-cycle-read.sh`" and "The next release reinstalls Claude Code ..."

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:91-92`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the list and the caller list exist without this script, and the cache reasoning; does not establish the floor's verdict by running it, or an observed build.

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|...'` (`scripts/lib/dev-cycle-read.sh:1064`) does not match `cc-mod-check.sh`. The repo's instruction file names only `scripts/lite-review.py` and `test/skills/generate-reports.bash` as live callers. The install `RUN` text and its ARG both changed, so its cached layer is not reused.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `CLAUDE.md:10`, `devcontainer-config/Dockerfile:418-419`

---

## Claim 15: "Mods do not load": what stops, what keeps working, how it is checked, what is not covered

**Location:** `guides/devcontainer-setup.md:196-217`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the design's stored measurements and the Dockerfile steps; does not establish that hooks from the user's or project's own settings files keep running, which the design marks as inferred.

In the stored `file-long` phase, `init skills` still lists `dir:mixedskill`, the skill of a plugin that also holds a module, while the design's table gives "none load" and hooks "run" for that phase. The check runs twice, before and after the file (`devcontainer-config/Dockerfile:563`, `:570`).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:51-83`, `docs/working/research-2026-12-22-mod-gap-design.md` ("Evidence"), `devcontainer-config/Dockerfile:563-570`

---

## Claim 16: exit table rows "2", "3, `--control`" and "4, otherwise"

**Location:** `guides/devcontainer-setup.md:397-401`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these three rows; does not establish the other two (claims 17 and 18).

- Exit 2: `usage()` prints the message and `exit 2`. The timeout pattern is `^[1-9][0-9]{0,3}$`. The bats cases pass (R2, test 17).
- Exit 3 with `--control`: R1 printed `Either a managed settings file is already there, or this version refuses mods by itself`.
- Exit 4 otherwise: no start, a signal, a timeout and unknown words each reach `unsure` (R2, tests 6 and 8-14).

**Evidence:** `scripts/cc-mod-check.sh:35-52`, `scripts/cc-mod-check.sh:89-102`, `FC1/run1.out`, `FC1/run2.out`

---

## Claim 17: "3, plain run | `LOADED planted mods` | This version does not honour the managed file."

**Location:** `guides/devcontainer-setup.md:398`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the causes of exit 3 in a plain run; does not establish which cause is likeliest in a real build.

A version that ignores the option is one cause. R1 got the same line and exit 3 from an unreadable file and from both dead spellings, on a version that does honour a correct file. The exit-3 branch prints no part of claude's stderr, so the `EACCES` warning is not shown. The Dockerfile comment itself names the unreadable case (`:560-561`).

Precise version: "This version does not honour the managed file, or the file is missing, unreadable or misspelled."

**Evidence:** `FC1/run1.out`, `FC1/kept.unread.err`, `scripts/cc-mod-check.sh:138-144`

---

## Claim 18a: "4, with `admitted, did not run` ... Treat it as `LOADED`" (plain run)

**Location:** `guides/devcontainer-setup.md:400`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the plain run, where admission means the file did not stop the mod; does not establish that the failed write is always the reason: a session that ended before `session.start` would look the same.

`admitted) odd+=" $m(admitted, did not run)"` (`scripts/cc-mod-check.sh:131`) is reached when the log says admitted and no marker exists. The stored case "write call renamed, no file" shows it with exit 4.

**Evidence:** `scripts/cc-mod-check.sh:109-136`, `H/results/mod-check-cases.txt`

---

## Claim 18b: "4, with `admitted, did not run` ... Treat it as `LOADED`" (as the row reads for the `--control` step)

**Location:** `guides/devcontainer-setup.md:400`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the control step printing this text; does not establish how likely such a change in Claude Code is.

The two exit-3 rows are marked "plain run" or `--control`; this one is not. R1 ran `renamed.sh --control` (the mods' write call renamed) with no managed file. It exited 4 with `control: flag(admitted, did not run) ...`. In that step admission is the wanted result.

`LOADED` is defined two rows up as "This version does not honour the managed file. Do not work around the check". That is wrong here, because no managed file exists yet. The control step also runs first, so a renamed write call stops the build there and never reaches the plain run.

The guide gives no remedy for this case either: its last paragraph covers only "no mod was admitted, and the log wording has changed" (`:429`). The real fix is the write call in `plant()` (`scripts/cc-mod-check.sh:65-70`).

Fix: mark the row "4, plain run, with ...", and add one for `--control`: the probe mods' own write no longer works on this version, so fix `plant()`.

**Evidence:** `FC1/run1.out` (the `renamed.sh --control` case), `guides/devcontainer-setup.md:395-430`, `devcontainer-config/Dockerfile:563`

---

## Claim 19: "set `CC_MOD_CHECK_TIMEOUT` (seconds) in front of the script on both `RUN` lines" with "For 3, 4 and 5, commit the edit ... and run install.sh"

**Location:** `guides/devcontainer-setup.md:405-406`, `guides/devcontainer-setup.md:423`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the step-1 edit needs to take effect; does not establish an observed build with a longer limit.

The variable works in front of the command (`LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}`), and the bats patterns allow that form. But step 1 edits the Dockerfile, and the launcher builds from the installed copy: `"dockerfile": "${localEnv:CC_CONFIG_DIR}/Dockerfile"`. So step 1 also needs the commit, the trailer (the gate's pattern includes `Dockerfile`) and `install.sh`. The sentence lists only 3, 4 and 5; without the install the next launch is unchanged. Precise version: "For 1, 3, 4 and 5".

**Evidence:** `scripts/cc-mod-check.sh:45`, `devcontainer-config/devcontainer.json` (`build`), `hooks/live-verify-gate.sh` (`enforcement=`), `test/scripts/cc-mod-check.bats:405-409`

---

## Claim 20: "Versions before 2.1.328 probably lack the option (2.1.316 did not list its plugin)."

**Location:** `guides/devcontainer-setup.md:408-409`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the repo's evidence; does not establish the long id's behaviour on any version before 2.1.354.

The part in brackets is true: the owner's paste shows `version: 2.1.316` and an empty `built-in plugins:` list, in the control and the managed phase. It listed no built-in plugin at all. On 2.1.354 the plugin is listed whenever a managed file exists.

The 2.1.328 boundary is weaker. The changelog line, as the repo quotes it, is about letting "apps that embed Claude Code ... switch on the policy plugin's `allowManagedModsOnly` option", and that doc adds "That dates the embedding route ... not the file route". It also says whether 2.1.316 reads the option from a file "is unknown". "Probably" keeps the sentence from being wrong. To settle it, run the check on versions between 2.1.316 and 2.1.328.

**Evidence:** `docs/human-author/answers-12-15-26.txt:38-58`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:189`

---

## Claim 21: "This build is slow: the version is an input to every layer, so the Android, Rust and .NET ones are built again too."

**Location:** `guides/devcontainer-setup.md:411-415`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every layer after the base image by Docker's documented ARG rule; does not establish build time or that `DISABLE_AUTOUPDATER` stops updates in a real container.

`ARG CLAUDE_CODE_VERSION=latest` is at `:19`, before the first `RUN` (`:22`). RUN steps after an ARG take it as an implicit input ([Dockerfile reference](https://docs.docker.com/reference/dockerfile/)). The build arg and `containerEnv` are both in `devcontainer.json`, as the step says.

**Evidence:** `devcontainer-config/Dockerfile:14-22`, `devcontainer-config/devcontainer.json`

---

## Claim 22: steps 4 and 5, and "`install.sh`, which installs and blesses it. `cc-isolated --bless` alone would bless the unchanged installed copy."

**Location:** `guides/devcontainer-setup.md:416-427`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers cache inputs, the trailer rule and the two bless routes; does not establish a real recovery run on a host.

`containerEnv` is not a build arg. Editing it changes only the config hash, which enters at `ARG CC_CONFIG_HASH=""` (`devcontainer-config/Dockerfile:500`), below the install layer, so that layer stays cached. `install.sh` ends its config target with `"$DEST/cc-isolated.sh" --bless` (`:622`). `--bless` works on the installed dir, `${CLAUDE_DEVC_CONFIG_DIR:-$HOME/.config/claude-devcontainer}` (`devcontainer-config/cc-isolated.sh:86`). The gate's pattern covers `Dockerfile` and `devcontainer\.json`.

**Evidence:** `devcontainer-config/install.sh:622`, `devcontainer-config/cc-isolated.sh:86`, `devcontainer-config/cc-isolated.sh:880`, `hooks/live-verify-gate.sh` (`enforcement=`)

---

## Claim 23: "If exit 4 persists, no mod was admitted, and the log wording has changed, the fix is in `judge()` in the script, and in the stub"

**Location:** `guides/devcontainer-setup.md:429-430`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers where the wording is matched; does not establish the renamed-write case (claim 18b).

All three matched strings are in `judge()`: `grep -F "plugin.register: cc-probe-$1 ("`, `*": admitted")` and `*": hooks module left out by "*`. The stub holds its own `ADMITTED` and `LEFT_OUT`.

**Evidence:** `scripts/cc-mod-check.sh:109-120`, `test/scripts/cc-mod-check.bats` (`write_stub`)

---

## Claim 24: "Refreshing the image's Claude Code": new date, trailer, `install.sh`; the next launch reinstalls, rebuilds the Lean layer, runs the check; layers above stay cached

**Location:** `guides/devcontainer-setup.md:432-438`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the path from edit to rebuild in the code; does not establish an observed refresh (no Docker).

A bless after the edit changes `blessed_hash`. On launch, `if ! container_config_matches "${dc[@]}"` leads to `devcontainer up --remove-existing-container`, which builds. Layer order is as in claim 1.

**Evidence:** `devcontainer-config/cc-isolated.sh:984-992`, `devcontainer-config/Dockerfile:412-570`

---

## Claim 25: "the egress profile and the config hash come *below* every heavy layer in the Dockerfile (only the mod check follows them)" and "reinstalls CC only when the re-blessed change is the refresh date or sits above the install layer"

**Location:** `guides/devcontainer-setup.md:487-496`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers layer order, reading "the mod check" as its two checks plus the managed-file step; does not establish an observed cache hit.

Both ARGs (`:494`, `:500`) follow the elan `RUN` (`:473`), the last heavy layer. They are written in the `RUN` at `:531`. Only `:563`, `:565` and `:570` run after that.

**Evidence:** `devcontainer-config/Dockerfile:467-570`

---

## Claim 26: exit codes in the header, including "1 not used, so that an ordinary error cannot pass for a verdict"

**Location:** `scripts/cc-mod-check.sh:15-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every explicit exit and the tested paths; does not establish the status when the last `echo` cannot write to stdout, which would be bash's own 1.

The script's `exit` statements are `exit 2` (`:35`), `exit 0` (`:42`), `exit 4` (`:52`) and `exit 3` (`:143`, `:151`). There is no `exit 1`. R1 produced 0, 3 and 4; R2 covers 2.

**Evidence:** `scripts/cc-mod-check.sh:35-155`, `FC1/run1.out`, `FC1/run2.out`

---

## Claim 27: the "left out" reasoning ("one line per mod ... "Refused" needs that second line for every mod ... If an update rewords the line, this script says it cannot tell, and the fix is in judge() below")

**Location:** `scripts/cc-mod-check.sh:21-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers refused mods and the control; does not establish "cannot tell" for a plain run where mods load: a marker still gives exit 3 after a rewording, as bats test 11 pins.

The kept logs hold exactly one `plugin.register: cc-probe-NAME` line per mod, `admitted` or `hooks module left out by cc-plugin-sec-default`. Pass needs `ran` and `odd` empty, and a mod with no line goes to `odd` (`none) odd+=" $m(no verdict)"`).

**Evidence:** `FC1/kept.empty.debug.log:88-91`, `FC1/kept.long.debug.log:95-116`, `scripts/cc-mod-check.sh:109-145`

---

## Claim 28: "No key or login is passed on, so no request reaches a model."

**Location:** `scripts/cc-mod-check.sh:26-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the environment and the measured absence of IP connections on 2.1.356; does not establish that later versions make no other network call.

`env -i PATH="$PATH" HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG" ...` drops every key and points the config at a fresh dir. The session answers `Not logged in · Please run /login`. The orchestrator's re-run recorded `connections it tried in that case: 0`.

**Evidence:** `scripts/cc-mod-check.sh:93-94`, `FC1/kept.long.out`, `H/results/mod-check-cases.txt`

---

## Claim 29: "limits all claude calls together; a stalled one gets up to 5 seconds more before it is killed"

**Location:** `scripts/cc-mod-check.sh:28-29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the shared deadline and the grace period to whole-second precision; does not establish anything about child processes claude leaves behind.

`left=$((LIMIT - SECONDS))` with `timeout --foreground -k 5 "$left"`. R3 with limit 3 and a `claude` ignoring SIGTERM ended 8.2 s from start.

**Evidence:** `scripts/cc-mod-check.sh:89-102`, `FC1/run3.out`

---

## Claim 30: "Bash runs this once the claude call in progress has ended, so nothing is still writing to the temp dir when it goes."

**Location:** `scripts/cc-mod-check.sh:55-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers claude itself; does not establish that no background child of claude outlives it.

R3: SIGTERM sent to the script alone was acted on 3.7 s later, when the 4-second limit ended the call. TMPDIR was empty after every signal case.

**Evidence:** `scripts/cc-mod-check.sh:54-57`, `FC1/run3.out`

---

## Claim 31: "Claude's own words, on one line and without control bytes, so that they cannot pass for a line of this script."

**Location:** `scripts/cc-mod-check.sh:86-87`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all four places claude's output is printed; does not establish that the text cannot imitate the script mid-line, or cover the raw `$1` and `$LIMIT` in usage messages, which come from the caller.

R4 fed newline, CR, ESC, 0x9b, UTF-8 C1, NUL, DEL and U+2028: each byte became a space with `LC_ALL` set to C, C.UTF-8 and en_US.ISO-8859-1 (I did not check that the last locale is installed). The uses are `:98` (did not start), `:104` (version, cut at the first space) and `:137` (`stale`, used in both modes). No raw `$T/err` or `$T/out` is printed elsewhere.

**Evidence:** `scripts/cc-mod-check.sh:88`, `scripts/cc-mod-check.sh:98-105`, `scripts/cc-mod-check.sh:137`, `FC1/run4.out`

---

## Claim 32: "--foreground: without it a Ctrl-C at the terminal does not reach claude"

**Location:** `scripts/cc-mod-check.sh:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers process groups and a SIGINT sent to the group; does not establish it at a real terminal.

R3: with the option, claude's process group equals the script's, and the script ended 0.0 s after the signal. Without it, claude was in another group (2146817 against 2146664) and the script ended 6.5 s later.

**Evidence:** `FC1/run3.out`

---

## Claim 33: "a logged-out session always ends with 1"

**Location:** `scripts/cc-mod-check.sh:106-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers four stand-in cases on 2.1.356; does not establish other versions, and nothing depends on it.

The kept-log runs printed `session rc 1` with no file, the long id, a malformed file and an unreadable file.

**Evidence:** `FC1/run1.out`

---

## Claim 34: header: "a PATH that holds nothing else but the tools", "finds the planted mods where the real program looks for them", "log lines copied from a real debug log"

**Location:** `test/scripts/cc-mod-check.bats:5-9`, `test/scripts/cc-mod-check.bats:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two verdict lines and the four folders; does not establish that the real program consults every file the stub reads, and the stub's "Read hooks.json" filler line names the module where the real line names `hooks.json` (the script never reads it).

Real log: `plugin.register: cc-probe-flag (user, cc-probe-flag@inline), judged by core alone: admitted` and `... judged by cc-plugin-sec-default: hooks module left out by cc-plugin-sec-default`. The stub's `ADMITTED` and `LEFT_OUT` are the same text with the same ids (`inline`, `skills-dir`, `claude-plugins-official`). `check()` runs with `PATH="$BIN"` only.

**Evidence:** `FC1/kept.empty.debug.log:88-91`, `FC1/kept.long.debug.log:95-116`, `test/scripts/cc-mod-check.bats:19-30`

---

## Claim 35: "As strict as the real parser: an unknown option or a missing value is an error."

**Location:** `test/scripts/cc-mod-check.bats:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers unknown options and missing values for the four value-taking options; does not establish validation of the values themselves.

R2, real program: `error: unknown option '--nonsense'`, and `argument missing` for `--debug-file`, `--plugin-dir`, `--settings` and `--tools`, all rc 1. The stub rejects the same cases and also any option set other than the expected one.

**Evidence:** `FC1/run2.out`, `test/scripts/cc-mod-check.bats:66-83`

---

## Claim 36: "Exactly one of each", "Nothing else names the managed settings directory", "The check is the last instruction"

**Location:** `test/scripts/cc-mod-check.bats:413-425`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Dockerfile instructions with comments removed; does not establish that a file inside a COPY source, or a path built from a variable, leaves the directory alone.

`[[ -n "$step" && "$step" != *$'\n'* ]]` fails on zero or two matches. `[ "$(grep -cF /etc/claude-code <<<"$all")" -eq 1 ]` counts instructions. `[ "$check" = "$(tail -n 1 <<<"$all")" ]` pins the end. Tests 19-21 pass in R2; all 21 pass.

**Evidence:** `test/scripts/cc-mod-check.bats:390-428`, `FC1/run2.out`

---

## Claim 37: the commit messages

**Location:** commits `c819b753`, `a297e7fe`, `27c2635a`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the statements about content; does not establish anything about a live image, which the `Live-verified: no` trailers say plainly.

- c819b753 says "changed in eight places": the table at that commit has eight rows. HEAD has nine, because a297e7fe added the stderr row.
- c819b753 says the harness gives the same results on 2.1.356: see claim 7.
- a297e7fe's listed changes (one-line text, single-copy test, three guide additions) are all in the tree. Its "'admitted, did not run' means a mod got in" describes the guide text faulted in claim 18b.

**Evidence:** `git show c819b753:docs/working/research-2026-12-22-cc-mod-check-build.md`, `git show --stat a297e7fe`

---

## Claims Requiring Attention

### Incorrect
- **Claim 18b** (`guides/devcontainer-setup.md:400`): "Treat it as `LOADED`" is wrong for the control step, where admission is wanted and no file exists yet. That step runs first, so it is where a renamed write call would stop the build. Limit the row to the plain run and add a `--control` row pointing at `plant()`.

### Stale
- None.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-22-cc-mod-check-build.md:43`): the check repeats per egress profile and blessed config, not per project.
- **Claim 10** (`docs/working/research-2026-12-22-cc-mod-check-build.md:44`): a retry can also mend an interruption, a one-off kill or a temp-dir failure; say "main cause".
- **Claim 17** (`guides/devcontainer-setup.md:398`): exit 3 also comes from a missing, unreadable or misspelled file.
- **Claim 19** (`guides/devcontainer-setup.md:423`): step 1 edits the Dockerfile too, so it needs the same commit, trailer and `install.sh`; write "For 1, 3, 4 and 5".

### Unverifiable
- **Claim 6** (`devcontainer-config/Dockerfile:560`): needs one real image build with a failing check. Nothing suggests it is false.
- **Claim 20** (`guides/devcontainer-setup.md:408-409`): needs the check run on versions between 2.1.316 and 2.1.328. The changelog line dates a different route to the option.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format, returned as your final message.
- **Answered:** every item on the task's list has a verdict: script header and comments, Dockerfile comments, the guide's new sentences, the research doc's table, re-run, unit 2, Q-494 and failure-pattern lines, the bats comments, and the commit messages. No fabricated symbol or option was found, so nothing is owed to the hallucination-pattern log.
- **Out of scope:** code quality, the design's choice of control, unit 2, and the pass-1 review reports.
- **Escalate:** claim 18b before merge. Claims 17 and 19 are one-line fixes in the same guide section.
- **Questions / Decisions:** none. No probe process is left running, and the worktree is clean.

Sources: [Dockerfile reference](https://docs.docker.com/reference/dockerfile/), [Build cache invalidation](https://docs.docker.com/build/cache/invalidation/)
