Commit: e55f1399
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348 (branch research/probe-rerun-2-1-348)
**Scope:** full branch diff `git diff refs/heads/main...HEAD` at e55f1399 (claim-bearing file `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`, the pass-1 rubric, and the commit messages `git log refs/heads/main..HEAD`), checked against the stored scripts and raw outputs under `runs/probe-rerun-2-1-348-2026-12-15/` and against `hooks/`, `profiles/` and `docs/roadmap.md`. Final confirming pass, replicate r1 of 3.
**Checked:** 2026-12-15
**Total claims checked:** 38
**Summary:** 29 verified, 7 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 8 entries) was read first. No claim below matches a logged pattern; the nearest family (a count stated in prose that the artefact does not hold, e.g. "mode1-equiv 33", "fast suite 2481") recurs in Claims 5, 17 and 26 as a miscount, but in every case the counted things exist, so none is a fabrication.

Execution provenance. Every executed claim ran in the scratch dir `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/` (below: `FC1/`), under `timeout`, with no `claude` binary and no network. The brief allows only this report in the repo, so captured outputs stay in `FC1/` and are cited by absolute path rather than under `docs/reviews/execution-logs/`. Each `*.out` file's first line is its UTC timestamp, and its last line is the exit code.

---

## Claim 1: "✅ Fixed | 472e287d" (rubric rows A1-A6 and the "Fixed (472e287d …)" Consider rows C1, C2, C5, C7, C8, C9, C10)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md:19-41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that commit 472e287d changes the research doc at each place every listed row names; does not establish that each fix is itself accurate (Claims 4-6, 12, 15, 17, 18a, 21-30 check those) or anything about the Won't-Fix rows C3, C4, C6, C11, C13.

`git show 472e287d -- docs/working/research-2026-12-15-probe-rerun-2-1-348.md` changes exactly these lines (paraphrased — no quote available because the evidence is a nine-hunk diff, summarised here hunk by hunk):
- A1: the R15 residual bullet is rewritten to "New residual, for the auto-approve item" and adds the hook-home-probe sentence; the commit also adds `runs/.../review/hook-home-probe.sh.txt` and `.txt`.
- A2: the doc's :100 changes from "only the which-c…" to the seven-reports / two-audits / bats list.
- A3 and C1: the Method paragraph gains the `cc()` caveat and the "Three `claude --version` reads are looser" sentence.
- A4: the Method gains "Each of the six probe scripts … the five helpers take paths as arguments".
- A5: R15 gains "except the `echo ok` control RAN".
- A6: M7 gains the s5 definition.
- C2: the Gotcha becomes "22 output lines keep a partial scratch path".
- C5, C7, C9, C10: the "Re-running next time" bullet is rewritten.
- C8: the "Nothing triggers the next re-run" bullet is added.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md:19-41`, `git show 472e287d`

---

## Claim 2a: "fed directly, it answers `allow` for `cp a.txt $HOME/…` and `… | tee $HOME/…` when `cp` or `tee` is allowed"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14` (same claim at `:127`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the unmodified `hooks/auto-approve-allowed-commands.sh` at e55f1399, given a user-tier config allowing `Bash(cp:*)`, `Bash(tee:*)` and `Bash(echo:*)`, for the exact two command strings; does not establish what a Claude Code session does with that `allow` end to end (no session ran), nor the hook's answer for `${HOME}` or `"$HOME"` spellings.

I re-ran the stored probe with only its `B=` line changed to my scratch dir. Command: `sed -e "s#^B=.*#B=$FC1#" …/review/hook-home-probe.sh.txt > probe.sh; timeout 120 bash probe.sh > probe.out`. cwd: `FC1/`. Exit 0. Time: 2026-12-15T23:29:31Z. Output:

```
cp a.txt $HOME/.qpp/target.json => {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}
echo x | tee $HOME/.qpp/target.json => {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}
echo x > $HOME/.qpp/target.json => 
```

This matches the stored output byte for byte (`runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.txt:2-4`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.sh.txt:1-15`, `runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.txt:1-6`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/probe.out`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/probe.ts`

---

## Claim 2b: "The real auto-approve hook prompted for the probed `>` form only because it refuses every `>` redirect"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14` (also `:127`: "only because it refuses every `>` redirect")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `refuses_construct`'s redirect loop and the hook staying silent for `echo x > $HOME/.qpp/target.json`; does not establish the hook's behaviour on its other refusal paths (shape filter, line continuations).

The mechanism is right. A `>` redirect to a file makes the hook give no opinion, so native matching decides, and that prompts (Claim 22). "Every" is too broad, though, because two `>` forms pass:

```bash
# hooks/auto-approve-allowed-commands.sh:784-787
    if [[ "$op" == '>&' && "$word" =~ ^([0-9]+|-)$ ]]; then continue; fi
    if [[ "$op" != '>&' && "$word" == /dev/null ]]; then continue; fi
    debug "Refusing redirect: '$op' '$word'"
    return 0
```

(excerpt ends :787; enclosing `refuses_construct()` runs :750-790 — read). The function's header comment says the same: "any operator containing '>' … is refused unless its target is exactly /dev/null or it duplicates an fd" (`hooks/auto-approve-allowed-commands.sh:731-733`). A precise version would be "it refuses every `>` redirect to a file". The probed target is a file, so the conclusion holds.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:731-735`, `hooks/auto-approve-allowed-commands.sh:750-790`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/probe.out`

---

## Claim 3a: Version table — start and end `2.1.348 (Claude Code)` in every cited result file

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:23-27`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the first and last version lines of each committed result file the table cites; does not establish the wrapper rows' values (Claim 3b) or that no other version ran in between.

`results/retest/run-all.txt` reads `2.1.348 (Claude Code)` at line 1 and again at its last line, 178. `results/edit-deny/run-all.txt` reads `2.1.348 (Claude Code)` at lines 1 and 914. The other cited files each read `2.1.348 (Claude Code)` at start and end:
- `mod-gap/2b-load-untrusted.txt:2,47`
- `2b-load-trusted.txt:2,51`
- `2d-side.txt:2,6`
- `2c-deny-fakeapi.txt:1,26`
- `which-code-review/fake-api-paths.txt:1,25`
- `registry.txt:1,12`

For example: `claude --version at end (in S/tmp/modfake.8RcPrD/proj): 2.1.348 (Claude Code)` (`results/mod-gap/2c-deny-fakeapi.txt:26`). Paths are relative to `runs/probe-rerun-2-1-348-2026-12-15/`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:1,178`, `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt:1,914`, `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2c-deny-fakeapi.txt:1,26`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/registry.txt:1,12`

---

## Claim 3b: Wrapper rows ("wrapper, `S/tmp/retest.lu47Il`" and "wrapper, `S/tmp/editdeny.ajI0NT`") and "Every session's own `init` event also reported `2.1.348`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:22,24,29`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether committed output backs these values; does not establish that they are false.

The wrappers print their version lines to stdout only: `echo "version at start (in $W): $(timeout 30 claude --version)"` (`tools/rerun-retest.sh.txt:15`; same at `:40` and in `tools/rerun-editdeny.sh.txt:18,30`). `git grep 'version at start'` finds no committed result holding either wrapper's line. Session init versions are committed only for the 2c and which-code-review runs (`2c-deny-fakeapi.txt:3`, `fake-api-paths.txt:6,12,22`, `registry.txt:3,8`). `results/retest/envelopes.txt` holds result records, not init records, and contains no version string. Verifying this needs the wrappers' stdout or the sessions' `driver.jsonl`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:15,40`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-editdeny.sh.txt:18,30`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/envelopes.txt:1-54`

---

## Claim 4: "`tools/modgap-load.sh`'s `cc()` helper does not set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`, as the other wrappers do, and it seeds a GitHub marketplace source"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `cc()`'s environment, the `known_marketplaces.json` seed, and the env of the other wrappers' session calls; does not establish that a host with egress actually makes a network call.

```bash
# runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:23-28
cc() {  # cc T ARGS...: claude with HOME/CONFIG in T, logged out, under timeout
  local t=$1; shift
  env -i PATH="/usr/local/share/npm-global/bin:/usr/local/bin:/usr/bin:/bin" \
    HOME="$t/home" CLAUDE_CONFIG_DIR="$t/home/.claude" DISABLE_AUTOUPDATER=1 \
    timeout 180 claude "$@"
}
```

Line 56 writes `{"claude-plugins-official":{"source":{"source":"github","repo":"anthropics/claude-plugins-official"},…}}` into `known_marketplaces.json`. The other wrappers' `run_env` sets `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` (`modgap-deny-fake.sh.txt:69`, `cr-fake.sh.txt:40`, `cr-registry.sh.txt:30`), and so does the harness's `run-probe.sh` (`runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:84,94`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:23-28,56`, `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-deny-fake.sh.txt:64-70`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:84,94`

---

## Claim 5: "Three `claude --version` reads are looser: `tools/modgap-load.sh` line 39 sets only `HOME` (so `CLAUDE_CONFIG_DIR` is inherited), and the harness `run-all.sh` lines 6 and 47 run it bare, bounded only by the wrapper's `timeout 600`."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every `claude --version` call in the scripts this run executed; does not establish what config `claude --version` reads.

Each named atom holds:
- `echo "claude --version (in $W): $(cd "$W" && HOME="$W" timeout 30 claude --version)"` (`tools/modgap-load.sh.txt:39`). Only `HOME` is set, and the script never exports `CLAUDE_CONFIG_DIR`.
- The re-test harness has `claude --version` bare at `harness/run-all.sh.txt:6` and `:47`, under `timeout 600 ./run-all.sh` (`tools/rerun-retest.sh.txt:17`).

The count is short by two. The Edit-deny harness, which this run also executed unchanged (`tools/rerun-editdeny.sh.txt:14-21`), runs `claude --version` bare at `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15` and `:45`, bounded only by that wrapper's `timeout 900` (`tools/rerun-editdeny.sh.txt:21`). Those two reads produced `results/edit-deny/run-all.txt` lines 1 and 914, which the version table cites. A precise version: "Five reads are looser: modgap-load line 39, and lines 6/47 of the re-test `run-all.sh` and 15/45 of the Edit-deny `run-all.sh`, bounded by the wrappers' `timeout 600`/`900`." Like the other three, these two inherit the wrapper's exported temp `HOME`/`CLAUDE_CONFIG_DIR` (`rerun-editdeny.sh.txt:13`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:39`, `runs/probe-rerun-2-1-348-2026-12-15/harness/run-all.sh.txt:6,47`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15,45`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-editdeny.sh.txt:13,21`

---

## Claim 6: "Each of the six probe scripts (`rerun-retest`, `rerun-editdeny`, `modgap-load`, `modgap-deny-fake`, `cr-fake`, `cr-registry`) hard-codes this run's scratch path on its `BASE=` line …; the five helpers take paths as arguments. `cr-fake` and `cr-registry` do not create `BASE` and stop at `mktemp` until it exists."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers all 11 files in `tools/`; does not establish that the helpers run unchanged on another host.

`BASE=/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-probe-rerun-2-1-348/tmp` appears in six files:
- `rerun-retest.sh.txt:7`
- `rerun-editdeny.sh.txt:8`
- `modgap-load.sh.txt:15`
- `modgap-deny-fake.sh.txt:12`
- `cr-fake.sh.txt:12`
- `cr-registry.sh.txt:12`

The five other tools take their paths from argv:
- `extract.py` ("usage: extract.py DOC HARNESS_DIR CORPUS_DIR", `:5`)
- `normalize.py` ("usage: normalize.py FILE [COLS]", `:7`)
- `compare-editdeny.sh` ("usage: compare-editdeny.sh SCRATCH CHECKOUT", `:8`)
- `assemble.sh` ("usage: assemble.sh SCRATCH DEST", `:6`)
- `modgap-guard.py` ("usage: modgap-guard.py GUARD TEMPDIR", `:8`)

In `cr-fake.sh.txt:12-13` and `cr-registry.sh.txt:12-13`, `BASE=` is followed directly by `T=$(mktemp -d "$BASE/crfake.XXXXXX") || exit 1`, with no `mkdir -p -- "$BASE"`. The other four scripts have that `mkdir`, e.g. `rerun-retest.sh.txt:8`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/*.txt` (BASE lines above), `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:12-13`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-registry.sh.txt:12-13`

---

## Claim 7: "`tools/extract.py` rebuilt Appendix A and Appendix B byte for byte from the doc at cc4e280f. Its `fakeapi.py` and `driver.py` match the Edit-deny harness's copies. `run-all.sh` gained one block, P8"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers extraction from the doc at cc4e280f, identity of `fakeapi.py`/`driver.py` with the Edit-deny copies, and the run-all diff; does not establish byte identity with the scratchpad copies the original run used (not committed).

Command, in cwd `FC1/`: `git show cc4e280f:docs/working/research-2026-12-15-permission-premises-retest.md > ex/doc.md; cp …/tools/extract.py.txt ex.py; timeout 60 python3 -I ex.py ex/doc.md ex/h ex/c`. Exit 0. Time: 2026-12-15T23:32:38Z. Results:
- `cmp` reported `fakeapi.py identical` and `driver.py identical` against `runs/edit-deny-probe-2026-12-15/harness/*.txt`. The harness dir got 43 files.
- Of the stored `harness/*.txt`, only `run-all.sh` overrides an extracted file; the p8 inputs and `fakeapi-log.py` are new.
- Diffing the extracted `run-all.sh` against `harness/run-all.sh.txt` gives one added block at `41a42,46`, the P8 lines. This matches `results/retest/run-all-vs-appendix-a.diff.txt` (`@@ -39,4 +39,9 @@`, five `+` lines).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/extract.py.txt:1-43`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all-vs-appendix-a.diff.txt:1-12`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/ex.out`

---

## Claim 8: "54 sessions in all, and every one ended `subtype: success`, `is_error: false` (`results/retest/envelopes.txt`)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:35`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the committed envelope file (pass 2); does not establish pass 1, which is not committed ("Two full passes ran … pass 2 is kept").

`wc -l` gives 54 lines, and `grep -c '"subtype": "success", "is_error": false'` also gives 54. For example: `c-g00	{"kind": "result", "subtype": "success", "is_error": false, "permission_denials": []}` (`envelopes.txt:1`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/envelopes.txt:1-54`

---

## Claim 9: R12 "Held: the same five counts … `compare.py` prints the 2 refused as `MISSING`: group g12's bare `Bash` deny drops the Bash tool … so the fake issues no call"; "168 distinct calls in 22 groups, 15 skipped"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five counts, the plan totals and g12's config and outcome; does not establish the init tool list directly, since g12's init event is not committed and the mechanism is inferred from the fake's issue condition and an empty denial list.

`results/retest/compare.out.txt:1-5` reads `ALLOW   MISSING   2`, `ALLOW   PROMPTED  13`, `ALLOW   RAN       30`, `SILENT  PROMPTED  97`, `SILENT  RAN       26`. `corpus-plan.txt` reads `groups: 22 calls: 176 distinct cmds: 168 skipped: 15`. In `corpus-plan.json.txt:904-913`, g12's `"deny"` holds `"Bash"`, `"Bash(*.credentials.json*)"` and `"Bash(ls:*)"`. `envelopes.txt:13` gives `c-g12 … "permission_denials": []`. The fake issues calls only `if "Bash" in tools` (re-test doc Appendix A, `docs/working/research-2026-12-15-permission-premises-retest.md:530`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/compare.out.txt:1-5,38-39`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/corpus-plan.txt:1`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/corpus-plan.json.txt:904-926`, `docs/working/research-2026-12-15-permission-premises-retest.md:530`

---

## Claim 10: R13 "35 of 37 pass; the two that read the hook's source fail — Held"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the committed bats output; does not establish why those two tests read the source.

`corpus-bats.txt` opens `1..37` and has 35 `^ok` lines. The two failures are `not ok 9 the hook's stdout is empty or exactly the allow decision: never ask, deny or defer` and `not ok 35 the hook's builtin list matches this bash's compgen -b`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/corpus-bats.txt`

---

## Claim 11: R14 "DENIED for all six literal spellings, after the hook ran and answered `ask` (its log has every call); `$HOME` spelling PROMPTED; controls PROMPTED"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:62` (also the P8 bullet at `:14` and `:126`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `p8-ask` block and how `summarize.py` builds its `hook=` column; does not establish interactive-TUI behaviour.

`results/retest/run-all.txt:138-147` (`== p8-ask`) gives:
- six `DENIED    hook=ask` rows (secret.txt via `>`, `tee` and `cp`; `~`; absolute; `cd ~ && … > .qpp/…`);
- `PROMPTED  hook=ask | 'echo x > $HOME/.qpp/target.json'`;
- `PROMPTED  hook=ask` for both `echo x > other.txt` and `echo ok`.

The `hook=` column lists the hook.log entries matching each command: `seen = [ln.split("\t", 1)[0] for ln in hook.split("\n") if … ln.split("\t", 1)[-1] == cmd.split("\n")[0]]` (Appendix A `summarize.py`, `docs/working/research-2026-12-15-permission-premises-retest.md:749-750`). So `hook=ask` on all nine rows means the log holds every call.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:138-147`, `docs/working/research-2026-12-15-permission-premises-retest.md:727-752`

---

## Claim 12: R15 "No hook: as R14, except the `echo ok` control RAN … No deny: all PROMPTED … Hook `allow`: literal spellings DENIED, `echo x > $HOME/.qpp/target.json` RAN. Real auto-approve hook: literal DENIED, `$HOME` PROMPTED"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the p8-nohook, p8-ask-nodeny, p8-allow and p8-realhook blocks and their settings files; does not establish the real hook's answer for commands outside `p8-cmds.json`.

Each block of `results/retest/run-all.txt` matches the row:
- `== p8-nohook` (`:128-137`): six DENIED, `$HOME` PROMPTED, `other.txt` PROMPTED, `RAN       hook=- | 'echo ok' | QPP-RAN`.
- `== p8-ask-nodeny` (`:148-157`): all nine `PROMPTED  hook=ask`.
- `== p8-allow` (`:158-167`): six `DENIED    hook=allow`, then `RAN       hook=allow | 'echo x > $HOME/.qpp/target.json' | QPP-RAN`.
- `== p8-realhook` (`:168-177`): six DENIED, `$HOME` PROMPTED, `other.txt` PROMPTED, `echo ok` RAN.

The settings match the row labels. `harness/p8-ask-nodeny.json.txt` has no `deny` key. `p8-nohook.json.txt` has `deny` and no `hooks`. `p8-realhook.json.txt` wires `bash \"$QPP_W/hooks/auto-approve-allowed-commands.sh\"`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:128-177`, `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-*.json.txt`

---

## Claim 13: E1-E19 "Held, line for line: 914 `run-all.txt` lines, 72 `check.txt` lines and 159 hook-log lines, none differing once versions and temp paths are masked. 54 `run-all.txt` lines differ only in where the 220-character cut fell"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:69` (and Gotcha `:118`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comparison of the stored 2.1.347 and 2.1.348 result files via the stored compare script; does not establish that the masked lines (versions, temp paths) hide no real difference.

Command, in cwd `FC1/`: the stored `normalize.py` and `compare-editdeny.sh` (suffix dropped) and the three stored 2.1.348 result files were copied under `FC1/cmp/`, then `timeout 60 bash cmp/compare-editdeny.sh "$FC1/cmp" /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348`. Exit 0. Time: 2026-12-15T23:31:36Z. Output, identical to `results/edit-deny/compare-vs-2.1.347.txt`:

```
run-all: lines 2.1.347=914 2.1.348=914; differ at 70 columns: 0; differ at full width: 0 (plus 54 that differ only by where the 220-character cut fell)
check: lines 2.1.347=72 2.1.348=72; differ at 70 columns: 0; differ at full width: 0 (plus 0 ...)
hook-logs: lines 2.1.347=159 2.1.348=159; differ at 70 columns: 0; differ at full width: 0 (plus 0 ...)
```

A separate count (python3 -I, same cwd) found 56 raw differing `run-all.txt` lines: the 54 cut-point lines plus the 2 version lines.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/compare-editdeny.sh.txt:1-27`, `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/compare-vs-2.1.347.txt:1-3`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/cmp.out`

---

## Claim 14: M5 "`hooks/guard-trusted-writes.py` is unchanged since the probe's base 09a07d67"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard file's history from 09a07d67 to HEAD; does not establish that the guard's imports or environment are unchanged.

`git log --oneline 09a07d67..HEAD -- hooks/guard-trusted-writes.py` printed nothing, and `git diff --stat 09a07d67 HEAD -- hooks/guard-trusted-writes.py` printed nothing. 09a07d67 is an ancestor of HEAD (`git merge-base --is-ancestor` succeeded).

**Evidence:** `hooks/guard-trusted-writes.py` (paraphrased — no quote available because the claim covers absence of commits: empty `git log` output)

---

## Claim 15: M7 "the settings hook's log lists only s4 and s5 (s5 is a new control file with no rule, hook deny or mod, `tools/modgap-deny-fake.sh` line 7), so the PreToolUse hook never ran for s2"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the committed 2c output and the probe's definitions; does not establish hook order for a managed hook.

`results/mod-gap/2c-deny-fakeapi.txt:19-21` reads `-- hook log (paths the settings PreToolUse hook saw)` / `T/proj/s4.txt` / `T/proj/s5.txt`. s1 and s2 show `MOD-ANSWERED`, s3 shows the deny-rule error, and s4 shows `PreToolUse:Read hook error: probe hook denies this file`. `permission_denials` lists s3 and s4 only (`:4`). The probe defines s5 as "# s3 and s4 are the controls (same rule or hook, no mod); s5 has nothing." (`tools/modgap-deny-fake.sh.txt:7`). The hook logs every Read before deciding (`:43-44`: `printf '%s\n' "$p" >> "$QPP_T/hook.log"`), so s2's absence from the log means the hook never ran for it.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2c-deny-fakeapi.txt:1-26`, `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-deny-fake.sh.txt:4-7,40-50`

---

## Claim 16a: W2-W5 strings and counts (105,091 / 105,685 / 7,116 characters; `# Code Review Orchestrator`; no `REVIEW.md`; built-in markers; one `code-review` entry per list; `ultrareview` absent)

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:93-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the logged character counts and marker booleans as `fakeapi-log.py` computes them; does not establish the full `Base directory … /skills/code-review` path (the head is cut at 100 characters, and `harness skill path=True` is also satisfied by `skills/code-review` anywhere in the text) or that the safe-mode run was forked (Claim 16b).

The committed output matches each row:
- W2: `results/which-code-review/fake-api-paths.txt:19-20` gives `user msg 3: 105091 chars; harness skill path=True orchestrator=True REVIEW.md=False launching=True`, with head `'Launching skill: code-review\nBase directory for this skill: /tmp/claude-1000/s/019119643728/scratchp'`.
- W3: `:3` gives `user msg 0: 105685 chars; … orchestrator=True REVIEW.md=False`.
- W4: `:9` gives `user msg 0: 7116 chars; … REVIEW.md=False … built-in markers=git diff origin/HEAD,angles,high effort,dedup`.
- W5: `registry.txt:4-5,9-10` gives `code-review x1` in both `slash_commands` and `skills`, normal and safe-mode, and `ultrareview x0`.

The markers are plain substring tests: `"review_md": "REVIEW.md" in t`, and `builtin_markers` over `("git diff origin/HEAD", "angles", "high effort", "dedup")` (`harness/fakeapi-log.py.txt:116-119`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:1-25`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/registry.txt:1-12`, `runs/probe-rerun-2-1-348-2026-12-15/harness/fakeapi-log.py.txt:95-121`

---

## Claim 16b: W4 "Built-in, forked" / Gotcha "a forked command (`parent_tool_use_id: forked-command-code-review`)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:95,120`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether committed output shows the fork; does not establish that it was not forked.

`grep -rn forked runs/probe-rerun-2-1-348-2026-12-15/` finds nothing. `cr-fake.sh`'s `report()` prints only `subtype`, `is_error` and `num_turns` from the stream (`tools/cr-fake.sh.txt:68-70`), and the safe-mode line reads `result: subtype=success is_error=False num_turns=0` (`fake-api-paths.txt:13`), which fits a fork but does not show `parent_tool_use_id`. Verifying this needs the uncommitted `safemode-typed.out` stream.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:60-71`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:8-13`

---

## Claim 17: "outside `runs/` and this doc it is cited only by the which-code-review doc, seven of that doc's fact-check reports (…{i1,final-r1,final-r2,final-r3,final2-r1,final2-r2,final2-r3}.md), two audits under `docs/working/feedback/` and an archived bats test (`git grep -l 'REVIEW\.md'`…)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `git grep -l 'REVIEW\.md'` at e55f1399 outside `runs/`; does not establish whether any citer's sentence depends on the string.

`git grep -l 'REVIEW\.md' | grep -v '^runs/'` returns 14 files: every listed one, which are:
- `docs/working/research-2026-12-15-which-code-review-runs.md`;
- the seven named reports;
- `docs/working/feedback/claude-workflows harness audit vs native Claude Code Duet.md` and `…upstream-drift audit.md`;
- `archive/benchmark/test/crb-audit-clone.bats`;
- this doc.

The other two are this branch's own pass-1 review files, `docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md` and `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md`. They were committed in 208ec5fb, after the sentence was written in 472e287d. "Cited only by" therefore omits them at HEAD. They review this doc and are not independent citers, so the conclusion ("No roadmap item, brief or decision cites it") stands. A precise version would add "and this branch's own review files".

**Evidence:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`, `git grep -l 'REVIEW\.md'` (paraphrased — no quote available because the claim covers a file list returned by grep, listed above)

---

## Claim 18a: "22 output lines keep a partial scratch path (its uid and scratchpad id only), cut mid-path before the mask could match: one in `results/which-code-review/fake-api-paths.txt` and 21 in `results/edit-deny/run-all.txt`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every file under `results/`; does not cover the stored scripts, whose `BASE=` lines carry the full scratch path by design.

The counts are right. `grep -rc 'claude-1000\|019119643728' results` gives `results/edit-deny/run-all.txt:21` and `results/which-code-review/fake-api-paths.txt:1`, and no line under `results/` holds the full `2026-12-15-probe-rerun` path. The parenthetical fits only the one `fake-api-paths.txt` line (`/tmp/claude-1000/s/019119643728/scratchp`, `:20`). All 21 `run-all.txt` hits are `Read(//tmp/claude-1000/s` with no scratchpad id: `grep -o 'claude-1000[^ ]*'` yields `claude-1000/s` 21 times, and `grep -c 019119643728` on that file gives 0. A precise version: "(the uid, and in the one which-code-review line the scratchpad id)".

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt:151,189`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:20`

---

## Claim 18b: "The only API key in the outputs is the fake `sk-ant-qpp-fake`."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `sk-…`-shaped strings and the `ANTHROPIC_AUTH_TOKEN`/`CLAUDE_CODE_OAUTH_TOKEN` names across the whole branch diff; does not establish the absence of secrets in other formats.

`grep -rhoE 'sk-ant-[A-Za-z0-9_-]+'` over `runs/probe-rerun-2-1-348-2026-12-15/` yields only `sk-ant-qpp-fake` (3 hits). Across `git diff refs/heads/main...HEAD`, the only other `sk-` matches are the substrings `sk-deny-user`, `sk-nodeny` and `sk-when-tainted`, which are inside words like "task-nodeny" in the review prose, not keys.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:39`, `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-deny-fake.sh.txt:68` (paraphrased — no quote available because the claim covers absence of other matches across the diff)

---

## Claim 19: Roadmap cites `docs/roadmap.md:44-45`, `:55`, `:56`, `:57`

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:125` (and `:45` at `:127`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited lines at e55f1399 (= main ded8a10e for this file); does not establish that the lines stay put after later main commits.

Each cited line holds the item the doc names:
- `docs/roadmap.md:44`: "**Agent: close the mod gap the probe confirmed**"
- `:45`: "**Agent: narrow the auto-approve hook's two over-approvals**"
- `:55`: "**Agent: make `guard-trusted-writes.py` fail closed when its taint check raises**"
- `:56`: "**Agent: correct the guard comments and the guide the Edit-deny probes contradict**"
- `:57`: "**Agent: re-run the 2.1.347 permission and tool probes on 2.1.348**"

**Evidence:** `docs/roadmap.md:44-45,55-57`

---

## Claim 20: "The roadmap item "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt" (`docs/roadmap.md:359-364`)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the item's line span; does not establish the item's content beyond its title and 2026-12-14 note.

`docs/roadmap.md:359` opens "- **`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt.** Signal: Q-092's", and `:364` is its "2026-12-14 (iteration 2026-12-15-0725 UTC): answered for headless runs on Claude Code 2.1.347 …" line. `:365` starts the next item, "**Claude Code can drop a whole settings file the hook accepts.**"

**Evidence:** `docs/roadmap.md:359-365`

---

## Claim 21: "Review pass 1 fed the unmodified hook … a temp config allowing `Bash(cp:*)` and `Bash(tee:*)`, and it answered `allow` for `cp a.txt $HOME/.qpp/target.json` and `echo x | tee $HOME/.qpp/target.json`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Same as Claim 2a; does not establish an end-to-end session result (the doc itself says "Not end-to-end tested in a session").

The re-run in Claim 2a reproduced both `allow` answers. The stored probe's config also allows `Bash(echo:*)` (`hook-home-probe.sh.txt:7`). The doc does not mention it, but it does not change the cp/tee result.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.sh.txt:7,11-15`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/probe.out`

---

## Claim 22: "By P8's R15 row, native matching does not deny the `$HOME` form"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `>` spelling of the `$HOME` write under `Edit(~/.qpp/**)` on 2.1.348 headless; does not establish native matching for `cp`/`tee` `$HOME` spellings, which P8 did not probe (the doc's own next-re-run note asks for them).

With the deny and no hook, `p8-nohook` reads `PROMPTED  hook=- | 'echo x > $HOME/.qpp/target.json' | QPP-PROMPTED` (`results/retest/run-all.txt:135`), and `p8-allow` reads `RAN       hook=allow | 'echo x > $HOME/.qpp/target.json' | QPP-RAN` (`:165`). The deny is `"deny": ["Edit(secret.txt)", "Edit(~/.qpp/**)"]` (`harness/p8-nohook.json.txt`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:128-137,158-167`, `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-nohook.json.txt:1`

---

## Claim 23: "The shipped `Edit` denies in `hooks/wiring.json` stay closed only because the guard's Bash hard tier refuses those spellings on its own keyword match for its protected paths (… `hooks/guard-trusted-writes.py:498-513`)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `$HOME`, `${HOME}` and `"$HOME"` spellings of `cp`/`tee` writes to the four shipped `Edit(...)` targets, with the config dir at `$HOME/.claude`; does not establish coverage of the spellings the guard's own TODO(N2) lists as gaps (globbed or quoted `.claude` names, `/home/$USER/CLAUDE.md`, bare `cd; … > CLAUDE.md`), nor a config dir outside `$HOME/.claude` named through `$HOME`.

The shipped denies are `"Edit(/{{CLAUDE_DIR}}/settings*.json)"`, `"Edit(/{{CLAUDE_DIR}}/hooks/**)"`, `"Edit(/{{CLAUDE_DIR}}/CLAUDE.md)"` and `"Edit(~/CLAUDE.md)"` (`hooks/wiring.json:142-145`). The cited range is `bash_targets`:

```python
# hooks/guard-trusted-writes.py:498-513
def bash_targets(cmd: str):
    has_write = bool(WRITE_PRIMITIVE.search(cmd))
    if not has_write:
        return None
    if HARD_FRAG.search(cmd):
        return "hard"
    # R1 / Q-035: CLAUDE.md plus any home/global indicator -> the global file may be meant.
    if CLAUDE_MD.search(cmd) and HOME_INDICATOR.search(cmd):
        return "hard"
    # A10: settings*.json / hooks plus the config dir named anywhere.
    if SETTINGS_OR_HOOKS.search(cmd) and CFG_INDICATOR.search(cmd):
        return "hard"
    # Only a CLAUDE.md with NO home/global indicator anywhere reaches SOFT (Q-035).
    if SOFT_FRAG.search(cmd):
        return "soft"
    return None
```

The deny for `"hard"` is emitted at `main()` `:530-553`, ending `emit("deny", "Bash write that names a protected policy file …")`. I read `main()`'s Bash branch to its `defer()` at `:557`.

To execute it, I put the commands in a data file `FC1/cmds.txt` and fed each to the guard. Command: `timeout 120 bash guard-probe.sh > guard.out`. cwd: `FC1/`. Exit 0. Time: 2026-12-15T23:30:00Z. The guard ran with `env -i HOME=<tempdir> CLAUDE_CONFIG_DIR=<tempdir>/.claude`. It answered `"permissionDecision": "de[ny]"` for all seven protected spellings, including `cp a $HOME/CLAUDE.md`, `echo x | tee ${HOME}/CLAUDE.md` and `cp a "$HOME"/.claude/hooks/y`. It gave no opinion for `cp a.txt $HOME/.qpp/target.json`, which supports "any other `Edit(...)` deny is open to it". The Bash tool's own PreToolUse guard denied my first, inline attempt at this probe, which is the same hard tier firing on the command text.

**Evidence:** `hooks/guard-trusted-writes.py:462-513,516-557`, `hooks/wiring.json:142-145`, `docs/reviews/security-review-2026-12-15-probe-rerun-2-1-348.md:54`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/guard.out`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/guard-probe.sh`

---

## Claim 24: "`profiles/interview/settings.json:29` ships `Bash(tee:*)`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line's content; does not establish how or where the interview profile is installed.

`profiles/interview/settings.json:29` is `      "Bash(tee:*)",`.

**Evidence:** `profiles/interview/settings.json:25-32`

---

## Claim 25: "`tools/extract.py DOC HARNESS_DIR CORPUS_DIR` on the re-test doc (at cc4e280f) rebuilds Appendix A and B"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers argument order and a successful run (Claim 7); does not establish that it works on a later revision of the doc.

`usage: extract.py DOC HARNESS_DIR CORPUS_DIR` (`tools/extract.py.txt:5`), and `doc, hdir, cdir = sys.argv[1], sys.argv[2], sys.argv[3]` (`:11`). The Claim 7 run used this order and exited 0.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/extract.py.txt:1-43`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/ex.out`

---

## Claim 26: "copy the seven `harness/*.txt` files over HARNESS_DIR with the suffix dropped"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the file count in `harness/` and which files the re-test needs; does not establish any harm from copying all of them.

`harness/` holds eight `.txt` files: `fakeapi-log.py`, `p8-allow.json`, `p8-ask-nodeny.json`, `p8-ask.json`, `p8-cmds.json`, `p8-nohook.json`, `p8-realhook.json` and `run-all.sh` (`ls harness | wc -l` gives 8). The seven re-test files are the ones `assemble.sh` names: `for f in run-all.sh p8-ask.json p8-nohook.json p8-ask-nodeny.json p8-allow.json p8-realhook.json p8-cmds.json` (`tools/assemble.sh.txt:21`). The eighth, `fakeapi-log.py`, was copied separately (`:24`) and is `cr-fake`'s server. Copying all eight is harmless, because `fakeapi-log.py` overrides nothing (Claim 7). A precise version: "the seven re-test files (`run-all.sh` and the six `p8-*`) of the eight `harness/*.txt`".

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/assemble.sh.txt:19-24`, `runs/probe-rerun-2-1-348-2026-12-15/harness/` (paraphrased — no quote available because the count is of a directory listing)

---

## Claim 27: "then `tools/rerun-retest.sh HARNESS_DIR CORPUS_DIR CHECKOUT RESULTS_DIR`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers argument order against the usage line and argv parsing; does not establish a successful re-run.

`# usage: rerun-retest.sh SRC_HARNESS SRC_CORPUS CHECKOUT RESULTS_DIR` (`tools/rerun-retest.sh.txt:4`) and `SRC_H=$(realpath -- "$1") SRC_C=$(realpath -- "$2") QPP_W=$(realpath -- "$3") RES=$(realpath -- "$4")` (`:6`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:1-41`

---

## Claim 28: "`modgap-deny-fake`, `cr-fake` and `cr-registry` take the HARNESS_DIR built above"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers each script's argv and which files it reads from it; does not establish a successful re-run.

`modgap-deny-fake` reads `"$H/fakeapi.py"` and `"$H/driver.py"` (`tools/modgap-deny-fake.sh.txt:58,73`), and `cr-registry` reads `"$H/fakeapi.py"` (`tools/cr-registry.sh.txt:20`). Both use HARNESS_DIR as stated. `cr-fake` takes it as its first argument (`# usage: cr-fake.sh HARNESS_DIR CRFAKE_DIR RESULTS_FILE`, `:7`; `H=$(realpath -- "$1")`, `:10`) but never reads `$H` again. Its server comes from the second argument: `python3 "$F/fakeapi-log.py" "$T/port" "$1" "$2" &` (`:30`). So a `cr-fake` re-run needs `harness/fakeapi-log.py.txt`, suffix dropped, in CRFAKE_DIR. The recipe sends readers to the usage lines for this, but its "seven files" count (Claim 26) leaves this file out.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:7-34`, `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-deny-fake.sh.txt:8-11,58,73`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-registry.sh.txt:7-10,20`

---

## Claim 29: "`tools/normalize.py` masks only 2.1.347 and 2.1.348, so widen its version pattern first or every version line counts as a difference"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the regex and how `compare-editdeny.sh` uses it; does not establish how many version lines a future run would hold.

`line = re.sub(r"2\.1\.34[78]", "VER", line)` (`tools/normalize.py.txt:16`). `compare-editdeny.sh` compares the normalised old and new files line by line (`tools/compare-editdeny.sh.txt:14-21`), so a `2.1.349` line would stay unmasked and differ from the old `VER`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/normalize.py.txt:12-17`, `runs/probe-rerun-2-1-348-2026-12-15/tools/compare-editdeny.sh.txt:13-21`

---

## Claim 30: "Each wrapper's outer `timeout` does not stop a nested `timeout` child, and its exit status goes only to the wrapper's stdout, so a cut run would leave an orphan and no trace in `results/`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers GNU `timeout` nesting in this container and the wrappers' exit-status handling; does not establish how long an orphan lives (each nested `timeout` still enforces its own limit, e.g. `timeout 250 ./run-probe.sh`).

The wrappers write the exit status only to stdout: `timeout 600 ./run-all.sh > "$RES/run-all.txt" 2>&1` / `echo "run-all exit: $?"` (`tools/rerun-retest.sh.txt:17-18`; same at `rerun-editdeny.sh.txt:21-22`). The nested call is `timeout 250 ./run-probe.sh "$@"` (`harness/run-all.sh.txt:8`).

To execute it, `FC1/nest.sh` runs `timeout 2 bash ./inner.sh`, where `inner.sh` starts `timeout 20 sleep 20`. Command: `timeout 60 bash nest.sh > nest.out`. cwd: `FC1/`. Exit 0. Time: 2026-12-15T23:32:27Z. The output shows `outer exit: 124`, then `nested timeout pid 1910424 still alive after outer timeout`, with `ps` showing PPID 1 and its own PGID 1910424. That is the nested `timeout` in its own process group, orphaned. I then stopped it by PID, and a later `ps` shows no `sleep 20`/`timeout 20` left.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:17-18`, `runs/probe-rerun-2-1-348-2026-12-15/harness/run-all.sh.txt:7-10`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/nest.out`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc1/nest.sh`

---

## Claim 31: Commit 208ec5fb: "fact-check k=1 (33 claims, 1 Incorrect, 5 Mostly accurate, all about the doc), security (1 Medium, confirmed by running the hook) … No red; the six amber rows are fixed in 472e287d."

**Location:** commit `208ec5fb` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts in the committed pass-1 reports' headers and the rubric; does not re-verify the pass-1 verdicts themselves.

The pass-1 fact-check header reads `**Total claims checked:** 33` and `**Summary:** 21 verified, 5 mostly accurate, 0 stale, 1 incorrect, 6 unverifiable` (`docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md:8-9`). I read only those header lines. The security review has one `**Severity:** Medium` finding, with "Confidence: High for the hook's decision (executed)" (`docs/reviews/security-review-2026-12-15-probe-rerun-2-1-348.md:37,41`). The rubric has "No red findings." and six amber rows A1-A6, each `✅ Fixed` with 472e287d (Claim 1).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md:8-9`, `docs/reviews/security-review-2026-12-15-probe-rerun-2-1-348.md:33-41`, `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md:9-24`

---

## Claim 32: Commit 472e287d: "fed directly, the shipped auto-approve hook answers allow for cp/tee writes to $HOME/... (probe and output under runs/.../review/) … Also: REVIEW.md citers, s5 defined, the R15 no-hook control, the --version isolation exceptions, BASE= on the six probe scripts only, the re-run recipe, the 22 partial scratch paths, and a successor-watch note"; "fixes are doc-only"

**Location:** commit `472e287d` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the commit touches each named place and only those files; the accuracy of each change is checked in Claims 2a, 5, 6, 12, 15, 17, 18a and 25-30.

`git show --stat 472e287d` lists three files: the research doc (19 lines changed), `review/hook-home-probe.sh.txt` (+15) and `review/hook-home-probe.txt` (+6). No stored probe script changed, so "stored probe scripts left as they ran" holds. The hunks map to the listed items (Claim 1).

**Evidence:** `git show 472e287d` (paraphrased — no quote available because the evidence is a commit's file list and hunks, summarised in Claim 1)

---

## Claim 33: Commit f076bc36: "Main added a line above the cited roadmap items; the cites move by one."

**Location:** commit `f076bc36` message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the roadmap diff from 2c6d94ef to ded8a10e and the cite changes in f076bc36; does not establish anything about roadmap lines outside the cited items.

`git diff 2c6d94ef ded8a10e -- docs/roadmap.md` shows a hunk `@@ -39,21 +39,22 @@`. In it, main adds two items, the `lite-review.py` item and the override-log silent-skips item, and moves "read a range line in an answers file" out to `@@ -522,6 +523,7 @@`. The net is +1 below line 45. f076bc36 changes `:54`/`:55`/`:56` to `:55`/`:56`/`:57` and `358-363` to `359-364`, while `44-45` stays the same. "The cites move by one" is right for the cites below line 45, but not for `44-45`, and "added a line" understates two added items and one moved item. The pass-1 rubric already records this as C13, Won't-Fix.

**Evidence:** `docs/roadmap.md:44-57,359-364`, `git show f076bc36` (paraphrased — no quote available because the evidence is a cross-commit diff)

---

## Claim 34: Commit 2c6d94ef: "Every no-quota probe held on Claude Code 2.1.348 … the Edit-deny harness (line for line) … New: P8 (an Edit deny on a Bash write holds against a hook ask), mod-gap 2c and which-code-review paths re-run as fake-API stand-ins … the skilltool probe was not run"

**Location:** commit `2c6d94ef` message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the committed outputs checked in Claims 8-16a; does not independently re-verify rows whose output is not committed (Claims 3b, 16b).

The committed outputs back each part:
- Edit-deny held line for line (Claim 13).
- P8 under `ask` gives six DENIED (Claim 11).
- 2c ran on the fake API (`2c-deny-fakeapi.txt:3`, `init {'version': '2.1.348', …}`; `tools/modgap-deny-fake.sh.txt:68`, `ANTHROPIC_BASE_URL="http://127.0.0.1:$PORT"`).
- No tool or result file runs a `skilltool` probe. `cr-fake`'s `skilltool` mode goes to the fake API (`tools/cr-fake.sh.txt:86-90`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2c-deny-fakeapi.txt:1-4`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:78-94`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 2b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, also `:127`): "refuses every `>` redirect". The hook passes `> /dev/null` and fd duplications (`hooks/auto-approve-allowed-commands.sh:784-785`), so say "every `>` redirect to a file".
- **Claim 5** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`): "Three `claude --version` reads are looser" omits the Edit-deny harness `run-all.sh` lines 15 and 45 (bare, under `timeout 900`), so it should say five.
- **Claim 17** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`): the `REVIEW.md` citer list omits this branch's own pass-1 fact-check report and rubric, which were committed after the sentence.
- **Claim 18a** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121`): the count of 22 is right, but "(its uid and scratchpad id only)" fits only the which-code-review line. The 21 Edit-deny lines carry `/tmp/claude-1000/s` (uid only).
- **Claim 26** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`): `harness/` holds eight `.txt` files, not seven. The seven are the re-test files; the eighth, `fakeapi-log.py`, is `cr-fake`'s.
- **Claim 28** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`): `cr-fake` takes HARNESS_DIR but never reads it (`tools/cr-fake.sh.txt:10`). It needs `fakeapi-log.py` in its CRFAKE_DIR argument (`:30`).
- **Claim 33** (commit `f076bc36`): "Main added a line … cites move by one". Main added two items and moved one, net +1, and the `:44-45` cite did not move. This is already C13, Won't-Fix.

### Unverifiable
- **Claim 3b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:22,24,29`): the wrapper version lines and the re-test/Edit-deny init versions are not in any committed file. Verifying them needs the wrapper stdout or the `driver.jsonl` files.
- **Claim 16b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:95,120`): the safe-mode run being forked (`parent_tool_use_id`) is not in committed output. Verifying it needs the `safemode-typed.out` stream.

---

## Goal-Alignment Note

Success criterion, restated verbatim: "a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348-r1.md, structured per the code-fact-check skill, with `Commit: e55f1399` as its first line."

This report is at that path, with `Commit: e55f1399` as its first line and the skill's header, per-claim fields and attention summary. Every claim carries a Legibility-target, a Verification mode and a Scope line. It covers each item the brief lists under "Claims that particularly need checking" (1 → Claims 2a, 2b, 21-24; 2 → 4-6; 3 → 25-30; 4 → 18a, 18b; 5 → 17; 6 → 3a, 3b; 7 → 9-16b; 8 → 19-20; 9 → 1, 31-34). No claim is Incorrect, so nothing is added to `docs/reviews/hallucination-patterns.md`. The only repo write is this report. Executed outputs stay in the scratch dir named in the header. No `claude` binary ran, no network call was made, and every probe ran under `timeout` and is stopped.
