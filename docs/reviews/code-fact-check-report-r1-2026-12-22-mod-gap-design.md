# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-mod-gap-design (branch `research/mod-gap-design`)
**Scope:** `docs/working/research-2026-12-22-mod-gap-design.md` (DOC), `runs/mod-gap-design-2026-12-22/{tools,etc,results}` (RUN), and the branch's commit messages that touch them
**Commit:** 78a05213
**Checked:** 2026-12-21 (18:44 to 18:48 PST)
**Total claims checked:** 31 (24 slots; 7 of them split)
**Summary:** 22 verified, 6 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

**Execution provenance.** cwd was my scratch `…/2026-12-22-mod-gap-design/p3/r1` (full prefix `/tmp/claude-1000/s/710998377279/scratchpad/`), called R1 below. Claude Code was 2.1.354.
- **E1** (`R1/cases.txt`, 2026-12-22T02:46:50Z to 02:47:04Z): `timeout 90 ./etcredir ETC redir.log bash tools/cc-mod-check.sh [--control]`, with a tracer I compiled from the stored source (gcc -Wall, exit 0).
- **E2** (`R1/edge.txt`, 02:47:04Z): `PATH=stub timeout 30 bash s/tools/cc-mod-check.sh`, and the same script with `--help`.
- **E3** (`R1/long.log`, 02:47:05Z): the sketch with its debug log kept, `etc/long` stand-in, exit 0.
- **E4** (`R1/floor.sh`, about 02:47Z): `timeout 60 bash floor.sh WORKTREE`. Printed to the terminal only, no output file.

**Limits.**
- The repo's write guard refused my command that created fresh `managed-settings.json` fixtures, and I did not recreate them. I passed the unit's existing scratch `etc/` read-only instead. `cmp` showed long, both, short, toplevel and bad identical to the stored copies.
- I did not re-run `mod-check-cases.sh`, the two `managed-file` scripts, the deny probe or the 564-verdict re-test. Those rows rest on the stored outputs.
- `docs/reviews/*` of this branch was not opened. That includes the hallucination log, as the brief asks.

---

## Claim 1: Commit messages (20ce8c04, 32b16c8d, 4182747b, 78a05213)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:1` (commit messages; no in-file line)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each message says changed, against its diff; does not establish the review history it mentions, nor the `docs/reviews`-only commits.
**Legibility-target:** for-orchestrator-synthesis

32b16c8d's "now also needs the result object" matches that commit's sketch: `grep -q '"type":"result"' out.json`. 4182747b's "left out" requirement and single time limit are in the current sketch: `[[ "$verdict" == *"left out"* ]]` (`tools/cc-mod-check.sh.txt:72`) and `local left=$((LIMIT - SECONDS)) rc` (`:53`). 78a05213 changes one DOC line.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:52-74`, `docs/working/research-2026-12-22-mod-gap-design.md:260`

---

## Claim 2: Summary, all five points

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:10-14`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers long id works, short id inert, five load paths, 564 verdicts with the both-ids file, and the 2.1.316 and 2.1.328 facts; does not establish behaviour of a real root-owned file or a logged-in session.
**Legibility-target:** for-orchestrator-synthesis

E1: `long: exit 0`, `short: exit 1`, `both: exit 0`. The fifth path is `more-paths-long: probe-url: not loaded` (`results/managed-file-2.txt:170`) against `probe-url: LOADED` (`:141`). `564 verdicts, all as expected` is at `results/retest-under-file.txt:4`. The last probe doc does say "Use the short id".

**Evidence:** `R1/cases.txt`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:141`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:170`, `runs/mod-gap-design-2026-12-22/results/retest-under-file.txt:2-4`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:187-189`

---

## Claim 3: The threat, and the ten-row family table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:18-35`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ten families matching the source list and the measured/inferred labels; does not establish the inferred rows (synced plugins, dev-mods).
**Legibility-target:** for-orchestrator-synthesis

The probe doc's "Those families are:" list has the same ten bullets. S1 reads "Gates defend against honest slips by a same-uid loop, not a deliberately hostile one". `.gitignore:39` is `.claude/`.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:1` (section "What a follow-up unit would change"), `docs/constraints.md:1` (S1), `.gitignore:39`

---

## Claim 4: What exists

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:39-42`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Dockerfile, launcher, installer and guide statements; does not establish how an actual build behaves.
**Legibility-target:** for-orchestrator-synthesis

`RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` runs after `USER node` (`Dockerfile:379`, `:411`). `*.sh` files in the payload become 0555 and root-owned (`:525-528`), and the file ends `USER node` (`:539`). `CLAUDE_HOME_SRC=(… hooks scripts)` stages the folder (`install.sh:146`), and the manifest walks `claude-home` with `find`. A grep for `/etc/claude-code` in `devcontainer-config`, `scripts` and `hooks` found nothing (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `devcontainer-config/Dockerfile:379-411`, `devcontainer-config/Dockerfile:508-539`, `devcontainer-config/install.sh:146`, `devcontainer-config/cc-isolated.sh:145-168`, `devcontainer-config/cc-isolated.sh:997-1015`, `guides/devcontainer-setup.md:412-424`

---

## Claim 5: Method paragraph and the tracer's header comment

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:46`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:1-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the syscalls listed in `patharg()`, the single-argument rewrite, the connect refusal, exit status and the absolute-TO check; does not establish coverage of calls outside that list (`chdir`, io_uring, unconnected `sendto`).
**Legibility-target:** for-orchestrator-synthesis

`patharg()` handles open, stat, access and readlink variants (`:33-35`), and only `*reg = at` is changed (`:95`). `if (argv[1][0] != '/')` refuses a relative path (`:102`). It compiled cleanly and gave the documented results in E1. All stored phase sets print 2.1.354 at start and end, except `retest-under-file.txt`, which prints no start or end line of its own.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:31-145`, `R1/cases.txt`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:1`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:521`

---

## Claim 6: The ten-row results table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:50-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all ten rows against the stored output, with five stand-ins (empty, short, long, both, top-level) re-run through the sketch; does not establish hooks from user or project settings files.
**Legibility-target:** for-orchestrator-synthesis

`summarize.py` over `managed-file.txt` prints the same outcome for each row. For example, `file-hooksonly -/-/-/-  no  no  no` and `file-hooksonly-and-hook … ran` for the managed hook (paraphrased — no quote available because each row is spread over a 20-line phase block).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:2-264`, `R1/cases.txt`

---

## Claim 7: Attempts to undo

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:63-69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed attempt against stored output; does not establish attempts by a logged-in session or through server-side flags.
**Legibility-target:** for-orchestrator-synthesis

The disable refusal is stored: "This plugin is managed by your organization" (`results/managed-file.txt:340`). The user-settings case is `file, long id: exit 0` (`results/mod-check-cases.txt:12`). The environment variable's name is in the installed program (`strings` count 2). With it set to `etc/long` and an empty stand-in, all four mods loaded.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:265-390`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:11-12`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:2-118`

---

## Claim 8: "The bypass itself closes"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers s1 to s5 in the three stored runs; the closing run used the both-ids file, not the long id alone that the pick ships.
**Legibility-target:** for-orchestrator-synthesis

Without the file: `s1.txt | … MOD-ANSWERED` (`deny-file-empty.txt:5`). With it: "denied by your permission settings" and "probe hook denies this file" (`deny-file-both.txt:5-6`). Hooks-only: s2 and s4 are `is_error=False` (`deny-file-hooksonly.txt:6`, `:9`).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/deny-file-both.txt:5-8`, `runs/mod-gap-design-2026-12-22/results/deny-file-empty.txt:5-10`, `runs/mod-gap-design-2026-12-22/results/deny-file-hooksonly.txt:5-10`

---

## Claim 9: `--plugin-url`, `--add-dir`, bad files, no network

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:74-76`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored phases, plus the malformed file re-run in E1; "no such call" covers `connect()` only, and the `--add-dir` result has no positive control.
**Legibility-target:** for-orchestrator-synthesis

Malformed gives `could not be parsed as a JSON object; none of its settings are in effect` with rc=1. Unreadable gives an EACCES warning and all four LOADED. `managed-file.txt` holds no `connect` line, and `mod-check-cases.txt:10` prints `connections it tried in that case: 0`.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:408-521`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:140-172`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:8-10`, `R1/cases.txt`

---

## Claim 10a: "What stays inferred", the list itself

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the untested list and the "read into a worker before the verdict" statement; does not establish whether a refused module's top-level code runs.
**Legibility-target:** for-orchestrator-synthesis

No stored result shows the worker line, but E3 does: `hooks module cc-probe-flag@inline loaded (worker, environment 2, tier user)` at line 71, before `hooks module left out by cc-plugin-sec-default` at line 95.

**Evidence:** `R1/long.log` lines 70-116, `docs/working/research-2026-12-22-mod-gap-design.md:78`

---

## Claim 10b: Is anything inferred presented elsewhere as measured?

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:113` (also `:128`, `:146`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers candidate 3's "M" label; does not dispute that `allowManagedHooksOnly` probably stops project hooks too.
**Legibility-target:** for-author

Row 3 says "M: mods out, managed hook runs, but every project and plugin hook stops". DOC:78 says hooks from the user's and the project's own settings files "were not planted". Only a `--settings` hook and one plugin's command hook were measured (`tools/managed-file.sh.txt:50`, `:57`). Precise version: M for `--settings` and plugin hooks, I for project and user settings hooks. The verdict on candidate 3 does not depend on this.

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:78`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:48-57`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:205-238`

---

## Claim 11: What the pick costs

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:82-89`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers logged-out plugin and skill lists, 564 verdicts under the both-ids file, and sandbox timing; does not establish logged-in lists or `devcontainer exec` time.
**Legibility-target:** for-orchestrator-synthesis

The control lists six built-ins and the file run seven, the new one `enabled · required by your org` (`managed-file.txt:59`). The `init skills` line is identical in 19 phases; only `--safe-mode` differs. Stored times are 475 to 634 ms. My three untraced runs took 707 to 814 ms on a shared machine (`R1/time.txt`).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:4-13`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:53-63`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:14-19`, `runs/mod-gap-design-2026-12-22/results/retest-under-file.txt:1-5`

---

## Claim 12: Design choice 1 (table, labels, prunings, survivors)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:95-146`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the M/I labels against evidence and the consistency of prunings and scores; does not judge the pick. Row 3 carries the verdict.
**Legibility-target:** for-author

- **Row 3:** its "M" overreaches, as in Claim 10b.
- **Row 4:** true, but the cited probe doc rests on the guard's own TODO text, not a run. I fed the guard `python3 /tmp/plant.py` as a Bash call, untainted; it printed nothing and exited 0. So "M" holds now.
- **Row 2:** the debug warning is stored: `--managed-settings ignored: invalid JSON object`.
- **Row 8:** the mods are absent from the `--safe-mode` plugin list, so that result does not hinge on the managed file also being present.
- **Counts:** "4 of 6" for [3] matches its two `~` marks, and the prunings match the marks.

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:108-129`, `runs/probe-rerun-2-1-354-2026-12-22/results/mod-gap/2e-managed-flag.txt:30`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:391-407`

---

## Claim 13: The one-line choices

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:148-152`
**Type:** Configuration / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the id, drop-in, location and GATE_CODE statements; does not judge whether the script should join GATE_CODE.
**Legibility-target:** for-author

GATE_CODE is `'^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'`, so neither named file is on it, and editing it is refused to a self-merge. One loose spot: "gates a launch, not a change, as `cc-isolated.sh` and `scripts/confine-tests.sh` do". `confine-tests.sh` says it will "Run a test command with the network denied"; it gates test runs, not a launch. Precise version: neither gates a change.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`, `scripts/confine-tests.sh:1-20`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`

---

## Claim 14a: Design choice 2, table and what a refusal does in `main`

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:154-175`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the options table, `probe_boundary` refusing in `main`, `rebuild_hint`'s commands and Q-455 [3]; does not establish the under-5-seconds hypothesis.
**Legibility-target:** for-orchestrator-synthesis

`main` says "`devcontainer up` on an already-running container skips postStartCommand" (`cc-isolated.sh:994`), which supports option d's `~`. The second `probe_boundary "$ws"` (`:1014`) stops the launcher on failure. `rebuild_hint` prints `cc-isolated --probe-only … && cc-isolated …`.

**Evidence:** `devcontainer-config/cc-isolated.sh:587-604`, `devcontainer-config/cc-isolated.sh:976-1023`, `docs/working/questions-archive.md:14406`

---

## Claim 14b: "two edits to `devcontainer-config/devcontainer.json` stop the loop … Then `cc-isolated --bless` and a recreate"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:171` (repeated in effect at `:228`)
**Type:** Behavioral / Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recovery steps as written, repo path plus `--bless`; the two settings themselves are plausible and were not run.
**Legibility-target:** for-author

The launcher and `--bless` read only the installed copy: `echo "${CLAUDE_DEVC_CONFIG_DIR:-$HOME/.config/claude-devcontainer}"` (`cc-isolated.sh:86`). A repo edit does nothing by itself: "Those edits are inert until a human runs this script and approves the diff" (`install.sh:16-17`). `install.sh` also stages committed content only.

So the owner who follows the text re-blesses an unchanged config. The recreate brings back the same auto-updating container, and the loop continues.

**Fix:** either edit the repo file, commit and run `devcontainer-config/install.sh` (which blesses), or name `~/.config/claude-devcontainer/devcontainer.json` as the file to edit before `--bless`. This matters because unit 2's launch message is meant to print these steps.

**Evidence:** `devcontainer-config/cc-isolated.sh:85-87`, `devcontainer-config/cc-isolated.sh:300-341`, `devcontainer-config/install.sh:14-25`, `devcontainer-config/install.sh:57-59`, `guides/cc-isolated-usage.md:1177-1183`

---

## Claim 15a: The check's exits, exit table and log-line paragraph

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:177-203`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every table row against stored output, eight cases re-run live, and the marker and log logic; does not cover load paths the check never plants (`--plugin-url`, synced plugins, dev-mods) or a logged-in session.
**Legibility-target:** for-orchestrator-synthesis

E1 reproduced: control 0, no file 1, long 0, long with `--control` 1, short 1, top-level 1, malformed 3, both 0. The remaining rows match `mod-check-cases.txt`. The two earlier flaws described at DOC:186 fit the commit history.

**Evidence:** `R1/cases.txt`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:16-84`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:1-57`

---

## Claim 15b: "A marker or an 'admitted' line is enough" (for exit 1)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:182`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers states where the sketch exits 0 although a mod may have loaded; does not establish that a real Claude Code ever logs two verdicts for one mod.
**Legibility-target:** for-author

Only the last matching line counts: `grep -F … | tail -n 1` (`cc-mod-check.sh.txt:69`). A stub that logged `admitted` and then `left out` for each mod, with no marker, got "refused all four planted mods", exit 0 (E2). Real 2.1.354 logged one verdict line per mod in E3, so this is an edge case. It is still the one exit-0 path I found where the log itself says a mod was admitted. Any `admitted` line should count, as DOC says.

`--help` also exits 0 without checking anything (E2). The exit bullets do not mention it, and no planned caller passes it.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:24`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:68-74`, `R1/edge.txt`, `R1/long.log`

---

## Claim 16a: `probe_mods` design against the launcher, stub and guides

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:249-263`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers why it stays out of `probe_boundary`, the 65-second bound, the stub's default arm, the "seven" lists and the `cc-verify.sh` codes; does not establish which exit code `devcontainer exec` really gives for a missing script.
**Legibility-target:** for-orchestrator-synthesis

On a failed `probe_boundary`, `main` runs `sudo /usr/local/bin/init-firewall.sh` (`cc-isolated.sh:1007`). The stub's last arm is `*) exit 0 ;;`. `timeout -k 5` on 60 s gives 65. "Seven" appears in both guides, three times in all: `cc-isolated-usage.md:91` and `:1032`, `devcontainer-setup.md:198`.

**Evidence:** `devcontainer-config/cc-isolated.sh:614-744`, `devcontainer-config/cc-isolated.sh:997-1015`, `test/cc-isolated-functions.bats:1352-1379`, `guides/cc-isolated-usage.md:91`, `guides/cc-isolated-usage.md:1032`, `guides/devcontainer-setup.md:198`, `devcontainer-config/cc-verify.sh:30-31`, `devcontainer-config/cc-verify.sh:346`

---

## Claim 16b: Unit 2's test row, with `record_verified_live` moved out of `probe_boundary`

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:253-254`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the move does to existing tests and comments; does not assess whether the move is right.
**Legibility-target:** for-author

The table lists only new cases and a stub arm. The move also breaks an existing test: `@test "probe_boundary passes and writes the receipt when the container carries the blessed hash"` calls `probe_boundary` directly and asserts `[ "$(cat "$(verified_path)")" = "$(blessed_hash)" ]`. That case must change. The helper's comment "Called by probe_boundary on a full pass" also goes stale. So does the line that `probe_boundary` prints after recording, "Recorded config … as verified live".

**Evidence:** `test/cc-isolated-functions.bats:1509-1521`, `devcontainer-config/cc-isolated.sh:127-132`, `devcontainer-config/cc-isolated.sh:741-743`

---

## Claim 17a: Dockerfile sketch: JSON, quoting, users, layer cache

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:205-221`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers JSON identity with `etc/long.json.txt`, the user switches, file modes and Docker's cached install layer; does not establish a successful build.
**Legibility-target:** for-orchestrator-synthesis

The JSON inside the sketch's single quotes equals `etc/long.json.txt` byte for byte (`python3 -I code.py`, exit 0; terminal output only). `PATH` already includes `npm-global/bin` at that point (`Dockerfile:383`). The guide confirms "Docker reuses that cached layer on later rebuilds until an input to a layer above it changes". The owner's paste shows 2.1.316 with an empty `built-in plugins:` list.

**Evidence:** `runs/mod-gap-design-2026-12-22/etc/long.json.txt:1`, `devcontainer-config/Dockerfile:379-411`, `guides/devcontainer-setup.md:412-420`

---

## Claim 17b: "`--network none` and logged out: both work", and "any non-zero exit fails the build"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:218-219`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the two build-time guarantees; the logged-out half is confirmed outside Docker by E1.
**Legibility-target:** for-orchestrator-synthesis

Execution is required and the sandbox has no Docker. The evidence is a tracer that makes `connect()` return ENETUNREACH (`etcredir.c.txt:66`), a close stand-in for `--network none` rather than the thing itself. DOC states "both work" without that qualifier. An image build would settle it.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:43-69`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:9-10`

---

## Claim 18: Pre-mortem, the facts it relies on

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:223-232`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rebuild on a changed config hash, the checked failure modes, and the linker message; story 2's recovery steps inherit Claim 14b's error.
**Legibility-target:** for-orchestrator-synthesis

`if ! container_config_matches …` leads to `devcontainer up --remove-existing-container` (`cc-isolated.sh:989-991`). The linker prints `exists and is not a symlink — leaving it alone` (`link-claude-home.sh:60`). The renamed-write case with no file exits 1, and the reworded-log case exits 3.

**Evidence:** `devcontainer-config/cc-isolated.sh:986-992`, `devcontainer-config/link-claude-home.sh:50-60`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:20-27`

---

## Claim 19: Build plan: paths, floor, never line, commit rules

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:234-267`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `truthrule` and GATE_CODE for all seven paths, the never line and the trailer hook's regex; does not cover the import walk (DOC says so) or the size estimates.
**Legibility-target:** for-orchestrator-synthesis

E4 printed "not refused" for all seven paths and `docs/decisions/log.md truth:record`. The never line is `Self-merge never: workflows/`. The hook's `enforcement` regex names `Dockerfile` and `cc-isolated.sh`, and nothing under `scripts/`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1063`, `docs/dev-cycle.md:11`, `hooks/live-verify-gate.sh:116`, `hooks/live-verify-gate.sh:124`, `R1/floor.sh`

---

## Claim 20: Q-487 and Q-490 branch overlap

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:269-271`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers file overlap at the branches' current tips; does not establish a semantic merge.
**Legibility-target:** for-orchestrator-synthesis

`git diff main...feat/git-exec-state-answer-filter` touches `cc-exit-scan.sh`, `install.sh`, six `scripts/` files, the skill and four bats files. Its three hunks in `cc-isolated-functions.bats` are at lines 918 to 940; the stub is at 1352. The guard branch touches the hook, its bats file and `guides/bare-host-hook-wiring.md` (paraphrased — no quote available because the claim is about changed-file lists).

**Evidence:** `test/cc-isolated-functions.bats:918-940`, `test/cc-isolated-functions.bats:1352`, `docs/working/questions.md:372`, `docs/working/questions.md:482`

---

## Claim 21: Invariants, Prior art, Gotchas

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:281-297`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers temp `HOME` and config in every script, the liveness hook, the relative-path refusal and the write guard; does not establish the history (the `LD_PRELOAD` attempt, the first draft), which only the author's scratch could show.
**Legibility-target:** for-orchestrator-synthesis

`env -i … HOME="$t/home" CLAUDE_CONFIG_DIR="$t/home/.claude"` is in `cc()`. The liveness hook ran in every started phase that carried a readable option, except `--safe-mode`; the malformed-file phase never started a session. The write guard refused my own fixture command for the reason DOC gives.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:19-25`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:55`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:102`, `hooks/guard-trusted-writes.py:493`

---

## Claim 22: FP entries and S/H constraint references

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:293-304` (constraints at `:18`, `:97-104`, `:152`, `:171`, `:263`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each cited FP, H and S entry exists and says what DOC attributes to it; does not judge relevance.
**Legibility-target:** for-orchestrator-synthesis

FP-017 `nxdomain-allowlist-domain-bricks-firewall-init`, FP-120 `empty-observation-judged-ok`, FP-150 `…restructuring-flushed`, FP-162 `probe-can-never-observe-a-pass` and FP-163 `real-default-is-untested` all match. H2 says a launch refusal "names a way forward that keeps the sandbox". S3 says "reuse ranks higher". S8 names `cc-isolated.sh`.

**Evidence:** `docs/failure-patterns.md:159`, `docs/failure-patterns.md:262`, `docs/failure-patterns.md:292`, `docs/failure-patterns.md:304-305`, `docs/constraints.md:1` (whole file read)

---

## Claim 23a: "For the dev cycle": Q-474, GATE_CODE, Q-492, short-id correction, hooks symlink

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:306-313`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paste's content, the short-id advice in both documents, the GATE_CODE overlap and the symlink gap; does not establish that a swapped `hooks` link works live.
**Legibility-target:** for-orchestrator-synthesis

The uncommitted diff of the answers file shows `version: 2.1.316`, with four `LOADED` lines under `== managed (allowManagedModsOnly)` and `session started: yes`. The brief's Motive holds the short-id JSON. The Q-487 branch edits the GATE_CODE line. The user settings run `python3 {{CLAUDE_DIR}}/hooks/guard-trusted-writes.py`.

**Evidence:** `/workspace/docs/human-author/answers-12-15-26.txt:37-58`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:187-190`, `docs/working/briefs/2026-12-22-mod-gap-design.md:1` (Motive), `scripts/lib/dev-cycle-read.sh:1063`, `docs/working/watching.md:288`, `hooks/wiring.json:76`

---

## Claim 23b: Re-run steps: "run, in this order … (the first makes the folders the others use)"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:314`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated reason for the order; the other steps (compile, layout, file renames, BASE lines) match the scripts. Low impact, since following the order does no harm.
**Legibility-target:** for-author

Each script makes its own folders: `mkdir -p -- "$S/tmp" "$S/results"` (`managed-file-2.sh.txt:15`) and `mkdir -p "$S/tmp" "$S/results"` (`mod-check-cases.sh.txt:8`). There is no order dependency, so someone who wants only the mod-check cases need not run the long first script. **Fix:** drop "in this order" and the parenthesis.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:13`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:15`, `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:8`

---

## Claim 24a: Headers and comments of the other scripts

**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:2-15`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:2-9`, `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:2-4`, `runs/mod-gap-design-2026-12-22/tools/summarize.py.txt:2`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers usage, exits, load paths and the one-log-line-per-mod statement; "Makes no network request" is shown for `connect()` only.
**Legibility-target:** for-orchestrator-synthesis

E3's log holds exactly one `plugin.register: cc-probe-…` verdict line per mod. E1 matches the header's exit list.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:2-15`, `R1/long.log`, `R1/cases.txt`

---

## Claim 24b: "The part above the line that sets E is managed-file.sh's, unchanged"

**Location:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-3`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a comparison of the two scripts above `E=$S/etc`; does not cover the phases below it.
**Legibility-target:** for-author

The code from `set -u` to that line is identical (`python3 -I code.py`, exit 0). The header comments differ: the usage name, and the dropped "Phases named *-nofile" sentence. Precise version: "the code above … is unchanged".

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:1-104`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:1-102`

---

## Claims Requiring Attention

### Incorrect
- **Claim 14b** (`docs/working/research-2026-12-22-mod-gap-design.md:171`): the recovery steps edit the repo's `devcontainer.json` and then run `--bless`, but the launcher reads only the installed copy, so the refusal loop would continue. Add commit plus `install.sh`, or name the installed file.
- **Claim 23b** (`docs/working/research-2026-12-22-mod-gap-design.md:314`): the first script does not make folders the others need; each makes its own. Low impact.

### Stale
- None.

### Mostly Accurate
- **Claim 10b** (`docs/working/research-2026-12-22-mod-gap-design.md:113`): "every project … hook stops" is labelled measured, but project settings hooks were never planted.
- **Claim 12** (`docs/working/research-2026-12-22-mod-gap-design.md:113`): the same row 3 label; the rest of the table holds.
- **Claim 13** (`docs/working/research-2026-12-22-mod-gap-design.md:152`): `confine-tests.sh` gates test runs, not a launch.
- **Claim 15b** (`docs/working/research-2026-12-22-mod-gap-design.md:182`): only the last verdict line counts, so "admitted" followed by "left out" exits 0 (shown with a stub).
- **Claim 16b** (`docs/working/research-2026-12-22-mod-gap-design.md:253-254`): moving `record_verified_live` breaks the existing test at `test/cc-isolated-functions.bats:1509`, which the plan does not mention.
- **Claim 24b** (`runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-3`): the code is unchanged, the header comments are not.

### Unverifiable
- **Claim 17b** (`docs/working/research-2026-12-22-mod-gap-design.md:218-219`): needs a real image build; only a `connect()`-failing stand-in was run.

## Goal-Alignment Note

- **Success criterion:** "a fact-check report in the skill's format, with the header line `**Commit:** <HEAD short SHA>` and one `## Claim N:` section for each slot below."
- **Answered:** all 24 slots. On slot 15's question: I found one exit-0 path where the log says a mod was admitted (Claim 15b, stub only), and `--help` exits 0 without checking. Stalled, killed, missing and no-verdict sessions all exit 3 in the stored run.
- **Out of scope:** whether the pick is right, code quality, earlier review records, and anything needing Docker, a login or the real `/etc`.
- **Escalate:** Claim 14b, because unit 2 would print those steps to the owner at the moment a launch is refused. Claims 15b and 16b should be settled in the unit briefs before the sketch becomes shipped code.
