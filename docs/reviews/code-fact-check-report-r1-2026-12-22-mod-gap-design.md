# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-22-mod-gap-design`)
**Commit:** f5788ccc
**Scope:** full branch `git diff main...HEAD`: the research doc (DOC), `runs/mod-gap-design-2026-12-22/`, commit messages
**Checked:** 2026-12-21 (PST), Claude Code 2.1.354
**Total claims checked:** 31
**Summary:** 24 verified, 4 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

**Independence note.** The brief did not exist when I first looked for it. While waiting I opened the earlier pass's rubric (`docs/reviews/code-review-rubric-2026-12-22-mod-gap-design.md`) before my verdicts were final. I did not open the earlier fact-check report. Every verdict below rests on evidence I read or ran, but this replicate is not blind to that rubric's findings.

**Path shorthand.** DOC = `docs/working/research-2026-12-22-mod-gap-design.md`. RUN = `runs/mod-gap-design-2026-12-22`. OUT = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/review/fcr1`. PRIOR = `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`. GAP = `docs/working/research-2026-12-15-mod-gap-probe.md`.

**Execution provenance** (cwd OUT for all; `S` is OUT/S, holding the repo's tools compiled or copied. `S/etc` is a link to the author's existing fixture folder. I compared the long, short, both, toplevel, bad and hooksonly fixtures byte for byte with RUN/etc; the others were not compared.)

| ID | Command | Exit | Time (PST) | Output |
|---|---|---|---|---|
| E1 | `timeout 580 bash S/tools/managed-file.sh "$PWD/S"` | 0 | 18:26:38 | `OUT/S/results/managed-file.txt` |
| E2 | `timeout 400 bash S/tools/managed-file-2.sh "$PWD/S"` | 0 | 18:27:31 | `OUT/S/results/managed-file-2.txt` |
| E3 | `timeout 180 bash S/tools/mod-check-cases.sh "$PWD/S"` | 0 | ends 18:28:17 | `OUT/S/results/mod-check-cases.txt` |
| E4 | `timeout 200 bash edge.sh` (untraced times; probe mod whose write call is renamed) | 0 | 18:30 | `OUT/edge.out` |
| E5 | `timeout 400 bash more.sh` (hook-to-mod gap; same dud mod with a debug log; `--safe-mode`) | 0 | 18:29:50 | `OUT/more.out` |
| E6 | `timeout 200 bash misc.sh` (tracer behaviour, sketch JSON, names in the program) | 0 | 18:30:06 | `OUT/misc.out` |
| E7 | `timeout 200 S/etcredir <etc/V> deny/V.log bash pt/deny.sh <harness> deny V ''`, V = empty, both, long, hooksonly | 0 each | about 18:29 | `OUT/deny/2c-deny-fakeapi-V.txt` |
| E8 | `timeout 60 bash floor.sh` | 0 | 18:30:56 | `OUT/floor.out` |
| E9 | `timeout 60 bash pt/diff-verdicts.sh <stored expected> <author's run-all.txt>` | 0 | 18:30:56 | `OUT/diff.out` |
| E10 | `timeout 60 bash guard.sh` | 0 | 18:30:56 | `OUT/guard.out` |

---

## Claim 1: Commit messages (20ce8c04, 32b16c8d)

**Location:** git log `main..HEAD`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers "works under the plugin's long id only", the stall fix and "the exit table was re-run, stalls added"; does not establish that the check catches every "cannot tell" state (15b).

The short-id file loads all mods and the long-id file none (E1). `RUN/results/mod-check-cases.txt:20-23` holds the stall and crash cases, and E3 gives the same exits.

**Evidence:** E1, E3, `RUN/results/mod-check-cases.txt:18-27`

## Claim 2: DOC Summary, all five points

**Location:** `DOC:10-14`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stand-in measurements, five load paths, 564 verdicts under the both-ids file, long against short id, and the 2.1.316 / 2.1.328 citations; does not establish root-owned behaviour, a logged-in session, or point 1's launch check (15b).

Five paths = four in E1 plus `--plugin-url` in E2. E9 prints `564 verdicts, all as expected`. PRIOR:186-188 does recommend the short id for the file: "Use the short id". Versions are at PRIOR:128 and PRIOR:189.

**Evidence:** E1, E2, E9, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`, `:186-189`

## Claim 3: "The threat" and its ten-row table

**Location:** `DOC:16-35`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that GAP lists these ten families and that each "measured" row has a phase behind it; does not establish the rows marked inferred (synced plugins, dev-mods).

GAP:197-206 lists ten bullets, matching one to one. S1 reads "honest slips by a same-uid loop, not a deliberately hostile one" (`docs/constraints.md`, S1). `.gitignore:39` covers `.claude/`.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:196-206`, `.gitignore:39`, E1, E2

## Claim 4: "What exists"

**Location:** `DOC:37-42`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Dockerfile, launcher, installer and guide statements as code reads; does not establish a real build.

`devcontainer-config/Dockerfile:411` `RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` follows `USER node` (:379). `:528` makes `*.sh` 0555, and `:539` ends `USER node`. `cc-isolated.sh:997` `if ! probe_boundary "$ws"; then` leads to the firewall re-assert (:1007) and a second probe (:1014). `install.sh:146` stages `scripts`. The guide says "a recreated container starts again from the image's version".

**Evidence:** `devcontainer-config/Dockerfile:379-411`, `:508-539`, `devcontainer-config/cc-isolated.sh:587-742`, `:984-1023`, `devcontainer-config/install.sh:146`, `guides/devcontainer-setup.md:412-424`

## Claim 5: Method paragraph and tracer header

**Location:** `DOC:46`, `RUN/tools/etcredir.c.txt:1-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers open/stat/access/readlink redirection, logging, status pass-through, the absolute-TO refusal and refused connects; does not establish that Claude Code reaches managed settings through no other call.

`patharg` (:31-38) lists exactly the call kinds the header names. E6: child exit 7 passed through, a relative TO was refused, `connect refused 127.0.0.1 port 9` was logged, and `cd /etc/claude-code` was not redirected.

**Evidence:** `RUN/tools/etcredir.c.txt:30-145`, E6

## Claim 6: The ten-row results table

**Location:** `DOC:50-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all ten rows on 2.1.354, logged out; does not establish other versions, a logged-in session, or project-settings hooks (only a `--settings` hook and a plugin hook were probed).

The stored results and my full re-run agree in every row.

**Evidence:** `RUN/results/managed-file.txt:2-264`, E1

## Claim 7: The "attempts to undo" list

**Location:** `DOC:63-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four listed attempts; does not establish the user's own `settings.json` (DOC says so). The settings `env` block was tried with an empty directory only, not a missing file.

Mods stayed out in every phase (E1, E2). `RUN/results/managed-file.txt:340` has "This plugin is managed by your organization." The variable's name is in the program (E6).

**Evidence:** `RUN/results/managed-file.txt:265-390`, `RUN/results/managed-file-2.txt:2-118`, E1, E2, E6

## Claim 8: "The bypass itself closes"

**Location:** `DOC:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a mod's `tool.call` answer to Read; does not establish other tools.

E7 reproduces all three stored files. I also ran the **long id alone**, which the branch did not store: s1 to s4 were all refused and both mods were not loaded. That closes the both-ids residue for this result.

**Evidence:** `RUN/results/deny-file-both.txt:5-22`, `deny-file-empty.txt:5-23`, `deny-file-hooksonly.txt:5-22`, E7

## Claim 9: `--plugin-url`, `--add-dir`, bad files, no network

**Location:** `DOC:73-75`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the listed cases; "no such call was attempted" covers `connect()` to IPv4/IPv6 with nonessential traffic turned off, not a session without that setting.

Unreadable file: all four LOADED, with stderr "policies from the failed source are NOT in effect". Malformed: rc=1 and no session. E1 and E2 agree.

**Evidence:** `RUN/results/managed-file.txt:408-520`, `RUN/results/managed-file-2.txt:119-172`, E1, E2

## Claim 10: "What stays inferred"

**Location:** `DOC:77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium (read for contradictions; "nowhere else" is a negative)
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that items listed as inferred are not called measured elsewhere; does not establish that the untried list is complete.

One untried condition is missing from the list. The mod-load phases and the check set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` (e.g. `RUN/tools/managed-file.sh.txt:23`). `devcontainer-config/devcontainer.json`'s comment says that variable "also disables feature-flag evaluation" and must not be set for real sessions. So the policy option was never observed with feature flags evaluated. See Escalate.

**Evidence:** `DOC:26`, `:30`, `:110`, `devcontainer-config/devcontainer.json:93-99`

## Claim 11a: Cost section, everything except time

**Location:** `DOC:83-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers built-ins, installed-plugin entries, skill lists, 564 verdicts and the corpus comparison; does not establish the logged-in built-in set.

A set comparison of the stored `init` lines gives identical skills and one extra plugin, `cc-plugin-sec-default`. E9 confirms 564. The author's `compare-all.out` is byte-identical to the stored one. No `hooks.json` exists under the installed plugin cache (E6).

**Evidence:** `RUN/results/managed-file.txt:4-12`, `:53-62`, `RUN/results/retest-under-file.txt:1-5`, E6, E9

## Claim 11b: "one check took 1.3 to 2.0 seconds in the sandbox (three untraced runs, on a loaded machine)"

**Location:** `DOC:88`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers sandbox wall time; does not establish time through `devcontainer exec`.

The size is right, but only one untraced run is stored: `RUN/results/mod-check-cases.txt:12`, 1463 ms. Neither the "three runs" nor the 2.0 can be checked. My untraced runs: 1140, 1259, 1169 ms, then 1297, 3080, 1404 ms, and 1328 ms in E3. Precise version: about 1.1 to 3.1 s under load, with the runs stored.

**Evidence:** `RUN/results/mod-check-cases.txt:12`, E3, E4 (the first three times came from an earlier run of the same script; `edge.out` holds the second three)

## Claim 12: Design choice 1: candidates, labels, prunings, survivors

**Location:** `DOC:90-145`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium (several rows rest on type declarations quoted in GAP, not re-read)
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers M/I labels against their sources, consistency of prunings with the table, and [3]'s "4 of 6"; does not establish the I rows or that H1's own success line is met (22).

Three M cells rest on evidence the doc does not store. I ran two, and both hold:
- **Candidate 4** ("no opinion on a script run by path"): GAP:104 takes this from the guard's own TODO, not a probe. E10: no output for `python3 ./plant.py` and `bash ./plant.sh`.
- **Candidate 8, C1**: the only stored `--safe-mode` phase also had the long-id file. E5: with no file, `--safe-mode` kept both probe mods out.
- **Candidate 3**, "every project … hook stops": the probed hooks came from `--settings` and a plugin, so project hooks are an extension.

The pruning grep does hit records 035 and 037, as the parenthetical says; neither is relevant.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:104`, `:210-214`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:177`, E5, E10

## Claim 13: The one-line choices

**Location:** `DOC:147-150`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the id quote, the drop-in result and "two file lists"; does not establish which id older releases read.

PRIOR:188 quotes "the id every release reads", and the string is in the program (E6). The two lists are `PAYLOAD` (`install.sh:121`) and `enforcement_files()` in `cc-isolated.sh`.

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`, `devcontainer-config/install.sh:121`, E1, E6

## Claim 14: Design choice 2, including what a refusal does in `main`

**Location:** `DOC:152-173`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the refusal path, `rebuild_hint`, `postStartCommand` skipping and Q-455 [3]; does not establish that the check in option b detects every version change (15b), nor option d's "fails closed".

`cc-isolated.sh:83` sets `set -euo pipefail`, so a failed second `probe_boundary "$ws"` (:1014) ends the launch. `:994` says "`devcontainer up` on an already-running container skips postStartCommand". Q-455 is answered `[3]`, keep `latest`.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `:587-604`, `:735-742`, `:994-1015`, `docs/working/questions-archive.md` (Q-455)

## Claim 15a: The exit table

**Location:** `DOC:185-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exactly the listed cases; does not establish exit 3 for unlisted "cannot tell" states (15b), nor the load paths the check does not plant (project skills, plugin cache, `--plugin-url`).

E3 reproduces every row with the same exit code.

**Evidence:** `RUN/results/mod-check-cases.txt:1-27`, E3

## Claim 15b: "Exit 0: both refused" and "3 cannot tell (… dud mod)"

**Location:** `DOC:179-181`, `RUN/tools/cc-mod-check.sh.txt:8-9`, `:37-42`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the no-argument mode, which every launch would run, with a probe mod that loads but cannot write its marker; does not establish how likely such a change to Claude Code is.

**With no managed file and both mods loaded, the check can still print "refused both planted mods" and exit 0.** I changed only the probe mod's marker call, from `$.fs.write` to a name that does not exist. That stands in for an update that renames or blocks the call:

```
cc-mod-check: claude 2.1.354 (Claude Code) refused both planted mods
dud mod, NO managed file, launch mode: exit 0
cc-mod-check: control: ... loaded only 0 of 2 planted mods with no managed file
dud mod, NO managed file, --control: exit 1
```

The debug log of the same case shows the mods were not refused: `plugin.register: cc-probe-m1 (user, cc-probe-m1@inline), judged by core alone: admitted`, then `session.start hook skipped: threw TypeError: $.fs.writeRenamed is not a function`.

Cause: the script infers "refused" from a missing marker file plus a finished session:

```bash
# RUN/tools/cc-mod-check.sh.txt:38, 42
   ! { [ -e alive ] && grep -q '"type":"result"' out.json; }; then
  refused0) echo "cc-mod-check: claude $v refused both planted mods" ;;
```
(excerpt; the whole 46-line script was read)

`claude plugin validate` accepted this mod, so the dud-mod guard covers only what validate rejects. At image build the `--control` step catches it. **The launch check has no control step**, and the launch check is the one meant to cover updated versions (`DOC:167`). DOC:215 gives this same reason for the build's control step, but does not say the launch check lacks it.

Precise version: exit 0 means "the session finished and neither mod wrote its marker"; exit 3 covers only duds that `validate` rejects.

**Evidence:** `RUN/tools/cc-mod-check.sh.txt:28-46`, `DOC:167`, `:179-181`, `:215`, E4, E5

## Claim 15c: "the mods load about a second after it [the liveness hook]"

**Location:** `DOC:183`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the order and gap in the sketch's logged-out session; does not establish the gap on another machine.

The order is right, and so is the conclusion that the hook alone is not enough. The figure is well off: marker times show 28 to 57 ms untraced (5 runs) and 54 to 132 ms traced (3 runs), at a load average around 40. Precise version: "shortly after it (tens of milliseconds here)".

**Evidence:** E5 (`OUT/more.out`)

## Claim 16: `claude plugin validate` accepted the good mod and rejected four broken ones

**Location:** `DOC:198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four named breakages; does not establish that it rejects a mod that fails at run time. It does not (15b).

E3: good exits 0; syntax, event, nofile and nomanifest exit 1.

**Evidence:** `RUN/results/mod-check-cases.txt:28-33`, E3

## Claim 17a: Dockerfile sketch: users, quoting, JSON, PATH, no network needed

**Location:** `DOC:200-215`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers JSON equality, step order and users, and `claude` being on PATH at that point; does not establish a real build (17b).

The sketch's JSON is byte-equal to `RUN/etc/long.json.txt` (E6). `Dockerfile:383` puts npm-global on PATH before the install line, so `&& claude --version` can resolve. The connect-refused case exits 0 with 0 connections (E3).

**Evidence:** `devcontainer-config/Dockerfile:382-411`, `:539`, E3, E6

## Claim 17b: "any non-zero exit fails the build" and "Docker otherwise reuses the cached install layer"

**Location:** `DOC:214`, `:216`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with the repo's guide; does not establish the build's behaviour.

This is an executable guarantee, and execution is blocked: the sandbox has no Docker. It agrees with `guides/devcontainer-setup.md:412-413` ("Docker reuses that cached layer on later rebuilds") and with standard Docker behaviour. An image build with unit 1 would settle it.

**Evidence:** `guides/devcontainer-setup.md:412-424`

## Claim 18: Pre-mortem facts

**Location:** `DOC:218-227`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rebuild-on-hash-change path, the linker message, and exit 3 when `claude -p` exits before the session starts; does not establish that story 3's three mitigations cover every quiet failure (15b is one they miss).

`cc-isolated.sh:989-991` recreates the container on a hash mismatch. `link-claude-home.sh:60` prints "exists and is not a symlink". The "does nothing" stub exits 3 (E3).

**Evidence:** `devcontainer-config/cc-isolated.sh:984-992`, `devcontainer-config/link-claude-home.sh:56-61`, E3

## Claim 19: Build plan: paths, floor, never line, commit rules, tests

**Location:** `DOC:229-255`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two floor rules DOC says it checked, the never line, the trailer rule and the file size; does not establish the import walk (DOC says it was not run) or the line estimates.

E8: all six plan paths pass both rules, and `docs/decisions/log.md` is refused as a record. `docs/dev-cycle.md:11` reads `Self-merge never: workflows/`. `cc-isolated.sh` has 1,040 lines. `hooks/live-verify-gate.sh:116` gates both files and accepts `Live-verified: no — …` (:18).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1105`, `docs/dev-cycle.md:11`, `hooks/live-verify-gate.sh:18`, `:116`, E8

## Claim 20: Q-487 and Q-490 branch overlap

**Location:** `DOC:257-259`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers file overlap at the branches' current tips; does not establish a clean merge.

`git diff --name-only main...<branch>` shows no unit 1 file on either branch. The Q-487 branch has three hunks in `test/cc-isolated-functions.bats`, near lines 918 to 943. Both branches also carry docs, and Q-490's carries `runs/` files; none are in either unit.

**Evidence:** paraphrased — no quote available because the evidence is `git diff` name lists for `feat/git-exec-state-answer-filter` and `fix/guard-taint-check-fail-closed`; `docs/working/questions.md` (Q-487, Q-490)

## Claim 21a: Invariants, Prior art, checkable Gotchas

**Location:** `DOC:269-284`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers temp homes in the scripts, the liveness hook in every option phase except `--safe-mode`, the relative-path refusal and the write-guard refusal; does not establish by audit what the author's session wrote.

E1 shows the hook running in each such phase. E6 shows the refusal message. The write guard refused two of my own Bash commands in the way DOC:284 describes.

**Evidence:** `RUN/tools/managed-file.sh.txt:12-25`, `devcontainer-config/Dockerfile:532-535`, E1, E6

## Claim 21b: History notes: the `LD_PRELOAD` attempt, and the first draft's short-id cases

**Location:** `DOC:283`, `:285`, `RUN/tools/etcredir.c.txt:5-6`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether the branch holds evidence for them; does not establish that they are false.

Neither attempt is stored on the branch (paraphrased — no quote available because the claim is about absent files). No result depends on either.

**Evidence:** `RUN/tools/` listing

## Claim 22: FP entries and S/H constraint references

**Location:** `DOC:94-103`, `:251`, `:281-292`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each cited FP, H and S entry exists and says what DOC uses it for; does not establish "meets every hard constraint" (`DOC:142`) against H1's own success line.

FP-017, 120, 150, 162 and 163 match their glosses, and S3 does rank reuse above S8. H1's success line also says "a new gate or reviewer path is added to GATE_CODE in `scripts/lib/dev-cycle-read.sh`". DOC never says whether that applies to `scripts/cc-mod-check.sh`. See Escalate.

**Evidence:** `docs/failure-patterns.md:159`, `:262`, `:292`, `:304-305`, `docs/constraints.md` (H1-H3, S1, S3, S8, S10)

## Claim 23a: "For the dev cycle": Q-474, Q-492, short-id correction, hooks link

**Location:** `DOC:294-300`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what those entries and docs say now; does not establish whether Q-474 should be closed.

Q-474's paste has `printf '{"allowManagedModsOnly": true}\n'`. The short-id advice is at PRIOR:186-190, and the brief's Motive repeats that form. `~/.claude/hooks` is a node-owned link into `/opt/claude-workflows/hooks` (`ls -ld`).

**Evidence:** `docs/working/questions.md` (Q-474), `docs/working/watching.md` (Q-492), `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:186-190`

## Claim 23b: The re-run steps

**Location:** `DOC:301`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the three scripts in the stated order; does not establish the by-hand fixture layout, since I linked the author's fixture folder.

The steps work: E1 to E3 reproduced those results. They leave out four of the stored result files. `deny-file-both`, `-empty` and `-hooksonly` came from the earlier unit's `modgap-deny-fake.sh` run under `etcredir`, which nothing on the branch says. `retest-under-file.txt` names its script, but not the command. Precise version: add one line for each. My E7 command is one that works; it needs that script's `BASE=` line changed and the re-test harness folder.

**Evidence:** `DOC:72`, `:301`, `RUN/results/retest-under-file.txt:1-2`, E1, E2, E3, E7

## Claim 24a: Headers and comments of the other scripts

**Location:** `RUN/tools/{cc-mod-check,managed-file,mod-check-cases}.sh.txt`, `RUN/tools/summarize.py.txt`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these headers apart from `cc-mod-check`'s exit-3 "dud mod" wording, judged in 15b.

A diff against `modgap-managed-flag.sh.txt` shows the same mod, load paths and liveness hook. `summarize.py` prints what its docstring says.

**Evidence:** `RUN/tools/managed-file.sh.txt:1-9`, `runs/probe-rerun-2-1-354-2026-12-22/tools/modgap-managed-flag.sh.txt`, E1, E3

## Claim 24b: `managed-file-2.sh` usage line

**Location:** `RUN/tools/managed-file-2.sh.txt:10`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the header; its "above the line that sets E … unchanged" claim holds for the code.

The line reads `# usage: managed-file.sh SCRATCH`, copied from the first script. It should name `managed-file-2.sh`. The arguments are right.

**Evidence:** `RUN/tools/managed-file-2.sh.txt:2-11`

---

## Claims Requiring Attention

### Incorrect
- **Claim 15b** (`DOC:179-181`, `RUN/tools/cc-mod-check.sh.txt:8-9,37-42`): in launch mode the check exits 0 and says "refused both planted mods" with no managed file and both mods loaded, if the mods' marker write fails. `validate` does not catch that, and launch has no control step. The script needs positive evidence of refusal, or the doc and header need the narrower meaning and the stated residual.

### Stale
- None.

### Mostly Accurate
- **Claim 11b** (`DOC:88`): one untraced run is stored, not three. I measured 1.1 to 3.1 s.
- **Claim 15c** (`DOC:183`): the gap is tens of milliseconds, not about a second.
- **Claim 23b** (`DOC:301`): no re-run command for the three `deny-file-*` results or the 564-verdict run.
- **Claim 24b** (`RUN/tools/managed-file-2.sh.txt:10`): the usage line names the wrong script.

### Unverifiable
- **Claim 17b** (`DOC:214`, `:216`): needs a real Docker build.
- **Claim 21b** (`DOC:283`, `:285`): the first draft and the `LD_PRELOAD` attempt are not stored.

## Goal-Alignment Note

- **Success criterion:** "a fact-check report in the skill's format, with the header line `**Commit:** <HEAD short SHA>` and one `## Claim N:` section for each slot below."
- **Answered:** all 24 slots; 11, 15, 17, 21, 23 and 24 are split. The three probe scripts were re-run in full, and every load result and exit code matched the stored ones. For slot 15's question, yes: the sketch can exit 0 where mods load (15b).
- **Out of scope:** design quality, and whether [1] is the right pick. No repo file was changed, so `docs/reviews/hallucination-patterns.md` was neither read nor updated; 15b is not a fabricated symbol, so it would not belong there. Nothing I started is still running (`ps` checked before two last short, finished scripts).
- **Escalate:**
  1. **15b is behavioural, not wording.** It sits in the launch check, which design choice 2 relies on to cover updates.
  2. **Feature flags were never on.** The mod-load probes and the check set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`, which this repo's `devcontainer.json` says turns off feature-flag evaluation; real sessions leave it unset. Whether that affects the policy option is unknown, and DOC does not list it as untried.
  3. **H1 and GATE_CODE.** H1 asks for new gate paths to be added to `GATE_CODE`. If that covers `scripts/cc-mod-check.sh`, unit 1 must also edit `scripts/lib/dev-cycle-read.sh`, which the self-merge floor refuses (E8), so "both units can be self-merge" would no longer hold. H1 speaks of code that gates "a change", so it may not apply; the doc should say which.
