# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-mod-gap-design (branch research/mod-gap-design)
**Scope:** `git diff main...HEAD` at 78a05213, full branch, final confirming pass
**Checked:** 2026-12-21 (UTC-8)
**Commit:** 78a05213
**Replication:** k=3
**Total claims checked:** 41
**Summary:** 19 verified, 15 mostly accurate, 0 stale, 5 incorrect, 2 unverifiable

Merged most-severe-wins from the three replicate reports (`code-fact-check-report-r1-…`, `-r2-…`, `-r3-…`), collated by script: each section is the winning replicate's, and the annotations are the other replicates' scope lines. `DOC` is `docs/working/research-2026-12-22-mod-gap-design.md`; `RUN` is `runs/mod-gap-design-2026-12-22`. Line numbers are those of 78a05213. Labels such as E1 and paths starting `R1/` or `R2/` refer to that replicate's own scratch output. No replicate opened this branch's earlier reviews. This report replaces pass 2's, which is in commit 76688b40.

---

## Claim 1: Commit messages (20ce8c04, 32b16c8d, 4182747b, 78a05213)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:1` (commit messages; no in-file line)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each message says changed, against its diff; does not establish the review history it mentions, nor the `docs/reviews`-only commits.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what each message says changed, against the sketch and results stored at that commit; does not establish who or what prompted the changes." · r3: "Covers what each message says changed, against its diff; does not establish the messages' account of what the review passes found."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers five load paths stopped, the short id inert in a file but working through the flag, the earlier doc's advice, and 2.1.316 against 2.1.328; does not establish behaviour of a root-owned file at the real path, or of a logged-in session." · r3: "Covers the long, short, top-level and both-ids file results, the five load paths, 564 verdicts, and the 2.1.316 and 2.1.328 versions; does not establish that a root-owned file at the real path, or a logged-in session, behaves the same."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers one-to-one correspondence with the ten families and the measured/inferred marks; does not establish the two inferred rows (synced plugin, dev-mods), nor swaps of links other than `skills` and `hooks`, which the row lists but does not dispose of." · r3: "Covers the ten families matching the mod-gap doc's list one for one, and each measured/inferred tag; does not establish the two rows DOC marks inferred (synced plugins, dev-mods)."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all four bullets; does not establish that the running image equals HEAD's Dockerfile. The firewall re-assert and second probe happen on a launch only, not on `--probe-only`." · r3: "Covers the Dockerfile, launcher, `install.sh` and guide statements; does not establish runtime behaviour in a real container."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the system calls listed in `patharg`, the one-argument rewrite, logging, NONET and exit status; does not establish coverage of paths opened relative to a directory descriptor, or of io_uring. It does not verify the history note that LD_PRELOAD was tried first." · r3: "Covers redirection of absolute-path open/stat/access/readlink calls, `connect()` refusal, logging and exit status; does not establish coverage of dirfd-relative paths, other path calls (`execve`, `chdir`, inotify), or unconnected UDP `sendto`."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all ten rows on 2.1.354, logged out, through the tracer; does not establish other versions or logged-in sessions." · r3: "Covers all ten rows against the stored marker and hook lines; does not establish hooks from the user's or project's own settings files (DOC says so at :78)."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each listed attempt; does not establish the `env`-block case with a missing-file path (DOC says so) or other undo routes." · r3: "Covers each listed attempt on 2.1.354, logged out; does not establish combinations, other environment variables, or logged-in sessions."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the three stored outputs (Read tool, fake API, both-ids file); does not establish the same deny probe under the long id alone, which was not run." · r3: "Covers `Read` with two `--plugin-dir` mods, using the both-ids file; does not establish it for the long-only file or for other tools."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the five stated outcomes; does not establish anything about UDP sends, or whether a logged-in session needs a network." · r3: "Covers the stored phases; "no such call" means no `connect()` to an IP address, and does not cover unconnected UDP."

Malformed gives `could not be parsed as a JSON object; none of its settings are in effect` with rc=1. Unreadable gives an EACCES warning and all four LOADED. `managed-file.txt` holds no `connect` line, and `mod-check-cases.txt:10` prints `connections it tried in that case: 0`.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:408-521`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:140-172`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:8-10`, `R1/cases.txt`

---

## Claim 10: "What stays inferred": is anything inferred presented as measured?

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:78`, `docs/working/research-2026-12-22-mod-gap-design.md:88`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers DOC's own consistency between measured and inferred statements; does not test dev-mods, sync or logged-in sessions.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the untested list and the "read into a worker before the verdict" statement; does not establish whether a refused module's top-level code runs." · r2: "Covers the threat table, candidate table, cost section and Invariants; the one label I could not match to a stored measurement is claim 12b."

The section is honest about root ownership, login, sync, dev-mods and server flags. One slip: the cost section opens "Measured with the file against the control", then says flatly that the pick stops "trying one out with the plugin-authoring skill". That is the dev-mods path, which `:30` and `:78` call inferred and not tried. Tag it as expected. (Two other mislabels are in 12b and 12c.)

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:30`, `docs/working/research-2026-12-22-mod-gap-design.md:78-88`

---

## Claim 11: "a refused mod's code is still read into a worker before the verdict, and only its hooks are left out; whether code at the top level of the module runs then was not tested"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:78`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether module code executes under the long-id file; does not establish what that code can reach (file system, network) before the verdict.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Mostly accurate (compound)
**Replicate annotations:** r1: "Covers the untested list and the "read into a worker before the verdict" statement; does not establish whether a refused module's top-level code runs." · r3: "Covers DOC's own consistency between measured and inferred statements; does not test dev-mods, sync or logged-in sessions."

The statement is true as far as it goes, but the open question can be answered: module code does run. In E4 I made each probe's `register` body `throw new Error(1)`. With the long-id file in place, the log shows `hooks module cc-probe-flag@inline failed to load: 1` before the verdict line. So `register()` was called although policy forbids the mod. Precise version: a refused mod's `register` function runs before the verdict; its hooks are then discarded. "Does not load" elsewhere in DOC therefore means "its hooks do not take effect".

**Evidence:** `R2/extra.log` ("## throws long"), `R2/tools/v-throws.sh`

---

## Claim 12: Is anything inferred presented elsewhere as measured?

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:113` (also `:128`, `:146`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers candidate 3's "M" label; does not dispute that `allowManagedHooksOnly` probably stops project hooks too.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the factual evidence cells and the internal consistency of prunings and survivors; does not establish the effort/risk ratings, or that managed guards (row 10) work: only a managed SessionStart hook was run." · r3: "Covers the M/I labels and tick counts for candidates 0-2 and 5-11, and the survivors' coverage counts; does not judge the ranking or re-run the pruning grep."

Row 3 says "M: mods out, managed hook runs, but every project and plugin hook stops". DOC:78 says hooks from the user's and the project's own settings files "were not planted". Only a `--settings` hook and one plugin's command hook were measured (`tools/managed-file.sh.txt:50`, `:57`). Precise version: M for `--settings` and plugin hooks, I for project and user settings hooks. The verdict on candidate 3 does not depend on this.

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:78`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:48-57`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:205-238`

---

## Claim 13: the cost section

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:80-89`
**Type:** Behavioral / Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers built-in counts, skill lists, the 564 count and sandbox timing; does not establish `devcontainer exec` timing (DOC says so).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers logged-out plugin and skill lists, 564 verdicts under the both-ids file, and sandbox timing; does not establish logged-in lists or `devcontainer exec` time." · r3: "Covers the plugin list, skill list, 564 verdicts and timings; does not establish time under `devcontainer exec`."

- **What holds:** seven built-ins with the file against six without; identical `init skills` lines in every phase but `--safe-mode`; five untraced runs of 475 to 634 ms (E3: 380 to 539 ms).
- **What is imprecise:** "Earlier versions, on a busier machine, took up to about 3". The outputs stored at 20ce8c04 reach 3984 ms traced, and the untraced ones were 1322 and 1463 ms. The current version also has a traced run of 3403 ms (`results/mod-check-cases.txt:7`). So the 3 s figure mostly reflects the tracer. "Busier machine" has no record.
- The five runs were all `--control` with no file, not the launch form.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:7,14-19`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:5-13,33,59`, `R2/results/mod-check-cases.txt`

---

## Claim 14: Design choice 1 (table, labels, prunings, survivors)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:95-146`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the M/I labels against evidence and the consistency of prunings and scores; does not judge the pick. Row 3 carries the verdict.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the factual evidence cells and the internal consistency of prunings and survivors; does not establish the effort/risk ratings, or that managed guards (row 10) work: only a managed SessionStart hook was run." · r3: "Covers the M/I labels and tick counts for candidates 0-2 and 5-11, and the survivors' coverage counts; does not judge the ranking or re-run the pruning grep."

- **Row 3:** its "M" overreaches, as in Claim 10b.
- **Row 4:** true, but the cited probe doc rests on the guard's own TODO text, not a run. I fed the guard `python3 /tmp/plant.py` as a Bash call, untainted; it printed nothing and exited 0. So "M" holds now.
- **Row 2:** the debug warning is stored: `--managed-settings ignored: invalid JSON object`.
- **Row 8:** the mods are absent from the `--safe-mode` plugin list, so that result does not hinge on the managed file also being present.
- **Counts:** "4 of 6" for [3] matches its two `~` marks, and the prunings match the marks.

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:108-129`, `runs/probe-rerun-2-1-354-2026-12-22/results/mod-gap/2e-managed-flag.txt:30`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:391-407`

---

## Claim 15: Candidate 3 (`allowManagedHooksOnly`) meets C1, whose success test is "`tools/cc-mod-check.sh` exits 0"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:97`, `docs/working/research-2026-12-22-mod-gap-design.md:113`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bare `allowManagedHooksOnly` stand-in against C1's stated success test; does not dispute that the mods stay out, and does not affect the pick.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Incorrect
**Replicate annotations:** r1: "Covers the M/I labels against evidence and the consistency of prunings and scores; does not judge the pick. Row 3 carries the verdict." · r2: "Covers the factual evidence cells and the internal consistency of prunings and survivors; does not establish the effort/risk ratings, or that managed guards (row 10) work: only a managed SessionStart hook was run."

By C1's own test, candidate 3 fails. E1:

`hooksonly: exit 1: cc-mod-check: claude 2.1.354 (Claude Code) LOADED planted mods: flag user project cache.`

The mods did not load, but the policy plugin still logs them as admitted, and another line reports the block:

- `[DEBUG] hooks module dir@inline not loaded: only managed plugins and built-in plugins run (allowManagedHooksOnly ...)`
- `[DEBUG] plugin.register: dir (user, dir@inline), judged by cc-plugin-sec-default: admitted`

Either the C1 cell needs "by the marker, not by the check", or C1's success line does.

**Evidence:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r3/probe.out`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:205-238`

---

## Claim 16: candidate 4, "M: the guard has no opinion on a script run by path"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the "M" label; does not establish the guard's answer for every interpreter or script path.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the M/I labels against evidence and the consistency of prunings and scores; does not judge the pick. Row 3 carries the verdict." · r3: "Covers the M label only; does not dispute the conclusion."

The fact is right, but the label is not backed by a stored measurement. The guard probe's columns are Write and `printf x > path` only (`runs/probe-rerun-2-1-354-2026-12-22/results/mod-gap/2b-guard.txt:1`). The script case in the mod-gap doc comes from reading: "The guard does not classify such a script. Its own TODO lists…" (`:104`). I fed the guard `python3 /tmp/x/build.py` and it printed nothing with exit 0, so the substance holds (output not captured to a file). Mark it "read", or store a one-line probe.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:94-104`, `runs/probe-rerun-2-1-354-2026-12-22/results/mod-gap/2b-guard.txt:1-8`

---

## Claim 17: hypothesis [1], "the first image build … prints 'refused all four planted mods', and every launch does for the next 60 days"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:133`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the design in the same doc; does not predict the outcome.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

The build half matches the script (`say "claude $v refused all four planted mods ($took)"`, `cc-mod-check.sh.txt:79`). The launch half conflicts with unit 2: `probe_mods` "prints one line before it starts … and nothing more on success" (`DOC:261`). As designed, no launch shows that line. The observable should be "no launch refuses", or the success line should be let through.

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:133,253,261`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:79`

---

## Claim 18: The one-line choices

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:148-152`
**Type:** Configuration / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the id, drop-in, location and GATE_CODE statements; does not judge whether the script should join GATE_CODE.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the id evidence, the drop-in, the payload route and GATE_CODE membership; does not establish how older versions treat the long id." · r3: "Covers the facts cited, apart from the analogy in 13b; does not establish how older versions read either id."

GATE_CODE is `'^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'`, so neither named file is on it, and editing it is refused to a self-merge. One loose spot: "gates a launch, not a change, as `cc-isolated.sh` and `scripts/confine-tests.sh` do". `confine-tests.sh` says it will "Run a test command with the network denied"; it gates test runs, not a launch. Precise version: neither gates a change.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`, `scripts/confine-tests.sh:1-20`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`

---

## Claim 19: "This script gates a launch, not a change, as `cc-isolated.sh` and `scripts/confine-tests.sh` do"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:152`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `confine-tests.sh` half; the `cc-isolated.sh` half and "neither is on the list" are true.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Incorrect
**Replicate annotations:** r1: "Covers the id, drop-in, location and GATE_CODE statements; does not judge whether the script should join GATE_CODE." · r2: "Covers the id evidence, the drop-in, the payload route and GATE_CODE membership; does not establish how older versions treat the long id."

`confine-tests.sh` gates no launch. Its header says "Run a test command with the network denied at the kernel level" and "WHERE THIS RUNS: CI and dev hosts. NOT inside the cc-isolated devcontainer". It is a test runner, so it is nearer to checking changes. This sentence is part of the reason given for departing from H1's success line. `cc-isolated.sh` alone supports it.

**Evidence:** `scripts/confine-tests.sh:1-22`, `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 20: Design choice 2, table and what a refusal does in `main`

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:154-175`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the options table, `probe_boundary` refusing in `main`, `rebuild_hint`'s commands and Q-455 [3]; does not establish the under-5-seconds hypothesis.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers `postStartCommand` being skipped, `rebuild_hint`, the version arg, `containerEnv` and Q-455; does not establish the under-5-seconds hypothesis, or that `DISABLE_AUTOUPDATER` stops updates in a real session." · r3: "Covers the options' facts, the current refusal path and `rebuild_hint`; does not establish the "under 5 seconds" hypothesis."

`main` says "`devcontainer up` on an already-running container skips postStartCommand" (`cc-isolated.sh:994`), which supports option d's `~`. The second `probe_boundary "$ws"` (`:1014`) stops the launcher on failure. `rebuild_hint` prints `cc-isolated --probe-only … && cc-isolated …`.

**Evidence:** `devcontainer-config/cc-isolated.sh:587-604`, `devcontainer-config/cc-isolated.sh:976-1023`, `docs/working/questions-archive.md:14406`

---

## Claim 21: "two edits to `devcontainer-config/devcontainer.json` stop the loop … Then `cc-isolated --bless` and a recreate"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:171` (repeated in effect at `:228`)
**Type:** Behavioral / Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recovery steps as written, repo path plus `--bless`; the two settings themselves are plausible and were not run.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Verified (compound) · r3=Incorrect
**Replicate annotations:** r2: "Covers `postStartCommand` being skipped, `rebuild_hint`, the version arg, `containerEnv` and Q-455; does not establish the under-5-seconds hypothesis, or that `DISABLE_AUTOUPDATER` stops updates in a real session." · r3: "Covers the recovery steps as written; does not establish that `DISABLE_AUTOUPDATER` works in a live container."

The launcher and `--bless` read only the installed copy: `echo "${CLAUDE_DEVC_CONFIG_DIR:-$HOME/.config/claude-devcontainer}"` (`cc-isolated.sh:86`). A repo edit does nothing by itself: "Those edits are inert until a human runs this script and approves the diff" (`install.sh:16-17`). `install.sh` also stages committed content only.

So the owner who follows the text re-blesses an unchanged config. The recreate brings back the same auto-updating container, and the loop continues.

**Fix:** either edit the repo file, commit and run `devcontainer-config/install.sh` (which blesses), or name `~/.config/claude-devcontainer/devcontainer.json` as the file to edit before `--bless`. This matters because unit 2's launch message is meant to print these steps.

**Evidence:** `devcontainer-config/cc-isolated.sh:85-87`, `devcontainer-config/cc-isolated.sh:300-341`, `devcontainer-config/install.sh:14-25`, `devcontainer-config/install.sh:57-59`, `guides/cc-isolated-usage.md:1177-1183`

---

## Claim 22: The check's exits, exit table and log-line paragraph

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:177-203`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every table row against stored output, eight cases re-run live, and the marker and log logic; does not cover load paths the check never plants (`--plugin-url`, synced plugins, dev-mods) or a logged-in session.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every row of the exit table and the two broken earlier versions; the Exit 3 bullet omits one case the table does show: under `--control`, a mod that is admitted but leaves no marker also exits 3." · r3: "Covers all 14 table rows against the stored output, eight of the real-session cases re-run in E1; does not establish the check for logged-in sessions, whose policy inputs differ, since it always runs logged out in a clean environment."

E1 reproduced: control 0, no file 1, long 0, long with `--control` 1, short 1, top-level 1, malformed 3, both 0. The remaining rows match `mod-check-cases.txt`. The two earlier flaws described at DOC:186 fit the commit history.

**Evidence:** `R1/cases.txt`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:16-84`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:1-57`

---

## Claim 23: "Exit 1: the opposite, for at least one mod. A marker or an 'admitted' line is enough."

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:182`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sketch's handling of "admitted" lines; does not show that real Claude Code 2.1.354 writes admitted-then-left-out for one mod.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Incorrect
**Replicate annotations:** r1: "Covers states where the sketch exits 0 although a mod may have loaded; does not establish that a real Claude Code ever logs two verdicts for one mod." · r2: "Covers the sketch's reading of the log; does not show that real Claude Code ever logs two verdicts for one mod."

It fails in both directions.

1. **An admitted line is not always enough, and the sketch can exit 0.** It reads only the last line per mod: `verdict=$(grep -F "plugin.register: cc-probe-$m (" "$T/debug.log" 2>/dev/null | tail -n 1)`. A stub that logged "admitted" and later "left out" for all four mods, with no marker, gave `refused all four planted mods`, exit 0. A mod that was admitted and could not write its marker is the case the log line was added for. This is reachable only if a mod is registered twice in one session. The program contains the string "hooks worker respawn: at plugin.register", which suggests that can happen, but I did not observe it. Fix: treat any "admitted" line as loaded.
2. **An admitted line does not prove that the mod loaded.** Under `allowManagedHooksOnly` all four are "admitted" and none runs, yet the script prints "LOADED planted mods" and exits 1 (claim 12b). This errs in the safe direction and does not arise with the picked file, but the message is false.

I found no other stub or stand-in state that exits 0 wrongly. The sketch also matches any "left out" text, whatever the stated reason.

**Evidence:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r3/probe.out`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:67-79`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:228-238`

---

## Claim 24: `probe_mods` design against the launcher, stub and guides

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:249-263`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers why it stays out of `probe_boundary`, the 65-second bound, the stub's default arm, the "seven" lists and the `cc-verify.sh` codes; does not establish which exit code `devcontainer exec` really gives for a missing script.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the reason for staying out of `probe_boundary`, the stub's default arm, the "seven" lists, the 65 s bound and the line count; does not establish that the flush really interrupts a second session, or `devcontainer exec`'s exit codes." · r3: "Covers the facts the design rests on; does not establish that `devcontainer exec` returns 1 for its own failures, or that a re-run interrupts another session (both plausible, not run)."

On a failed `probe_boundary`, `main` runs `sudo /usr/local/bin/init-firewall.sh` (`cc-isolated.sh:1007`). The stub's last arm is `*) exit 0 ;;`. `timeout -k 5` on 60 s gives 65. "Seven" appears in both guides, three times in all: `cc-isolated-usage.md:91` and `:1032`, `devcontainer-setup.md:198`.

**Evidence:** `devcontainer-config/cc-isolated.sh:614-744`, `devcontainer-config/cc-isolated.sh:997-1015`, `test/cc-isolated-functions.bats:1352-1379`, `guides/cc-isolated-usage.md:91`, `guides/cc-isolated-usage.md:1032`, `guides/devcontainer-setup.md:198`, `devcontainer-config/cc-verify.sh:30-31`, `devcontainer-config/cc-verify.sh:346`

---

## Claim 25: Unit 2's test row, with `record_verified_live` moved out of `probe_boundary`

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:253-254`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the move does to existing tests and comments; does not assess whether the move is right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers completeness and consistency of the plan against today's code; does not judge the design." · r3: "Covers completeness against today's code; does not judge the design."

The table lists only new cases and a stub arm. The move also breaks an existing test: `@test "probe_boundary passes and writes the receipt when the container carries the blessed hash"` calls `probe_boundary` directly and asserts `[ "$(cat "$(verified_path)")" = "$(blessed_hash)" ]`. That case must change. The helper's comment "Called by probe_boundary on a full pass" also goes stale. So does the line that `probe_boundary` prints after recording, "Recorded config … as verified live".

**Evidence:** `test/cc-isolated-functions.bats:1509-1521`, `devcontainer-config/cc-isolated.sh:127-132`, `devcontainer-config/cc-isolated.sh:741-743`

---

## Claim 26: Dockerfile sketch: JSON, quoting, users, layer cache

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:205-221`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers JSON identity with `etc/long.json.txt`, the user switches, file modes and Docker's cached install layer; does not establish a successful build.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers placement, users, quoting, JSON equality, cache reuse and fail-closed logic by reading; does not establish a real build (no Docker here), nor whether 2.1.316 passes the control step." · r3: "Covers the text of the sketch and the existing Dockerfile; does not establish that a build succeeds (17b)."

The JSON inside the sketch's single quotes equals `etc/long.json.txt` byte for byte (`python3 -I code.py`, exit 0; terminal output only). `PATH` already includes `npm-global/bin` at that point (`Dockerfile:383`). The guide confirms "Docker reuses that cached layer on later rebuilds until an input to a layer above it changes". The owner's paste shows 2.1.316 with an empty `built-in plugins:` list.

**Evidence:** `runs/mod-gap-design-2026-12-22/etc/long.json.txt:1`, `devcontainer-config/Dockerfile:379-411`, `guides/devcontainer-setup.md:412-420`

---

## Claim 27: "`--network none` and logged out: both work", and "any non-zero exit fails the build"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:218-219`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the two build-time guarantees; the logged-out half is confirmed outside Docker by E1.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Verified (compound) · r3=Unverifiable
**Replicate annotations:** r2: "Covers placement, users, quoting, JSON equality, cache reuse and fail-closed logic by reading; does not establish a real build (no Docker here), nor whether 2.1.316 passes the control step." · r3: "Covers the build-time guarantee; the script's exits and the lack of `connect()` calls are established in the sandbox only."

Execution is required and the sandbox has no Docker. The evidence is a tracer that makes `connect()` return ENETUNREACH (`etcredir.c.txt:66`), a close stand-in for `--network none` rather than the thing itself. DOC states "both work" without that qualifier. An image build would settle it.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:43-69`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:9-10`

---

## Claim 28: Pre-mortem, the facts it relies on

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:223-232`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rebuild on a changed config hash, the checked failure modes, and the linker message; story 2's recovery steps inherit Claim 14b's error.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the present-day facts the stories use; does not establish the likelihoods." · r3: "Covers the present-day facts the stories use; does not establish likelihoods. Story 2's mitigation inherits 14b's missing install step."

`if ! container_config_matches …` leads to `devcontainer up --remove-existing-container` (`cc-isolated.sh:989-991`). The linker prints `exists and is not a symlink — leaving it alone` (`link-claude-home.sh:60`). The renamed-write case with no file exits 1, and the reworded-log case exits 3.

**Evidence:** `devcontainer-config/cc-isolated.sh:986-992`, `devcontainer-config/link-claude-home.sh:50-60`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:20-27`

---

## Claim 29: Build plan: paths, floor, never line, commit rules

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:234-267`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `truthrule` and GATE_CODE for all seven paths, the never line and the trailer hook's regex; does not cover the import walk (DOC says so) or the size estimates.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers `truthrule` and `GATE_CODE` for all seven paths, the never line and the trailer gate; does not establish the import walk (DOC says it was not run) or the size estimates." · r3: "Covers the read-as-truth and gate-code rules for each planned path, the never line, and the trailer hook's list; the import walk was not run (DOC says the same). The omitted test is in 16b."

E4 printed "not refused" for all seven paths and `docs/decisions/log.md truth:record`. The never line is `Self-merge never: workflows/`. The hook's `enforcement` regex names `Dockerfile` and `cc-isolated.sh`, and nothing under `scripts/`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1063`, `docs/dev-cycle.md:11`, `hooks/live-verify-gate.sh:116`, `hooks/live-verify-gate.sh:124`, `R1/floor.sh`

---

## Claim 30: Q-487 and Q-490 branch overlap

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:269-271`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers file overlap at the branches' current tips; does not establish a semantic merge.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the branches at b6bbb898 and 86c22052; does not establish a trial merge." · r3: "Covers the branches at b6bbb898 and 86c22052; does not establish a clean merge."

`git diff main...feat/git-exec-state-answer-filter` touches `cc-exit-scan.sh`, `install.sh`, six `scripts/` files, the skill and four bats files. Its three hunks in `cc-isolated-functions.bats` are at lines 918 to 940; the stub is at 1352. The guard branch touches the hook, its bats file and `guides/bare-host-hook-wiring.md` (paraphrased — no quote available because the claim is about changed-file lists).

**Evidence:** `test/cc-isolated-functions.bats:918-940`, `test/cc-isolated-functions.bats:1352`, `docs/working/questions.md:372`, `docs/working/questions.md:482`

---

## Claim 31: Invariants, Prior art, Gotchas

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:281-297`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers temp `HOME` and config in every script, the liveness hook, the relative-path refusal and the write guard; does not establish the history (the `LD_PRELOAD` attempt, the first draft), which only the author's scratch could show.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers temp homes in every script, the absolute-path refusal and the write-guard behaviour; does not establish the history notes (the LD_PRELOAD attempt, the first draft of `managed-file.sh`)." · r3: "Covers what the scripts and stored outputs show; does not establish what the loop did outside the stored scripts."

`env -i … HOME="$t/home" CLAUDE_CONFIG_DIR="$t/home/.claude"` is in `cc()`. The liveness hook ran in every started phase that carried a readable option, except `--safe-mode`; the malformed-file phase never started a session. The write guard refused my own fixture command for the reason DOC gives.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:19-25`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:55`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:102`, `hooks/guard-trusted-writes.py:493`

---

## Claim 32: "liveness hook in every phase with the option except the `--safe-mode` one"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:284`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all phases of both phase sets; does not cover the user's or the project's own settings hooks.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r1: "Covers temp `HOME` and config in every script, the liveness hook, the relative-path refusal and the write guard; does not establish the history (the `LD_PRELOAD` attempt, the first draft), which only the author's scratch could show." · r3: "Covers what the scripts and stored outputs show; does not establish what the loop did outside the stored scripts."

There is one more exception. `file-malformed`'s stand-in text holds the option, and its hook "did not run", because Claude Code refused to start. Say "every phase where a session started with the option, except `--safe-mode`".

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:405-420`, `runs/mod-gap-design-2026-12-22/etc/bad.json.txt:1`, `R2/results/managed-file.txt`

---

## Claim 33: Process history (LD_PRELOAD tried first; first draft used the short id)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:294-297`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the unstored attempts only.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Unverifiable
**Replicate annotations:** r1: "Covers temp `HOME` and config in every script, the liveness hook, the relative-path refusal and the write guard; does not establish the history (the `LD_PRELOAD` attempt, the first draft), which only the author's scratch could show." · r2: "Covers temp homes in every script, the absolute-path refusal and the write-guard behaviour; does not establish the history notes (the LD_PRELOAD attempt, the first draft of `managed-file.sh`)."

The branch stores neither the shim nor the first draft. The loop's scratch directory does hold an `etcredir.so`, which fits the first statement. The shim's failure would need to be re-run.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:5-6`

---

## Claim 34: FP entries and S/H constraint references

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:293-304` (constraints at `:18`, `:97-104`, `:152`, `:171`, `:263`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each cited FP, H and S entry exists and says what DOC attributes to it; does not judge relevance.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that each ID exists and says what DOC uses it for; does not assess how apt each analogy is." · r3: "Covers FP-017, 120, 150, 162, 163 and H1, H2, H3, S1, S3, S8, S10 as cited; does not establish that other entries are irrelevant."

FP-017 `nxdomain-allowlist-domain-bricks-firewall-init`, FP-120 `empty-observation-judged-ok`, FP-150 `…restructuring-flushed`, FP-162 `probe-can-never-observe-a-pass` and FP-163 `real-default-is-untested` all match. H2 says a launch refusal "names a way forward that keeps the sandbox". S3 says "reuse ranks higher". S8 names `cc-isolated.sh`.

**Evidence:** `docs/failure-patterns.md:159`, `docs/failure-patterns.md:262`, `docs/failure-patterns.md:292`, `docs/failure-patterns.md:304-305`, `docs/constraints.md:1` (whole file read)

---

## Claim 35: "For the dev cycle"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:306-314`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-474's output, GATE_CODE, Q-492, the short-id correction, the hooks link and the three-script re-run; does not cover re-running `deny-file-*` or the 564 verdicts.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Verified
**Replicate annotations:** r1: "Covers the paste's content, the short-id advice in both documents, the GATE_CODE overlap and the symlink gap; does not establish that a swapped `hooks` link works live." · r3: "Covers the facts cited; does not judge how each entry is routed."

- **Holds:** Q-474's pasted output shows 2.1.316 with all four LOADED in both phases, and it is uncommitted. Both short-id bullets exist (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:187-190`), as does the brief's Motive. The Q-487 branch changes `dev-cycle-read.sh`. The re-run steps work (E1 to E3).
- **Imprecise:** "in this order … the first makes the folders the others use". Each script creates its own `tmp` and `results` (`managed-file-2.sh.txt:15`, `mod-check-cases.sh.txt:8`). I ran the first two at the same time and both succeeded. The order is not needed.

**Evidence:** `/workspace/docs/human-author/answers-12-15-26.txt:37-58`, `docs/working/briefs/2026-12-22-mod-gap-design.md:12`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:15`, `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:8`, `docs/working/watching.md:288-296`

---

## Claim 36: Re-run steps: "run, in this order … (the first makes the folders the others use)"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:314`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated reason for the order; the other steps (compile, layout, file renames, BASE lines) match the scripts. Low impact, since following the order does no harm.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers Q-474's output, GATE_CODE, Q-492, the short-id correction, the hooks link and the three-script re-run; does not cover re-running `deny-file-*` or the 564 verdicts." · r3: "Covers paths, prerequisites and the ordering reason; I followed the steps for the check sketch only."

Each script makes its own folders: `mkdir -p -- "$S/tmp" "$S/results"` (`managed-file-2.sh.txt:15`) and `mkdir -p "$S/tmp" "$S/results"` (`mod-check-cases.sh.txt:8`). There is no order dependency, so someone who wants only the mod-check cases need not run the long first script. **Fix:** drop "in this order" and the parenthesis.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:13`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:15`, `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:8`

---

## Claim 37: headers and comments of the other scripts

**Location:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:2-9`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-11`, `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:2-4`, `runs/mod-gap-design-2026-12-22/tools/summarize.py.txt:2`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:2-15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all header statements; "makes no network request" was checked only for TCP-style `connect()`, logged out.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Verified
**Replicate annotations:** r1: "Covers usage, exits, load paths and the one-log-line-per-mod statement; "Makes no network request" is shown for `connect()` only." · r3: "Covers the stated usage, exits and shared code; "one line per mod" describes the runs seen and is not enforced (15b), and "makes no network request" means no `connect()` was seen."

- `managed-file-2.sh`: "The part above the line that sets E is managed-file.sh's, unchanged". A diff shows the code is identical, but the header comment differs (a dropped sentence and the usage name). Say "the code above".
- `managed-file.sh`: its comment "Can a source that is not managed undo the file?" (`:120`) also heads `file-long-vs-flag-false`, whose source is managed. DOC notes that; the script does not.
- The rest is accurate. `--help` prints the 14 header lines.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:2-9,120-131`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-11`, `R2/results/mod-check-cases.txt`

---

## Claim 38: "The part above the line that sets E is managed-file.sh's, unchanged"

**Location:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-3`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a comparison of the two scripts above `E=$S/etc`; does not cover the phases below it.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r2: "Covers all header statements; "makes no network request" was checked only for TCP-style `connect()`, logged out." · r3: "Covers the stated usage, exits and shared code; "one line per mod" describes the runs seen and is not enforced (15b), and "makes no network request" means no `connect()` was seen."

The code from `set -u` to that line is identical (`python3 -I code.py`, exit 0). The header comments differ: the usage name, and the dropped "Phases named *-nofile" sentence. Precise version: "the code above … is unchanged".

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:1-104`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:1-102`

---

## Claim 39: "the fix is a one-line change to the script" (if an update rewords the log line)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:186`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers how many places match log wording; does not predict which wording changes.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

The wording is matched on four lines: the prefix (`:69`), `": admitted"` (`:70`, `:71`) and `"left out"` (`:72`). A new prefix or a new "left out" is a one-line fix. A new "admitted" is two lines. The bats stub lines need the same change.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:69-72`

---

## Claim 40: "The version was 2.1.354 at the start and end of each phase set"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:46`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `managed-file*.txt` and `deny-file-*.txt`, which print both; `retest-under-file.txt` records no start/end version line of its own.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none

The files print "claude --version at start: 2.1.354 (Claude Code)" and the same at the end.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:1,521`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:1,173`, `runs/mod-gap-design-2026-12-22/results/deny-file-both.txt:1,25`

---

## Claim 41: "A missing script (126 or 127) means that the container was built before unit 1"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:260`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers what `main` lets reach `probe_mods`; does not establish the code `devcontainer exec` returns for a missing command (no Docker here).
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

By the time `probe_mods` runs, `probe_boundary` has already required the container's config hash to equal the blessed one (`devcontainer-config/cc-isolated.sh:712-720`). Unit 1 changes hashed files, so a container older than the blessed config never gets this far. The case left is a blessed config that itself lacks the script, for example a launcher newer than its payload. The message should say so, since recreating from the same blessed config would not help there.

**Evidence:** `devcontainer-config/cc-isolated.sh:708-720,986-992`

---

## Claims Requiring Attention

### Incorrect
- **Claim 15** (r3's 12b): Candidate 3 (`allowManagedHooksOnly`) meets C1, whose success test is "`tools/cc-mod-check.sh` exits 0"
- **Claim 19** (r3's 13b): "This script gates a launch, not a change, as `cc-isolated.sh` and `scripts/confine-tests.sh` do"
- **Claim 21** (r1's 14b): "two edits to `devcontainer-config/devcontainer.json` stop the loop … Then `cc-isolated --bless` and a recreate"
- **Claim 23** (r3's 15b): "Exit 1: the opposite, for at least one mod. A marker or an 'admitted' line is enough."
- **Claim 36** (r1's 23b): Re-run steps: "run, in this order … (the first makes the folders the others use)"

### Stale
None.

### Mostly Accurate
- **Claim 10** (r3's 10): "What stays inferred": is anything inferred presented as measured?
- **Claim 11** (r2's 10b): "a refused mod's code is still read into a worker before the verdict, and only its hooks are left out; whether code at the top level of the module runs then was not tested"
- **Claim 12** (r1's 10b): Is anything inferred presented elsewhere as measured?
- **Claim 13** (r2's 11): the cost section
- **Claim 14** (r1's 12): Design choice 1 (table, labels, prunings, survivors)
- **Claim 16** (r2's 12b): candidate 4, "M: the guard has no opinion on a script run by path"
- **Claim 17** (r2's 12c): hypothesis [1], "the first image build … prints 'refused all four planted mods', and every launch does for the next 60 days"
- **Claim 18** (r1's 13): The one-line choices
- **Claim 25** (r1's 16b): Unit 2's test row, with `record_verified_live` moved out of `probe_boundary`
- **Claim 32** (r2's 21b): "liveness hook in every phase with the option except the `--safe-mode` one"
- **Claim 35** (r2's 23): "For the dev cycle"
- **Claim 37** (r2's 24): headers and comments of the other scripts
- **Claim 38** (r1's 24b): "The part above the line that sets E is managed-file.sh's, unchanged"
- **Claim 39** (r2's 25): "the fix is a one-line change to the script" (if an update rewords the log line)
- **Claim 41** (r2's 27): "A missing script (126 or 127) means that the container was built before unit 1"

### Unverifiable
- **Claim 27** (r1's 17b): "`--network none` and logged out: both work", and "any non-zero exit fails the build"
- **Claim 33** (r3's 21b): Process history (LD_PRELOAD tried first; first draft used the short id)

## Escalations

- "Admitted" followed by "left out" gives exit 0 (r1, r2, r3; `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:69`; addressee: security-reviewer). Security finding 2.
- The recovery steps leave out the install (r1, r3; DOC:171; addressee: orchestrator). Tech-debt D1 took it further.
- Moving the receipt breaks an existing test and misplaces the "passed" line (r1, r2, r3; DOC:253-254; addressee: api-consistency-reviewer). API finding F2, tech-debt D2.
- A refused mod's `register()` still runs (r2; DOC:78; addressee: security-reviewer). Measured by the security critic and by the loop (`runs/mod-gap-design-2026-12-22/results/refused-code.txt`).

## Verdict stability

- Clusters: 41. All reporting replicates agreed: 24. Disagreed: 17.
  - Claim 10: r1=Verified · r2=Verified · r3=Mostly accurate
  - Claim 11: r1=Verified (compound) · r2=Mostly accurate · r3=Mostly accurate (compound)
  - Claim 12: r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
  - Claim 13: r1=Verified · r2=Mostly accurate · r3=Mostly accurate
  - Claim 14: r1=Mostly accurate · r2=Verified · r3=Verified
  - Claim 15: r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Incorrect
  - Claim 18: r1=Mostly accurate · r2=Verified · r3=Verified
  - Claim 19: r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Incorrect
  - Claim 21: r1=Incorrect · r2=Verified (compound) · r3=Incorrect
  - Claim 23: r1=Mostly accurate · r2=Mostly accurate · r3=Incorrect
  - Claim 27: r1=Unverifiable · r2=Verified (compound) · r3=Unverifiable
  - Claim 32: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
  - Claim 33: r1=Verified (compound) · r2=Verified (compound) · r3=Unverifiable
  - Claim 35: r1=Verified · r2=Mostly accurate (compound) · r3=Verified
  - Claim 36: r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate
  - Claim 37: r1=Verified · r2=Mostly accurate (compound) · r3=Verified
  - Claim 38: r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
- Agreement rate: 59%.
