# Code Fact-Check Report

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-22-mod-gap-design`
**Commit:** f5788ccc
**Scope:** `docs/working/research-2026-12-22-mod-gap-design.md` (DOC), comments and headers of `runs/mod-gap-design-2026-12-22/tools/*`, messages of commits 20ce8c04 and 32b16c8d
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 31 (24 slots, some split)
**Summary:** 20 verified, 8 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Shorthand: `R` = `runs/mod-gap-design-2026-12-22`. `F` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/review/fcr3` (replicate 3's scratch directory).

**Execution provenance, cited below as E1 to E6.** All ran on 2026-12-21 local time (PST), with Claude Code 2.1.354 logged out.
- **E1**: `bash runall.sh`, cwd `F`, 18:27:18 to 18:28:46. It ran `managed-file.sh F`, `managed-file-2.sh F` and `mod-check-cases.sh F`, each under `timeout`. All three exited 0 (`F/runall.log`). Outputs are in `F/results/`.
  - After masking temp names and ports, and leaving out the init, debug, open-count, `claude -p` envelope and version lines, `managed-file` and `managed-file-2` match the stored files.
  - `mod-check-cases` differs from the stored file only in times, one pid and truncation points.
- **E2**: `timeout 500 bash dud.sh`, cwd `F`, 18:27:59 to 18:28:07, exit 0. Output `F/dud.log`.
- **E3**: `stamp-check.sh --control`, 4 untraced and 3 traced runs, cwd `F`, from 18:28:16. Output `F/stamp.log`. Per-run exit codes were not recorded; every run printed the "loaded both" line, which is the exit 0 branch.
- **E4**: `timeout 200 bash dud-debug.sh`, cwd `F`, 18:29:18, exit 0. Output `F/dud-debug.log`.
- **E5**: tracer sanity check, `ETCREDIR_NONET=1 ./etcredir F/etc/empty F/tmp/c.log bash -c 'exec 3<>/dev/tcp/127.0.0.1/9'`, cwd `F`, about 18:29, exit 1 as expected. Log `F/tmp/c.log` holds `connect refused 127.0.0.1 port 9`, so "0 connections" is not a blind instrument.
- **E6**: ad-hoc checks from the worktree, about 18:27 (guard fed two script commands; `truthrule` and `GATE_CODE` applied to the planned paths; `cmp` of the Dockerfile JSON against `etc/long.json.txt`). Output was not saved to a file, so no verdict below rests on E6 alone.

**Two disclosures.**
- `fc-brief.md` did not exist at my first read. I read it once it appeared, before reaching any verdict.
- A repo-wide grep showed me one claim title and one evidence line from the earlier fact-check report. I read this branch's rubric only after my verdicts were final.

---

## Claim 1: Commit messages of 20ce8c04 and 32b16c8d

**Location:** commits 20ce8c04, 32b16c8d
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "works under the plugin's long id only", the stall fix, the 564-verdict correction and "exit table was re-run, stalls added"; does not establish that the new check catches every "cannot tell" state (Claim 15b).
**Legibility-target:** for-orchestrator-synthesis

`git diff 20ce8c04 32b16c8d` shows the result-object test, the new stall rows and the "both-ids version" wording (paraphrased — no quote available because the change spans seven files). E1 reproduced the short-id and long-id results.

**Evidence:** `R/results/managed-file.txt:30-83`, `R/results/mod-check-cases.txt:18-27`, `F/runall.log`, `F/results/managed-file.txt`

---

## Claim 2a: Summary points 1, 2, 4 and 5, and the id facts in point 3

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:10-14`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers five load paths stopped, 564 verdicts under the both-ids file, long id works and short id inert in the file, and 2.1.316 < 2.1.328; does not establish behaviour of a root-owned file, or whether 2.1.316 honours the option.
**Legibility-target:** for-orchestrator-synthesis

E1 reproduced all five paths. The stored re-test says `564 verdicts, all as expected` (`R/results/retest-under-file.txt:4`); I did not re-run it. The guide says Docker "reuses that cached layer on later rebuilds" (`guides/devcontainer-setup.md:413`).

**Evidence:** `R/results/managed-file.txt:39-42,68-71`, `R/results/managed-file-2.txt:140-141,169-170`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:189`, `F/results/managed-file-2.txt`

---

## Claim 2b: "A file written as recommended would have shipped inert."

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the earlier doc recommended; does not dispute that the short-id file is inert.
**Legibility-target:** for-author

The file would be inert, but the same recommendation also required a check that would have caught it: "Whatever file ships needs a check that a planted mod is refused, on the version that will really run". More precise: "would have been inert, and failed the check that doc also asks for".

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`

---

## Claim 3: "The threat" and its ten-row table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:16-35`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match to the probe doc's ten families and every "(measured)" cell; does not establish the synced-plugin and dev-mods rows, which DOC marks inferred.
**Legibility-target:** for-orchestrator-synthesis

The probe doc lists exactly these ten families. The measured rows correspond to `probe-dir`, `uskill`, `pskill`, `cache` and `url`, all reproduced in E1.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:197-206`, `docs/constraints.md` (S1), `F/results/managed-file.txt`

---

## Claim 4: "What exists"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:37-42`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Dockerfile, `probe_boundary`, `rebuild_hint`, `main`, the `scripts` payload and the guide; does not establish behaviour in a real container.
**Legibility-target:** for-orchestrator-synthesis

`RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` runs after `USER node` (`devcontainer-config/Dockerfile:379,411`), and `*.sh` in the payload gets `chmod 0555` (`:528`). The second probe is inside `if ! probe_boundary "$ws"; then` (`devcontainer-config/cc-isolated.sh:997`).

**Evidence:** `devcontainer-config/Dockerfile:508-539`, `devcontainer-config/cc-isolated.sh:587-742,984-1023`, `devcontainer-config/install.sh:146`, `guides/devcontainer-setup.md:412-424`

---

## Claim 5: The method paragraph and the tracer's header comment

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:46`, `R/tools/etcredir.c.txt:1-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers open, stat, access and readlink calls whose path text starts with `/etc/claude-code`, the no-network mode, the log and the exit status; does not cover other spellings of the path or calls such as `creat` and `inotify_add_watch`, which pass unredirected.
**Legibility-target:** for-orchestrator-synthesis

`patharg` lists exactly those call families (`R/tools/etcredir.c.txt:31-38`), and `redirect` rewrites one register (`*reg = at;`, `:95`). It compiles with `-Wall` cleanly, and E5 shows the connect trap works.

**Evidence:** `R/tools/etcredir.c.txt:31-38,71-98,100-145`, `F/tmp/c.log`

---

## Claim 6: The ten-row results table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:48-61`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all ten rows, each reproduced; does not establish the result for hooks in the user's own `settings.json` or a project's settings.
**Legibility-target:** for-author

Every cell matches. The column header "Ordinary hooks (user's, …)" is imprecise. The hook was passed on the command line, `--settings "$T/liveness.json"` (`R/tools/managed-file.sh.txt:71`), and the output calls it "non-managed SessionStart hook". No user or project settings file was used. Say "a non-managed hook passed with `--settings`".

**Evidence:** `R/results/managed-file.txt:2-264`, `R/tools/managed-file.sh.txt:57,70-71`, `F/results/managed-file.txt`

---

## Claim 7: The "attempts to undo" list

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:63-68`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed attempt, all reproduced with the mods staying out; does not establish an attempt from the user's `settings.json`.
**Legibility-target:** for-author

The outcomes are right. The lead-in, "from a source that is not managed", does not fit `--managed-settings`: the earlier doc shows that flag feeding the managed tier, with the engine enforcing the option "once it is in the managed tier". Also, the settings `env` block was tried only with an empty directory, not a missing file (`R/tools/managed-file-2.sh.txt:118-119`).

**Evidence:** `R/results/managed-file.txt:265-390`, `R/results/managed-file-2.txt:2-118`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:131`, `F/results/managed-file-2.txt`

---

## Claim 8: "The bypass itself closes"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three stored outputs; the "with the file" run used the both-ids file, and I did not re-run it.
**Legibility-target:** for-orchestrator-synthesis

Without the file s1 and s2 return `MOD-ANSWERED`. With it, s1 is "denied by your permission settings" and s2 is "probe hook denies this file". Under hooks-only, s2 and s4 return their canaries.

**Evidence:** `R/results/deny-file-empty.txt:5-10`, `R/results/deny-file-both.txt:5-8`, `R/results/deny-file-hooksonly.txt:5-10`

---

## Claim 9: `--plugin-url`, `--add-dir`, bad files, no network

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:73-75`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated outcome; "no such call was attempted" covers IP `connect()` calls only.
**Legibility-target:** for-orchestrator-synthesis

E1 reproduced all of them. The unreadable file prints "policies from the failed source are NOT in effect" and all four mods load. The malformed file gives rc=1 and no init message.

**Evidence:** `R/results/managed-file.txt:408-521`, `R/results/managed-file-2.txt:119-172`, `F/results/managed-file.txt`, `F/tmp/c.log`

---

## Claim 10: "What stays inferred"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the items listed; it does not list project-level hooks under `allowManagedHooksOnly`, which DOC presents as measured elsewhere (Claim 12).
**Legibility-target:** for-orchestrator-synthesis

Each listed gap is real: no stored run has a login, a synced plugin, dev-mods or the option in a user `settings.json` (paraphrased — no quote available because the claim covers absence of runs).

**Evidence:** `R/tools/managed-file.sh.txt:107-141`, `R/tools/managed-file-2.sh.txt:106-139`

---

## Claim 11a: The cost section, except time

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:81-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers built-in and installed plugins, the identical skill list and the 564 verdicts as stored; my re-run had no installed-plugin copies, so those lines rest on the stored output.
**Legibility-target:** for-orchestrator-synthesis

The stored control and long-id `init skills` lines are identical. The built-in list goes from six to seven, the new one marked `required by your org` (`R/results/managed-file.txt:59`).

**Evidence:** `R/results/managed-file.txt:4-13,53-63`, `R/results/retest-under-file.txt:1-5`, `F/results/managed-file.txt`

---

## Claim 11b: "one check took 1.3 to 2.0 seconds in the sandbox (three untraced runs, on a loaded machine)"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:88`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the stated range can be traced to stored output; does not suggest the size is wrong.
**Legibility-target:** for-orchestrator-synthesis

Only one untraced time is stored at HEAD, `exit 0 in 1463 ms` (`R/results/mod-check-cases.txt:12`). The other two runs would need to be stored. My three untraced runs took 1393, 1172 and 1587 ms at load about 40, which is the same order.

**Evidence:** `R/results/mod-check-cases.txt:12`, `F/dud.log`

---

## Claim 12: Design choice 1 (candidates, M/I labels, prunings, survivors)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:90-145`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the labels, the prunings and the survivors' coverage counts against the table; does not judge the choice, or check the inferred cells beyond their cited sources.
**Legibility-target:** for-author

The prunings and the 6, 4 and 6 of 6 counts follow from the table. One label is too strong: row 3 says "M: … every project and plugin hook stops". Only a `--settings` hook and one `--plugin-dir` plugin's hook were measured. "Every project hook" is an inference, repeated at `:127`, `:128` and `:145`.

Row 4's "M" (guard has no opinion on a script run by path) rests in the stored evidence on the guard's own TODO (`hooks/guard-trusted-writes.py:458-463`), not a run. I ran it (E6) and the guard printed nothing, so the statement holds.

**Evidence:** `R/results/managed-file.txt:205-264`, `R/tools/managed-file.sh.txt:48-50,57`, `docs/working/research-2026-12-15-mod-gap-probe.md:104,210-214`, `F/results/managed-file.txt`

---

## Claim 13: The one-line choices

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:147-150`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the id, drop-in and `scripts/` statements; I did not enumerate exactly which "two file lists" are meant.
**Legibility-target:** for-orchestrator-synthesis

The program's help text does say "sec-default@builtin, the id every release reads". The drop-in works. `scripts` is in `CLAUDE_HOME_SRC` (`devcontainer-config/install.sh:146`).

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`, `R/results/managed-file.txt:155-179`, `F/results/managed-file.txt`

---

## Claim 14: Design choice 2, including what a refusal does in `main`

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:152-173`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `main`, `rebuild_hint`, the `postStartCommand` skip and the Q-455 reference; does not establish that a failing `postStartCommand` stops `devcontainer up`, or that a managed hook cannot stop a session.
**Legibility-target:** for-orchestrator-synthesis

On a failed probe `main` re-asserts the firewall and calls `probe_boundary "$ws"` again (`devcontainer-config/cc-isolated.sh:997-1015`). The hint's first command always recreates the container (`:592-596`). Q-455 is answered `[3]`, keep `latest`.

**Evidence:** `devcontainer-config/cc-isolated.sh:587-604,976-1023`, `docs/working/questions-archive.md:14406`, `devcontainer-config/devcontainer.json:141-142`

---

## Claim 15a: The exit table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:185-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed cases only; does not establish that they are all the ways the check can be unable to tell.
**Legibility-target:** for-orchestrator-synthesis

E1 gave the same exit code in every row. The no-network case ran under the both-ids file.

**Evidence:** `R/results/mod-check-cases.txt:1-27`, `F/results/mod-check-cases.txt`

---

## Claim 15b: "Exit 0: both refused" / "Exit 3: it cannot tell, because the session did not run to its end or `claude plugin validate` rejects the probe mod"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:179-183`, `R/tools/cc-mod-check.sh.txt:8-9,33-36`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the no-argument mode, the one planned for every launch; the `--control` step at image build does catch this state (exit 1).
**Legibility-target:** for-author

**The sketch can exit 0 and print "refused both planted mods" while both mods are admitted and no managed file exists.** The only evidence that a mod loaded is a file it writes with `$.fs.write`. If an update renames or changes that call, the mod still loads, its write throws, `validate` still passes and the session still prints its result object.

I changed only `.fs.write(` to `.fs.writeRenamed(` and ran with no managed file:
- Output: `claude 2.1.354 (Claude Code) refused both planted mods`, exit 0 (E2).
- Debug log of the same case (E4): `plugin.register: cc-probe-m1 (user, …), judged by core alone: admitted`, the same for m2, then `session.start hook skipped: threw TypeError: $.fs.writeRenamed is not a function`.

What this contradicts:
- DOC's reason for the `validate` step (`:181`): "if the mod format changed, 'not loaded' would prove nothing". `validate` catches a bad event name but not a bad API call.
- Constraint C3 (`:98`), that a launch where the check "cannot tell" exits non-zero.
- The sketch's comment that "not loaded" is proof if the session ran to its end. That is necessary, not sufficient.

The build's control step does not cover a version that arrives later by auto-update, which is the case the launch check exists for.

Separately, the check plants mods on two of the five measured load paths (`--plugin-dir` and user skills). An update that stopped enforcing the option only for project skills, the plugin cache or `--plugin-url` would also give exit 0 (from reading, not run).

**Evidence:** `R/tools/cc-mod-check.sh.txt:16-46`, `F/dud.log`, `F/dud-debug.log`, `F/dud-check.sh`

---

## Claim 15c: "the mods load about a second after it"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:183`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the delay between the liveness hook's file and the mods' files; the order, which the fix depends on, held in all 8 runs.
**Legibility-target:** for-author

In all 5 untraced runs the first mod's file came 28 to 40 ms after the hook's. In 3 traced runs it was about 62 ms, 70 ms and 1.4 s. "Shortly after it (tens of milliseconds, up to about 1.4 s under the tracer)" would be accurate. The stored results hold no such measurement.

**Evidence:** `F/stamp.log`, `F/dud.log`

---

## Claim 16: The `claude plugin validate` claims

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the good mod and the four broken ones; does not establish that `validate` rejects a mod calling an API that does not exist (it accepts one: Claim 15b).
**Legibility-target:** for-orchestrator-synthesis

E1 reproduced exit 0 for `good` and exit 1 for `syntax`, `event`, `nofile` and `nomanifest`.

**Evidence:** `R/results/mod-check-cases.txt:28-33`, `F/results/mod-check-cases.txt`

---

## Claim 17: The Dockerfile sketch and its bullets

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:200-216`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers placement, users, quoting, JSON equality, the layer-cache reasoning and the no-network result as `connect()` failures; no image was built (no Docker here), so the sketch as a whole has not run.
**Legibility-target:** for-orchestrator-synthesis

The `printf` JSON is byte-equal to `etc/long.json.txt` (E6; `:207` against that file's line 1 shows the same). The payload step and the closing `USER node` are the end of the file today (`devcontainer-config/Dockerfile:523-539`). An edited `RUN` line misses Docker's cache.

**Evidence:** `R/etc/long.json.txt:1`, `devcontainer-config/Dockerfile:411,492-539`, `R/results/mod-check-cases.txt:9-10`, `F/results/mod-check-cases.txt`

---

## Claim 18: Facts the pre-mortem relies on

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:218-227`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the cache and config-hash mechanics, story 3's exit 3 for a session that never starts, and the linker's message; story 3's mitigation does not cover the "goes quiet" route in Claim 15b.
**Legibility-target:** for-orchestrator-synthesis

The launcher recreates the container when the baked hash differs (`devcontainer-config/cc-isolated.sh:989-992`). The linker prints `exists and is not a symlink — leaving it alone` (`devcontainer-config/link-claude-home.sh:60`).

**Evidence:** `devcontainer-config/cc-isolated.sh:145-168,984-992`, `devcontainer-config/link-claude-home.sh:50-66`, `F/results/mod-check-cases.txt`

---

## Claim 19a: Build plan: paths, floor, never line, commit rules, tests

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:229-255`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `truthrule`, `GATE_CODE`, the never line and the trailer rule for the six planned paths; like DOC, it does not cover the import walk, and it does not settle whether H1 wants the new script added to `GATE_CODE` (see Escalate).
**Legibility-target:** for-orchestrator-synthesis

`GATE_CODE` is `'^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'`, which matches none of the paths. `docs/decisions/` is refused as a record. The never line "holds only `workflows/`". The gate's `enforcement` pattern names `Dockerfile` and `cc-isolated\.sh`. Calling both rules directly agreed (E6).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019,1063,1090-1107`, `docs/dev-cycle.md:44-48`, `hooks/live-verify-gate.sh` (`enforcement=`), `devcontainer-config/cc-isolated.sh:1-1040`

---

## Claim 19b: "the check runs twice before the launch stops: harmless, and a few seconds"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:251`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a refusal's added time; "runs twice" is right for a normal launch (`--probe-only` probes once).
**Legibility-target:** for-author

"A few seconds" holds when the mod loads (exit 1). For the stall cases behind exit 3, each `claude` call may wait `timeout -k 5 "${CC_MOD_CHECK_TIMEOUT:-60}"`. A session that stalls after the hook therefore costs over a minute per probe, so over two minutes for the two. If `--version` or `validate` hangs too, it is longer.

**Evidence:** `R/tools/cc-mod-check.sh.txt:24-31`, `devcontainer-config/cc-isolated.sh:997-1015`

---

## Claim 20: The Q-487 and Q-490 branch overlap

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:257-259`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers file overlap at the branches' current tips; does not establish a conflict-free merge.
**Legibility-target:** for-orchestrator-synthesis

`git diff main...feat/git-exec-state-answer-filter` has three hunks in `test/cc-isolated-functions.bats` (lines 918, 925, 936 of 3453). The Q-490 branch changes the guard, its bats file and `guides/bare-host-hook-wiring.md`, plus docs and runs (paraphrased — no quote available because these are diff listings).

**Evidence:** `test/cc-isolated-functions.bats:918-945`, `docs/working/questions.md:372,482`

---

## Claim 21: Invariants, Prior art, Gotchas

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:269-285`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the temp `HOME` and config in every stored script, the liveness hook, the absolute-path refusal and the write guard's refusal; does not establish the two history notes (the `LD_PRELOAD` attempt and the first draft with short-id override cases), which have no stored evidence.
**Legibility-target:** for-orchestrator-synthesis

The tracer prints `TO must be absolute` (`R/tools/etcredir.c.txt:102`). The write guard refused my own Bash command that created scratch `managed-settings.json` files, so I made them with the Write tool. The guard matches `managed-settings` on its own (`hooks/guard-trusted-writes.py:493`), so "near a `.claude` path" is narrower than the real rule.

**Evidence:** `R/tools/managed-file.sh.txt:19-25`, `R/tools/etcredir.c.txt:102`, `hooks/guard-trusted-writes.py:493`, `F/results/managed-file.txt`

---

## Claim 22a: The FP entries and the S and H constraint references

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:18,96-103,160,169,251,281,287-292`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers FP-017, 120, 150, 162, 163 and S1, S3, S8, S10, H1, H2, H3 as DOC paraphrases them; DOC's C2 uses only part of H1's success line (see Escalate).
**Legibility-target:** for-orchestrator-synthesis

The entries match, for example FP-120 `empty-observation-judged-ok` and FP-162 `can-never-observe-a-pass`. S3 says "Where reuse and the S8 line pull apart, reuse ranks higher".

**Evidence:** `docs/failure-patterns.md:159,262,292,304,305`, `docs/constraints.md` (H1-H3, S1, S3, S8, S10)

---

## Claim 22b: "Only the build check uses the real path"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:292`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which checks read the real `/etc/claude-code`; the conclusion, that the build check is not redundant, stands.
**Legibility-target:** for-author

DOC's own unit 2 runs the same script inside the container at every launch, which also reads the real path (`:10`, `:248`). Say "only the build and launch checks".

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:10,248`

---

## Claim 23a: "For the dev cycle": Q-492, short-id correction, `hooks` symlink gap, re-run steps

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:296,298-301`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the re-run steps for the three named scripts; does not cover re-running the `deny-file-*` or 564-verdict outputs, for which DOC gives no steps.
**Legibility-target:** for-orchestrator-synthesis

I followed the steps in the order given and all three scripts ran and reproduced the stored results (E1). Both bullets of the earlier doc do say "Use the short id" or "written with the short id". `~/.claude/hooks` is a node-owned link per the probe doc.

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:186-190`, `docs/working/research-2026-12-15-mod-gap-probe.md:88`, `docs/working/watching.md:288`, `F/runall.log`

---

## Claim 23b: "Its literal question, whether a *root-owned* file stops a mod, has not been observed yet"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:297`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the Q-474 paste has been run and what it showed; does not dispute that a root-owned file with the long-id option is still unobserved.
**Legibility-target:** for-author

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

## Claim 24: Headers and comments of the scripts other than `etcredir.c`

**Location:** `R/tools/managed-file-2.sh.txt:2-11`, `R/tools/managed-file.sh.txt:2-9`, `R/tools/mod-check-cases.sh.txt:2-4`, `R/tools/summarize.py.txt:2`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four scripts' headers and inline comments; `cc-mod-check.sh`'s exit comments are under Claim 15b.
**Legibility-target:** for-author

- `managed-file-2.sh`'s usage line names the wrong script: `usage: managed-file.sh SCRATCH` (`:10`). Its `*-nofile` sentence describes phases this script does not have.
- Both `managed-file` headers say the installed-plugin copies are "for the cost phases", but `phase()` passes them in every phase (`R/tools/managed-file.sh.txt:61-62,71`).
- The rest holds. The shared part of the two scripts is identical apart from the two added comment lines (checked with `diff`), and `summarize.py` ran as described.

**Evidence:** `R/tools/managed-file-2.sh.txt:2-11,104-139`, `R/tools/managed-file.sh.txt:2-9,61-71`, `F/results/managed-file.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 15b** (`docs/working/research-2026-12-22-mod-gap-design.md:179-183`, `R/tools/cc-mod-check.sh.txt:8-9,33-36`): without `--control`, the check exits 0 and says "refused" when the mods load but their file write no longer works. Reproduced with no managed file. It needs positive evidence of refusal, or it must return "cannot tell". The two-of-five path coverage should be stated.
- **Claim 23b** (`docs/working/research-2026-12-22-mod-gap-design.md:297`): the owner has run the Q-474 paste. A root-owned top-level-key file did not stop the mods on 2.1.316.

### Stale
- None.

### Mostly Accurate
- **Claim 2b** (`docs/working/research-2026-12-22-mod-gap-design.md:12`): the short-id advice came with a check that would have caught it.
- **Claim 6** (`docs/working/research-2026-12-22-mod-gap-design.md:50`): "user's" hook was a `--settings` hook.
- **Claim 7** (`docs/working/research-2026-12-22-mod-gap-design.md:63-68`): `--managed-settings` is not an unmanaged source; the `env` block was not tried with a missing file.
- **Claim 12** (`docs/working/research-2026-12-22-mod-gap-design.md:112`): "every project hook stops" is inferred, not measured.
- **Claim 15c** (`docs/working/research-2026-12-22-mod-gap-design.md:183`): the delay is usually tens of milliseconds, not about a second.
- **Claim 19b** (`docs/working/research-2026-12-22-mod-gap-design.md:251`): a stalled check costs over a minute per probe.
- **Claim 22b** (`docs/working/research-2026-12-22-mod-gap-design.md:292`): the launch check uses the real path too.
- **Claim 24** (`R/tools/managed-file-2.sh.txt:10`): wrong script name in the usage line; "cost phases" means every phase.

### Unverifiable
- **Claim 11b** (`docs/working/research-2026-12-22-mod-gap-design.md:88`): only one of the three timings is stored.

No Incorrect verdict is a fabricated symbol or API, so I propose no entry for `docs/reviews/hallucination-patterns.md`. No claim matched a logged pattern.

## Goal-Alignment Note

- **Success criterion:** a fact-check report in the skill's format, with the header line `**Commit:** <HEAD short SHA>` and one `## Claim N:` section for each slot below.
- **Answered:** all 24 slots, seven of them split (2, 11, 15, 19, 22, 23, and the time part of 11). The three stored probe scripts were re-run and reproduced. Slot 15's question, whether the sketch can exit 0 where a mod could load or it cannot tell: **yes**, shown by a run.
- **Out of scope:** building the image, any logged-in session, the real `/etc/claude-code`, and re-running the 564 verdicts or the `deny-file-*` probes. I changed nothing in the repo, and no process of mine was left running at my last check.
- **Escalate:**
  - Claim 15b is a behavioural defect in the sketch that unit 1 would ship, on the launch path where no control step runs.
  - Claim 23b rests on an uncommitted owner file in `/workspace`. The orchestrator should confirm it and decide how Q-474 is described.
  - H1's success line says "a new gate or reviewer path is added to GATE_CODE". DOC does not say whether `scripts/cc-mod-check.sh` counts. If it does, unit 1 would also edit `scripts/lib/dev-cycle-read.sh`, which the self-merge floor refuses. `cc-isolated.sh` is not in `GATE_CODE` today, which points the other way.
