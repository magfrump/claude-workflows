# Code Fact-Check Report

**Commit:** f5788ccc
**Repository:** /workspace/.worktrees/wt-2026-12-22-mod-gap-design (branch `research/mod-gap-design`)
**Scope:** `docs/working/research-2026-12-22-mod-gap-design.md` (DOC), headers and comments of `runs/mod-gap-design-2026-12-22/tools/*`, messages of the commits touching DOC or `runs/`
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 30 (24 slots; 11, 12, 15, 21 and 24 split)
**Summary:** 22 verified, 5 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

**Independence caveat.** `fc-brief.md` did not exist when I first looked. Working from the skill alone, I read this branch's `docs/reviews/code-review-rubric-…-mod-gap-design.md` before any verdict was final. The brief, which appeared later, says not to. I did not open the earlier fact-check report itself, but one `git grep` for "2.1.316" returned two lines of it. Treat this replicate as not fully blind to pass 1's findings. The two Incorrect verdicts (one root cause) and 15c are not in that rubric.

**Execution provenance**
- `F` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/review/fcr2`, and `R` = `runs/mod-gap-design-2026-12-22`.
- Every run used Claude Code 2.1.354, logged out, with a temp HOME and config.
- **E1:** `timeout -k 5 590 bash F/setup-run.sh`, cwd F, exit 0, 02:27:23Z to 02:28:43Z. It follows DOC's re-run steps. Outputs: `F/setup-run.out`, `F/S/results/{managed-file,managed-file-2,mod-check-cases}.txt`.
- **E2:** `timeout 500 bash F/edge.sh`, cwd F, 02:29:00Z to 02:29:18Z, ran to its last line. Output: `F/edge.out`.
- **E3:** `timeout 400 bash F/edge2.sh`, cwd F, 02:29:30Z to 02:29:41Z, ran to its last line. Outputs: `F/edge2.out`, `F/edge/fsname.log`.
- **E4:** `timeout 100 python3 F/guardprobe.py <worktree>/hooks/guard-trusted-writes.py F`, about 02:27Z, ran to its last line. Output: `F/guardprobe.out`.
- The exit codes of E2, E3 and E4 themselves were not captured. The exit code of each case inside E2 and E3 is in its output.
- No process of mine was left (`ps`), and the worktree is clean.

---

## Claim 1: Commit messages (20ce8c04, 32b16c8d)

**Location:** commits `20ce8c04`, `32b16c8d`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "works under the plugin's long id only", the stall fix and the re-run exit table; does not establish that every "cannot tell" state exits 3 (see 15b).
**Legibility-target:** for-orchestrator-synthesis

E1 reproduced long id = not loaded and short id = loaded. The sketch now has `grep -q '"type":"result"' out.json` (`R/tools/cc-mod-check.sh.txt:38`), which the 20ce8c04 version lacked. f5788ccc touches only `docs/reviews/`, so it is out of slot.

**Evidence:** `R/tools/cc-mod-check.sh.txt:37-40`, `F/S/results/managed-file.txt`, `F/S/results/mod-check-cases.txt`

## Claim 2: DOC Summary, five points

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:10-14`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers five load paths, long against short id, 564 verdicts under the both-ids file and the version numbers; does not establish the root-owned file's behaviour, nor re-run the 564.
**Legibility-target:** for-orchestrator-synthesis

- E1 gave the same per-phase results as the stored ones; `--plugin-url` is the fifth path.
- I ran the stored `diff-verdicts.sh` on the author's raw scratch `run-all.txt`: `564 verdicts, all as expected`, rc 0.
- The last probe doc says "2.1.328 is the first version whose changelog names the option … whether the image's 2.1.316 reads it from a file is unknown" (`research-2026-12-22-probe-rerun-2-1-354.md:189`).

**Evidence:** `F/S/results/managed-file.txt`, `F/S/results/managed-file-2.txt`, `R/results/retest-under-file.txt:4`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:186-189`

## Claim 3: "The threat" and its ten-row table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:18-35`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-to-one match with the source's ten families and each measured/inferred tag; does not establish the two rows DOC marks inferred (synced plugins, dev-mods).
**Legibility-target:** for-orchestrator-synthesis

The source lists the same ten in the same order, from "a mod planted by a Bash or script write" to "a mod committed under `.claude/`" (`research-2026-12-15-mod-gap-probe.md:197-206`). S1's wording matches: "honest slips by a same-uid loop, not a deliberately hostile one" (`docs/constraints.md:15`).

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:196-206`, `docs/constraints.md:15`

## Claim 4: "What exists"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:39-42`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Dockerfile, `probe_boundary`, `rebuild_hint`, `main`, the payload and the guide; does not establish behaviour in a live container.
**Legibility-target:** for-orchestrator-synthesis

- Dockerfile: `RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` (`:411`) under `USER node` (`:379`). `*.sh` gets `chmod 0555` (`:528`), and the file ends `USER node` (`:539`).
- Payload: `CLAUDE_HOME_SRC=(… hooks scripts)` (`install.sh:146`).
- Guide: "a recreated container starts again from the image's version" (`guides/devcontainer-setup.md:423-424`).
- No `/etc/claude-code` hit under `devcontainer-config/` (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `devcontainer-config/Dockerfile:379-411`, `devcontainer-config/Dockerfile:508-539`, `devcontainer-config/cc-isolated.sh:587-749`, `devcontainer-config/cc-isolated.sh:997-1023`, `devcontainer-config/install.sh:146`

## Claim 5: Method paragraph and the tracer's header

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:46`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:1-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers absolute paths in the handled calls, logging, exit status and the no-network mode; does not establish coverage of relative or dirfd-based opens, io_uring, or unconnected UDP sends.
**Legibility-target:** for-orchestrator-synthesis

`patharg` handles open, stat, access and readlink variants (`etcredir.c.txt:31-38`), and only a `FROM` prefix is redirected (`:89`). `ENETUNREACH` is set at `:66`. The status is `WEXITSTATUS(st)` (`:126`), or 128 plus the signal (`:127`). It built with `-Wall` and worked in E1.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:31-98`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:100-145`, `F/setup-run.out`

## Claim 6: The ten-row results table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:50-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all ten rows for the four load paths and the two probed hooks; does not establish hooks wired in a real user or project `settings.json` (claim 10).
**Legibility-target:** for-orchestrator-synthesis

`summarize.py` over the stored file and over my E1 file gives identical lines for all phases. All ten rows match them (paraphrased — no quote available because the comparison spans 21 phases).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt`, `F/S/results/managed-file.txt`

## Claim 7: The "attempts to undo" list

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:63-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four listed routes; does not establish the option in the user's own `settings.json`, which DOC says was not tried.
**Legibility-target:** for-orchestrator-synthesis

Every `file-long-vs-*` and `*-envvar-*` phase that has the file shows no mod loaded, in both the stored run and E1. The CLI refusal reads "This plugin is managed by your organization" (`results/managed-file.txt:340`).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:340`, `F/S/results/managed-file.txt`, `F/S/results/managed-file-2.txt`

## Claim 8: "The bypass itself closes"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three stored `deny-file-*` outputs; not re-run here, and the pick's long-id-only file was not the one used (it was both ids).
**Legibility-target:** for-orchestrator-synthesis

- Empty: `s1.txt … MOD-ANSWERED` and `s2.txt … MOD-ANSWERED` (`deny-file-empty.txt:5-8`).
- Both ids: `s1.txt … denied by your permission settings` and `s2.txt … hook error: probe hook denies this file` (`deny-file-both.txt:5-6`).
- Hooks only: s2 and s4 are `is_error=False` (`deny-file-hooksonly.txt:6-10`).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/deny-file-empty.txt:5-10`, `runs/mod-gap-design-2026-12-22/results/deny-file-both.txt:5-8`, `runs/mod-gap-design-2026-12-22/results/deny-file-hooksonly.txt:5-10`

## Claim 9: `--plugin-url`, `--add-dir`, bad files, no network

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:73-75`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four bullets; "no such call was attempted" covers the no-network phases only, for `connect()` to an IP address.
**Legibility-target:** for-orchestrator-synthesis

- E1: `more-paths-empty: probe-url: LOADED`, `more-paths-long: probe-url: not loaded`, and `probe-added: not loaded` in both.
- Malformed gives rc=1 with no result. The bad sibling key gives "remaining valid policies are still enforced".
- Unreadable gives an `EACCES` warning and all four mods LOADED.

**Evidence:** `F/S/results/managed-file-2.txt`, `F/S/results/managed-file.txt`

## Claim 10: "What stays inferred": is anything inferred presented as measured?

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:77`, `docs/working/research-2026-12-22-mod-gap-design.md:50`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the inferred list is complete; does not question any measured row.
**Legibility-target:** for-author

The list omits one inference. The table column says "Ordinary hooks (user's, …)", and candidate 3 is marked M for "every project and plugin hook stops" (`:113`). The probed non-managed hook came from a flag file, `--settings "$T/liveness.json"` (`managed-file.sh.txt:71`), and the other from a `--plugin-dir` plugin (`:70`). No hook from the user `settings.json` or a project's `.claude/settings.json` was run.

Precise version: "a `--settings` hook and a plugin's command hook". Add user-settings and project-settings hooks to the inferred list.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:57`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:70-71`

## Claim 11a: The cost section, except time

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:83-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers built-ins, three plugin copies, the skill list and the 564 verdicts; does not establish logged-in built-ins or skill-creator.
**Legibility-target:** for-orchestrator-synthesis

The control lists six built-ins and `file-long` lists seven. The new one is `cc-plugin-sec-default@builtin … enabled · required by your org` (`results/managed-file.txt:59`). The `init skills` lines are identical (`:13`, `:63`) and keep `dir:mixedskill`. The author's raw corpus comparison is byte-identical to the stored one (`cmp`).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/managed-file.txt:4-13`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt:53-63`, `F/S/results/managed-file.txt`

## Claim 11b: "one check took 1.3 to 2.0 seconds in the sandbox (three untraced runs …)"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:88`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers untraced sandbox time; does not establish time through `devcontainer exec`.
**Legibility-target:** for-author

Only one untraced run is stored: `untraced, no file, --control: exit 0 in 1463 ms` (`mod-check-cases.txt:12`). My five runs (E2) took 2650, 1336, 1233, 1166 and 1207 ms, so the range is wider both ways. Precise version: "about 1.2 to 2.7 s", or store the other two runs. The under-5-seconds hypothesis is unaffected.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:12`, `F/edge.out`

## Claim 12a: Design choice 1: verdict cells, prunings, survivors' table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:94-145`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers consistency of cells, prunings and "4 of 6 / 6 of 6", and candidate 4's guard claim; does not establish the rows marked I, or that managed *guards* (PreToolUse) work, since only a managed SessionStart hook ran.
**Legibility-target:** for-orchestrator-synthesis

- E4: the guard prints nothing for `python3 /tmp/x/plant.py` and `bash ./plant.sh`, tainted or not. That supports candidate 4's M, which no stored run showed.
- Each pruned row carries the ⚠ or ✗ named for it. Candidate 3's two `~` cells give 4 of 6.

**Evidence:** `F/guardprobe.out`, `runs/mod-gap-design-2026-12-22/results/managed-file.txt`

## Claim 12b: "Prior pruning grep: no matches found … (…; the hits concerned installs and repo splits)"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:92`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the grep's reported outcome; does not judge the relevance of the hits.
**Legibility-target:** for-author

The sentence says "no matches found" and then describes "the hits". There are a few hits for "plugin" and "root-owned" in those sections (paraphrased — no quote available because the matching lines are very long single-line entries). Precise version: "no relevant matches".

**Evidence:** `docs/decisions/036-cc-isolated-repo-split.md:90`, `docs/decisions/037-bare-host-copy-install.md:46`

## Claim 13: The one-line choices

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:147-150`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the short id being inert in the file, the drop-in working, the help-text quote as carried by the last doc, and `scripts/` reaching the image; does not establish which id older releases honour.
**Legibility-target:** for-orchestrator-synthesis

E1 reproduced `file-short` (all LOADED) and `file-dropin` (none). The last doc carries the quote "the id every release reads" (`research-2026-12-22-probe-rerun-2-1-354.md:188`).

**Evidence:** `F/S/results/managed-file.txt`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:188`, `devcontainer-config/install.sh:146`

## Claim 14: Design choice 2: table, prose, and what a refusal does in `main`

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:152-173`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the control flow and Q-455 [3]; "Fails closed ✓" for option b does not hold for the drift in 15b.
**Legibility-target:** for-orchestrator-synthesis

- `if ! probe_boundary "$ws"` (`cc-isolated.sh:997`) runs `init-firewall.sh` (`:1007`), then a bare `probe_boundary "$ws"` (`:1014`). Under `set -euo pipefail` (`:83`) that aborts before `claude` (`:1023`).
- Option d matches "`devcontainer up` on an already-running container skips postStartCommand" (`:994`).

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `devcontainer-config/cc-isolated.sh:984-1023`, `docs/working/questions-archive.md` (Q-455)

## Claim 15a: The exit table

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:185-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every listed case; does not cover states that are not listed (15b).
**Legibility-target:** for-orchestrator-synthesis

E1 gave the same exit code in every case. Apart from times, pids and scratch-path lengths, the outputs are the same.

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt`, `F/S/results/mod-check-cases.txt`

## Claim 15b: "Exit 0: both refused" / "Exit 3: it cannot tell … if the mod format changed, 'not loaded' would prove nothing"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:179-181`, also `:98` (C3), `:224`
**Type:** Error-handling / Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the no-argument mode, which is what a launch runs, when a mod loads but its marker write fails; does not establish that any real update will cause this. The build's `--control` step should catch it for the image's version.
**Legibility-target:** for-author

**The sketch can exit 0, "refused both planted mods", while both mods are loaded.** It sees a load only through a file the mod writes with `$.fs.write` (`cc-mod-check.sh.txt:21`, counted at `:32`). If the mod loads but that write fails, the count is 0. The session still ends normally, so `refused0` prints success (`:42`).

I ran the sketch with **no managed file** and one change, `fs.write` to `fs.writeRenamed`, standing in for an API rename in an update:

```
cc-mod-check: claude 2.1.354 (Claude Code) refused both planted mods
fsname: exit 0
```

- The debug log of that variant shows `hooks module cc-probe-m1@inline loaded (worker, environment 1, tier user)`, and the same for m2 (`F/edge/fsname.log`).
- `claude plugin validate` accepted the mod, so the step DOC relies on for a changed mod format does not cover a changed call.
- An unwritable marker path gave the same false exit 0 (`badpath`).
- The launch check is the exposed one. It runs without `--control` on a self-updated version, the case design choice 2 exists for.

What would make the claim true is evidence of refusal, or of the mod running, that does not depend on that one write. One example is the policy plugin's debug line `dir was not loaded`. Otherwise DOC should state this as a residual.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:17-46`, `F/edge.out`, `F/edge2.out`, `F/edge/fsname.log`

## Claim 15c: "the mods load about a second after it"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:183`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the gap between the liveness marker and the mod markers on this machine; does not establish it under heavier load.
**Legibility-target:** for-author

The order is right, and so is the conclusion that the hook alone is not enough. The size is off by about ten times: 0.03 to 0.05 s untraced and 0.06 to 0.09 s traced, three runs each. No stored output supports "a second". Precise version: "shortly after it (under 0.1 s here)".

**Evidence:** `F/edge.out`, `F/edge2.out`

## Claim 16: The `claude plugin validate` claims

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the good mod and the four named breakages; does not establish that validate notices a wrong API call inside a handler. It does not (15b).
**Legibility-target:** for-orchestrator-synthesis

E1: good exits 0; syntax, event, nofile and nomanifest each exit 1, as stored (`mod-check-cases.txt:29-33`).

**Evidence:** `runs/mod-gap-design-2026-12-22/results/mod-check-cases.txt:29-33`, `F/S/results/mod-check-cases.txt`

## Claim 17: The Dockerfile sketch and its bullets

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:200-216`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers quoting, JSON bytes, user order, placement and the unreadable-file case; does not establish a real image build (no Docker). "Fails closed" is subject to 15b, which the control step covers at build.
**Legibility-target:** for-orchestrator-synthesis

- The `printf` run under `sh` is byte-identical to `etc/long.json.txt` (E2, `cmp`).
- With an unreadable file the sketch exits 1, `LOADED 2 of 2` (E2).
- The guide confirms that Docker "reuses that cached layer on later rebuilds" (`guides/devcontainer-setup.md:413`). Editing the `RUN` text changes that layer.

**Evidence:** `F/edge.out`, `guides/devcontainer-setup.md:412-424`, `devcontainer-config/Dockerfile:379-411`, `devcontainer-config/Dockerfile:510-539`

## Claim 18: Pre-mortem: facts it relies on

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:218-227`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the config-hash rebuild, the message text and the linker's warning; story 3's mitigation covers an early exit, not the write-call drift in 15b.
**Legibility-target:** for-orchestrator-synthesis

A changed hash triggers `devcontainer up --remove-existing-container` (`cc-isolated.sh:989-992`), and a failed build aborts under `set -e`. The linker prints "exists and is not a symlink — leaving it alone" (`link-claude-home.sh:60`).

**Evidence:** `devcontainer-config/cc-isolated.sh:984-992`, `devcontainer-config/link-claude-home.sh:60`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:41-46`

## Claim 19: Build plan: paths, floor, never line, commit rules, tests

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:229-255`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the two floor lists, the never line, the decision-log refusal, the enforcement regex and the file size; does not run `floor` or the import walk, and does not address H1's GATE_CODE criterion (see Escalate).
**Legibility-target:** for-orchestrator-synthesis

- `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` (`dev-cycle-read.sh:1063`) matches none of the six paths.
- `docs/(decisions|human-author)/` is refused as a record (`:1017`).
- `Self-merge never: workflows/` (`docs/dev-cycle.md:11`).
- The enforcement regex names `Dockerfile` and `cc-isolated\.sh` (`live-verify-gate.sh:116`).
- `cc-isolated.sh` is 1040 lines.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1063`, `docs/dev-cycle.md:11`, `hooks/live-verify-gate.sh:116`, `docs/constraints.md:17-22`

## Claim 20: The Q-487 and Q-490 branch overlap

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:257-259`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers files changed at the current branch tips; does not establish that a later tip or a trial merge is clean.
**Legibility-target:** for-orchestrator-synthesis

- Q-487's branch changes `cc-exit-scan.sh`, `install.sh`, six files under `scripts/`, `skills/dev-cycle/SKILL.md` and four test files. `test/cc-isolated-functions.bats` has three hunks (`@@ -918`, `-925`, `-936`).
- Q-490's branch changes the guard, its bats file and `guides/bare-host-hook-wiring.md`, plus docs and runs.

**Evidence:** `git diff --name-only main...feat/git-exec-state-answer-filter`, `git diff --name-only main...fix/guard-taint-check-fail-closed`

## Claim 21a: Invariants, Prior art, and the testable Gotchas

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:269-284`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers temp HOME and config in the stored scripts, hooks running in phases where the option is in force, and the tracer's absolute-path check; does not audit every command the author ran.
**Legibility-target:** for-orchestrator-synthesis

The liveness hook ran in every phase with the option except `file-long-safe-mode` (E1). `etcredir` refuses a relative path: "TO must be absolute" (`etcredir.c.txt:102`).

**Evidence:** `F/S/results/managed-file.txt`, `runs/mod-gap-design-2026-12-22/tools/etcredir.c.txt:102`, `runs/mod-gap-design-2026-12-22/tools/managed-file.sh.txt:19-25`

## Claim 21b: The history notes (LD_PRELOAD shim tried first; first draft used the short id)

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:283`, `docs/working/research-2026-12-22-mod-gap-design.md:285`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the branch evidences these notes; no result rests on them.
**Legibility-target:** for-orchestrator-synthesis

Neither the shim nor the draft is stored in the branch (paraphrased — no quote available because the claim covers absence of files). The author's scratch directory has an `etcredir.so` and superseded `etc/` variants, which fits the notes but does not prove them.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/`

## Claim 22: The FP entries and S/H constraint references

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:281`, `docs/working/research-2026-12-22-mod-gap-design.md:287-292`, and S/H mentions throughout
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers FP-017, 120, 150, 162, 163 and H1, H2, H3, S1, S3, S8, S10 as cited; does not establish that the design meets each one (H2: 15b; H1: see Escalate).
**Legibility-target:** for-orchestrator-synthesis

FP-120 is `empty-observation-judged-ok…`, FP-162 `…probe-can-never-observe-a-pass`, and FP-163 `all-tests-relocate-the-subject…` (`docs/failure-patterns.md:262`, `:304-305`). S3 says "reuse ranks higher" (`docs/constraints.md:17`), and H2 says a launch refusal "names a way forward that keeps the sandbox" (`:6`).

**Evidence:** `docs/failure-patterns.md:159`, `docs/failure-patterns.md:262`, `docs/failure-patterns.md:292`, `docs/failure-patterns.md:304-305`, `docs/constraints.md:3-23`

## Claim 23: "For the dev cycle"

**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:294-301`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-474, Q-492, the short-id correction, the hooks-link gap and the three-script re-run; does not cover re-running `deny-file-*` or the 564-verdict test, for which DOC gives no steps.
**Legibility-target:** for-orchestrator-synthesis

- The re-run steps worked as written (E1): all three scripts exited 0 with the same results.
- Q-474's paste writes `{"allowManagedModsOnly": true}` at the top level. `file-toplevel` shows that is inert in the file too.
- The last doc does say "Use the short id" (`research-2026-12-22-probe-rerun-2-1-354.md:188`), and the brief's Motive repeats it (`:12`).

**Evidence:** `F/setup-run.out`, `docs/working/questions.md` (Q-474), `docs/working/watching.md` (Q-492), `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:186-190`, `docs/working/research-2026-12-15-mod-gap-probe.md:88`

## Claim 24a: cc-mod-check header: "0 as expected; … 3 cannot tell (no session, one that did not finish, dud mod)"

**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:8-9`, also `:5`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same root cause as 15b, so count it as one defect; covers a probe mod that passes validate but cannot write its marker.
**Legibility-target:** for-author

A dud mod of that kind exits 0, not 3 (`fsname: exit 0`, `badpath: exit 0`). The comment at `:34-36` is also too strong. It says `"Not loaded" is proof only if the session ran to its end`, but a finished session with no marker is still not proof.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:5-9`, `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:29-46`, `F/edge.out`

## Claim 24b: Headers of the other scripts

**Location:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-11`
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `managed-file.sh`, `managed-file-2.sh`, `mod-check-cases.sh` and `summarize.py`; only `managed-file-2.sh`'s header needs a change.
**Legibility-target:** for-author

- "The part above the line that sets E is managed-file.sh's, unchanged" is true for the code (`diff` is empty).
- The copied header no longer fits its own file. It says `usage: managed-file.sh SCRATCH` (`:10`). It also says "Phases named *-nofile use an empty stand-in directory" (`:8`), but its empty-directory phases are `envvar-dir-only`, `envvar-file-only` and `more-paths-empty`.
- The other three headers match what the scripts did in E1.

**Evidence:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:1-12`, `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:104-137`, `F/setup-run.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 15b** (`docs/working/research-2026-12-22-mod-gap-design.md:179-181`): the check exits 0, "refused both planted mods", when both mods loaded but their marker write failed. Validate does not catch it, and the launch check runs no control. Change how the check sees a load, or state the residual.
- **Claim 24a** (`runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:8-9`): same defect in the header; such a dud mod exits 0, not 3.

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-12-22-mod-gap-design.md:77`): hooks from a real user or project `settings.json` were not probed; add them to the inferred list.
- **Claim 11b** (`docs/working/research-2026-12-22-mod-gap-design.md:88`): only one of the three timings is stored; I measured 1.2 to 2.7 s.
- **Claim 12b** (`docs/working/research-2026-12-22-mod-gap-design.md:92`): "no matches" should be "no relevant matches".
- **Claim 15c** (`docs/working/research-2026-12-22-mod-gap-design.md:183`): the gap is under 0.1 s here, not about a second.
- **Claim 24b** (`runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:8-10`): the copied usage line and phase-naming line describe the other script.

### Unverifiable
- **Claim 21b** (`docs/working/research-2026-12-22-mod-gap-design.md:283-285`): would need the shim and first draft to be stored; nothing rests on them.

Hallucination log: no claim matched a logged pattern, and neither Incorrect verdict is a fabricated symbol, so there is no entry to add.

## Goal-Alignment Note

- **Success criterion:** a fact-check report in the skill's format, with the header line `**Commit:** <HEAD short SHA>` and one `## Claim N:` section for each slot below.
- **Answered:** all 24 slots. The three stored probe scripts were re-run in full and reproduced every stored verdict and exit code. The 564 verdicts were checked against the author's raw scratch output, not re-run. The `deny-file-*` results were read, not re-run.
- **Out of scope:** a real image build, `devcontainer exec`, a logged-in session, synced plugins and dev-mods (no Docker, no live model), and whether the design is the right one.
- **Escalate:**
  1. 15b/24a is a behavioural defect in the sketch that unit 1 will ship, and it affects the launch check most.
  2. H1's success line asks that "a new gate or reviewer path is added to GATE_CODE in `scripts/lib/dev-cycle-read.sh`" (`docs/constraints.md:4`). The build plan adds a gate script but does not say whether this applies. If it does, unit 1 touches `scripts/lib/`, which the self-merge floor refuses, so "both units can be self-merge" would no longer hold. This needs a judgment, not a fact-check.
  3. I read the branch's rubric early (see the caveat at the top).
