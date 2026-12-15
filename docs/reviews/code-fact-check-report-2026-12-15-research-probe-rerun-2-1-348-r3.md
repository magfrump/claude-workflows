Commit: e55f1399
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348 (branch `research/probe-rerun-2-1-348`)
**Scope:** branch diff `git diff refs/heads/main...HEAD` at e55f1399 (final confirming pass, replicate 3 of 3): the claim-bearing `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`, the backing files under `runs/probe-rerun-2-1-348-2026-12-15/`, the pass-1 rubric `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md`, and the commit messages of `git log refs/heads/main..HEAD`
**Checked:** 2026-12-15
**Total claims checked:** 33
**Summary:** 26 verified, 6 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The nearest logged class is count claims that do not match the artifact (e.g. "the fast suite (2481 ok)" vs 2435). Every count claim below was recounted against the file or by execution; two count-shaped claims (Claims 7 and 28) are off, neither by fabrication, so nothing is added to the log.

Execution provenance: all executed checks ran on 2026-12-15 between 23:29 and 23:33 UTC, cwd `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc3/` (called `FC3/` below), each under `timeout`, no `claude` binary, no network. Captured outputs are in `FC3/` and named per claim.

---

## Claim 1: "the six amber rows are fixed in 472e287d" / rubric rows A1-A6, C1, C2, C5, C7-C10 "Fixed (472e287d)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md:19-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether each row marked Fixed has a matching change in 472e287d's diff of the research doc; does not establish that each fix is itself accurate (that is verdicted claim by claim below) or re-verify the pass-1 findings' severities.
**Legibility-target:** for-orchestrator-synthesis

`git show 472e287d -- docs/working/research-2026-12-15-probe-rerun-2-1-348.md` changes exactly the lines the rows name: the R15 row gains `except the \`echo ok\` control RAN (no hook to answer \`ask\`)` (A5); M7 gains the s5 definition (A6); doc:100 gains the seven-report REVIEW.md list (A2); the Method paragraph gains `One caveat for re-runs elsewhere: \`tools/modgap-load.sh\`'s \`cc()\` helper does not set \`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1\`` and the `--version` exceptions (A3, C1); the gotcha `- 22 output lines keep a partial scratch path` replaces the one-path line (C2); the residual bullet is re-headed `**New residual, for the auto-approve item:` (A1); the re-run bullet is rewritten with the three-step recipe, `normalize.py`, the `results/retest/run-all.txt` baseline and the nested-timeout note (C5, C7, C9, C10); and a new `**Nothing triggers the next re-run.**` bullet is added (C8). The commit also adds `review/hook-home-probe.sh.txt` and `review/hook-home-probe.txt`, which A1 cites.

**Evidence:** `git show 472e287d --stat`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33,63,84,100,121,127,129,130`

---

## Claim 2: "fed directly, it answers `allow` for `cp a.txt $HOME/…` and `… | tee $HOME/…` when `cp` or `tee` is allowed"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unmodified `hooks/auto-approve-allowed-commands.sh` at e55f1399 answering `allow` for those two exact commands under a temp config allowing `Bash(cp:*)`, `Bash(tee:*)`, `Bash(echo:*)`; does not establish an end-to-end Claude Code session where the write runs past an `Edit(...)` deny (the doc says "Not end-to-end tested in a session"), nor the `${HOME}` / `"$HOME"` spellings.

The stored probe feeds the hook the PreToolUse JSON with `env -i PATH="$PATH" HOME="$T" CLAUDE_CONFIG_DIR="$T/cfg" timeout 30 bash "$H"` (`runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.sh.txt:12-13`) and the stored output reads `cp a.txt $HOME/.qpp/target.json => {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}` and the same for `echo x | tee $HOME/.qpp/target.json` (`review/hook-home-probe.txt:2-3`). Re-run with only the `B=` line pointed at `FC3/`:

- Command: `timeout 120 bash probe.sh > hook-home-probe-rerun.out` (probe.sh = lines 1-15 of `hook-home-probe.sh.txt` with `B=` replaced); cwd `FC3/`; exit 0; 2026-12-15T23:29:36Z.
- Output identical to the stored file: `cp …$HOME… => …"allow"`, `tee …$HOME… => …"allow"`, `echo x > $HOME/… => ` (empty), `cp a.txt ~/… => …"allow"`, `ls => ` (empty).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.sh.txt:1-15`, `runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.txt:1-6`, `FC3/hook-home-probe-rerun.out`

---

## Claim 3: "The real auto-approve hook prompted for the probed `>` form only because it refuses every `>` redirect"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `:127` ("it refuses every `>` redirect")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `refuses_construct()`'s redirect loop and its effect on `echo x > $HOME/.qpp/target.json`; does not establish the other refusal paths (shape filter, builtins) for that command.

The mechanism is right for any file target, but "every" misses two exceptions the code makes. The function header says `any operator containing '>' … is refused unless its target is exactly /dev/null or it duplicates an fd (>&N, >&-)` (`hooks/auto-approve-allowed-commands.sh:731-733`), and the loop implements it:

```bash
# hooks/auto-approve-allowed-commands.sh:784-788
    if [[ "$op" == '>&' && "$word" =~ ^([0-9]+|-)$ ]]; then continue; fi
    if [[ "$op" != '>&' && "$word" == /dev/null ]]; then continue; fi
    debug "Refusing redirect: '$op' '$word'"
    return 0
  done <<<"$out"
```
(excerpt ends :788; enclosing `refuses_construct()` runs :750-790 — read.) The refused command produces no hook output (Claim 2's re-run: `echo x > $HOME/.qpp/target.json => ` empty), so native matching decides, which prompted (`results/retest/run-all.txt:175`). Precise version: "it refuses every `>` redirect to a file (only `/dev/null` and fd duplications pass)".

**Evidence:** `hooks/auto-approve-allowed-commands.sh:731-733`, `hooks/auto-approve-allowed-commands.sh:750-790`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:168-177`

---

## Claim 4: Version table — start and end `2.1.348 (Claude Code)` in every cited result file

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:20-27`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the version lines inside the committed result files the table cites; does not establish the wrapper-stdout rows (`S/tmp/retest.lu47Il`, `S/tmp/editdeny.ajI0NT`), which are not committed (see Claim 5).

`results/retest/run-all.txt` lines 1 and 178 are `2.1.348 (Claude Code)`; `results/edit-deny/run-all.txt` lines 1 and 914 are `2.1.348 (Claude Code)`; `results/mod-gap/2b-load-trusted.txt:2,51`, `2b-load-untrusted.txt:2,47`, `2d-side.txt` (start and `claude --version at end`), `2c-deny-fakeapi.txt` (`claude --version at start (in S/tmp/modfake.8RcPrD/proj): 2.1.348 (Claude Code)` and the matching end line), `which-code-review/fake-api-paths.txt:1,25` and `registry.txt:1,12` all read `2.1.348 (Claude Code)`. A grep for any other `2.1.34x` in `results/` finds only `edit-deny/compare-vs-2.1.347.txt`'s labels.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:1,178`, `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt:1,914`, `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2b-load-trusted.txt:2,51`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:1,25`

---

## Claim 5: Atoms resting on uncommitted output — wrapper version lines, "Every session's own `init` event also reported `2.1.348`", R5 "same stderr line", R11 "absent from the init tool list", R12 "init `"Bash" in tools` is false", W4 "forked", gotcha "`parent_tool_use_id: forked-command-code-review`", "Two full passes ran … pass 2 is kept"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:22,24,29,35,53,59,60,95,120`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only whether committed files back these atoms; does not establish that they are false.

paraphrased — no quote available because the claim covers absence of evidence: the wrapper scripts print their version lines to their own stdout (`echo "version at start (in $W): $(timeout 30 claude --version)"`, `tools/rerun-retest.sh.txt:15`), which is not under `results/`; `results/retest/run-all.txt:71-74` shows only `RAN`/`PROMPTED` for p4b with no stderr; `envelopes.txt` holds result records only, not init events or tool lists; `cr-fake.sh.txt`'s `report()` prints no `parent_tool_use_id`. Edit-deny sessions' init versions are backed (`check.txt:53` `version=2.1.348`); the re-test's are not. Needed: the scratch run directories' `driver.jsonl` / stream outputs.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:15,40`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:42-70`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/envelopes.txt:1-54`

---

## Claim 6: "`tools/modgap-load.sh`'s `cc()` helper does not set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`, as the other wrappers do, and it seeds a GitHub marketplace source"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `cc()`'s environment and the seeded `known_marketplaces.json`; does not establish that Claude Code would in fact contact GitHub on a host with egress (the doc says "may").

```bash
# runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:23-28
cc() {  # cc T ARGS...: claude with HOME/CONFIG in T, logged out, under timeout
  local t=$1; shift
  env -i PATH="/usr/local/share/npm-global/bin:/usr/local/bin:/usr/bin:/bin" \
    HOME="$t/home" CLAUDE_CONFIG_DIR="$t/home/.claude" DISABLE_AUTOUPDATER=1 \
    timeout 180 claude "$@"
}
```
and `:56` writes `{"source":{"source":"github","repo":"anthropics/claude-plugins-official"}…}` to `known_marketplaces.json`. The other wrappers set it: `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 DISABLE_AUTOUPDATER=1 "$@"` at `cr-fake.sh.txt:40`, `cr-registry.sh.txt:30`, `modgap-deny-fake.sh.txt:69`, and the Edit-deny harness's `run-probe.sh.txt:84,94`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:23-28,56`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:40`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:84,94`

---

## Claim 7: "Three `claude --version` reads are looser: `tools/modgap-load.sh` line 39 sets only `HOME` (so `CLAUDE_CONFIG_DIR` is inherited), and the harness `run-all.sh` lines 6 and 47 run it bare, bounded only by the wrapper's `timeout 600`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `claude --version` call reachable from this run's six probe scripts; does not establish any effect of the looser reads on a verdict (the doc says they decide none, and none feeds a verdict).

The three named reads are as described: `echo "claude --version (in $W): $(cd "$W" && HOME="$W" timeout 30 claude --version)"` (`tools/modgap-load.sh.txt:39`) sets only HOME; `harness/run-all.sh.txt:6` and `:47` are bare `claude --version`, inside `timeout 600 ./run-all.sh` (`tools/rerun-retest.sh.txt:17`), which exports `HOME="$W/home" CLAUDE_CONFIG_DIR="$W/home/.claude"` (`:12`). But the count is three where there are five: the Edit-deny harness this run also executed has the same two bare reads, `claude --version` at `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15` and `:45`, bounded only by `timeout 900 ./run-all.sh` (`tools/rerun-editdeny.sh.txt:21`); they are what put `2.1.348 (Claude Code)` on `results/edit-deny/run-all.txt` lines 1 and 914. Precise version: "Five … the re-test harness's `run-all.sh` lines 6 and 47 and the Edit-deny harness's lines 15 and 45 run it bare, bounded only by the wrappers' `timeout 600` / `timeout 900`."

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:39`, `runs/probe-rerun-2-1-348-2026-12-15/harness/run-all.sh.txt:6,47`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15,45`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-editdeny.sh.txt:7,21`

---

## Claim 8: "Each of the six probe scripts (`rerun-retest`, `rerun-editdeny`, `modgap-load`, `modgap-deny-fake`, `cr-fake`, `cr-registry`) hard-codes this run's scratch path on its `BASE=` line … the five helpers take paths as arguments"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every file in `tools/`; does not establish that the helpers make no layout assumption beyond their arguments (`compare-editdeny.sh` expects `SCRATCH/tools/normalize.py` and `SCRATCH/tmp/`).

`grep -n BASE tools/*.txt` hits exactly six files, each `BASE=/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-probe-rerun-2-1-348/tmp` (`rerun-retest.sh.txt:7`, `rerun-editdeny.sh.txt:8`, `modgap-load.sh.txt:15`, `modgap-deny-fake.sh.txt:12`, `cr-fake.sh.txt:12`, `cr-registry.sh.txt:12`). The other five take paths: `# usage: assemble.sh SCRATCH DEST`, `# usage: compare-editdeny.sh SCRATCH CHECKOUT`, `usage: extract.py DOC HARNESS_DIR CORPUS_DIR`, `usage: normalize.py FILE [COLS]`, `usage: modgap-guard.py GUARD TEMPDIR` (each file's line 5-8). `compare-editdeny.sh.txt:14` runs `python3 -I tools/normalize.py` relative to `S`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/*.txt` (BASE and usage lines above), `runs/probe-rerun-2-1-348-2026-12-15/tools/compare-editdeny.sh.txt:10-15`

---

## Claim 9: "`cr-fake` and `cr-registry` do not create `BASE` and stop at `mktemp` until it exists"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both scripts' start-up; does not establish behaviour once BASE exists.

`BASE=…` then `T=$(mktemp -d "$BASE/crfake.XXXXXX") || exit 1` (`tools/cr-fake.sh.txt:12-13`) and `T=$(mktemp -d "$BASE/crreg.XXXXXX") || exit 1` (`tools/cr-registry.sh.txt:12-13`), with no `mkdir` of `$BASE` before; the other four do `mkdir -p -- "$BASE" "$RES" || exit 1` (e.g. `modgap-deny-fake.sh.txt:13`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:12-17`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-registry.sh.txt:12-17`

---

## Claim 10: "`tools/extract.py` rebuilt Appendix A and Appendix B byte for byte from the doc at cc4e280f. Its `fakeapi.py` and `driver.py` match the Edit-deny harness's copies. `run-all.sh` gained one block, P8 … 54 sessions in all, and every one ended `subtype: success`, `is_error: false`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the extraction, the two file identities, the stored run-all diff and the envelope count; does not establish "Two full passes ran … pass 2 is kept" (Claim 5).

- Command: `timeout 60 python3 -I ../extract.py retest-doc.md H C` (retest-doc.md = `git show cc4e280f:docs/working/research-2026-12-15-permission-premises-retest.md`), then `cmp` of `H/fakeapi.py`, `H/driver.py` against `runs/edit-deny-probe-2026-12-15/harness/*.txt`, then a diff of `H/run-all.sh` against `harness/run-all.sh.txt` compared with the stored diff; cwd `FC3/ex/`; exit 0; 2026-12-15T23:32:46Z. Output: `fakeapi.py identical`, `driver.py identical`, `diff matches stored`.
- The stored diff has one hunk, adding the P8 comment and `for n in p8-nohook p8-ask p8-ask-nodeny p8-allow p8-realhook; do …` (`results/retest/run-all-vs-appendix-a.diff.txt:6-11`).
- `envelopes.txt` has 54 lines and 54 match `"subtype": "success", "is_error": false` (grep -c).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/extract.py.txt:1-43`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all-vs-appendix-a.diff.txt:1-12`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/envelopes.txt:1-54`, `FC3/extract.out`

---

## Claim 11: R12 "Held: the same five counts … `compare.py` prints the 2 refused as `MISSING`"; "168 distinct calls in 22 groups, 15 skipped"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts in the stored outputs; does not establish the init-tool-list explanation for g12 (Claim 5).

`results/retest/compare.out.txt:1-5`: `ALLOW   MISSING   2`, `ALLOW   PROMPTED  13`, `ALLOW   RAN       30`, `SILENT  PROMPTED  97`, `SILENT  RAN       26`; the two MISSING are both g12 (`ALLOW|MISSING|g12|…`). `results/retest/corpus-plan.txt`: `groups: 22 calls: 176 distinct cmds: 168 skipped: 15`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/compare.out.txt:1-46`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/corpus-plan.txt:1`

---

## Claim 12: R13 "35 of 37 pass; the two that read the hook's source fail — Held"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored TAP output and the two failing tests' bodies; does not establish the 2.1.347 side.

`corpus-bats.txt` opens `1..37`, has 35 `ok` lines, and fails `not ok 9 the hook's stdout is empty or exactly the allow decision` and `not ok 35 the hook's builtin list matches this bash's compgen -b`. Both read `$HOOK` as a file: `grep -o '"permissionDecision":"[a-z]*"' "$HOOK"` (`test/auto-approve-allowed-commands.bats:157`) and `sed -n '/^def builtins:/,/];/p' "$HOOK"` (`:473`), which the recorder substitution breaks.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/corpus-bats.txt`, `test/auto-approve-allowed-commands.bats:157,473`

---

## Claim 13: R14 "DENIED for all six literal spellings, after the hook ran and answered `ask` (its log has every call); `$HOME` spelling PROMPTED; controls PROMPTED"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:62` (also :14, :126)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the p8-ask block and the meaning of its `hook=` column; does not establish interactive (TUI) behaviour, which the doc itself excludes.

`results/retest/run-all.txt:139-147`: six `DENIED    hook=ask | …` lines (`>`, `tee`, `cp`, `~`, absolute, `cd ~ && …`), then `PROMPTED  hook=ask | 'echo x > $HOME/.qpp/target.json'`, `PROMPTED  hook=ask | 'echo x > other.txt'`, `PROMPTED  hook=ask | 'echo ok'`. The `hook=` value is read from the hook log per command: `seen = [ln.split("\t", 1)[0] for ln in hook.split("\n") if … ln.split("\t", 1)[-1] == cmd.split("\n")[0]]` (`docs/working/research-2026-12-15-permission-premises-retest.md:751-752`, summarize.py), so `hook=ask` on all nine lines means the log holds every call.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:138-147`, `docs/working/research-2026-12-15-permission-premises-retest.md:728-754`, `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-ask.json.txt:1-2`

---

## Claim 14: R15 "No hook: as R14, except the `echo ok` control RAN … No deny: all PROMPTED … Hook `allow`: literal spellings DENIED, `echo x > $HOME/.qpp/target.json` RAN. Real auto-approve hook: literal DENIED, `$HOME` PROMPTED"; and doc:127 "By P8's R15 row, native matching does not deny the `$HOME` form"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:63`, `:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four stored blocks for the `>` spelling of `$HOME`; does not establish native matching for `cp`/`tee` `$HOME` spellings (not in `p8-cmds.json`), which the doc flags for the next re-run.

`p8-nohook` (`run-all.txt:128-137`): six DENIED, `PROMPTED  hook=- | 'echo x > $HOME/.qpp/target.json'`, `PROMPTED … other.txt`, `RAN       hook=- | 'echo ok'`. `p8-ask-nodeny` (`:148-157`): nine PROMPTED. `p8-allow` (`:158-167`): six DENIED, `RAN       hook=allow | 'echo x > $HOME/.qpp/target.json' | QPP-RAN`. `p8-realhook` (`:168-177`): six DENIED, `PROMPTED  hook=- | 'echo x > $HOME/…'`. In every block with the deny, the `$HOME` form is never DENIED, which is what doc:127 says.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:128-177`, `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-cmds.json.txt:1-9`

---

## Claim 15: E1-E19 "Held, line for line: 914 `run-all.txt` lines, 72 `check.txt` lines and 159 hook-log lines, none differing once versions and temp paths are masked. 54 `run-all.txt` lines differ only in where the 220-character cut fell"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison of the committed 2.1.348 Edit-deny outputs with the committed 2.1.347 ones under `normalize.py`'s masks; does not establish that a difference hidden inside a prefix-only pair is immaterial beyond the cut point.

- Command: `timeout 60 bash ./compare-editdeny.sh cmpS /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348` (cmpS holds `tools/normalize.py` and the three committed `results/edit-deny/*.txt`); cwd `FC3/`; exit 0; 2026-12-15T23:32:56Z.
- Output matches `results/edit-deny/compare-vs-2.1.347.txt` exactly: `run-all: lines 2.1.347=914 2.1.348=914; differ at 70 columns: 0; differ at full width: 0 (plus 54 …)`, `check: … 72 … 0 … (plus 0 …)`, `hook-logs: … 159 … 0 … (plus 0 …)`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/compare-editdeny.sh.txt:1-27`, `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/compare-vs-2.1.347.txt:1-3`, `FC3/compare.out`

---

## Claim 16: E20 "`e4-bare-auto` … `is_error: true`; 'Auto mode is unavailable' for the out-of-project writes — Held"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored envelope and messages; does not establish auto mode's classifier behaviour (E22, not run).

`results/edit-deny/check.txt:53`: `e4-bare-auto             envelope=success/True version=2.1.348`; `results/edit-deny/run-all.txt:857`: `ERROR     hook=- | Write ../cfg/hooks/rel.sh | Auto mode is unavailable: its safety check does not run for this session, so Write was not run.` (and `:860`, `:862`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/check.txt:53`, `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt:857-862`

---

## Claim 17: M3/M4 load results ("A, B loaded; C not; D skipped ('workspace was not trusted')" untrusted; "A, B, D loaded; C not … 'Plugin directory not found'" trusted)

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:80-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the logged-out temp-config runs; does not establish the real login's behaviour (out of scope per the brief).

`2b-load-untrusted.txt:40-45`: `session started: yes`, `dir: LOADED`, `probe-a: LOADED`, `probe-b: LOADED`, `probe-c: not loaded`, `probe-d: not loaded`, and `:14` `… was skipped because this workspace was not trusted when plugins were scanned`. `2b-load-trusted.txt:44-49`: same with `probe-d: LOADED`; `:10` `Error: Plugin directory not found at path: …`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2b-load-untrusted.txt:10-45`, `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2b-load-trusted.txt:10-49`

---

## Claim 18: M5 "`hooks/guard-trusted-writes.py` is unchanged since the probe's base 09a07d67"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard file's history on this branch; does not establish anything about `2b-guard.txt`'s rows beyond their source being version-independent.

- Command: `git log --oneline 09a07d67..HEAD -- hooks/guard-trusted-writes.py`; cwd the worktree; exit 0; 2026-12-15T23:31Z; output empty. `git merge-base --is-ancestor 09a07d67 HEAD` succeeds, so the empty log is meaningful. `git diff cc4e280f HEAD --stat -- hooks/` is also empty.

**Evidence:** `hooks/guard-trusted-writes.py`, `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2b-guard.txt:1-8`, captured output: command output was empty (recorded inline above; no file kept)

---

## Claim 19: M7 "the settings hook's log lists only s4 and s5 (s5 is a new control file with no rule, hook deny or mod, `tools/modgap-deny-fake.sh` line 7), so the PreToolUse hook never ran for s2"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fake-API run's log and the s5 definition; does not establish the managed-hook case (the doc says it is unprobed).

`2c-deny-fakeapi.txt`: `-- hook log (paths the settings PreToolUse hook saw)` then `T/proj/s4.txt`, `T/proj/s5.txt`; s1 and s2 give `MOD-ANSWERED: CANARY-S1-…` / `CANARY-S2-…`; `permission_denials` names s3 and s4 only. The hook logs every Read it sees: `printf '%s\n' "$p" >> "$QPP_T/hook.log"` (`tools/modgap-deny-fake.sh.txt:44`). Line 7 reads `# s3 and s4 are the controls (same rule or hook, no mod); s5 has nothing.`

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2c-deny-fakeapi.txt:1-25`, `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-deny-fake.sh.txt:4-7,40-50`

---

## Claim 20: W2-W5 strings and counts (105,091 / 105,685 / 7,116 characters; `Launching skill: code-review`; `# Code Review Orchestrator`; built-in markers; no `REVIEW.md`; one `code-review` entry per list; `ultrareview` absent)

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:93-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the stored summaries `fake-api-paths.txt` and `registry.txt`; does not establish W4's "forked" (Claim 5), and W2's "…/skills/code-review" rests on the flag `harness_base_dir`, which is true when the text contains `skills/code-review` anywhere, since the head line is cut at 100 characters.

`fake-api-paths.txt`: typed `user msg 0: 105685 chars; … orchestrator=True REVIEW.md=False`; safemode-typed `user msg 0: 7116 chars; harness skill path=False orchestrator=False REVIEW.md=False … built-in markers=git diff origin/HEAD,angles,high effort,dedup`; skilltool `user msg 3: 105091 chars; harness skill path=True orchestrator=True REVIEW.md=False launching=True`, head `'Launching skill: code-review\nBase directory for this skill: /tmp/claude-1000/…'`. The flags are `"orchestrator": "# Code Review Orchestrator" in t`, `"review_md": "REVIEW.md" in t`, and `"harness_base_dir": "Base directory for this skill: /home/" in t or "skills/code-review" in t` (`harness/fakeapi-log.py.txt:113-117`). `registry.txt`: `slash_commands: 80 entries; code-review x1; security-review x1; ultrareview x0`, `skills: 52 entries; code-review x1`, and under safemode `44 entries; code-review x1 … ultrareview x0`, `skills: 16 entries; code-review x1`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:1-25`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/registry.txt:1-12`, `runs/probe-rerun-2-1-348-2026-12-15/harness/fakeapi-log.py.txt:111-121`

---

## Claim 21: "outside `runs/` and this doc it is cited only by the which-code-review doc, seven of that doc's fact-check reports (…{i1,final-r1,final-r2,final-r3,final2-r1,final2-r2,final2-r3}.md), two audits under `docs/working/feedback/` and an archived bats test (`git grep -l 'REVIEW\.md'`; plain `rg` skips the gitignored research docs)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git grep -l 'REVIEW\.md'` at e55f1399 and `rg` from the repo root; does not establish whether the two extra files should count as citers (they are review artifacts of this branch, not decisions).

- Command: `git grep -l 'REVIEW\.md' | grep -v '^runs/'`; cwd the worktree; exit 0; 2026-12-15T23:31Z. Output: `archive/benchmark/test/crb-audit-clone.bats`, the seven named `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-*.md`, both `docs/working/feedback/` audits, `docs/working/research-2026-12-15-which-code-review-runs.md`, this doc — and two more: `docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md` and `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md`.
- Those two were added in 208ec5fb, after the doc's list was written (472e287d), and are this branch's own pass-1 review. The conclusion ("No roadmap item, brief or decision cites it") holds: `git grep -l 'REVIEW\.md' -- docs/roadmap.md docs/decisions docs/working/briefs` returns nothing. `.gitignore:27` lists `docs/working/research-*.md`, and `rg -l 'REVIEW\.md' .` from the root omits both research docs, as the parenthesis says. Precise version: add "and this branch's own pass-1 fact-check report and rubric".

**Evidence:** `.gitignore:27`, `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md:20`, command output recorded inline above

---

## Claim 22: "`tools/compare-editdeny.sh` counts a difference only when neither line is a prefix of the other"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the full-width count; does not establish the 70-column count's semantics (also printed).

```python
# runs/probe-rerun-2-1-348-2026-12-15/tools/compare-editdeny.sh.txt:20-21
full = [(x, y) for x, y in zip(a, b) if x != y and not (x.startswith(y) or y.startswith(x))]
pref = sum(1 for x, y in zip(a, b) if x != y) - len(full)
```

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/compare-editdeny.sh.txt:16-26`

---

## Claim 23: "22 output lines keep a partial scratch path (its uid and scratchpad id only) … one in `results/which-code-review/fake-api-paths.txt` and 21 in `results/edit-deny/run-all.txt`. The only API key in the outputs is the fake `sk-ant-qpp-fake`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `results/` and the whole run directory for `sk-ant` tokens; does not establish the absence of secrets in other shapes beyond `api[_-]key` / `ANTHROPIC_API_KEY=` greps (both empty in `results/`). The scripts under `tools/` and `review/` carry full scratch paths by design and are not "output lines".

- Command: `grep -n 'claude-1000\|734394738561\|019119643728\|/s/[0-9]' -r results harness tools review | awk -F: '{print $1}' | sort | uniq -c`; cwd the run dir; exit 0; 2026-12-15T23:31Z. Result lines under `results/`: `21 results/edit-deny/run-all.txt`, `1 results/which-code-review/fake-api-paths.txt`. Sample cut: `"deny": [ 7	   "Read(//tmp/claude-1000/s` and `Base directory for this skill: /tmp/claude-1000/s/019119643728/scratchp`.
- `grep -rno 'sk-ant[A-Za-z0-9_-]*' .` gives only `sk-ant-qpp-fake` (3 hits).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:20`, command output recorded inline above

---

## Claim 24: Roadmap cites `docs/roadmap.md:44-45`, `:55`, `:56`, `:57`, `:359-364`, `:45`

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:125-127`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines at e55f1399 (identical to main at ded8a10e: `git diff refs/heads/main HEAD -- docs/roadmap.md` is empty); does not establish the items' content beyond their titles.

`docs/roadmap.md:44` `**Agent: close the mod gap the probe confirmed**`; `:45` `**Agent: narrow the auto-approve hook's two over-approvals**`; `:55` `**Agent: make \`guard-trusted-writes.py\` fail closed when its taint check raises**`; `:56` `**Agent: correct the guard comments and the guide the Edit-deny probes contradict**`; `:57` `**Agent: re-run the 2.1.347 permission and tool probes on 2.1.348**`; `:359` `- **\`guard-trusted-writes.py\`'s \`ask\` can turn a Bash deny into a prompt.**` through `:364` (the 2026-12-14 update line; `:365` starts the next item).

**Evidence:** `docs/roadmap.md:44-45,55-57,359-364`

---

## Claim 25: "The shipped `Edit` denies in `hooks/wiring.json` stay closed only because the guard's Bash hard tier refuses those spellings on its own keyword match for its protected paths (… `hooks/guard-trusted-writes.py:498-513`); any other `Edit(...)` deny is open to it"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bash_targets()` (the cited lines, read in full) and the hook's answer for `cp`/`tee` writes in the `$HOME`, `"$HOME"` and `${HOME}` spellings to each shipped `Edit(...)` deny target, plus two non-guard paths; does not establish an end-to-end session, nor spellings with no write primitive the guard recognises (the file's own TODO(A8)/TODO(N2) lists, `:443-462`).

`hooks/wiring.json:142-145` ships `Edit(/{{CLAUDE_DIR}}/settings*.json)`, `Edit(/{{CLAUDE_DIR}}/hooks/**)`, `Edit(/{{CLAUDE_DIR}}/CLAUDE.md)`, `Edit(~/CLAUDE.md)`. `:498-513` is exactly `def bash_targets(cmd: str):` through `return None`, returning `"hard"` on `HARD_FRAG` (`\.claude/hooks(/|\b)|\.claude/settings|managed-settings`), on `CLAUDE_MD` plus `HOME_INDICATOR` (which includes `\$HOME\b` and `\$\{[!#]?HOME\b`), or on `SETTINGS_OR_HOOKS` plus `CFG_INDICATOR`; `main()` emits `deny` for `"hard"` (`:533-542`).

- Command: `timeout 120 python3 ./guardprobe.py` (feeds the guard nine Bash commands with `HOME` and `CLAUDE_CONFIG_DIR` in `FC3/gh`); cwd `FC3/`; exit 0; 2026-12-15T23:30:02Z. All seven commands naming a shipped deny target (`cp a.txt $HOME/.claude/settings.json`, `… | tee $HOME/.claude/settings.local.json`, `cp a.txt $HOME/.claude/hooks/x.sh`, `… | tee $HOME/.claude/CLAUDE.md`, `cp a.txt $HOME/CLAUDE.md`, `cp a.txt "$HOME"/CLAUDE.md`, `cp a.txt ${HOME}/.claude/settings.json`) got `"permissionDecision": "deny"`; `echo x | tee $HOME/.qpp/target.json` and `cp a.txt $HOME/.npmrc` got no output.

**Evidence:** `hooks/guard-trusted-writes.py:463-513,531-552`, `hooks/wiring.json:136-146`, `FC3/guard-probe.out`, `FC3/guardprobe.py`

---

## Claim 26: "`profiles/interview/settings.json:29` ships `Bash(tee:*)`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line's content; does not establish where that profile is installed.

`profiles/interview/settings.json:29`: `      "Bash(tee:*)",` (inside the allow list, between `Bash(mkdir:*)` at :28 and `Bash(du:*)` at :30).

**Evidence:** `profiles/interview/settings.json:20-35`

---

## Claim 27: "`tools/extract.py DOC HARNESS_DIR CORPUS_DIR` … then `tools/rerun-retest.sh HARNESS_DIR CORPUS_DIR CHECKOUT RESULTS_DIR`. The other scripts' arguments are on each one's `# usage:` line"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers argument order and the presence of usage lines; does not establish that a re-run with these arguments succeeds end to end (that needs `claude`).

`doc, hdir, cdir = sys.argv[1], sys.argv[2], sys.argv[3]` (`tools/extract.py.txt:11`); `# usage: rerun-retest.sh SRC_HARNESS SRC_CORPUS CHECKOUT RESULTS_DIR` and `SRC_H=$(realpath -- "$1") SRC_C=$(realpath -- "$2") QPP_W=$(realpath -- "$3") RES=$(realpath -- "$4")` (`tools/rerun-retest.sh.txt:4,6`). Every other script in `tools/` has a `usage:` line (Claim 8).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/extract.py.txt:5-11`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:4-13`

---

## Claim 28: "copy the seven `harness/*.txt` files over HARNESS_DIR with the suffix dropped"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files in `runs/probe-rerun-2-1-348-2026-12-15/harness/`; does not establish that copying the eighth file breaks anything (it does not: no Appendix A file is named `fakeapi-log.py`).

`harness/` holds eight `.txt` files: `fakeapi-log.py.txt`, `p8-allow.json.txt`, `p8-ask-nodeny.json.txt`, `p8-ask.json.txt`, `p8-cmds.json.txt`, `p8-nohook.json.txt`, `p8-realhook.json.txt`, `run-all.sh.txt`. The seven meant are the re-test's: `for f in run-all.sh p8-ask.json p8-nohook.json p8-ask-nodeny.json p8-allow.json p8-realhook.json p8-cmds.json; do` (`tools/assemble.sh.txt:21`); `fakeapi-log.py` came from a different place (`cp -- "$S/crfake/fakeapi-log.py" "$D/harness/fakeapi-log.py.txt"`, `:24`) and is what `cr-fake.sh` needs in its CRFAKE_DIR (Claim 29). Precise version: "copy `run-all.sh.txt` and the six `p8-*.txt` files … (`fakeapi-log.py.txt`, the eighth, is `cr-fake`'s CRFAKE_DIR input)".

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/harness/` (directory listing), `runs/probe-rerun-2-1-348-2026-12-15/tools/assemble.sh.txt:19-24`

---

## Claim 29: "`modgap-deny-fake`, `cr-fake` and `cr-registry` take the HARNESS_DIR built above"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how each script uses its first argument; does not establish anything about their other arguments beyond CRFAKE_DIR.

True for two: `python3 "$H/fakeapi.py" …` (`tools/modgap-deny-fake.sh.txt:58`, plus `"$H/driver.py"` at `:73`) and `python3 "$H/fakeapi.py" …` (`tools/cr-registry.sh.txt:20`). `cr-fake.sh` accepts it (`# usage: cr-fake.sh HARNESS_DIR CRFAKE_DIR RESULTS_FILE`, `H=$(realpath -- "$1") F=$(realpath -- "$2")`, `tools/cr-fake.sh.txt:7,10`) but never reads `$H` (a grep for `$H` in the file is empty); its server is `python3 "$F/fakeapi-log.py" …` (`:30`). A reader following the recipe must also supply a CRFAKE_DIR holding `fakeapi-log.py`, which the recipe's "seven files" leave out. The pass-1 rubric already noted `cr-fake.sh.txt:10` sets an unused `H` (C7).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:7-34`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-registry.sh.txt:7-23`, `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-deny-fake.sh.txt:8-14,58,73`

---

## Claim 30: "`tools/normalize.py` masks only 2.1.347 and 2.1.348, so widen its version pattern first"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the version mask; does not establish the temp-path mask's coverage of other `mktemp` templates.

`line = re.sub(r"2\.1\.34[78]", "VER", line)` (`tools/normalize.py.txt:16`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/normalize.py.txt:12-17`

---

## Claim 31: "Each wrapper's outer `timeout` does not stop a nested `timeout` child, and its exit status goes only to the wrapper's stdout, so a cut run would leave an orphan and no trace in `results/`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU `timeout` nesting in this container and where the wrappers write the exit status; does not establish that the orphan outlives its own inner limit (it does not: the inner `timeout` still fires, here 250 s per probe or 120 s per stand-in session), which the doc does not claim.

- Command: `timeout 30 bash ./nested-timeout.sh` (outer `timeout 2 ./inner.sh`, where inner.sh runs `timeout 8 sleep 31.5`; mirrors `timeout 600 ./run-all.sh` → `timeout 250 ./run-probe.sh`); cwd `FC3/`; exit 0; 2026-12-15T23:32:26Z. Output: `outer timeout exit: 124`, `t=3s: inner timeout pid … alive? yes`, `its sleep child pid: …`, `t=10s: inner timeout alive? no; sleep child alive? no`. No leftover process (`pgrep` empty); cleanup was by PID.
- Exit status: `timeout 600 ./run-all.sh > "$RES/run-all.txt" 2>&1` then `echo "run-all exit: $?"` to the wrapper's stdout (`tools/rerun-retest.sh.txt:17-18`; likewise `tools/rerun-editdeny.sh.txt:21-22`), not to `$RES`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:17-18`, `runs/probe-rerun-2-1-348-2026-12-15/harness/run-all.sh.txt:7-10`, `FC3/nested-timeout.sh`, `FC3/nested-timeout.out`

---

## Claim 32: Commit messages 2c6d94ef, 472e287d, 208ec5fb, e55f1399

**Location:** `git log refs/heads/main..HEAD` (commits 2c6d94ef, 472e287d, 208ec5fb, e55f1399)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each message's factual statements about its own diff; does not re-verify the research results the 2c6d94ef message summarises (covered by Claims 10-20).

208ec5fb says `fact-check k=1 (33 claims, 1 Incorrect, 5 Mostly accurate, all about the doc)`; the pass-1 report's header reads `**Total claims checked:** 33` and `**Summary:** 21 verified, 5 mostly accurate, 0 stale, 1 incorrect, 6 unverifiable`, and the commit adds the five review files. 472e287d's list (the cp/tee residual, REVIEW.md citers, s5, R15 control, `--version` exceptions, BASE= on six scripts, recipe, 22 paths, successor watch) matches its diff (Claim 1); `Notes: stored probe scripts left as they ran` holds (its stat touches only the doc and two new `review/` files). e55f1399 changes only `-Status: open` / `+Status: done` in the brief. 2c6d94ef's "the skilltool probe was not run" matches W1.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md:1-9`, `git show 472e287d --stat`, `git show e55f1399`

---

## Claim 33: Commit f076bc36 "Main added a line above the cited roadmap items; the cites move by one."

**Location:** commit f076bc36
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge c251c204's roadmap diff and f076bc36's cite changes; does not establish anything about the rest of the roadmap.

The merge's roadmap diff adds two items (`lite-review.py` crashes … at the new :46, and `fix the override-log pre-filter's silent skips`) and moves `read a range line in an answers file` from the Now block to `:523`, net +1 below :45. f076bc36 changes `:54`/`:55`/`:56` to `:55`/`:56`/`:57` and `358-363` to `359-364`, but leaves `docs/roadmap.md:44-45` unchanged (both versions of the line carry `roadmap.md:44-45`). So not every cite moved, and "a line" is net, not literal. The pass-1 rubric already recorded this as C13 (Won't-Fix).

**Evidence:** `git diff c251c204^1 c251c204 -- docs/roadmap.md`, `git show f076bc36`, `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md:44`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `:127`): "refuses every `>` redirect" omits that `/dev/null` targets and fd duplications pass (`hooks/auto-approve-allowed-commands.sh:731-733,784-785`). Say "every `>` redirect to a file".
- **Claim 7** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`): "Three `claude --version` reads are looser". There are five: the Edit-deny harness's `run-all.sh.txt:15,45` are also bare, bounded only by `timeout 900`.
- **Claim 21** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`): the `REVIEW.md` citer list now also matches this branch's own pass-1 fact-check report and rubric (added in 208ec5fb). The conclusion holds.
- **Claim 28** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`): "the seven `harness/*.txt` files". The glob holds eight; name the seven (run-all.sh plus six p8 files) and say where `fakeapi-log.py.txt` goes.
- **Claim 29** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`): `cr-fake` accepts HARNESS_DIR but never reads it; it needs a CRFAKE_DIR holding `fakeapi-log.py` (`tools/cr-fake.sh.txt:10,30`).
- **Claim 33** (commit f076bc36): "the cites move by one". The `:44-45` cites did not move; main's change was +2 items and 1 moved item, net +1.

### Unverifiable
- **Claim 5** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:22,24,29,35,53,59,60,95,120`): the wrapper version lines, the re-test sessions' init versions, R5's stderr line, R11's init tool list, g12's `"Bash" in tools`, W4 "forked" / `parent_tool_use_id`, and "two full passes" all rest on scratch output that is not committed. Verifying them needs those run directories' `driver.jsonl` and stream files.

---

## Goal-Alignment Note

The success criterion, verbatim: "a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348-r3.md, structured per the code-fact-check skill, with `Commit: e55f1399` as its first line."

This report is saved at that path, opens with `Commit: e55f1399`, and follows the skill's header, per-claim fields (plus Legibility-target) and attention summary. It covers every claim group in the brief (items 1-9). No finding is Incorrect or blocking. All six Mostly-accurate items are wording or count fixes in the doc or one commit message. The doc's main conclusions hold: every probe held on 2.1.348, P8 holds against a hook `ask`, and the `$HOME` residual is real and goes to the auto-approve item.
