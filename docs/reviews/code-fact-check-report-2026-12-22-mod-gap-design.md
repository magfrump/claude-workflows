# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-mod-gap-design (branch research/mod-gap-design)
**Scope:** `git diff main...HEAD` at f5788ccc, full branch
**Checked:** 2026-12-21 (UTC)
**Commit:** f5788ccc
**Replication:** k=3
**Total claims checked:** 37
**Summary:** 19 verified, 13 mostly accurate, 0 stale, 3 incorrect, 2 unverifiable

Merged most-severe-wins from the three replicate reports (`code-fact-check-report-r1-…`, `-r2-…`, `-r3-…`), collated by script: each section is the winning replicate's, and the annotations are the other replicates' scope lines. `DOC` is `docs/working/research-2026-12-22-mod-gap-design.md`; `RUN` or `R` is `runs/mod-gap-design-2026-12-22`; `GAP` is the mod-gap probe doc. Line numbers are those of f5788ccc. Labels such as E4 refer to the winning replicate's own evidence list.

Independence caveat: the shared brief file was missing at the replicates' first look and was sent moments later. By then replicates 1 and 2 had opened the pass 1 rubric; replicate 3 had seen one claim title of the pass 1 report, and read the rubric only after its verdicts.

---

## Claim 1: Commit messages (20ce8c04, 32b16c8d)

**Location:** commit messages of `main..HEAD`, about docs/working/research-2026-12-22-mod-gap-design.md:1
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers "works under the plugin's long id only", the stall fix and "the exit table was re-run, stalls added"; does not establish that the check catches every "cannot tell" state (15b).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers "works under the plugin's long id only", the stall fix and the re-run exit table; does not establish that every "cannot tell" state exits 3 (see 15b)." · r3: "Covers "works under the plugin's long id only", the stall fix, the 564-verdict correction and "exit table was re-run, stalls added"; does not establish that the new check catches every "cannot tell" state (Claim 15b)."

The short-id file loads all mods and the long-id file none (E1). `RUN/results/mod-check-cases.txt:20-23` holds the stall and crash cases, and E3 gives the same exits.

**Evidence:** E1, E3, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:18-27`

---

## Claim 2: DOC Summary, all five points

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:10-14`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stand-in measurements, five load paths, 564 verdicts under the both-ids file, long against short id, and the 2.1.316 / 2.1.328 citations; does not establish root-owned behaviour, a logged-in session, or point 1's launch check (15b).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers five load paths, long against short id, 564 verdicts under the both-ids file and the version numbers; does not establish the root-owned file's behaviour, nor re-run the 564." · r3: "Covers five load paths stopped, 564 verdicts under the both-ids file, long id works and short id inert in the file, and 2.1.316 < 2.1.328; does not establish behaviour of a root-owned file, or whether 2.1.316 honours the option."

Five paths = four in E1 plus `--plugin-url` in E2. E9 prints `564 verdicts, all as expected`. PRIOR:186-188 does recommend the short id for the file: "Use the short id". Versions are at PRIOR:128 and PRIOR:189.

**Evidence:** E1, E2, E9, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`, `:186-189`

---

## Claim 3: "A file written as recommended would have shipped inert."

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the earlier doc recommended; does not dispute that the short-id file is inert.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the stand-in measurements, five load paths, 564 verdicts under the both-ids file, long against short id, and the 2.1.316 / 2.1.328 citations; does not establish root-owned behaviour, a logged-in session, or point 1's launch check (15b)." · r2: "Covers five load paths, long against short id, 564 verdicts under the both-ids file and the version numbers; does not establish the root-owned file's behaviour, nor re-run the 564."

The file would be inert, but the same recommendation also required a check that would have caught it: "Whatever file ships needs a check that a planted mod is refused, on the version that will really run". More precise: "would have been inert, and failed the check that doc also asks for".

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`

---

## Claim 4: "The threat" and its ten-row table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:16-35`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that GAP lists these ten families and that each "measured" row has a phase behind it; does not establish the rows marked inferred (synced plugins, dev-mods).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the one-to-one match with the source's ten families and each measured/inferred tag; does not establish the two rows DOC marks inferred (synced plugins, dev-mods)." · r3: "Covers the match to the probe doc's ten families and every "(measured)" cell; does not establish the synced-plugin and dev-mods rows, which DOC marks inferred."

GAP:197-206 lists ten bullets, matching one to one. S1 reads "honest slips by a same-uid loop, not a deliberately hostile one" (`docs/constraints.md`, S1). `.gitignore:39` covers `.claude/`.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:196-206`, `.gitignore:39`, E1, E2

---

## Claim 5: "What exists"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:37-42`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Dockerfile, launcher, installer and guide statements as code reads; does not establish a real build.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the Dockerfile, `probe_boundary`, `rebuild_hint`, `main`, the payload and the guide; does not establish behaviour in a live container." · r3: "Covers the Dockerfile, `probe_boundary`, `rebuild_hint`, `main`, the `scripts` payload and the guide; does not establish behaviour in a real container."

`devcontainer-config/Dockerfile:411` `RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` follows `USER node` (:379). `:528` makes `*.sh` 0555, and `:539` ends `USER node`. `cc-isolated.sh:997` `if ! probe_boundary "$ws"; then` leads to the firewall re-assert (:1007) and a second probe (:1014). `install.sh:146` stages `scripts`. The guide says "a recreated container starts again from the image's version".

**Evidence:** `devcontainer-config/Dockerfile:379-411`, `:508-539`, `devcontainer-config/cc-isolated.sh:587-742`, `:984-1023`, `devcontainer-config/install.sh:146`, `guides/devcontainer-setup.md:412-424`

---

## Claim 6: Method paragraph and tracer header

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:46`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:1-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers open/stat/access/readlink redirection, logging, status pass-through, the absolute-TO refusal and refused connects; does not establish that Claude Code reaches managed settings through no other call.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers absolute paths in the handled calls, logging, exit status and the no-network mode; does not establish coverage of relative or dirfd-based opens, io_uring, or unconnected UDP sends." · r3: "Covers open, stat, access and readlink calls whose path text starts with `/etc/claude-code`, the no-network mode, the log and the exit status; does not cover other spellings of the path or calls such as `creat` and `inotify_add_watch`, which pass unredirected."

`patharg` (:31-38) lists exactly the call kinds the header names. E6: child exit 7 passed through, a relative TO was refused, `connect refused 127.0.0.1 port 9` was logged, and `cd /etc/claude-code` was not redirected.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:30-145`, E6

---

## Claim 7: The ten-row results table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:48-61`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all ten rows, each reproduced; does not establish the result for hooks in the user's own `settings.json` or a project's settings.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Covers all ten rows on 2.1.354, logged out; does not establish other versions, a logged-in session, or project-settings hooks (only a `--settings` hook and a plugin hook were probed)." · r2: "Covers all ten rows for the four load paths and the two probed hooks; does not establish hooks wired in a real user or project `settings.json` (claim 10)."

Every cell matches. The column header "Ordinary hooks (user's, …)" is imprecise. The hook was passed on the command line, `--settings "$T/liveness.json"` (`R/tools/managed-file.sh.txt:71`), and the output calls it "non-managed SessionStart hook". No user or project settings file was used. Say "a non-managed hook passed with `--settings`".

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:2-264`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:57,70-71`, `F/results/managed-file.txt`

---

## Claim 8: The "attempts to undo" list

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:63-68`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed attempt, all reproduced with the mods staying out; does not establish an attempt from the user's `settings.json`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the four listed attempts; does not establish the user's own `settings.json` (DOC says so). The settings `env` block was tried with an empty directory only, not a missing file." · r2: "Covers the four listed routes; does not establish the option in the user's own `settings.json`, which DOC says was not tried."

The outcomes are right. The lead-in, "from a source that is not managed", does not fit `--managed-settings`: the earlier doc shows that flag feeding the managed tier, with the engine enforcing the option "once it is in the managed tier". Also, the settings `env` block was tried only with an empty directory, not a missing file (`R/tools/managed-file-2.sh.txt:118-119`).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:265-390`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:2-118`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:131`, `F/results/managed-file-2.txt`

---

## Claim 9: "The bypass itself closes"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a mod's `tool.call` answer to Read; does not establish other tools.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the three stored `deny-file-*` outputs; not re-run here, and the pick's long-id-only file was not the one used (it was both ids)." · r3: "Covers the three stored outputs; the "with the file" run used the both-ids file, and I did not re-run it."

E7 reproduces all three stored files. I also ran the **long id alone**, which the branch did not store: s1 to s4 were all refused and both mods were not loaded. That closes the both-ids residue for this result.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/deny-file-both.txt:5-22`, `deny-file-empty.txt:5-23`, `deny-file-hooksonly.txt:5-22`, E7

---

## Claim 10: `--plugin-url`, `--add-dir`, bad files, no network

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:73-75`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the listed cases; "no such call was attempted" covers `connect()` to IPv4/IPv6 with nonessential traffic turned off, not a session without that setting.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all four bullets; "no such call was attempted" covers the no-network phases only, for `connect()` to an IP address." · r3: "Covers each stated outcome; "no such call was attempted" covers IP `connect()` calls only."

Unreadable file: all four LOADED, with stderr "policies from the failed source are NOT in effect". Malformed: rc=1 and no session. E1 and E2 agree.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:408-520`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:119-172`, E1, E2

---

## Claim 11: "What stays inferred": is anything inferred presented as measured?

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:77`, `docs/working/research-2026-12-22-mod-gap-design.md:50`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the inferred list is complete; does not question any measured row.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers that items listed as inferred are not called measured elsewhere; does not establish that the untried list is complete." · r3: "Covers the items listed; it does not list project-level hooks under `allowManagedHooksOnly`, which DOC presents as measured elsewhere (Claim 12)."

The list omits one inference. The table column says "Ordinary hooks (user's, …)", and candidate 3 is marked M for "every project and plugin hook stops" (`:113`). The probed non-managed hook came from a flag file, `--settings "$T/liveness.json"` (`managed-file.sh.txt:71`), and the other from a `--plugin-dir` plugin (`:70`). No hook from the user `settings.json` or a project's `.claude/settings.json` was run.

Precise version: "a `--settings` hook and a plugin's command hook". Add user-settings and project-settings hooks to the inferred list.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:57`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:70-71`

---

## Claim 12: Cost section, everything except time

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:83-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers built-ins, installed-plugin entries, skill lists, 564 verdicts and the corpus comparison; does not establish the logged-in built-in set.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers built-ins, three plugin copies, the skill list and the 564 verdicts; does not establish logged-in built-ins or skill-creator." · r3: "Covers built-in and installed plugins, the identical skill list and the 564 verdicts as stored; my re-run had no installed-plugin copies, so those lines rest on the stored output."

A set comparison of the stored `init` lines gives identical skills and one extra plugin, `cc-plugin-sec-default`. E9 confirms 564. The author's `compare-all.out` is byte-identical to the stored one. No `hooks.json` exists under the installed plugin cache (E6).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:4-12`, `:53-62`, `runs/mod-gap-design-2026-12-22/results/retest-under-file.txt:1-5`, E6, E9

---

## Claim 13: "one check took 1.3 to 2.0 seconds in the sandbox (three untraced runs, on a loaded machine)"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:88`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers sandbox wall time; does not establish time through `devcontainer exec`.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Unverifiable
**Replicate annotations:** r2: "Covers untraced sandbox time; does not establish time through `devcontainer exec`." · r3: "Covers whether the stated range can be traced to stored output; does not suggest the size is wrong."

The size is right, but only one untraced run is stored: `RUN/results/mod-check-cases.txt:12`, 1463 ms. Neither the "three runs" nor the 2.0 can be checked. My untraced runs: 1140, 1259, 1169 ms, then 1297, 3080, 1404 ms, and 1328 ms in E3. Precise version: about 1.1 to 3.1 s under load, with the runs stored.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:12`, E3, E4 (the first three times came from an earlier run of the same script; `edge.out` holds the second three)

---

## Claim 14: Design choice 1 (candidates, M/I labels, prunings, survivors)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:90-145`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the labels, the prunings and the survivors' coverage counts against the table; does not judge the choice, or check the inferred cells beyond their cited sources.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Covers M/I labels against their sources, consistency of prunings with the table, and [3]'s "4 of 6"; does not establish the I rows or that H1's own success line is met (22)." · r2: "Covers consistency of cells, prunings and "4 of 6 / 6 of 6", and candidate 4's guard claim; does not establish the rows marked I, or that managed *guards* (PreToolUse) work, since only a managed SessionStart hook ran."

The prunings and the 6, 4 and 6 of 6 counts follow from the table. One label is too strong: row 3 says "M: … every project and plugin hook stops". Only a `--settings` hook and one `--plugin-dir` plugin's hook were measured. "Every project hook" is an inference, repeated at `:127`, `:128` and `:145`.

Row 4's "M" (guard has no opinion on a script run by path) rests in the stored evidence on the guard's own TODO (`hooks/guard-trusted-writes.py:458-463`), not a run. I ran it (E6) and the guard printed nothing, so the statement holds.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:205-264`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:48-50,57`, `docs/working/research-2026-12-15-mod-gap-probe.md:104,210-214`, `F/results/managed-file.txt`

---

## Claim 15: "Prior pruning grep: no matches found … (…; the hits concerned installs and repo splits)"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:92`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the grep's reported outcome; does not judge the relevance of the hits.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Mostly accurate (compound)
**Replicate annotations:** r1: "Covers M/I labels against their sources, consistency of prunings with the table, and [3]'s "4 of 6"; does not establish the I rows or that H1's own success line is met (22)." · r3: "Covers the labels, the prunings and the survivors' coverage counts against the table; does not judge the choice, or check the inferred cells beyond their cited sources."

The sentence says "no matches found" and then describes "the hits". There are a few hits for "plugin" and "root-owned" in those sections (paraphrased — no quote available because the matching lines are very long single-line entries). Precise version: "no relevant matches".

**Evidence:** `docs/decisions/036-cc-isolated-repo-split.md:90`, `docs/decisions/037-bare-host-copy-install.md:46`

---

## Claim 16: The one-line choices

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:147-150`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the id quote, the drop-in result and "two file lists"; does not establish which id older releases read.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the short id being inert in the file, the drop-in working, the help-text quote as carried by the last doc, and `scripts/` reaching the image; does not establish which id older releases honour." · r3: "Covers the id, drop-in and `scripts/` statements; I did not enumerate exactly which "two file lists" are meant."

PRIOR:188 quotes "the id every release reads", and the string is in the program (E6). The two lists are `PAYLOAD` (`install.sh:121`) and `enforcement_files()` in `cc-isolated.sh`.

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`, `devcontainer-config/install.sh:121`, E1, E6

---

## Claim 17: Design choice 2, including what a refusal does in `main`

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:152-173`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the refusal path, `rebuild_hint`, `postStartCommand` skipping and Q-455 [3]; does not establish that the check in option b detects every version change (15b), nor option d's "fails closed".
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the control flow and Q-455 [3]; "Fails closed ✓" for option b does not hold for the drift in 15b." · r3: "Covers `main`, `rebuild_hint`, the `postStartCommand` skip and the Q-455 reference; does not establish that a failing `postStartCommand` stops `devcontainer up`, or that a managed hook cannot stop a session."

`cc-isolated.sh:83` sets `set -euo pipefail`, so a failed second `probe_boundary "$ws"` (:1014) ends the launch. `:994` says "`devcontainer up` on an already-running container skips postStartCommand". Q-455 is answered `[3]`, keep `latest`.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `:587-604`, `:735-742`, `:994-1015`, `docs/working/questions-archive.md` (Q-455)

---

## Claim 18: The exit table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:185-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exactly the listed cases; does not establish exit 3 for unlisted "cannot tell" states (15b), nor the load paths the check does not plant (project skills, plugin cache, `--plugin-url`).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every listed case; does not cover states that are not listed (15b)." · r3: "Covers the listed cases only; does not establish that they are all the ways the check can be unable to tell."

E3 reproduces every row with the same exit code.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:1-27`, E3

---

## Claim 19: "Exit 0: both refused" and "3 cannot tell (… dud mod)"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:179-181`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:8-9`, `:37-42`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the no-argument mode, which every launch would run, with a probe mod that loads but cannot write its marker; does not establish how likely such a change to Claude Code is.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2: "Covers the no-argument mode, which is what a launch runs, when a mod loads but its marker write fails; does not establish that any real update will cause this. The build's `--control` step should catch it for the image's version." · r3: "Covers the no-argument mode, the one planned for every launch; the `--control` step at image build does catch this state (exit 1)."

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

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:28-46`, `docs/working/research-2026-12-22-mod-gap-design.md:167`, `:179-181`, `:215`, E4, E5

---

## Claim 20: cc-mod-check header: "0 as expected; … 3 cannot tell (no session, one that did not finish, dud mod)"

**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:8-9`, also `:5`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same root cause as 15b, so count it as one defect; covers a probe mod that passes validate but cannot write its marker.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect (compound) · r2=Incorrect · r3=Incorrect (compound)
**Replicate annotations:** r1: "Covers the no-argument mode, which every launch would run, with a probe mod that loads but cannot write its marker; does not establish how likely such a change to Claude Code is." · r3: "Covers the no-argument mode, the one planned for every launch; the `--control` step at image build does catch this state (exit 1)."

A dud mod of that kind exits 0, not 3 (`fsname: exit 0`, `badpath: exit 0`). The comment at `:34-36` is also too strong. It says `"Not loaded" is proof only if the session ran to its end`, but a finished session with no marker is still not proof.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:5-9`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:29-46`, `F/edge.out`

---

## Claim 21: "the mods load about a second after it [the liveness hook]"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:183`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the order and gap in the sketch's logged-out session; does not establish the gap on another machine.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the gap between the liveness marker and the mod markers on this machine; does not establish it under heavier load." · r3: "Covers the delay between the liveness hook's file and the mods' files; the order, which the fix depends on, held in all 8 runs."

The order is right, and so is the conclusion that the hook alone is not enough. The figure is well off: marker times show 28 to 57 ms untraced (5 runs) and 54 to 132 ms traced (3 runs), at a load average around 40. Precise version: "shortly after it (tens of milliseconds here)".

**Evidence:** E5 (`OUT/more.out`)

---

## Claim 22: `claude plugin validate` accepted the good mod and rejected four broken ones

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four named breakages; does not establish that it rejects a mod that fails at run time. It does not (15b).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the good mod and the four named breakages; does not establish that validate notices a wrong API call inside a handler. It does not (15b)." · r3: "Covers the good mod and the four broken ones; does not establish that `validate` rejects a mod calling an API that does not exist (it accepts one: Claim 15b)."

E3: good exits 0; syntax, event, nofile and nomanifest exit 1.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:28-33`, E3

---

## Claim 23: Dockerfile sketch: users, quoting, JSON, PATH, no network needed

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:200-215`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers JSON equality, step order and users, and `claude` being on PATH at that point; does not establish a real build (17b).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers quoting, JSON bytes, user order, placement and the unreadable-file case; does not establish a real image build (no Docker). "Fails closed" is subject to 15b, which the control step covers at build." · r3: "Covers placement, users, quoting, JSON equality, the layer-cache reasoning and the no-network result as `connect()` failures; no image was built (no Docker here), so the sketch as a whole has not run."

The sketch's JSON is byte-equal to `RUN/etc/long.json.txt` (E6). `Dockerfile:383` puts npm-global on PATH before the install line, so `&& claude --version` can resolve. The connect-refused case exits 0 with 0 connections (E3).

**Evidence:** `devcontainer-config/Dockerfile:382-411`, `:539`, E3, E6

---

## Claim 24: "any non-zero exit fails the build" and "Docker otherwise reuses the cached install layer"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:214`, `:216`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with the repo's guide; does not establish the build's behaviour.
**Replicate verdicts:** r1=Unverifiable · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers quoting, JSON bytes, user order, placement and the unreadable-file case; does not establish a real image build (no Docker). "Fails closed" is subject to 15b, which the control step covers at build." · r3: "Covers placement, users, quoting, JSON equality, the layer-cache reasoning and the no-network result as `connect()` failures; no image was built (no Docker here), so the sketch as a whole has not run."

This is an executable guarantee, and execution is blocked: the sandbox has no Docker. It agrees with `guides/devcontainer-setup.md:412-413` ("Docker reuses that cached layer on later rebuilds") and with standard Docker behaviour. An image build with unit 1 would settle it.

**Evidence:** `guides/devcontainer-setup.md:412-424`

---

## Claim 25: Pre-mortem facts

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:218-227`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rebuild-on-hash-change path, the linker message, and exit 3 when `claude -p` exits before the session starts; does not establish that story 3's three mitigations cover every quiet failure (15b is one they miss).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the config-hash rebuild, the message text and the linker's warning; story 3's mitigation covers an early exit, not the write-call drift in 15b." · r3: "Covers the cache and config-hash mechanics, story 3's exit 3 for a session that never starts, and the linker's message; story 3's mitigation does not cover the "goes quiet" route in Claim 15b."

`cc-isolated.sh:989-991` recreates the container on a hash mismatch. `link-claude-home.sh:60` prints "exists and is not a symlink". The "does nothing" stub exits 3 (E3).

**Evidence:** `devcontainer-config/cc-isolated.sh:984-992`, `devcontainer-config/link-claude-home.sh:56-61`, E3

---

## Claim 26: Build plan: paths, floor, never line, commit rules, tests

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:229-255`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two floor rules DOC says it checked, the never line, the trailer rule and the file size; does not establish the import walk (DOC says it was not run) or the line estimates.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the two floor lists, the never line, the decision-log refusal, the enforcement regex and the file size; does not run `floor` or the import walk, and does not address H1's GATE_CODE criterion (see Escalate)." · r3: "Covers `truthrule`, `GATE_CODE`, the never line and the trailer rule for the six planned paths; like DOC, it does not cover the import walk, and it does not settle whether H1 wants the new script added to `GATE_CODE` (see Escalate)."

E8: all six plan paths pass both rules, and `docs/decisions/log.md` is refused as a record. `docs/dev-cycle.md:11` reads `Self-merge never: workflows/`. `cc-isolated.sh` has 1,040 lines. `hooks/live-verify-gate.sh:116` gates both files and accepts `Live-verified: no — …` (:18).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1105`, `docs/dev-cycle.md:11`, `hooks/live-verify-gate.sh:18`, `:116`, E8

---

## Claim 27: "the check runs twice before the launch stops: harmless, and a few seconds"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:251`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a refusal's added time; "runs twice" is right for a normal launch (`--probe-only` probes once).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the refusal path, `rebuild_hint`, `postStartCommand` skipping and Q-455 [3]; does not establish that the check in option b detects every version change (15b), nor option d's "fails closed"." · r2: "Covers the control flow and Q-455 [3]; "Fails closed ✓" for option b does not hold for the drift in 15b."

"A few seconds" holds when the mod loads (exit 1). For the stall cases behind exit 3, each `claude` call may wait `timeout -k 5 "${CC_MOD_CHECK_TIMEOUT:-60}"`. A session that stalls after the hook therefore costs over a minute per probe, so over two minutes for the two. If `--version` or `validate` hangs too, it is longer.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:24-31`, `devcontainer-config/cc-isolated.sh:997-1015`

---

## Claim 28: Q-487 and Q-490 branch overlap

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:257-259`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers file overlap at the branches' current tips; does not establish a clean merge.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers files changed at the current branch tips; does not establish that a later tip or a trial merge is clean." · r3: "Covers file overlap at the branches' current tips; does not establish a conflict-free merge."

`git diff --name-only main...<branch>` shows no unit 1 file on either branch. The Q-487 branch has three hunks in `test/cc-isolated-functions.bats`, near lines 918 to 943. Both branches also carry docs, and Q-490's carries `runs/` files; none are in either unit.

**Evidence:** paraphrased — no quote available because the evidence is `git diff` name lists for `feat/git-exec-state-answer-filter` and `fix/guard-taint-check-fail-closed`; `docs/working/questions.md` (Q-487, Q-490)

---

## Claim 29: Invariants, Prior art, checkable Gotchas

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:269-284`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers temp homes in the scripts, the liveness hook in every option phase except `--safe-mode`, the relative-path refusal and the write-guard refusal; does not establish by audit what the author's session wrote.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers temp HOME and config in the stored scripts, hooks running in phases where the option is in force, and the tracer's absolute-path check; does not audit every command the author ran." · r3: "Covers the temp `HOME` and config in every stored script, the liveness hook, the absolute-path refusal and the write guard's refusal; does not establish the two history notes (the `LD_PRELOAD` attempt and the first draft with short-id override cases), which have no stored evidence."

E1 shows the hook running in each such phase. E6 shows the refusal message. The write guard refused two of my own Bash commands in the way DOC:284 describes.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:12-25`, `devcontainer-config/Dockerfile:532-535`, E1, E6

---

## Claim 30: History notes: the `LD_PRELOAD` attempt, and the first draft's short-id cases

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:283`, `:285`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:5-6`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether the branch holds evidence for them; does not establish that they are false.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Verified (compound)
**Replicate annotations:** r2: "Covers whether the branch evidences these notes; no result rests on them." · r3: "Covers the temp `HOME` and config in every stored script, the liveness hook, the absolute-path refusal and the write guard's refusal; does not establish the two history notes (the `LD_PRELOAD` attempt and the first draft with short-id override cases), which have no stored evidence."

Neither attempt is stored on the branch (paraphrased — no quote available because the claim is about absent files). No result depends on either.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/` listing

---

## Claim 31: FP entries and S/H constraint references

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:94-103`, `:251`, `:281-292`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each cited FP, H and S entry exists and says what DOC uses it for; does not establish "meets every hard constraint" (`DOC:142`) against H1's own success line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers FP-017, 120, 150, 162, 163 and H1, H2, H3, S1, S3, S8, S10 as cited; does not establish that the design meets each one (H2: 15b; H1: see Escalate)." · r3: "Covers FP-017, 120, 150, 162, 163 and S1, S3, S8, S10, H1, H2, H3 as DOC paraphrases them; DOC's C2 uses only part of H1's success line (see Escalate)."

FP-017, 120, 150, 162 and 163 match their glosses, and S3 does rank reuse above S8. H1's success line also says "a new gate or reviewer path is added to GATE_CODE in `scripts/lib/dev-cycle-read.sh`". DOC never says whether that applies to `scripts/cc-mod-check.sh`. See Escalate.

**Evidence:** `docs/failure-patterns.md:159`, `:262`, `:292`, `:304-305`, `docs/constraints.md` (H1-H3, S1, S3, S8, S10)

---

## Claim 32: "Only the build check uses the real path"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:292`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which checks read the real `/etc/claude-code`; the conclusion, that the build check is not redundant, stands.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "Covers that each cited FP, H and S entry exists and says what DOC uses it for; does not establish "meets every hard constraint" (`DOC:142`) against H1's own success line." · r2: "Covers FP-017, 120, 150, 162, 163 and H1, H2, H3, S1, S3, S8, S10 as cited; does not establish that the design meets each one (H2: 15b; H1: see Escalate)."

DOC's own unit 2 runs the same script inside the container at every launch, which also reads the real path (`:10`, `:248`). Say "only the build and launch checks".

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:10,248`

---

## Claim 33: "For the dev cycle": Q-474, Q-492, short-id correction, hooks link

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:294-300`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what those entries and docs say now; does not establish whether Q-474 should be closed.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers Q-474, Q-492, the short-id correction, the hooks-link gap and the three-script re-run; does not cover re-running `deny-file-*` or the 564-verdict test, for which DOC gives no steps." · r3: "Covers the re-run steps for the three named scripts; does not cover re-running the `deny-file-*` or 564-verdict outputs, for which DOC gives no steps."

Q-474's paste has `printf '{"allowManagedModsOnly": true}\n'`. The short-id advice is at PRIOR:186-190, and the brief's Motive repeats that form. `~/.claude/hooks` is a node-owned link into `/opt/claude-workflows/hooks` (`ls -ld`).

**Evidence:** `docs/working/questions.md` (Q-474), `docs/working/watching.md` (Q-492), `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:186-190`

---

## Claim 34: "Its literal question, whether a *root-owned* file stops a mod, has not been observed yet"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:297`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the Q-474 paste has been run and what it showed; does not dispute that a root-owned file with the long-id option is still unobserved.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Incorrect
**Replicate annotations:** r1: "Covers what those entries and docs say now; does not establish whether Q-474 should be closed." · r2: "Covers Q-474, Q-492, the short-id correction, the hooks-link gap and the three-script re-run; does not cover re-running `deny-file-*` or the 564-verdict test, for which DOC gives no steps."

**The owner has already run the Q-474 paste.** The output is in the main checkout's uncommitted `docs/human-author/answers-12-15-26.txt`. With a root-owned file holding the top-level key, on 2.1.316, all four probes print `LOADED` under `== managed`. So the paste's own question has a result: that file does not stop the mod.

Committed records in this branch mention the run:
- `docs/roadmap.md:389`: "a host run of Q-474's paste printed 2.1.316 for the image".
- `docs/working/cycles/cycle-2026-12-21.md:52`: "the only uncommitted answers text is Q-474's probe output".

What this changes in DOC:
- "Withdraw the paste" should say it was run and what it showed. What remains unobserved is the long-id form at the real path.
- The same output has an empty `built-in plugins:` list on 2.1.316. That may mean the image's version lacks the policy plugin, or only that its list prints differently. It bears on "whether that version honours the option from a file is unknown" (`:216`) and supports pre-mortem story 1.

Confidence is medium because the output itself is uncommitted and the loop's worktree does not hold it.

**Evidence:** `/workspace/docs/human-author/answers-12-15-26.txt:37-58` (uncommitted), `docs/roadmap.md:130,389`, `docs/working/cycles/cycle-2026-12-21.md:52`, `docs/working/questions.md:110`

---

## Claim 35: The re-run steps

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:301`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the three scripts in the stated order; does not establish the by-hand fixture layout, since I linked the author's fixture folder.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers Q-474, Q-492, the short-id correction, the hooks-link gap and the three-script re-run; does not cover re-running `deny-file-*` or the 564-verdict test, for which DOC gives no steps." · r3: "Covers the re-run steps for the three named scripts; does not cover re-running the `deny-file-*` or 564-verdict outputs, for which DOC gives no steps."

The steps work: E1 to E3 reproduced those results. They leave out four of the stored result files. `deny-file-both`, `-empty` and `-hooksonly` came from the earlier unit's `modgap-deny-fake.sh` run under `etcredir`, which nothing on the branch says. `retest-under-file.txt` names its script, but not the command. Precise version: add one line for each. My E7 command is one that works; it needs that script's `BASE=` line changed and the re-test harness folder.

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:72`, `:301`, `runs/mod-gap-design-2026-12-22/results/retest-under-file.txt:1-2`, E1, E2, E3, E7

---

## Claim 36: Headers of the other scripts

**Location:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-11`
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `managed-file.sh`, `managed-file-2.sh`, `mod-check-cases.sh` and `summarize.py`; only `managed-file-2.sh`'s header needs a change.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** r1: "Covers these headers apart from `cc-mod-check`'s exit-3 "dud mod" wording, judged in 15b." · r3: "Covers these four scripts' headers and inline comments; `cc-mod-check.sh`'s exit comments are under Claim 15b."

- "The part above the line that sets E is managed-file.sh's, unchanged" is true for the code (`diff` is empty).
- The copied header no longer fits its own file. It says `usage: managed-file.sh SCRATCH` (`:10`). It also says "Phases named *-nofile use an empty stand-in directory" (`:8`), but its empty-directory phases are `envvar-dir-only`, `envvar-file-only` and `more-paths-empty`.
- The other three headers match what the scripts did in E1.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:1-12`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:104-137`, `F/setup-run.out`

---

## Claim 37: `managed-file-2.sh` usage line

**Location:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:10`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the header; its "above the line that sets E … unchanged" claim holds for the code.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers `managed-file.sh`, `managed-file-2.sh`, `mod-check-cases.sh` and `summarize.py`; only `managed-file-2.sh`'s header needs a change." · r3: "Covers these four scripts' headers and inline comments; `cc-mod-check.sh`'s exit comments are under Claim 15b."

The line reads `# usage: managed-file.sh SCRATCH`, copied from the first script. It should name `managed-file-2.sh`. The arguments are right.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-11`

---

## Claims Requiring Attention

### Incorrect
- **Claim 19** (r1's 15b): "Exit 0: both refused" and "3 cannot tell (… dud mod)"
- **Claim 20** (r2's 24a): cc-mod-check header: "0 as expected; … 3 cannot tell (no session, one that did not finish, dud mod)"
- **Claim 34** (r3's 23b): "Its literal question, whether a *root-owned* file stops a mod, has not been observed yet"

### Stale
None.

### Mostly Accurate
- **Claim 3** (r3's 2b): "A file written as recommended would have shipped inert."
- **Claim 7** (r3's 6): The ten-row results table
- **Claim 8** (r3's 7): The "attempts to undo" list
- **Claim 11** (r2's 10): "What stays inferred": is anything inferred presented as measured?
- **Claim 13** (r1's 11b): "one check took 1.3 to 2.0 seconds in the sandbox (three untraced runs, on a loaded machine)"
- **Claim 14** (r3's 12): Design choice 1 (candidates, M/I labels, prunings, survivors)
- **Claim 15** (r2's 12b): "Prior pruning grep: no matches found … (…; the hits concerned installs and repo splits)"
- **Claim 21** (r1's 15c): "the mods load about a second after it [the liveness hook]"
- **Claim 27** (r3's 19b): "the check runs twice before the launch stops: harmless, and a few seconds"
- **Claim 32** (r3's 22b): "Only the build check uses the real path"
- **Claim 35** (r1's 23b): The re-run steps
- **Claim 36** (r2's 24b): Headers of the other scripts
- **Claim 37** (r1's 24b): `managed-file-2.sh` usage line

### Unverifiable
- **Claim 24** (r1's 17b): "any non-zero exit fails the build" and "Docker otherwise reuses the cached install layer"
- **Claim 30** (r1's 21b): History notes: the `LD_PRELOAD` attempt, and the first draft's short-id cases

## Escalations

- The sketch's "refused" is a behavioural defect on the launch path, where no control step runs (r1, r2, r3; `RUN/tools/cc-mod-check.sh.txt:37-42`; addressee: orchestrator, security-reviewer). Read by all four critics.
- H1 asks that a new gate path join `GATE_CODE` in `scripts/lib/dev-cycle-read.sh`; the build plan does not say whether the check script counts (r1, r2, r3; `docs/constraints.md:4`, DOC:253; addressee: orchestrator). Taken up by the security, API and tech-debt critics.
- The probes ran with feature flags off and real sessions run with them on (r1; DOC:77; addressee: security-reviewer). Security finding 4.
- The Q-474 host paste has been run; its output is in an uncommitted file of the owner's (r3; DOC:297; addressee: orchestrator). Confirmed by the orchestrator.

## Verdict stability

- Clusters: 37. All reporting replicates agreed: 23. Disagreed: 14.
  - Claim 3: r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
  - Claim 7: r1=Verified · r2=Verified · r3=Mostly accurate
  - Claim 8: r1=Verified · r2=Verified · r3=Mostly accurate
  - Claim 11: r1=Verified · r2=Mostly accurate · r3=Verified
  - Claim 13: r1=Mostly accurate · r2=Mostly accurate · r3=Unverifiable
  - Claim 14: r1=Verified · r2=Verified · r3=Mostly accurate
  - Claim 15: r1=Verified (compound) · r2=Mostly accurate · r3=Mostly accurate (compound)
  - Claim 24: r1=Unverifiable · r2=Verified (compound) · r3=Verified (compound)
  - Claim 27: r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
  - Claim 30: r1=Unverifiable · r2=Unverifiable · r3=Verified (compound)
  - Claim 32: r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
  - Claim 34: r1=Verified (compound) · r2=Verified (compound) · r3=Incorrect
  - Claim 35: r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
  - Claim 36: r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate (compound)
- Agreement rate: 62%.
