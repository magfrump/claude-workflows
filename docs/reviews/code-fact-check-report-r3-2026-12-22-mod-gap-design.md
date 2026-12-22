# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-mod-gap-design (branch `research/mod-gap-design`)
**Commit:** 78a05213
**Scope:** `git diff main...HEAD` without `docs/reviews/`: the research doc, `runs/mod-gap-design-2026-12-22/`, and the messages of the four commits that touch them
**Checked:** 2026-12-21 18:44-18:48 PST (2026-12-22 UTC)
**Total claims checked:** 33 (24 slots, some split)
**Summary:** 22 verified, 5 mostly accurate, 0 stale, 4 incorrect, 2 unverifiable

**Conventions**
- "DOC" is `docs/working/research-2026-12-22-mod-gap-design.md`. "RUN" is `runs/mod-gap-design-2026-12-22`.
- Prose with no quote is `paraphrased — no quote available because the evidence is a many-line result file or spans several files`. The Evidence line gives the places.

**Execution record E1** (used by the `executed` claims)
- Command: `timeout 115 bash /tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r3/probe.sh`
- Working directory: that `r3` directory. Exit code: 0. Time: 2026-12-22T02:47:01Z to 02:47:17Z.
- Output: `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r3/probe.out`
- It runs the committed sketch, unmodified, on Claude Code 2.1.354. It uses the supplied `p3/etcredir` and the loop's own stand-in directories, read-only. `cmp` showed the six I compared (long, both, short, toplevel, hooksonly, bad) equal to `RUN/etc/*.json.txt`. `mods-hook2` and `empty` were used without a comparison.

**What I did not re-run**
- The write guard refused a Bash command of mine that copied the fixtures. I used the existing stand-ins instead and did not get round it.
- So `mod-check-cases.sh`, `managed-file.sh` and `managed-file-2.sh` were not re-run. That includes the user-`settings.json` undo case.

---

## Claim 1: Commit messages (20ce8c04, 32b16c8d, 4182747b, 78a05213)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:1`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each message says changed, against its diff; does not establish the messages' account of what the review passes found.
**Legibility-target:** for-orchestrator-synthesis

32b16c8d adds the result-object test (`grep -q '"type":"result"' out.json`) and re-records the cases. 4182747b brings the per-mod log verdict, strict arguments and one deadline (`RUN/tools/cc-mod-check.sh.txt:20-28`, `:52-54`, `:67-74`). 78a05213 changes one DOC line.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:20-84`, `docs/working/research-2026-12-22-mod-gap-design.md:260`

---

## Claim 2: DOC Summary, five points

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:10-14`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the long, short, top-level and both-ids file results, the five load paths, 564 verdicts, and the 2.1.316 and 2.1.328 versions; does not establish that a root-owned file at the real path, or a logged-in session, behaves the same.
**Legibility-target:** for-orchestrator-synthesis

E1: long and both exit 0; short and top-level exit 1. The fifth path is `--plugin-url` (`RUN/results/managed-file-2.txt:141`, `:170`). The retest file says "564 verdicts, all as expected" under `etc/both`. The probe-rerun doc does recommend the short id for the file.

**Evidence:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r3/probe.out`, `runs/mod-gap-design-2026-12-22/results/retest-under-file.txt:1-5`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:140-171`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:186-189`

---

## Claim 3: "The threat" and its ten-row table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:16-35`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ten families matching the mod-gap doc's list one for one, and each measured/inferred tag; does not establish the two rows DOC marks inferred (synced plugins, dev-mods).
**Legibility-target:** for-orchestrator-synthesis

The source lists ten bullets under "What a follow-up unit would change", in the same order. S1 reads "honest slips by a same-uid loop, not a deliberately hostile one". `.gitignore` holds `.claude/`.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:201-212`, `docs/constraints.md:15`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:51-72`

---

## Claim 4: "What exists"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:37-42`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Dockerfile, launcher, `install.sh` and guide statements; does not establish runtime behaviour in a real container.
**Legibility-target:** for-orchestrator-synthesis

- Install line: `RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` (`devcontainer-config/Dockerfile:411`), after `USER node` (`:379`). The file ends `USER node` (`:539`).
- `find /opt/claude-workflows ... -name '*.sh' ... -exec chmod 0555` makes a new script executable. `CLAUDE_HOME_SRC` includes `scripts` (`devcontainer-config/install.sh:146`).
- `main` probes, re-asserts the firewall on a failure, and probes once more.

**Evidence:** `devcontainer-config/Dockerfile:379-411`, `devcontainer-config/Dockerfile:510-539`, `devcontainer-config/install.sh:146`, `devcontainer-config/cc-isolated.sh:614-742`, `devcontainer-config/cc-isolated.sh:976-1022`, `guides/devcontainer-setup.md:412-424`

---

## Claim 5: Method paragraph and the tracer's header comment

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:46`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:1-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers redirection of absolute-path open/stat/access/readlink calls, `connect()` refusal, logging and exit status; does not establish coverage of dirfd-relative paths, other path calls (`execve`, `chdir`, inotify), or unconnected UDP `sendto`.
**Legibility-target:** for-orchestrator-synthesis

`patharg()` lists the open, stat, access and readlink families only, and `redirect()` rewrites one register (`*reg = at;`). A `TO` that is not absolute is refused at `:102`. The program returns the command's status, or 128 plus the signal number.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:31-38`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:43-69`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:71-98`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:100-145`

---

## Claim 6: The ten-row results table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:50-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all ten rows against the stored marker and hook lines; does not establish hooks from the user's or project's own settings files (DOC says so at :78).
**Legibility-target:** for-orchestrator-synthesis

Every row matches. E1 independently reproduced the mod column for the empty, short, long, both and top-level rows, and for the option plus a managed hook. It cannot confirm the two `allowManagedHooksOnly` rows: see claim 12b.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:2-252`

---

## Claim 7: The "attempts to undo" list

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:63-69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed attempt on 2.1.354, logged out; does not establish combinations, other environment variables, or logged-in sessions.
**Legibility-target:** for-orchestrator-synthesis

All five bullets match the stored phases, including the refusal text "This plugin is managed by your organization" and the env-block case being tried with the empty directory only.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:265-389`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:2-118`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:11-13`

---

## Claim 8: "The bypass itself closes"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `Read` with two `--plugin-dir` mods, using the both-ids file; does not establish it for the long-only file or for other tools.
**Legibility-target:** for-orchestrator-synthesis

Without the file, s1 and s2 return "MOD-ANSWERED". With it, s1 is refused by the deny rule and s2 by the hook. Under hooks-only, s2 and s4 are read. DOC says "with the file"; the file was `etc/both`, not the pick.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/deny-file-empty.txt:5-10`, `runs/mod-gap-design-2026-12-22/results/deny-file-both.txt:5-8`, `runs/mod-gap-design-2026-12-22/results/deny-file-hooksonly.txt:5-10`

---

## Claim 9: `--plugin-url`, `--add-dir`, bad files, no network

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:74-76`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored phases; "no such call" means no `connect()` to an IP address, and does not cover unconnected UDP.
**Legibility-target:** for-orchestrator-synthesis

- Malformed file: rc=1 with no result object.
- Invalid neighbour: "remaining valid policies are still enforced". Only `permissions.deny` is reported; the fixture's unknown key `noSuchKey` is not mentioned in the shown stderr.
- Unreadable file: an EACCES warning, and all four mods LOADED.
- No `connect` line appears in either no-network phase.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:408-440`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:450-509`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:140-172`

---

## Claim 10: "What stays inferred": is anything inferred presented as measured?

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:78`, `docs/working/research-2026-12-22-mod-gap-design.md:88`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers DOC's own consistency between measured and inferred statements; does not test dev-mods, sync or logged-in sessions.
**Legibility-target:** for-author

The section is honest about root ownership, login, sync, dev-mods and server flags. One slip: the cost section opens "Measured with the file against the control", then says flatly that the pick stops "trying one out with the plugin-authoring skill". That is the dev-mods path, which `:30` and `:78` call inferred and not tried. Tag it as expected. (Two other mislabels are in 12b and 12c.)

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:30`, `docs/working/research-2026-12-22-mod-gap-design.md:78-88`

---

## Claim 11: The cost section

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:80-89`
**Type:** Behavioral / Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the plugin list, skill list, 564 verdicts and timings; does not establish time under `devcontainer exec`.
**Legibility-target:** for-author

- Plugins and skills are right: six built-ins become seven, the new one "required by your org". The skill line is identical in every phase that printed one except `--safe-mode` (19 identical, 1 different).
- The five untraced runs are right (475-634 ms).
- The time comparison mixes conditions. "Earlier versions, on a busier machine, took up to about 3" compares traced runs (at most 3009 ms in 32b16c8d) with untraced ones. The earlier untraced figure was 1463 ms. The current version's own traced maximum is 3403 ms.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:5-13`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:54-64`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:7`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:14-19`

---

## Claim 12a: Design choice 1, the table, prunings and survivors (apart from 12b and 12c)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:91-146`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the M/I labels and tick counts for candidates 0-2 and 5-11, and the survivors' coverage counts; does not judge the ranking or re-run the pruning grep.
**Legibility-target:** for-orchestrator-synthesis

- Candidates 5 and 7 match the mod-gap doc's quotes of the type declarations.
- Candidate 8's loss of hooks and skills is in the `--safe-mode` phase. That phase also had the long-id file, so its "none loaded" result does not isolate the flag.
- Candidate 10 is measured (`file-mods-and-hook`; E1 exit 0).

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:214-220`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:180-193`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:391-404`

---

## Claim 12b: Candidate 3 (`allowManagedHooksOnly`) meets C1, whose success test is "`tools/cc-mod-check.sh` exits 0"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:97`, `docs/working/research-2026-12-22-mod-gap-design.md:113`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bare `allowManagedHooksOnly` stand-in against C1's stated success test; does not dispute that the mods stay out, and does not affect the pick.
**Legibility-target:** for-author

By C1's own test, candidate 3 fails. E1:

`hooksonly: exit 1: cc-mod-check: claude 2.1.354 (Claude Code) LOADED planted mods: flag user project cache.`

The mods did not load, but the policy plugin still logs them as admitted, and another line reports the block:

- `[DEBUG] hooks module dir@inline not loaded: only managed plugins and built-in plugins run (allowManagedHooksOnly ...)`
- `[DEBUG] plugin.register: dir (user, dir@inline), judged by cc-plugin-sec-default: admitted`

Either the C1 cell needs "by the marker, not by the check", or C1's success line does.

**Evidence:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r3/probe.out`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:205-238`

---

## Claim 12c: Candidate 4, "M: the guard has no opinion on a script run by path"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:114`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the M label only; does not dispute the conclusion.
**Legibility-target:** for-author

The conclusion holds, but it was read from the guard's code, not measured. The mod-gap doc says "The guard does not classify such a script" and cites the guard's TODO. The stored guard probe covers file-tool Writes and inline Bash redirects only.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:104`, `runs/probe-rerun-2-1-354-2026-12-22/results/mod-gap/2b-guard.txt:1-8`

---

## Claim 13a: One-line choices (id, main file, script location, GATE_CODE mechanics)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:148-152`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the facts cited, apart from the analogy in 13b; does not establish how older versions read either id.
**Legibility-target:** for-orchestrator-synthesis

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` matches neither the new script nor the two named files. It does match `dev-cycle-read.sh` itself. H1's success line does ask that a new gate be added, and DOC says it is not doing so.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`, `docs/constraints.md:4`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`

---

## Claim 13b: "This script gates a launch, not a change, as `cc-isolated.sh` and `scripts/confine-tests.sh` do"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:152`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `confine-tests.sh` half; the `cc-isolated.sh` half and "neither is on the list" are true.
**Legibility-target:** for-author

`confine-tests.sh` gates no launch. Its header says "Run a test command with the network denied at the kernel level" and "WHERE THIS RUNS: CI and dev hosts. NOT inside the cc-isolated devcontainer". It is a test runner, so it is nearer to checking changes. This sentence is part of the reason given for departing from H1's success line. `cc-isolated.sh` alone supports it.

**Evidence:** `scripts/confine-tests.sh:1-22`, `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 14a: Design choice 2, table and prose, and what a refusal does in `main`

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:154-175`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the options' facts, the current refusal path and `rebuild_hint`; does not establish the "under 5 seconds" hypothesis.
**Legibility-target:** for-orchestrator-synthesis

- The second `probe_boundary "$ws"` is a bare call under `set -euo pipefail`, so a failure ends the launcher before `devcontainer exec … claude`.
- `up` on a running container skips `postStartCommand` (comment above `cc-isolated.sh:997`).
- Q-455 [3] is "Keep `latest`".

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `devcontainer-config/cc-isolated.sh:587-604`, `devcontainer-config/cc-isolated.sh:976-1022`

---

## Claim 14b: "two edits to `devcontainer-config/devcontainer.json` stop the loop … Then `cc-isolated --bless` and a recreate"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:171`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recovery steps as written; does not establish that `DISABLE_AUTOUPDATER` works in a live container.
**Legibility-target:** for-author

The steps leave out the install. `devcontainer-config/` is the repo copy. The launcher and the bless read `${CLAUDE_DEVC_CONFIG_DIR:-$HOME/.config/claude-devcontainer}` (`devcontainer-config/cc-isolated.sh:85-87`). Editing the repo file and running `--bless` hashes the unchanged installed copy, so the recreate builds the same image and the refusals continue.

The guide's sequence is "Install and bless, on the host. `./devcontainer-config/install.sh`". `install.sh` also takes committed content only. Fix: commit the edits, run `install.sh`, then recreate; or name the installed path. This matters because unit 2's refusal message is meant to carry these steps (pre-mortem story 2).

**Evidence:** `devcontainer-config/cc-isolated.sh:85-87`, `devcontainer-config/cc-isolated.sh:300-312`, `guides/devcontainer-setup.md:330`, `devcontainer-config/install.sh:58-59`

---

## Claim 15a: The check's exit table and its paragraph on the log line

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:177-203`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 14 table rows against the stored output, eight of the real-session cases re-run in E1; does not establish the check for logged-in sessions, whose policy inputs differ, since it always runs logged out in a clean environment.
**Legibility-target:** for-orchestrator-synthesis

- Every row matches `RUN/results/mod-check-cases.txt`. E1 reproduced both no-file cases, long with and without `--control`, both ids, short, top-level and malformed.
- `--help` also exits 0. The script's usage line names it; DOC's exit list does not.
- A session that logs four refusals and then crashes with SIGSEGV also exits 0 (E1). That fits the listed "then ends / 0" row.

**Evidence:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r3/probe.out`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:1-57`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:52-84`

---

## Claim 15b: "Exit 1: the opposite, for at least one mod. A marker or an 'admitted' line is enough."

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:182`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sketch's handling of "admitted" lines; does not show that real Claude Code 2.1.354 writes admitted-then-left-out for one mod.
**Legibility-target:** for-author

It fails in both directions.

1. **An admitted line is not always enough, and the sketch can exit 0.** It reads only the last line per mod: `verdict=$(grep -F "plugin.register: cc-probe-$m (" "$T/debug.log" 2>/dev/null | tail -n 1)`. A stub that logged "admitted" and later "left out" for all four mods, with no marker, gave `refused all four planted mods`, exit 0. A mod that was admitted and could not write its marker is the case the log line was added for. This is reachable only if a mod is registered twice in one session. The program contains the string "hooks worker respawn: at plugin.register", which suggests that can happen, but I did not observe it. Fix: treat any "admitted" line as loaded.
2. **An admitted line does not prove that the mod loaded.** Under `allowManagedHooksOnly` all four are "admitted" and none runs, yet the script prints "LOADED planted mods" and exits 1 (claim 12b). This errs in the safe direction and does not arise with the picked file, but the message is false.

I found no other stub or stand-in state that exits 0 wrongly. The sketch also matches any "left out" text, whatever the stated reason.

**Evidence:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r3/probe.out`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:67-79`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:228-238`

---

## Claim 16a: Launch-check design against `main`, `probe_boundary`, the stub and the guides

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:249-263`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the facts the design rests on; does not establish that `devcontainer exec` returns 1 for its own failures, or that a re-run interrupts another session (both plausible, not run).
**Legibility-target:** for-orchestrator-synthesis

- `record_verified_live` is at the end of `probe_boundary` (`:739`), and `main` re-runs `init-firewall.sh` when it fails.
- The stub's default arm is `*) exit 0 ;;`. Both guides say "seven".
- `cc-verify.sh` uses 0, 1, 2 and 3 with other meanings. The launcher is 1,040 lines. 60 s plus `timeout -k 5` gives 65 s.

**Evidence:** `devcontainer-config/cc-isolated.sh:734-742`, `devcontainer-config/cc-isolated.sh:976-1016`, `test/cc-isolated-functions.bats:1352-1377`, `guides/devcontainer-setup.md:198`, `guides/cc-isolated-usage.md:91`, `guides/cc-isolated-usage.md:1032`, `devcontainer-config/cc-verify.sh:21-23`

---

## Claim 16b: Unit 2's change list (receipt move, "passed" line, test cases)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:253-254`, `docs/working/research-2026-12-22-mod-gap-design.md:261`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers completeness against today's code; does not judge the design.
**Legibility-target:** for-author

The direction is right, with two gaps:

- **An existing test breaks and is not listed.** "probe_boundary passes and writes the receipt when the container carries the blessed hash" calls `run probe_boundary` and then asserts `[ "$(cat "$(verified_path)")" = "$(blessed_hash)" ]`. Moving `record_verified_live` out makes it fail.
- **The "passed" line cannot simply name the new check.** `probe_boundary` prints "Boundary self-probe passed (…)" and "Recorded config … as verified live" (`:740-741`) before `probe_mods` would run. Both lines have to move with the receipt, or they announce a check that has not run. DOC also says the check prints "nothing more on success".

**Evidence:** `test/cc-isolated-functions.bats:1509-1521`, `devcontainer-config/cc-isolated.sh:739-741`

---

## Claim 17a: The Dockerfile sketch: position, users, quoting, JSON, layer cache

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:205-221`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of the sketch and the existing Dockerfile; does not establish that a build succeeds (17b).
**Legibility-target:** for-orchestrator-synthesis

- The JSON in the sketch plus a newline is byte-equal to `etc/long.json.txt` (`cmp` clean).
- The insertion point matches the end of the file (`:539`), and both check steps run as `node`.
- The guide confirms that the cached install layer is reused.
- The owner's paste shows 2.1.316 with an empty "built-in plugins:" list.
- The new steps follow `ARG CC_CONFIG_HASH`, so they will probably re-run per project and per bless. DOC does not mention this.

**Evidence:** `devcontainer-config/Dockerfile:411`, `devcontainer-config/Dockerfile:486-539`, `runs/mod-gap-design-2026-12-22/etc/long.json.txt:1`, `guides/devcontainer-setup.md:412-420`

---

## Claim 17b: The sketch fails closed in a real build, and works with `--network none`

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:218-220`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the build-time guarantee; the script's exits and the lack of `connect()` calls are established in the sandbox only.
**Legibility-target:** for-orchestrator-synthesis

Execution required; blocked because the sandbox has no Docker. The supporting facts hold: `file, long id, connect() to any address fails: exit 0` and `connections it tried in that case: 0`. The first image build would settle it.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:9-10`

---

## Claim 18: Pre-mortem facts

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:223-232`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the present-day facts the stories use; does not establish likelihoods. Story 2's mitigation inherits 14b's missing install step.
**Legibility-target:** for-orchestrator-synthesis

A changed config hash triggers `up --remove-existing-container`. `link-claude-home.sh` prints "exists and is not a symlink". The renamed-write and renamed-log-line cases end in 1 or 3 where the mods are not shown to be refused. (Renamed write with the long id exits 0, correctly.)

**Evidence:** `devcontainer-config/cc-isolated.sh:988-991`, `devcontainer-config/link-claude-home.sh:60`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:20-27`

---

## Claim 19: Build plan: paths, floor, never line, commit rules

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:234-267`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the read-as-truth and gate-code rules for each planned path, the never line, and the trailer hook's list; the import walk was not run (DOC says the same). The omitted test is in 16b.
**Legibility-target:** for-orchestrator-synthesis

- `truthrule` and `GATE_CODE` refuse none of the seven paths. `docs/decisions/log.md` is refused as `record`. (I also ran the two rules; no log was saved, so I rest on reading.)
- `Self-merge never: workflows/`.
- The hook's `enforcement` pattern covers `Dockerfile` and `cc-isolated.sh`, not `scripts/`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1010-1021`, `scripts/lib/dev-cycle-read.sh:1063`, `docs/dev-cycle.md:11`, `hooks/live-verify-gate.sh:122-130`

---

## Claim 20: Overlap with the Q-487 and Q-490 branches

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:269-271`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branches at b6bbb898 and 86c22052; does not establish a clean merge.
**Legibility-target:** for-orchestrator-synthesis

Q-487's diff has three hunks in `test/cc-isolated-functions.bats`, near lines 918, 925 and 936. The stub is at 1352. Unit 1's files are absent from it. Q-490 changes the guard, its tests and one guide (`guides/bare-host-hook-wiring.md`), plus run records and docs.

**Evidence:** `test/cc-isolated-functions.bats:918-940`, `test/cc-isolated-functions.bats:1352`, `docs/working/questions.md:110`

---

## Claim 21a: Invariants, Prior art, and the checkable Gotchas

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:281-296`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the scripts and stored outputs show; does not establish what the loop did outside the stored scripts.
**Legibility-target:** for-orchestrator-synthesis

- Each script sets a temp `HOME` and config directory. `managed-file.sh:17` refuses a work directory under the real home.
- The liveness hook ran in every phase with a readable option, except `--safe-mode`. In the malformed-file phase no session started.
- The guard gotcha is real: it refused my own Bash command that named such a file in scratch.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:12-25`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:102`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:391-414`

---

## Claim 21b: Process history (LD_PRELOAD tried first; first draft used the short id)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:294-297`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the unstored attempts only.
**Legibility-target:** for-orchestrator-synthesis

The branch stores neither the shim nor the first draft. The loop's scratch directory does hold an `etcredir.so`, which fits the first statement. The shim's failure would need to be re-run.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:5-6`

---

## Claim 22: FP entries and S/H constraint references

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:293`, `docs/working/research-2026-12-22-mod-gap-design.md:299-304`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers FP-017, 120, 150, 162, 163 and H1, H2, H3, S1, S3, S8, S10 as cited; does not establish that other entries are irrelevant.
**Legibility-target:** for-orchestrator-synthesis

All five entries exist with the stated symptoms, for example FP-120 `empty-observation-judged-ok-dead-proxy-passes-preflight`. S3 does say "reuse ranks higher" than S8. H2 does ask for a way forward at launch.

**Evidence:** `docs/failure-patterns.md:159`, `docs/failure-patterns.md:262`, `docs/failure-patterns.md:292`, `docs/failure-patterns.md:304-305`, `docs/constraints.md:3-24`

---

## Claim 23a: "For the dev cycle": Q-474, GATE_CODE, Q-492, short-id correction, hooks symlink

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:306-313`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the facts cited; does not judge how each entry is routed.
**Legibility-target:** for-orchestrator-synthesis

- The uncommitted answers file shows 2.1.316, session started, and all four probes LOADED in both phases.
- The short-id advice is in both named bullets and in the brief's Motive.
- Q-487 does change `dev-cycle-read.sh`.
- The hooks swap is described in the mod-gap doc.

**Evidence:** `/workspace/docs/human-author/answers-12-15-26.txt:37-58`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:186-190`, `docs/working/research-2026-12-15-mod-gap-probe.md:82`

---

## Claim 23b: Re-run steps: "in this order … (the first makes the folders the others use …)"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:314`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers paths, prerequisites and the ordering reason; I followed the steps for the check sketch only.
**Legibility-target:** for-author

The layout, the prerequisites and both `BASE=` scripts are right. The ordering reason is not needed: all three scripts create `$S/tmp` and `$S/results` themselves, so they can run in any order.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:13`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:15`, `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:8`, `runs/probe-rerun-2-1-354-2026-12-22/tools/modgap-deny-fake.sh.txt:16`, `runs/probe-rerun-2-1-354-2026-12-22/tools/rerun-retest.sh.txt:10`

---

## Claim 24: Headers and comments of the other scripts

**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:2-15`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:2-9`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-12`, `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:2-4`, `runs/mod-gap-design-2026-12-22/tools/summarize.py.txt:2`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated usage, exits and shared code; "one line per mod" describes the runs seen and is not enforced (15b), and "makes no network request" means no `connect()` was seen.
**Legibility-target:** for-orchestrator-synthesis

- The part of `managed-file-2.sh` above `E=` differs from `managed-file.sh` in header comments only, so "unchanged" holds for the code.
- `--help` prints 14 lines, exit 0 (E1 for the line count).
- The mods and load paths match `modgap-managed-flag.sh.txt`, with a skill and an ordinary plugin added.

**Evidence:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r3/probe.out`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:10-101`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:55`

---

## Claims Requiring Attention

### Incorrect
- **Claim 15b** (`docs/working/research-2026-12-22-mod-gap-design.md:182`): an "admitted" line is not enough. The sketch reads only the last verdict line, so admitted-then-left-out exits 0. Match any "admitted" line. "Admitted" also does not prove a load.
- **Claim 14b** (`docs/working/research-2026-12-22-mod-gap-design.md:171`): the recovery steps edit the repo's `devcontainer.json` but skip `install.sh`, so `--bless` hashes the old installed copy and the refusals continue.
- **Claim 12b** (`docs/working/research-2026-12-22-mod-gap-design.md:113`): candidate 3 is ticked on C1, but C1's own success test (the check exits 0) gives exit 1 for it.
- **Claim 13b** (`docs/working/research-2026-12-22-mod-gap-design.md:152`): `scripts/confine-tests.sh` is a test runner, not a launch gate. Drop it from the GATE_CODE argument.

### Stale
- None.

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-12-22-mod-gap-design.md:88`): the plugin-authoring loss sits under "Measured" but is inferred.
- **Claim 11** (`docs/working/research-2026-12-22-mod-gap-design.md:89`): the "up to about 3" seconds were traced runs, compared with untraced ones.
- **Claim 12c** (`docs/working/research-2026-12-22-mod-gap-design.md:114`): "M" should say read from the guard's code.
- **Claim 16b** (`docs/working/research-2026-12-22-mod-gap-design.md:253-254`): list the existing receipt test that breaks (`test/cc-isolated-functions.bats:1509-1521`), and move the "passed" and "Recorded" lines with the receipt.
- **Claim 23b** (`docs/working/research-2026-12-22-mod-gap-design.md:314`): the stated reason for the run order does not hold; each script makes its own folders.

### Unverifiable
- **Claim 17b** (`docs/working/research-2026-12-22-mod-gap-design.md:218-220`): needs a real image build.
- **Claim 21b** (`docs/working/research-2026-12-22-mod-gap-design.md:295-297`): needs the unstored shim and first draft.

## Goal-Alignment Note
- **Success criterion:** "a fact-check report in the skill's format, with the header line `**Commit:** <HEAD short SHA>` and one `## Claim N:` section for each slot below."
- **Answered:** all 24 slots, with 10, 12-17, 21 and 23 covering the split or qualified parts. The main measured result (the long-id file keeps the mods out; the short id and the top-level key do not) reproduced on 2.1.354. None of the four Incorrect verdicts overturns the pick.
- **Out of scope:** design quality, `docs/reviews/*` (not opened), and any Docker or logged-in run. The three large case scripts were not re-run (see "What I did not re-run"). No repo file was changed, and no process of mine is still running.
- **Escalate:** 15b, because unit 1 turns the sketch into shipped code and this is the one route I found to a wrong exit 0; and 14b, because unit 2's refusal message would print steps that do not work.
