# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-mod-gap-design (branch research/mod-gap-design)
**Commit:** 78a05213
**Scope:** DOC = `docs/working/research-2026-12-22-mod-gap-design.md`; RUN = `runs/mod-gap-design-2026-12-22/`; the messages of the 4 commits touching them
**Checked:** 2026-12-21 (local), 2026-12-22 UTC
**Total claims checked:** 33 (24 slots, with 10, 12, 15, 16 and 21 split, plus 25 to 27)
**Summary:** 22 verified, 11 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

`docs/reviews/*` of this branch was not opened, so the hallucination-pattern log in it was not consulted.

**Execution provenance (used by every `executed` claim).** R2 = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/r2`.
- **Setup:** cwd R2, Claude Code 2.1.354, tracer compiled from `tools/etcredir.c.txt` (gcc exit 0, `-Wall`, no warnings). Fixtures are byte-identical to `RUN/etc/*` (`cmp`).
- **E1:** `timeout 500 bash tools/managed-file.sh R2`, exit 0. Output: `R2/results/managed-file.txt`.
- **E2:** `timeout 300 bash tools/managed-file-2.sh R2`, exit 0. Output: `R2/results/managed-file-2.txt`.
- **E3:** `timeout 200 bash tools/mod-check-cases.sh R2`, exit 0. Output: `R2/results/mod-check-cases.txt`. E1 to E3 ran 18:46:36 to 18:47:50 -08:00.
- **E4:** variants of the sketch, 18:48:06 to 18:48:14 -08:00. Per-case exit codes are in `R2/extra.log`; the variant scripts are `R2/tools/v-*.sh` and `R2/stubd/claude`.
- **E5:** ran `truthrule` and `GATE_CODE` over the plan's paths, cwd the worktree. Output was shown inline only, no file captured, so it is supporting evidence, not the basis for a verdict.
- No process of mine is left running. The worktree is clean.

---

## Claim 1: the four commit messages

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:1` (commits 20ce8c04, 32b16c8d, 4182747b, 78a05213)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each message says changed, against the sketch and results stored at that commit; does not establish who or what prompted the changes.
**Legibility-target:** for-orchestrator-synthesis

32b16c8d's sketch does require the result object: `[ -e alive ] && grep -q '"type":"result"' out.json`. 4182747b's requires "left out" per mod, parses arguments strictly and has one limit (`tools/cc-mod-check.sh.txt:20-28,53,72`).

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:20-73`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:1-57`

---

## Claim 2: Summary, all five points

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:10-14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers five load paths stopped, the short id inert in a file but working through the flag, the earlier doc's advice, and 2.1.316 against 2.1.328; does not establish behaviour of a root-owned file at the real path, or of a logged-in session.
**Legibility-target:** for-orchestrator-synthesis

E1 and E2 reproduce it: `file-short` loads all four, `file-long` none, `flag-short-nofile` none, `more-paths-long` keeps the URL mod out. The earlier doc says "Use the short id" and also asks for "a check that a planted mod is refused" (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`). The 564-verdict run was read, not re-run.

**Evidence:** `R2/results/managed-file.txt`, `R2/results/managed-file-2.txt`, `runs/mod-gap-design-2026-12-22/results/retest-under-file.txt:1-5`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:128`

---

## Claim 3: "The threat" and its ten-row table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:18-35`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers one-to-one correspondence with the ten families and the measured/inferred marks; does not establish the two inferred rows (synced plugin, dev-mods), nor swaps of links other than `skills` and `hooks`, which the row lists but does not dispose of.
**Legibility-target:** for-orchestrator-synthesis

The source list has ten bullets (`docs/working/research-2026-12-15-mod-gap-probe.md:197-206`), all present. The `hooks` swap is described there as "an H1 gap" (`:88`).

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:88,194-206`, `docs/constraints.md:15`

---

## Claim 4: "What exists"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:39-42`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all four bullets; does not establish that the running image equals HEAD's Dockerfile. The firewall re-assert and second probe happen on a launch only, not on `--probe-only`.
**Legibility-target:** for-orchestrator-synthesis

`RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` follows `USER node` (`devcontainer-config/Dockerfile:379,411`). `.sh` payload files get 0555 (`:528`), and the file ends `USER node` (`:539`). `scripts` is in `CLAUDE_HOME_SRC` (`devcontainer-config/install.sh:146`). The guide says "a recreated container starts again from the image's version" (`guides/devcontainer-setup.md:423-424`).

**Evidence:** `devcontainer-config/Dockerfile:379-411,508-539`, `devcontainer-config/cc-isolated.sh:587-604,614-742,976-1023`, `devcontainer-config/install.sh:121,146`, `guides/devcontainer-setup.md:412-424`

---

## Claim 5: the method paragraph and the tracer's header

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:46`; `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:1-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the system calls listed in `patharg`, the one-argument rewrite, logging, NONET and exit status; does not establish coverage of paths opened relative to a directory descriptor, or of io_uring. It does not verify the history note that LD_PRELOAD was tried first.
**Legibility-target:** for-orchestrator-synthesis

`patharg` covers open, stat, lstat, access, readlink and their `*at` forms (`etcredir.c.txt:31-37`). DOC omits readlink; the header names it. `if (argv[1][0] != '/')` enforces an absolute TO (`:102`). It built and ran in E1 to E3.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:28-145`, `R2/results/managed-file.txt`

---

## Claim 6: the ten-row results table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:50-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all ten rows on 2.1.354, logged out, through the tracer; does not establish other versions or logged-in sessions.
**Legibility-target:** for-orchestrator-synthesis

The stored output and E1 agree on every row (paraphrased — no quote available because the result spans ten output blocks).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:1-521`, `R2/results/managed-file.txt`

---

## Claim 7: the "attempts to undo" list

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:63-69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed attempt; does not establish the `env`-block case with a missing-file path (DOC says so) or other undo routes.
**Legibility-target:** for-orchestrator-synthesis

The disable refusal is stored verbatim: "This plugin is managed by your organization" (`results/managed-file.txt:340`). E1 to E3 repeat every "stayed out" result.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:340`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:2-118`, `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:11-13`, `R2/results/`

---

## Claim 8: "The bypass itself closes"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three stored outputs (Read tool, fake API, both-ids file); does not establish the same deny probe under the long id alone, which was not run.
**Legibility-target:** for-orchestrator-synthesis

Empty: `s1.txt | is_error=True | <tool_use_error>MOD-ANSWERED:` (`deny-file-empty.txt:5`). Both ids: s1 to s4 are refused by rule or hook (`deny-file-both.txt:5-8`). Hooks-only: s2 and s4 `is_error=False` (`deny-file-hooksonly.txt:6,9`).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/deny-file-both.txt:5-22`, `runs/mod-gap-design-2026-12-22/results/deny-file-empty.txt:5-23`, `runs/mod-gap-design-2026-12-22/results/deny-file-hooksonly.txt:5-22`

---

## Claim 9: `--plugin-url`, `--add-dir`, bad files, no network

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:74-76`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five stated outcomes; does not establish anything about UDP sends, or whether a logged-in session needs a network.
**Legibility-target:** for-orchestrator-synthesis

E2: `more-paths-empty: probe-url: LOADED`, `more-paths-long: probe-url: not loaded`, and `probe-added` not loaded in both. E1: the unreadable file loads all four with a stderr warning; the malformed file gives rc=1 and no init message; no `connect` lines were logged.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:140-172`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:405-521`, `R2/results/`

---

## Claim 10a: "What stays inferred" is complete, and nothing in it is presented elsewhere as measured

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:78`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the threat table, candidate table, cost section and Invariants; the one label I could not match to a stored measurement is claim 12b.
**Legibility-target:** for-orchestrator-synthesis

Root ownership is marked "root ownership I" (`DOC:111`), and synced plugins and dev-mods are marked inferred (`DOC:26,30`).

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:26,30,78,111,309`

---

## Claim 10b: "a refused mod's code is still read into a worker before the verdict, and only its hooks are left out; whether code at the top level of the module runs then was not tested"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:78`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether module code executes under the long-id file; does not establish what that code can reach (file system, network) before the verdict.
**Legibility-target:** for-author

The statement is true as far as it goes, but the open question can be answered: module code does run. In E4 I made each probe's `register` body `throw new Error(1)`. With the long-id file in place, the log shows `hooks module cc-probe-flag@inline failed to load: 1` before the verdict line. So `register()` was called although policy forbids the mod. Precise version: a refused mod's `register` function runs before the verdict; its hooks are then discarded. "Does not load" elsewhere in DOC therefore means "its hooks do not take effect".

**Evidence:** `R2/extra.log` ("## throws long"), `R2/tools/v-throws.sh`

---

## Claim 11: the cost section

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:80-89`
**Type:** Behavioral / Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers built-in counts, skill lists, the 564 count and sandbox timing; does not establish `devcontainer exec` timing (DOC says so).
**Legibility-target:** for-author

- **What holds:** seven built-ins with the file against six without; identical `init skills` lines in every phase but `--safe-mode`; five untraced runs of 475 to 634 ms (E3: 380 to 539 ms).
- **What is imprecise:** "Earlier versions, on a busier machine, took up to about 3". The outputs stored at 20ce8c04 reach 3984 ms traced, and the untraced ones were 1322 and 1463 ms. The current version also has a traced run of 3403 ms (`results/mod-check-cases.txt:7`). So the 3 s figure mostly reflects the tracer. "Busier machine" has no record.
- The five runs were all `--control` with no file, not the launch form.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:7,14-19`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:5-13,33,59`, `R2/results/mod-check-cases.txt`

---

## Claim 12a: Design choice 1: candidate table, prunings, survivors

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:91-146`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the factual evidence cells and the internal consistency of prunings and survivors; does not establish the effort/risk ratings, or that managed guards (row 10) work: only a managed SessionStart hook was run.
**Legibility-target:** for-orchestrator-synthesis

- **Row 2:** "`--managed-settings` fails quietly: a bad value is only a warning in the debug log" (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:177`).
- **Row 7:** "a judge that throws lets the module join" (`docs/working/research-2026-12-15-mod-gap-probe.md:210`).
- **Row 8:** the `--safe-mode` phase lost user and plugin skills and hooks.
- **Pruning grep:** I saw install-related hits (records 035, 037) but did not reproduce the "repo splits" ones.

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:113-123,177`, `docs/working/research-2026-12-15-mod-gap-probe.md:210-214`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:389-404`

---

## Claim 12b: candidate 4, "M: the guard has no opinion on a script run by path"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the "M" label; does not establish the guard's answer for every interpreter or script path.
**Legibility-target:** for-author

The fact is right, but the label is not backed by a stored measurement. The guard probe's columns are Write and `printf x > path` only (`runs/probe-rerun-2-1-354-2026-12-22/results/mod-gap/2b-guard.txt:1`). The script case in the mod-gap doc comes from reading: "The guard does not classify such a script. Its own TODO lists…" (`:104`). I fed the guard `python3 /tmp/x/build.py` and it printed nothing with exit 0, so the substance holds (output not captured to a file). Mark it "read", or store a one-line probe.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:94-104`, `runs/probe-rerun-2-1-354-2026-12-22/results/mod-gap/2b-guard.txt:1-8`

---

## Claim 12c: hypothesis [1], "the first image build … prints 'refused all four planted mods', and every launch does for the next 60 days"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:133`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the design in the same doc; does not predict the outcome.
**Legibility-target:** for-author

The build half matches the script (`say "claude $v refused all four planted mods ($took)"`, `cc-mod-check.sh.txt:79`). The launch half conflicts with unit 2: `probe_mods` "prints one line before it starts … and nothing more on success" (`DOC:261`). As designed, no launch shows that line. The observable should be "no launch refuses", or the success line should be let through.

**Evidence:** `docs/working/research-2026-12-22-mod-gap-design.md:133,253,261`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:79`

---

## Claim 13: the one-line choices

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:148-152`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the id evidence, the drop-in, the payload route and GATE_CODE membership; does not establish how older versions treat the long id.
**Legibility-target:** for-orchestrator-synthesis

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` contains neither `cc-isolated.sh` nor `confine-tests.sh`, and it refuses an edit to `dev-cycle-read.sh` itself. H1's success line does ask for the addition (`docs/constraints.md:4`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1055-1063`, `docs/constraints.md:3-4`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`

---

## Claim 14: Design choice 2, table and prose

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:154-175`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `postStartCommand` being skipped, `rebuild_hint`, the version arg, `containerEnv` and Q-455; does not establish the under-5-seconds hypothesis, or that `DISABLE_AUTOUPDATER` stops updates in a real session.
**Legibility-target:** for-orchestrator-synthesis

`` `devcontainer up` on an already-running container skips postStartCommand `` (`devcontainer-config/cc-isolated.sh:994`). `"CLAUDE_CODE_VERSION": "latest"` and `containerEnv` are where DOC says (`devcontainer-config/devcontainer.json:29,82`).

**Evidence:** `devcontainer-config/cc-isolated.sh:587-604,994-1015`, `devcontainer-config/devcontainer.json:29,77-90`, `docs/working/watching.md:294`

---

## Claim 15a: exit meanings, the exit table, and the log-line paragraph

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:179-203`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row of the exit table and the two broken earlier versions; the Exit 3 bullet omits one case the table does show: under `--control`, a mod that is admitted but leaves no marker also exits 3.
**Legibility-target:** for-orchestrator-synthesis

E3 reproduced every row with the same exit codes. At 32b16c8d the sketch judged by marker plus result object, which fits the "loaded but could not write" description.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:1-57`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:52-84`, `R2/results/mod-check-cases.txt`

---

## Claim 15b: "Exit 1: … A marker or an 'admitted' line is enough" (can the sketch exit 0 when a mod could load?)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:182`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sketch's reading of the log; does not show that real Claude Code ever logs two verdicts for one mod.
**Legibility-target:** for-author

- **One gap found.** The script reads only the last verdict: `grep -F "plugin.register: cc-probe-$m (" … | tail -n 1` (`cc-mod-check.sh.txt:69`). In E4, a stub that logged `admitted` and then `left out` for each mod, with no marker, got "refused all four planted mods", exit 0. So an "admitted" line is enough only when it is the last one. Testing whether any line says admitted would make the sentence true.
- **Not false passes:** a probe module that does not parse, or whose `register` throws, exits 3 with no file and 1 with the long-id file. The exit 1 text says "LOADED" although the module failed to load; that is a false alarm in the safe direction.
- I found no other route to exit 0 in the no-argument mode. `--help` also exits 0.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:67-79`, `R2/extra.log`

---

## Claim 16a: launch-check design against `main`, `probe_boundary`, the stub and the guides

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:253-263`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reason for staying out of `probe_boundary`, the stub's default arm, the "seven" lists, the 65 s bound and the line count; does not establish that the flush really interrupts a second session, or `devcontainer exec`'s exit codes.
**Legibility-target:** for-orchestrator-synthesis

`if ! probe_boundary "$ws"; then` leads to `init-firewall.sh` (`devcontainer-config/cc-isolated.sh:997-1007`), which runs `iptables -F` (`devcontainer-config/init-firewall.sh:779`). The stub ends `*) exit 0 ;;` (`test/cc-isolated-functions.bats:1373`). The limit is 60 s plus `timeout -k 5`. "Seven" appears at `guides/devcontainer-setup.md:198` and `guides/cc-isolated-usage.md:91,1032`.

**Evidence:** `devcontainer-config/cc-isolated.sh:735-742,976-1015`, `devcontainer-config/init-firewall.sh:779-783`, `test/cc-isolated-functions.bats:1352-1377`, `guides/devcontainer-setup.md:198`, `guides/cc-isolated-usage.md:91,1032`

---

## Claim 16b: unit 2's change list (`record_verified_live` moves; "the 'passed' line names the new check"; the bats changes)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:253-254,261`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers completeness and consistency of the plan against today's code; does not judge the design.
**Legibility-target:** for-author

- **An existing test would break and is not listed.** `@test "probe_boundary passes and writes the receipt when the container carries the blessed hash"` calls `probe_boundary` directly and asserts `[ "$(cat "$(verified_path)")" = "$(blessed_hash)" ]` (`test/cc-isolated-functions.bats:1509-1521`). Moving the call out of `probe_boundary` fails it.
- **The "passed" line is inside `probe_boundary`** (`cc-isolated.sh:740`), and so is the "Recorded config … as verified live" line (`:741`). Naming the mod check there would report it as passed before it has run. Both lines must move with the call, and DOC says neither.
- **Internal tension:** the "passed" line names the check, yet `probe_mods` prints "nothing more on success".
- The function comment "Called by probe_boundary on a full pass" (`:127`) would go stale.

**Evidence:** `devcontainer-config/cc-isolated.sh:127-132,735-742`, `test/cc-isolated-functions.bats:1509-1521`

---

## Claim 17: the Dockerfile sketch and its bullets

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:205-221`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers placement, users, quoting, JSON equality, cache reuse and fail-closed logic by reading; does not establish a real build (no Docker here), nor whether 2.1.316 passes the control step.
**Legibility-target:** for-orchestrator-synthesis

The JSON in the `printf` equals `etc/long.json.txt`. The guide confirms that Docker reuses the install layer until an input above it changes (`guides/devcontainer-setup.md:412-418`). The npm-global bin directory is on `PATH` (`devcontainer-config/Dockerfile:383`), and the sketch passes `PATH` through `env -i`. The answers file shows an empty built-in list on 2.1.316. On that image the build stops either way: the control step or the check would refuse.

**Evidence:** `devcontainer-config/Dockerfile:379-411,510-539`, `runs/mod-gap-design-2026-12-22/etc/long.json.txt:1`, `guides/devcontainer-setup.md:412-421`

---

## Claim 18: pre-mortem facts

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:223-232`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the present-day facts the stories use; does not establish the likelihoods.
**Legibility-target:** for-orchestrator-synthesis

E3 confirms that a renamed write call ends in exit 1 or 3 when the control is absent. `link-claude-home.sh` prints "exists and is not a symlink — leaving it alone". A re-bless makes each project's next launch recreate its container.

**Evidence:** `R2/results/mod-check-cases.txt`, `devcontainer-config/link-claude-home.sh:50-62`, `devcontainer-config/cc-isolated.sh:986-992`, `guides/devcontainer-setup.md:419-420`

---

## Claim 19: build plan: paths, floor, never line, commit rules, tests

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:234-267`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `truthrule` and `GATE_CODE` for all seven paths, the never line and the trailer gate; does not establish the import walk (DOC says it was not run) or the size estimates.
**Legibility-target:** for-orchestrator-synthesis

E5 agreed with the reading: no plan path is refused, and `docs/decisions/log.md` is refused as `record`. `Self-merge never: workflows/` (`docs/dev-cycle.md:11`). The gate's pattern lists `Dockerfile` and `cc-isolated\.sh` and nothing under `scripts/`. "Reading a failure" exists (`guides/devcontainer-setup.md:352`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019,1063,1090-1107`, `docs/dev-cycle.md:11,44-50`, `hooks/live-verify-gate.sh:1`, `guides/devcontainer-setup.md:352`

---

## Claim 20: overlap with the Q-487 and Q-490 branches

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:269-271`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branches at b6bbb898 and 86c22052; does not establish a trial merge.
**Legibility-target:** for-orchestrator-synthesis

The Q-487 branch has three hunks in the bats file, near lines 921, 929 and 940; the stub is at 1352. The Q-490 branch changes the guard, its bats file and one guide (`guides/bare-host-hook-wiring.md`), plus records (paraphrased — no quote available because the claim rests on `git diff --stat` output).

**Evidence:** `test/cc-isolated-functions.bats:921-940,1352`, `docs/working/questions.md:372,482`

---

## Claim 21a: Prior art and Gotchas; Invariants 1 and 3

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:283,285,287-297`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers temp homes in every script, the absolute-path refusal and the write-guard behaviour; does not establish the history notes (the LD_PRELOAD attempt, the first draft of `managed-file.sh`).
**Legibility-target:** for-orchestrator-synthesis

Scripts use `env -i … HOME="$t/home" CLAUDE_CONFIG_DIR="$t/home/.claude"` (`managed-file.sh.txt:21-22`). The write guard refused my own Bash command that wrote scratch fixtures next to such names, as DOC says it would.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:16-25`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:102`, `devcontainer-config/Dockerfile:532-535`

---

## Claim 21b: "liveness hook in every phase with the option except the `--safe-mode` one"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:284`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all phases of both phase sets; does not cover the user's or the project's own settings hooks.
**Legibility-target:** for-author

There is one more exception. `file-malformed`'s stand-in text holds the option, and its hook "did not run", because Claude Code refused to start. Say "every phase where a session started with the option, except `--safe-mode`".

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:405-420`, `runs/mod-gap-design-2026-12-22/etc/bad.json.txt:1`, `R2/results/managed-file.txt`

---

## Claim 22: FP entries and S/H constraint references

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:97-104,263,293,299-304`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each ID exists and says what DOC uses it for; does not assess how apt each analogy is.
**Legibility-target:** for-orchestrator-synthesis

FP-017, 120, 150, 162 and 163 all match. S3: "Where reuse and the S8 line pull apart, reuse ranks higher" (`docs/constraints.md:17`). S8 names `cc-isolated.sh` (`:22`), which has 1040 lines. H1, H2, H3, S1 and S10 are used as written.

**Evidence:** `docs/failure-patterns.md:159,262,292,304,305`, `docs/constraints.md:3-23`

---

## Claim 23: "For the dev cycle"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:306-314`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-474's output, GATE_CODE, Q-492, the short-id correction, the hooks link and the three-script re-run; does not cover re-running `deny-file-*` or the 564 verdicts.
**Legibility-target:** for-author

- **Holds:** Q-474's pasted output shows 2.1.316 with all four LOADED in both phases, and it is uncommitted. Both short-id bullets exist (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:187-190`), as does the brief's Motive. The Q-487 branch changes `dev-cycle-read.sh`. The re-run steps work (E1 to E3).
- **Imprecise:** "in this order … the first makes the folders the others use". Each script creates its own `tmp` and `results` (`managed-file-2.sh.txt:15`, `mod-check-cases.sh.txt:8`). I ran the first two at the same time and both succeeded. The order is not needed.

**Evidence:** `/workspace/docs/human-author/answers-12-15-26.txt:37-58`, `docs/working/briefs/2026-12-22-mod-gap-design.md:12`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:15`, `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:8`, `docs/working/watching.md:288-296`

---

## Claim 24: headers and comments of the other scripts

**Location:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:2-9`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-11`, `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:2-4`, `runs/mod-gap-design-2026-12-22/tools/summarize.py.txt:2`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:2-15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all header statements; "makes no network request" was checked only for TCP-style `connect()`, logged out.
**Legibility-target:** for-author

- `managed-file-2.sh`: "The part above the line that sets E is managed-file.sh's, unchanged". A diff shows the code is identical, but the header comment differs (a dropped sentence and the usage name). Say "the code above".
- `managed-file.sh`: its comment "Can a source that is not managed undo the file?" (`:120`) also heads `file-long-vs-flag-false`, whose source is managed. DOC notes that; the script does not.
- The rest is accurate. `--help` prints the 14 header lines.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:2-9,120-131`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-11`, `R2/results/mod-check-cases.txt`

---

## Claim 25: "the fix is a one-line change to the script" (if an update rewords the log line)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:186`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers how many places match log wording; does not predict which wording changes.
**Legibility-target:** for-author

The wording is matched on four lines: the prefix (`:69`), `": admitted"` (`:70`, `:71`) and `"left out"` (`:72`). A new prefix or a new "left out" is a one-line fix. A new "admitted" is two lines. The bats stub lines need the same change.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:69-72`

---

## Claim 26: "The version was 2.1.354 at the start and end of each phase set"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:46`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `managed-file*.txt` and `deny-file-*.txt`, which print both; `retest-under-file.txt` records no start/end version line of its own.
**Legibility-target:** for-orchestrator-synthesis

The files print "claude --version at start: 2.1.354 (Claude Code)" and the same at the end.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:1,521`, `runs/mod-gap-design-2026-12-22/results/managed-file-2.txt:1,173`, `runs/mod-gap-design-2026-12-22/results/deny-file-both.txt:1,25`

---

## Claim 27: "A missing script (126 or 127) means that the container was built before unit 1"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:260`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers what `main` lets reach `probe_mods`; does not establish the code `devcontainer exec` returns for a missing command (no Docker here).
**Legibility-target:** for-author

By the time `probe_mods` runs, `probe_boundary` has already required the container's config hash to equal the blessed one (`devcontainer-config/cc-isolated.sh:712-720`). Unit 1 changes hashed files, so a container older than the blessed config never gets this far. The case left is a blessed config that itself lacks the script, for example a launcher newer than its payload. The message should say so, since recreating from the same blessed config would not help there.

**Evidence:** `devcontainer-config/cc-isolated.sh:708-720,986-992`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 16b** (`docs/working/research-2026-12-22-mod-gap-design.md:253-254`): moving `record_verified_live` breaks the existing test at `test/cc-isolated-functions.bats:1509-1521`, which unit 2 does not list. The "passed" and "Recorded" lines sit inside `probe_boundary` and would name the mod check before it runs.
- **Claim 15b** (`docs/working/research-2026-12-22-mod-gap-design.md:182`): an "admitted" line is not always enough. `tail -n 1` lets a later "left out" line win, and a stub showed exit 0.
- **Claim 10b** (`docs/working/research-2026-12-22-mod-gap-design.md:78`): the "not tested" question now has an answer. A refused mod's `register()` body does run.
- **Claim 12c** (`docs/working/research-2026-12-22-mod-gap-design.md:133`): launches will not print "refused all four planted mods" under unit 2's "nothing more on success".
- **Claim 27** (`docs/working/research-2026-12-22-mod-gap-design.md:260`): a container built before unit 1 is already caught by the config-hash check; a missing script means the blessed payload lacks it.
- **Claim 12b** (`docs/working/research-2026-12-22-mod-gap-design.md:114`): labelled measured, but the stored basis is a code reading.
- **Claim 11** (`docs/working/research-2026-12-22-mod-gap-design.md:89`): the "about 3" seconds were traced runs (up to 3.98 s); earlier untraced runs took 1.3 to 1.5 s.
- **Claim 21b** (`docs/working/research-2026-12-22-mod-gap-design.md:284`): the malformed-file phase is a second exception.
- **Claim 23** (`docs/working/research-2026-12-22-mod-gap-design.md:314`): the re-run order is not needed; each script makes its own folders.
- **Claim 24** (`runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2`): the code is unchanged, the header comment is not.
- **Claim 25** (`docs/working/research-2026-12-22-mod-gap-design.md:186`): up to two script lines, plus the test stub.

### Unverifiable
- No whole claim. Unverified parts are named in the Scope lines: a real image build, `devcontainer exec` exit codes and timing, and the history notes.

## Goal-Alignment Note

- **Success criterion:** a fact-check report in the skill's format, with the header line `**Commit:** <HEAD short SHA>` and one `## Claim N:` section for each slot below.
- **Answered:** all 24 slots, five of them split, plus claims 25 to 27. The logged-out probes were re-run in full on 2.1.354 and matched the stored results. Slot 15's question: I found one way for the sketch to exit 0 when a mod was admitted (claim 15b). It was shown with a stub only, not with real Claude Code.
- **Out of scope:** the 564-verdict and `deny-file-*` runs were read, not re-run. No Docker build, no logged-in session, no code-quality judgment, and `docs/reviews/*` was not opened.
- **Escalate:** claim 16b (the unlisted test and the misplaced "passed" line) and claim 15b (`tail -n 1`) should be settled before units 1 and 2 are briefed. Claim 10b may matter to the security critic, since a refused mod's `register()` still executes.
