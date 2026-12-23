# Code Fact-Check Report

**Commit:** c819b753
**Replication:** k=1 (loop pass, decision 031)
**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-22-cc-mod-check-build`)
**Scope:** branch diff `main...HEAD` on `feat/cc-mod-check` (5 files and the commit message)
**Checked:** 2026-12-22 (executions 2026-12-23 00:45–00:57 UTC)
**Total claims checked:** 32
**Summary:** 22 verified, 5 mostly accurate, 1 stale, 1 incorrect, 3 unverifiable

**Conventions used below**
- `FC` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc`. Raw outputs are in `FC/logs/`. `H` = its sibling `h/`.
- `RUNS` = `runs/mod-gap-design-2026-12-22`.
- Real Claude Code runs were 2.1.356, logged out.
- No claim matches an entry in `docs/reviews/hallucination-patterns.md`. The one Incorrect is not a fabricated symbol, so nothing belongs in that log.

**Executions** (cited by letter)

| | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 300 bats test/scripts/cc-mod-check.bats` | worktree | 0 (21/21 ok) | 00:45 | `FC/logs/bats.txt` |
| E2 | `timeout 500 bats test/cc-isolated-functions.bats`, then `bats -f <names of the remaining cases>` | worktree | First run hit my own limit: 124 after 204/213 ok, none failing. Second run: 0, covers the rest | 00:46, 00:55 | `FC/logs/bats-iso.txt`, `FC/logs/bats-iso-tail.txt` |
| E3 | `timeout 110 bash H/tools/mod-check-cases.sh FC/sk` (the design's sketch, unchanged harness) | `FC/sk` | 0 | 00:48 | `FC/logs/sketch-cases.txt` |
| E4 | `timeout 110 bash probe.sh` | `FC` | 0 | 00:49 | `FC/logs/probes.txt` |
| E5 | `timeout 110 bash dup.sh` (a second copy of each Dockerfile line, in a scratch copy) | `FC` | 0 | 00:50 | `FC/logs/dup.txt` |
| E6 | `timeout 60 python3 fg.py …` (Ctrl-C with and without `--foreground`) | `FC/p` | 0 | 00:56 | `FC/logs/fg.txt` |

---

## Claim 1: "the design's check sketch was changed in eight places, listed in the research doc"

**Location:** commit c819b753, body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and list against the sketch; does not establish that the unlisted changes matter.
**Legibility-target:** for-author

The research table has eight rows and all are true (Claim 9), but the script differs from the sketch in more places:
- Exit 125 is now handled: `125|126|127) unsure "claude did not start…` (`scripts/cc-mod-check.sh:94`). The sketch has `126|127)`.
- The version is trimmed: `v=${v% (Claude Code)}` (`scripts/cc-mod-check.sh:100`). The sketch has `v=$(head -n 1 "$T/out")`. The research doc mentions this only as advice for unit 2.

Precise version: "eight notable changes".

**Evidence:** `scripts/cc-mod-check.sh:92-101`, `RUNS/tools/cc-mod-check.sh.txt`

---

## Claim 2: "a new value re-runs the install (and the small elan layer below)… not at the top of the file, where a new value would also rebuild the Android, Rust and .NET layers"

**Location:** `devcontainer-config/Dockerfile:412-416`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers layer order and use of the argument, with Docker's documented ARG cache rule; does not establish a real build, and the comment leaves out that the per-project tail below also re-runs.
**Legibility-target:** for-orchestrator-synthesis

- The argument is used: `RUN : "$CLAUDE_CODE_REFRESH" && npm install -g …` (`Dockerfile:418`).
- Android (`:241`), Rust (`:305`) and .NET (`:363`) are above it. elan (`:472`) is below.
- `devcontainer.json` does not pass the argument, so the Dockerfile default is what counts (paraphrased — no quote available because the claim is an absence in `build.args`).

**Evidence:** `devcontainer-config/Dockerfile:241-472`, `devcontainer-config/devcontainer.json:27-60`

---

## Claim 3: "makes Claude Code refuse every mod that is not itself managed"

**Location:** `devcontainer-config/Dockerfile:551`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers user-tier and built-in modules in stored logged-out logs with the long-id file; does not establish logged-in-only paths (synced plugins, dev-mods).
**Legibility-target:** for-author

Claude Code's own built-in hooks modules still load with the file in place: `plugin.register: cc-plugin-agents-md (builtin, …), judged by core alone: admitted` (`H/long.log:83`; five more at `:84-88`). All four planted ones are left out (`:95-116`).

Precise version: "every mod that is neither managed nor built in".

**Evidence:** `H/long.log:82-116`

---

## Claim 4: "works in this file only under the long id. The short id … and a top-level allowManagedModsOnly do nothing here"

**Location:** `devcontainer-config/Dockerfile:553-555`; also `docs/working/research-2026-12-22-cc-mod-check-build.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mod loading on 2.1.356 through the stand-in directory; does not establish a root-owned file at the real path.
**Legibility-target:** for-orchestrator-synthesis

E3 gave "file, long id: exit 0", "file, short id: exit 3" and "file, top-level key: exit 3". The Dockerfile's JSON has the same content as the `long` stand-in.

**Evidence:** E3, `FC/logs/sketch-cases.txt`, `H/results/mod-check-cases.txt`

---

## Claim 5: "A loaded one answers tool calls before the deny rules and the hooks see them, and a session can write one"

**Location:** `devcontainer-config/Dockerfile:549-550`; also `guides/devcontainer-setup.md:198-200`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers Read calls in the stored fake-API run on 2.1.354; not re-run on 2.1.356, and does not establish other tools.
**Legibility-target:** for-orchestrator-synthesis

- Without the file, the mods answered: `s1.txt | is_error=True | <tool_use_error>MOD-ANSWERED: CANARY-S1-…`, and the same for s2.
- The hook log lists only `T/proj/s4.txt` and `T/proj/s5.txt`, so the hook never saw s1 or s2.

**Evidence:** `RUNS/results/deny-file-empty.txt:5-27`

---

## Claim 6: "a file that `node` cannot read is ignored with only a warning"

**Location:** `devcontainer-config/Dockerfile:559-560`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the author's stored 2.1.356 run with an unreadable file; does not establish an unreadable parent directory.
**Legibility-target:** for-orchestrator-synthesis

The run shows `Managed settings failed to load; policies from the failed source are NOT in effect:` on stderr, and all four mods `LOADED`.

**Evidence:** `H/results/managed-file.txt:450-474`

---

## Claim 7: "Either check exiting non-zero stops the build"

**Location:** `devcontainer-config/Dockerfile:559`; also `guides/devcontainer-setup.md:208-210` and the commit body
**Type:** Error-handling
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step order, users and script exit codes by reading; does not establish that the steps work or stop a real build.
**Legibility-target:** for-orchestrator-synthesis

Blocker: execution required, and there is no Docker here. The parts that can be read are right:
- The two checks are bare `RUN` lines (`Dockerfile:562`, `:569`), each under `USER node` (`:546`, `:568`).
- `install.sh` stages `scripts` (`CLAUDE_HOME_SRC=(… hooks scripts)`, `install.sh:146`), and the Dockerfile makes `*.sh` files 0555.

The commit's `Live-verified: no` says the same.

**Evidence:** `devcontainer-config/Dockerfile:530-569`, `devcontainer-config/install.sh:146`

---

## Claim 8: The re-run on 2.1.356: "521 lines of output, as in the stored run"; "every case ended with the exit code of the design's table"; one `sed` address changed

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:17-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both harness outputs, for the sketch and the finished script; does not establish `managed-file-2.sh` or the deny probe on 2.1.356.
**Legibility-target:** for-orchestrator-synthesis

- Both files have 521 lines. I diffed the whole file, not only the first 40 lines. With times, versions, temp names and the three optional plugins removed, nothing differs.
- My own sketch run (E3) and the author's stored run of the final script both give the same 38 exit results as the design's stored run.
- `cases2.sh` differs from the stored harness in one line: `s|^cd proj .*|` became `s|^if run --version; then|`. The tested copy of the script is identical to HEAD.

**Evidence:** E3, `FC/logs/sketch-cases.txt`, `H/results/`, `RUNS/results/`

---

## Claim 9: The table of changes to the sketch, all eight rows

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:27-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Rows 5 and 6 were executed on both versions, the "Now" halves of rows 1, 3 and 4 by E1, the rest read; does not establish completeness (Claim 1).
**Legibility-target:** for-orchestrator-synthesis

- **Rows 1 and 2:** the sketch tests `[[ "$verdicts" == *"left out"* ]]` over all of a mod's lines, so an unknown extra line was ignored.
- **Row 3:** the sketch's `case $rc` handles only 124, 137, 126 and 127, so 139 fell through.
- **Row 4:** no "way forward" text exists in the sketch.
- **Row 5 (E4):** a `claude` that catches SIGINT and exits gave sketch exit **0** ("refused all four planted mods") and new exit 4 ("interrupted"). The old fault was a false pass, stronger than "bash could carry on".
- **Row 6 (E4):** with a relative `TMPDIR`, the sketch exited 4 and left one directory behind. The new script exited 0 and left none.
- **Row 7:** the sketch's config `printf` lines have no status check. The new ones are chained into `setup || unsure`.
- **Row 8:** the sketch says `refused planted mods with no managed file:`.

**Evidence:** E1, E4, `FC/logs/probes.txt`, `RUNS/tools/cc-mod-check.sh.txt`, `scripts/cc-mod-check.sh:56-151`

---

## Claim 10: "21 cases"; the image still ends as `USER node`; COPY sources and tail unchanged (`cc-isolated-functions.bats` passes); `CLAUDE_CODE_VERSION` unchanged

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:12`, `:59-61`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test count, both suites and the diff; does not establish a built image.
**Legibility-target:** for-orchestrator-synthesis

`bats --count` gives 21, all passing. All 213 cases of the other suite passed, over two runs (E2). The diff touches no `COPY` line and not `devcontainer.json` (paraphrased — no quote available because the claim is an absence in the diff).

**Evidence:** E1, E2, `FC/logs/bats.txt`, `FC/logs/bats-iso.txt`, `FC/logs/bats-iso-tail.txt`

---

## Claim 11: Adding the script to `GATE_CODE`, and naming it in the instruction file, were "refused to this unit by the self-merge floor"

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:89`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the floor's rules by reading; does not establish a run of the floor on such a diff.
**Legibility-target:** for-orchestrator-synthesis

- `GATE_CODE='…|^scripts/lib/|…'` (`scripts/lib/dev-cycle-read.sh:1064`) matches the file that would be edited, and `floor()` sets `FLOOR_WHY=gate` for it.
- Instruction files have their own refusal word, `instr) echo "an instruction or prompt file…`.
- `cc-mod-check.sh` is not in the list today.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `:1091-1130`

---

## Claim 12: The advice for unit 2 (no argument, never `--control`; stderr then "way forward"; one stdout line; version form; 65 seconds; SIGTERM; unfiltered text)

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:81-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet from outputs and code; does not establish behaviour through `devcontainer exec`.
**Legibility-target:** for-orchestrator-synthesis

- "file, long id, --control: exit 3" (E3 and the author's run). The version prints as `2.1.356`.
- SIGTERM sent to bash alone was acted on after 3.2 s, when the stub had ended (E4).
- Limits: `-k 5 "$left"` with `LIMIT` 60 (`scripts/cc-mod-check.sh:44`, `:90`).
- Two details unit 2 should know. When `claude` is killed by SIGKILL, bash prints its own `… Killed env -i …` line before the finding. The 300-byte cap covers only the stderr text; the version is an uncapped first line.

**Evidence:** E3, E4, `FC/logs/probes.txt`, `H/results/mod-check-cases.txt`, `scripts/cc-mod-check.sh:48-101`

---

## Claim 13: Q-494's first observation is build output "which only the host sees", its second stands, and its interim line needs changing

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of the watch entry; does not establish that an in-container run equals the build's, since a container may have updated its Claude Code and does not re-run the control step.
**Legibility-target:** for-orchestrator-synthesis

- The entry says `(1) the image build prints "refused all four planted mods"; (2) a logged-in session … logs "left out" for it.`
- Its interim is `mods still load in cc-isolated, as before.`
- The doc gives the second as `hooks module left out by`, which is tighter wording than the entry's own.

**Evidence:** `docs/working/watching.md:311-319`

---

## Claim 14: Gotchas: the write guard refuses such Bash commands "even when it writes elsewhere"; the FP entries; no bare `! grep`

**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:69-77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the guard's observed refusals, the FP entries and the bats file's negative checks; does not establish that bats itself starts tests with SIGINT ignored, or that every read-only command naming these paths is allowed.
**Legibility-target:** for-orchestrator-synthesis

- The guard refused my own commands that named such paths while writing only to scratch: `Bash write that names a protected policy file`. Read-only commands naming them mostly passed.
- FP-120, FP-150, FP-162 and FP-168 all exist with matching causes (`docs/failure-patterns.md:262-310`).
- The bats file's only `!` command is `! cmp -s … || { …; return 1; }`.

**Evidence:** `docs/failure-patterns.md:262-310`, `test/scripts/cc-mod-check.bats:184-189`

---

## Claim 15: "What stops working" and "What keeps working"

**Location:** `guides/devcontainer-setup.md:204-207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers planted plugins, skills, `--settings` hooks and a plugin command hook, logged out; does not establish hooks in the user's or project's own settings files, which the design calls inferred.
**Legibility-target:** for-orchestrator-synthesis

With the long-id file, the `init skills` line still lists `dir:mixedskill` (a plugin holding both a module and a skill), `plain:plainplug` and `plainskill`. Both hook lines say `ran`.

**Evidence:** `H/results/managed-file.txt:51-83`

---

## Claim 16: "What the check does not cover: a logged-in session … and a Claude Code that updated itself after the build"

**Location:** `guides/devcontainer-setup.md:211-212`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two named gaps; the list is not complete, since `--plugin-url`, synced plugins and dev-mods are not planted either.
**Legibility-target:** for-orchestrator-synthesis

`env -i PATH="$PATH" HOME="$T/home" …` (`scripts/cc-mod-check.sh:89`) removes any login, and only the Dockerfile calls the script.

**Evidence:** `scripts/cc-mod-check.sh:89-90`, `devcontainer-config/Dockerfile:562-569`

---

## Claim 17: "The image build stops … No container starts."

**Location:** `guides/devcontainer-setup.md:388-389`; also `docs/working/research-2026-12-22-cc-mod-check-build.md:90`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the launcher's order of steps; does not establish what the devcontainer CLI does with the old container when a build fails.
**Legibility-target:** for-author

For a project that already has a container, the launcher first runs `devcontainer up "${dc[@]}"`, which reuses the old container. Only then does it run `if ! container_config_matches …; then … devcontainer up --remove-existing-container`. A failed build there ends the launcher under `set -euo pipefail` (`cc-isolated.sh:83`). So the old container can be started, but no Claude Code session is.

Precise version: "No session starts."

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `:985-1000`

---

## Claim 18a: Exit table, rows for 2, "3, plain run" and "3, --control"

**Location:** `guides/devcontainer-setup.md:397-399`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers codes, quoted words and causes for a build; on a bare host, exit 3 only means there is no managed file.
**Legibility-target:** for-orchestrator-synthesis

The quoted strings match the outputs `LOADED planted mods:` and `refused planted mods:`, and both exit 3. A bad argument exits 2 with a usage message.

**Evidence:** E1, `FC/logs/bats.txt`, `H/results/mod-check-cases.txt`

---

## Claim 18b: Exit 4: "Claude Code did not start, ran out of time, or logs in words the script does not know. The control may still hold, but nothing shows it."

**Location:** `guides/devcontainer-setup.md:400`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the causes of exit 4 in a plain run; does not establish how likely each is.
**Legibility-target:** for-author

One cause is missing, and for it the reassurance points the wrong way. A mod that Claude Code **admitted** but that left no marker also gives exit 4. There the log says the mod got in, so the control is probably not holding. The case "the mods' write call renamed", with no file, printed `cannot tell … flag(admitted, did not run) …` with exit 4.

A reader who sees `admitted, did not run` should treat it like exit 3. An interrupted run and a failed temp dir are also exit 4 and unlisted; those are minor.

**Evidence:** E1 (cases 7 and 10), `H/results/mod-check-cases.txt`, `scripts/cc-mod-check.sh:119-132`

---

## Claim 19: "Versions before 2.1.328 probably lack the option (2.1.316 did not list its plugin)."

**Location:** `guides/devcontainer-setup.md:406-407`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The parenthesis is true; the inference about earlier versions is not established.
**Legibility-target:** for-orchestrator-synthesis

- In the owner's paste, `version: 2.1.316` is followed by an empty `built-in plugins:` list. It is empty for every plugin, not only this one.
- The changelog's first mention is under 2.1.328, but it is about "apps that embed Claude Code". An earlier review (rubric row A11 of the 2.1.354 probe) already recorded that it is not a proven minimum.
- The word "probably" carries this honestly. Settling it needs an old version run with the long-id file.

**Evidence:** `/workspace/docs/human-author/answers-12-15-26.txt:36-57`, `/home/node/.claude/cache/changelog.md:2806`

---

## Claim 20a: Where the edits go, the trailer, and `install.sh` versus `cc-isolated --bless`

**Location:** `guides/devcontainer-setup.md:408-419`, `:428-429`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers file locations, the commit gate and the install and bless paths; does not establish the effect of the edits (Claim 20b).
**Legibility-target:** for-orchestrator-synthesis

- `"CLAUDE_CODE_VERSION": "latest"` is in `build.args`, and `containerEnv` exists.
- The gate covers both files: `enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|…'` (`hooks/live-verify-gate.sh:116`).
- `install.sh` copies the files, then runs `"$DEST/cc-isolated.sh" --bless` (`install.sh:622`).
- `--bless` alone is documented as "re-bless the installed config".

**Evidence:** `devcontainer-config/devcontainer.json:27-60`, `hooks/live-verify-gate.sh:116`, `devcontainer-config/install.sh:590-625`, `devcontainer-config/cc-isolated.sh:15-16`

---

## Claim 20b: The recovery and refresh procedures work ("The install layer stays cached…"; "The next launch reinstalls Claude Code…"; "The layers above stay cached")

**Location:** `guides/devcontainer-setup.md:404-415`, `:426-431`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with layer order and launcher logic; does not establish a real build, or that auto-update stays off.
**Legibility-target:** for-orchestrator-synthesis

Blocker: execution required, and there is no Docker. Nothing I read contradicts it:
- A bless changes the config hash, and the launcher then rebuilds.
- `CC_CONFIG_HASH` sits in the tail (`Dockerfile:499`), below the install (`:418`).

One consequence the guide does not mention: `ARG CLAUDE_CODE_VERSION` is at `Dockerfile:19`. By Docker's documented rule for ARGs, step 3's version edit re-runs every `RUN` after that line, including the heavy layers. The guide promises caching only for step 4 and for the refresh, so no sentence is wrong.

**Evidence:** `devcontainer-config/Dockerfile:19`, `:417-418`, `:493-499`, `devcontainer-config/cc-isolated.sh:920-1000`

---

## Claim 21: "the egress profile and the config hash are the *last* layer in the Dockerfile"

**Location:** `guides/devcontainer-setup.md:484-485`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the layer order; the conclusion, that projects still share every heavy layer, still holds.
**Legibility-target:** for-author

This branch edited the sentence around this clause and made the clause false. The layer that writes the profile and hash is `Dockerfile:530`. Three `RUN` layers now follow it: `:562` (control), `:564` (the file) and `:569` (check).

Accurate version: they are in the per-project tail, which ends with the mod-check steps.

**Evidence:** `devcontainer-config/Dockerfile:484-569`

---

## Claim 22: Exit codes, with "1 not used, so that an ordinary error cannot pass for a verdict"

**Location:** `scripts/cc-mod-check.sh:15-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every explicit exit and one ordinary error; does not establish that 1 is never seen.
**Legibility-target:** for-orchestrator-synthesis

The only explicit exits are 0, 2, 3 and 4. An ordinary error does surface as 1, as the reasoning expects: with stdout on `/dev/full`, the run ended `echo: write error: No space left on device`, exit 1 (E4).

**Evidence:** E1, E4, `FC/logs/probes.txt`, `scripts/cc-mod-check.sh:29-151`

---

## Claim 23: One log line per mod; "Refused" needs the "left out" line for every mod; a reworded line gives "cannot tell", fixed in `judge()`

**Location:** `scripts/cc-mod-check.sh:21-24`; also `guides/devcontainer-setup.md:423-424`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four planted paths; does not establish `--plugin-url`, a fifth load path the design measured, so "one per load path" (`:3`) means these four.
**Legibility-target:** for-orchestrator-synthesis

- Real logs hold exactly one `plugin.register: cc-probe-…` line per mod (`H/empty.log:88-91`, `H/long.log:95-116`).
- With the line renamed, the long-id file gives exit 4. A mod that ran still gives exit 3 in a plain run, because its marker counts first.

**Evidence:** E1 (cases 6-8 and 11), `H/results/mod-check-cases.txt`, `scripts/cc-mod-check.sh:106-139`

---

## Claim 24: "No key or login is passed on, so no request reaches a model."

**Location:** `scripts/cc-mod-check.sh:26-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the image's conditions; does not establish a host whose managed settings supply credentials.
**Legibility-target:** for-orchestrator-synthesis

`env -i` passes six named variables, none of them a key. The session prints `Not logged in · Please run /login`. With all connections made to fail, the traced case recorded `connections it tried in that case: 0`, in both my E3 run's harness and the author's.

**Evidence:** E3, E4, `FC/logs/sketch-cases.txt`, `H/results/mod-check-cases.txt`, `scripts/cc-mod-check.sh:89-90`

---

## Claim 25: "CC_MOD_CHECK_TIMEOUT (seconds, default 60) limits all claude calls together."

**Location:** `scripts/cc-mod-check.sh:28`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both calls under one deadline; the kill grace adds up to 5 s, which the header does not say.
**Legibility-target:** for-orchestrator-synthesis

`local left=$((LIMIT - SECONDS))` is computed for each call from one counter (`:87`). Stubs that hang in either call end at the limit (E1, case 14).

**Evidence:** E1, `FC/logs/bats.txt`, `scripts/cc-mod-check.sh:44-47`, `:85-98`

---

## Claim 26: "Bash runs this once the claude call in progress has ended…" and "--foreground: without it a Ctrl-C at the terminal does not reach claude"

**Location:** `scripts/cc-mod-check.sh:54-55`, `:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `claude` process itself; "nothing is still writing" does not cover a child that outlives it.
**Legibility-target:** for-orchestrator-synthesis

- SIGTERM to bash alone: exit 4 after 3.2 s, once the stub had ended, with the temp dir gone (E4).
- SIGINT to the process group: exit 4 after 0.0 s with `--foreground`, and after 3.3 s in a copy without it, so the signal had not reached the stub (E6).

**Evidence:** E4, E6, `FC/logs/probes.txt`, `FC/logs/fg.txt`

---

## Claim 27: "a logged-out session always ends with 1"

**Location:** `scripts/cc-mod-check.sh:102-103`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers 2.1.354 and 2.1.356, with stored runs loaded, refused and malformed; "always" is not established for other versions, and the script does not depend on it.
**Legibility-target:** for-orchestrator-synthesis

My run printed `Not logged in · Please run /login -> exit 1`. The stored phases I read also show `claude -p rc=1`.

**Evidence:** E4, `FC/logs/probes.txt`, `H/results/managed-file.txt`

---

## Claim 28: "a stub on a PATH that holds nothing else but the tools the script uses"

**Location:** `test/scripts/cc-mod-check.bats:5`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tool list; the isolation itself holds, with no network-capable tool besides `python3`.
**Legibility-target:** for-author

The list is `bash cat env grep head mkdir mktemp python3 rm sed sleep timeout` (`:23`). The script never uses `cat`, `sleep` or `python3` (a word grep of the script finds none). `python3` is there for the stub; I found no user of `cat` or `sleep` on that PATH.

Precise version: "the tools the script and the stub use", with those two dropped.

**Evidence:** `test/scripts/cc-mod-check.bats:20-26`, `scripts/cc-mod-check.sh:1-151`

---

## Claim 29: The stub "takes only the arguments the script may pass", is "as strict as the real parser", and "writes log lines copied from a real debug log"

**Location:** `test/scripts/cc-mod-check.bats:5-9`, `:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unknown options, missing values and the admitted and left-out lines; the "deferred" line is invented on purpose, and the stub's exit status for errors (64) is not the real one (1).
**Legibility-target:** for-orchestrator-synthesis

- The real program refuses the same things: `error: unknown option '--nosuchoption'` and `error: option '--debug-file <path>' argument missing` (E4).
- The `ADMITTED` and `LEFT_OUT` strings match `H/empty.log:88` and `H/long.log:95` word for word. The 2.1.354 lines have the same wording (`RUNS/results/managed-file.txt:80-83`).

**Evidence:** E4, `FC/logs/probes.txt`, `H/empty.log:58-91`, `H/long.log:95-116`

---

## Claim 30: "One line each: a second copy would make the comparisons below fail on a newline."

**Location:** `test/scripts/cc-mod-check.bats:407`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a second copy placed just before the final check, for each line; does not establish every other position, some of which do fail on order.
**Legibility-target:** for-author

The comparisons use `${control%% *}`, which cuts at the **first** space. With two matching lines that leaves only the first line's number, with no newline, so `-lt` still works. The `== *" node RUN "*` patterns also match two lines.

| Second copy of | Case 19 (order and user) | Case 20 (the JSON) |
|---|---|---|
| control step | passes | passes |
| managed-file step | passes | passes |
| payload `chown` | passes | passes |
| final check | fails, on the `tail -n 1` equality | passes |

The managed-file row matters most. The second copy I added wrote the **dead short id** over the good file just before the check, and all three Dockerfile cases still passed, because `re.search` reads only the first match. A real build should still catch it, since the check would see the mods load. The static tests do not give the protection the comment claims.

**Evidence:** E5, `FC/logs/dup.txt`, `test/scripts/cc-mod-check.bats:399-433`

---

## Claims Requiring Attention

### Incorrect
- **Claim 30** (`test/scripts/cc-mod-check.bats:407`): a second control, managed-file or payload line does not fail the tests, even one that writes the dead short id. Assert one match for each, or correct the comment.

### Stale
- **Claim 21** (`guides/devcontainer-setup.md:484-485`): the egress profile and config hash are no longer the last layer; three mod-check layers follow.

### Mostly Accurate
- **Claim 18b** (`guides/devcontainer-setup.md:400`): the exit 4 row omits "admitted, did not run", where the control is probably *not* holding, yet the row says it may still hold.
- **Claim 3** (`devcontainer-config/Dockerfile:551`): built-in modules still load; say "neither managed nor built in".
- **Claim 17** (`guides/devcontainer-setup.md:389`): an existing old container can still be started; say "No session starts".
- **Claim 1** (commit c819b753): more than eight changes to the sketch; exit 125 and the version trim are not in the table.
- **Claim 28** (`test/scripts/cc-mod-check.bats:5`): `python3` is for the stub, and nothing seems to use `cat` or `sleep`.

### Unverifiable
- **Claim 7** (`devcontainer-config/Dockerfile:559`): needs a real image build.
- **Claim 19** (`guides/devcontainer-setup.md:406-407`): needs an old version run with the long-id file. The text already says "probably".
- **Claim 20b** (`guides/devcontainer-setup.md:404-431`): needs Docker, to see the recovery and refresh steps work.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message."
- **Answered:** every item on your list. The script header, the sketch table, the re-run and the stub's claims were executed; the Dockerfile, guide, unit 2 and Q-494 text was checked against the code and stored runs. One Incorrect and one Stale need an edit. Nothing contradicts the pick or the long id.
- **Out of scope:** code quality, whether the design is right, and the launch check (unit 2). Nothing was written in the worktree, the home config directory or `/etc`. No process of mine is still running.
- **Escalate:** nothing blocks on the owner. The real root-owned path stays unseen until the first image build, as the commit's `Live-verified: no` says.
- **Questions / Decisions:** for Claim 30, I suggest fixing the test rather than only the comment, since a duplicate managed-file line with a dead spelling passes today.
