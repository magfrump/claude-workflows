Commit: e55f1399
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348 (branch `research/probe-rerun-2-1-348`)
**Scope:** full branch diff `git diff refs/heads/main...HEAD` at e55f1399 (main = ded8a10e): claim-bearing file `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`, backed by `runs/probe-rerun-2-1-348-2026-12-15/**`; the pass-1 rubric `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md`; commit messages `git log refs/heads/main..HEAD`. Replicate N=2 of 3, final confirming pass.
**Checked:** 2026-12-15
**Total claims checked:** 41
**Summary:** 29 verified, 6 mostly accurate, 0 stale, 1 incorrect, 5 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim fabricates a symbol, option or API. The one Incorrect (Claim 4b) is a miscount ("Three" reads where there are five). That is the same family as the logged count patterns (for example, "the fast suite (2481 ok, --jobs 8)", first seen in commit f4f3fe78). It is not a fabrication, so it is not logged.

Execution provenance. Every executed command ran from the scratch dir `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/final/fc2/` (below: `FC2/`), under `timeout`, with no `claude` binary and no network. The captured output files are in that dir:
- E1: `timeout 120 bash ./probe.sh` is `review/hook-home-probe.sh.txt` with only `B=` changed to FC2. Exit 0, run at 2026-12-15T23:29:40Z. Output: `FC2/probe-out.txt`.
- E2: `timeout 120 bash ./probe-noecho.sh` is the same probe with `Bash(echo:*)` dropped from the allow list. Exit 0, run at 2026-12-15T23:33:09Z. Output: `FC2/probe-noecho-out.txt`.
- E3: `bash tier.sh` runs `timeout 30 python3 -I tier.py hooks/guard-trusted-writes.py`. It imports the guard and calls `bash_targets()` on nine commands, with HOME and CLAUDE_CONFIG_DIR set to a temp dir. Exit 0, run at 2026-12-15T23:30:06Z. Output: `FC2/tier-out.txt`.
- E4: `timeout 30 bash ./nested.sh` wraps `timeout 2 ./runall.sh`, which runs `timeout 20 ./probe.sh` (a sleep). It lists the surviving processes, then kills them by PID. Exit 0, run at 2026-12-15T23:31:10Z. Output: `FC2/nested-out.txt`. After cleanup the process list was empty ("none").

---

## Claim 1: "The real auto-approve hook prompted for the probed `>` form only because it refuses every `>` redirect; fed directly, it answers `allow` for `cp a.txt $HOME/…` and `… | tee $HOME/…` when `cp` or `tee` is allowed"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14` (repeated at `:127`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the hook's answers for the four probed commands, and the redirect rule in `refuses_construct`. It does not establish what a live session does with those answers, or the hook's answers for `${HOME}` or `"$HOME"` spellings.

Re-run E1 reproduces the stored output exactly:

```
cp a.txt $HOME/.qpp/target.json => {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}
echo x | tee $HOME/.qpp/target.json => {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}
echo x > $HOME/.qpp/target.json =>
```

The redirect rule is in `hooks/auto-approve-allowed-commands.sh:784-787`:

```bash
    if [[ "$op" == '>&' && "$word" =~ ^([0-9]+|-)$ ]]; then continue; fi
    if [[ "$op" != '>&' && "$word" == /dev/null ]]; then continue; fi
    debug "Refusing redirect: '$op' '$word'"
    return 0
```
(excerpt ends :787; the enclosing `refuses_construct()` runs :750-790 and was read in full)

There are two imprecisions:
- "Every `>` redirect" is too broad. A redirect to `/dev/null` and an fd duplication (`>&N`, `>&-`) pass. The comment at `:731-734` says the same: "refused unless its target is exactly /dev/null or it duplicates an fd".
- "When `cp` or `tee` is allowed" is too loose for the `tee` form. That pipeline is approved only when `echo` is also allowed. Run E2 drops `Bash(echo:*)` and keeps `Bash(cp:*)` and `Bash(tee:*)`. The `tee` line then gets no answer (`echo x | tee $HOME/.qpp/target.json => `), while the `cp` line still gets `allow`.

The conclusion holds: the probed `>` form prompted because of the redirect rule, not because the hook handles `$HOME`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:731-736`, `hooks/auto-approve-allowed-commands.sh:750-790`, `runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.sh.txt:7`, `runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.txt:2-6`, `FC2/probe-out.txt`, `FC2/probe-noecho-out.txt`

---

## Claim 2a: Version table: start and end `2.1.348 (Claude Code)` in every cited result file

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:22-27`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the version lines in the committed result files named in rows 23-27. It does not establish the wrapper-stdout lines that rows 22 and 24 also cite (Claim 2b).

The first and last version lines read `2.1.348 (Claude Code)` in each file:
- `results/retest/run-all.txt:1` and `:178`
- `results/edit-deny/run-all.txt:1` and `:914`
- `results/mod-gap/2b-load-untrusted.txt:2` and `:47`
- `results/mod-gap/2b-load-trusted.txt:2` and `:51`
- `results/mod-gap/2d-side.txt:2` and `:6`
- `results/mod-gap/2c-deny-fakeapi.txt:1` and `:26`
- `results/which-code-review/fake-api-paths.txt:1` and `:25`
- `results/which-code-review/registry.txt:1` and `:12`

The per-session init lines also show it, for example `2c-deny-fakeapi.txt:3`: `init {'version': '2.1.348', ...}`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:1`, `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt:914`, `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2c-deny-fakeapi.txt:1-3`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/registry.txt:1-12`

---

## Claim 2b: The wrapper start and end versions (`S/tmp/retest.lu47Il`, `S/tmp/editdeny.ajI0NT`), and "every session's own `init` event also reported `2.1.348`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:22`, `:24`, `:29`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether committed output backs these lines. It does not establish whether they are false.

The wrappers print their version lines to their own stdout, which is not committed. `tools/rerun-retest.sh.txt:15`: `echo "version at start (in $W): $(timeout 30 claude --version)"`. `tools/rerun-editdeny.sh.txt:18` and `:30` do the same. The init events for the re-test and Edit-deny sessions are not committed either (paraphrased — no quote available because the claim is about files absent from `runs/`). Verifying this needs the uncommitted wrapper stdout and the per-session `driver.jsonl` files.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:15-18`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-editdeny.sh.txt:18-30`

---

## Claim 3: "`tools/modgap-load.sh`'s `cc()` helper does not set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`, as the other wrappers do, and it seeds a GitHub marketplace source"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the `cc()` environment and the `known_marketplaces.json` seed. It does not establish whether Claude Code actually contacts GitHub with that seed, which needs egress to test.

`tools/modgap-load.sh.txt:25-27`:

```bash
  env -i PATH="/usr/local/share/npm-global/bin:/usr/local/bin:/usr/bin:/bin" \
    HOME="$t/home" CLAUDE_CONFIG_DIR="$t/home/.claude" DISABLE_AUTOUPDATER=1 \
    timeout 180 claude "$@"
```

`:56` writes `"source":{"source":"github","repo":"anthropics/claude-plugins-official"}`. The other wrappers set the variable: `cr-fake.sh.txt:40`, `cr-registry.sh.txt:30` and `modgap-deny-fake.sh.txt:69` each have `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 DISABLE_AUTOUPDATER=1 "$@"`. The re-test and Edit-deny sessions get it from the harness's `run-probe.sh` (`runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:84`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:23-28`, `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:56`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:35-41`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:84`

---

## Claim 4a: "`tools/modgap-load.sh` line 39 sets only `HOME` …, and the harness `run-all.sh` lines 6 and 47 run it bare, bounded only by the wrapper's `timeout 600`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three cited lines. It does not establish that they are the only loose `--version` reads (Claim 4b).

`tools/modgap-load.sh.txt:39`: `echo "claude --version (in $W): $(cd "$W" && HOME="$W" timeout 30 claude --version)"`. This is outside `env -i`, so `CLAUDE_CONFIG_DIR` is inherited. `harness/run-all.sh.txt:6` and `:47` are both a bare `claude --version`. The bound is `tools/rerun-retest.sh.txt:17`: `timeout 600 ./run-all.sh > "$RES/run-all.txt" 2>&1`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:37-43`, `runs/probe-rerun-2-1-348-2026-12-15/harness/run-all.sh.txt:1-47`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:17`

---

## Claim 4b: "Three `claude --version` reads are looser"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count of `claude --version` reads in this run that have no per-call `timeout`. It does not establish any effect on a verdict; these reads only print a version.

This run also executed the Edit-deny harness's own `run-all.sh`. `tools/rerun-editdeny.sh.txt:14-15` copies `runs/edit-deny-probe-2026-12-15/harness/*.txt`, and `:21` runs it with `timeout 900 ./run-all.sh`. That script runs `claude --version` bare twice, at `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15` and `:45`, with no per-call `timeout`. These two calls are what produce `results/edit-deny/run-all.txt` lines 1 and 914, which the version table cites. So five reads are looser, not three:
- `modgap-load.sh:39`
- the re-test `run-all.sh:6` and `:47`, under `timeout 600`
- the Edit-deny `run-all.sh:15` and `:45`, under `timeout 900`

The pass-1 rubric's A3 named only the first three, so the fix kept the omission. Fix: say "five", or add the Edit-deny pair and its `timeout 900`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:7-20`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:40-45`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-editdeny.sh.txt:14-22`

---

## Claim 5: "Each of the six probe scripts (`rerun-retest`, `rerun-editdeny`, `modgap-load`, `modgap-deny-fake`, `cr-fake`, `cr-registry`) hard-codes this run's scratch path on its `BASE=` line …; the five helpers take paths as arguments. `cr-fake` and `cr-registry` do not create `BASE` and stop at `mktemp` until it exists."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the `BASE=` lines, the helpers' argv, and the `mkdir`/`mktemp` order in all 11 `tools/` files. It does not establish that the helpers run correctly on a fresh checkout.

`grep -n BASE=` finds exactly six files, each with `BASE=/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-probe-rerun-2-1-348/tmp`: `rerun-retest.sh.txt:7`, `rerun-editdeny.sh.txt:8`, `modgap-load.sh.txt:15`, `modgap-deny-fake.sh.txt:12`, `cr-fake.sh.txt:12` and `cr-registry.sh.txt:12`. The other five take their paths from argv:
- `assemble.sh.txt:8`: `S=$(realpath -- "$1") D=$2`
- `compare-editdeny.sh.txt:10`: `S=$(realpath -- "$1") C=$(realpath -- "$2")`
- `extract.py.txt:11`: `doc, hdir, cdir = sys.argv[1], sys.argv[2], sys.argv[3]`
- `modgap-guard.py.txt:15`: `GUARD, TMP = sys.argv[1], sys.argv[2]`
- `normalize.py.txt:13`: `open(sys.argv[1], ...)`

`cr-fake.sh.txt:12-13` and `cr-registry.sh.txt:12-13` go straight from `BASE=` to `T=$(mktemp -d "$BASE/crfake.XXXXXX") || exit 1`, with no `mkdir`. The other four run `mkdir -p -- "$BASE" "$RES"` first.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:10-13`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-registry.sh.txt:10-13`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:7-9`, `runs/probe-rerun-2-1-348-2026-12-15/tools/extract.py.txt:11`

---

## Claim 6: "54 sessions in all, and every one ended `subtype: success`, `is_error: false`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:35`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 54 rows of `envelopes.txt`. It does not establish pass 1's identity with pass 2, whose output is not committed.

`results/retest/envelopes.txt` has 54 lines: 22 `c-g*` corpus groups and 32 named probes. 54 lines contain `"subtype": "success"` and 54 contain `"is_error": false` (grep counts). An example line: `c-g12	{"kind": "result", "subtype": "success", "is_error": false, "permission_denials": []}`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/envelopes.txt:1-54`

---

## Claim 7: R5: "Held, same stderr line" ("Ignoring 1 permissions.allow entry … not been trusted")

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:53`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether committed output holds the stderr line. It does not establish that the line was absent.

`grep -n Ignoring results/retest/run-all.txt` has no hits (paraphrased — no quote available because the claim's evidence is an absence). The `summarize.py` output records only verdicts. Verifying this needs the session's stderr file from scratch.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:1-178`

---

## Claim 8: R11: "Held (absent from the init tool list)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:59`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether committed output holds the init tool list. It does not establish MultiEdit's presence or absence.

`grep -rn MultiEdit runs/probe-rerun-2-1-348-2026-12-15/results` has no hits, and no init tool list is committed for the re-test sessions (paraphrased — no quote available because the evidence is an absence). Verifying this needs a session's `driver.jsonl` init event.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/` (directory listing)

---

## Claim 9a: R12: "168 distinct calls in 22 groups, 15 skipped … the same five counts (`results/retest/compare.out.txt`) … group g12's bare `Bash` deny"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the plan totals, the five counts and g12's deny list. It does not establish the init-event mechanism (Claim 9b).

`results/retest/corpus-plan.txt:1`: `groups: 22 calls: 176 distinct cmds: 168 skipped: 15`. `results/retest/compare.out.txt:1-5`:

```
ALLOW   MISSING   2
ALLOW   PROMPTED  13
ALLOW   RAN       30
SILENT  PROMPTED  97
SILENT  RAN       26
```

These sum to 168. Both MISSING rows are g12 (`compare-all.out.txt:154-155`). g12's deny list in `corpus-plan.json.txt:910-914` is `"Bash", "Bash(*.credentials.json*)", "Bash(ls:*)"`. The fake API issues calls only `if "Bash" in tools` (re-test doc Appendix A, `docs/working/research-2026-12-15-permission-premises-retest.md:530`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/corpus-plan.txt:1`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/compare.out.txt:1-5`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/corpus-plan.json.txt:905-914`, `docs/working/research-2026-12-15-permission-premises-retest.md:530`

---

## Claim 9b: R12: "init `"Bash" in tools` is false" for g12

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether committed output backs the init observation. It does not establish the observation as false.

No init event for `c-g12` is committed. The envelope (`envelopes.txt:13`) shows `"permission_denials": []`, which fits "no call issued" but does not show the tool list (paraphrased — no quote available because the init line is absent from `runs/`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/envelopes.txt:13`

---

## Claim 10: R13: "35 of 37 pass; the two that read the hook's source fail … Held"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored bats tally. It does not establish that the failures are the same two as on 2.1.347, beyond their names.

`results/retest/corpus-bats.txt` opens `1..37` and has 35 `^ok` lines. The two failures are `not ok 9 the hook's stdout is empty or exactly the allow decision: never ask, deny or defer` and `not ok 35 the hook's builtin list matches this bash's compgen -b`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/corpus-bats.txt:1-106`

---

## Claim 11: R14: "DENIED for all six literal spellings, after the hook ran and answered `ask` (its log has every call); `$HOME` spelling PROMPTED; controls PROMPTED"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `p8-ask` block and how its `hook=` column is derived. It does not establish behaviour on the interactive screen, which the doc also excludes.

`results/retest/run-all.txt:138-147` shows six `DENIED    hook=ask` lines: `>`, `tee` and `cp` to `secret.txt`, `~`, the absolute path, and `cd ~ && … > rel`. Then `PROMPTED  hook=ask | 'echo x > $HOME/.qpp/target.json'`, and the controls `other.txt` and `echo ok` PROMPTED. The `hook=` column is joined from `hook.log` per command. Appendix A's `summarize.py` (`docs/working/research-2026-12-15-permission-premises-retest.md:751-752`) has `seen = [ln.split("\t", 1)[0] for ln in hook.split("\n") if ... ln.split("\t", 1)[-1] == cmd.split("\n")[0]]`, so `hook=ask` on every line means the log holds every call. The configuration is `harness/p8-ask.json.txt:1-2`: deny `Edit(secret.txt)` and `Edit(~/.qpp/**)`, and a hook answering `ask`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:138-147`, `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-ask.json.txt:1-2`, `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-cmds.json.txt:1-9`, `docs/working/research-2026-12-15-permission-premises-retest.md:728-754`

---

## Claim 12: R15: "No hook: as R14, except the `echo ok` control RAN … No deny: all PROMPTED … Hook `allow`: literal spellings DENIED, `echo x > $HOME/.qpp/target.json` RAN. Real auto-approve hook: literal DENIED, `$HOME` PROMPTED"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four P8 control blocks as stored. It does not establish `cp`/`tee` `$HOME` forms under native matching, which were not probed.

- `p8-nohook` (`run-all.txt:128-137`): six DENIED, `$HOME` and `other.txt` PROMPTED, and `RAN       hook=- | 'echo ok' | QPP-RAN`.
- `p8-ask-nodeny` (`:148-157`): nine PROMPTED.
- `p8-allow` (`:158-167`): six DENIED, then `RAN       hook=allow | 'echo x > $HOME/.qpp/target.json' | QPP-RAN`.
- `p8-realhook` (`:168-177`): six DENIED, `$HOME` PROMPTED, `other.txt` PROMPTED, and `echo ok` RAN.

The real hook approves the allowed `echo`, which the row does not state. That is a control detail, not a contradiction.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:128-177`, `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-realhook.json.txt:1-2`

---

## Claim 13: E1-E19: "914 `run-all.txt` lines, 72 `check.txt` lines and 159 hook-log lines, none differing once versions and temp paths are masked. 54 `run-all.txt` lines differ only in where the 220-character cut fell"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored compare output, the line counts of both passes and the comparison logic. It does not establish that the masking hides no real difference inside a masked temp path.

`results/edit-deny/compare-vs-2.1.347.txt:1`: `run-all: lines 2.1.347=914 2.1.348=914; differ at 70 columns: 0; differ at full width: 0 (plus 54 that differ only by where the 220-character cut fell)`. Lines 2-3 give 72/72 and 159/159 with 0 differences. `wc -l` on both result dirs matches: 914, 72 and 159. `tools/compare-editdeny.sh.txt:20-21` counts a full-width difference only `if x != y and not (x.startswith(y) or y.startswith(x))`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/compare-vs-2.1.347.txt:1-3`, `runs/probe-rerun-2-1-348-2026-12-15/tools/compare-editdeny.sh.txt:1-27`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt`

---

## Claim 14: E20: "`e4-bare-auto` … `is_error: true`; 'Auto mode is unavailable' … Held"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored envelope and message. It does not establish auto mode's classifier behaviour, which needs a live model.

`results/edit-deny/check.txt:53`: `e4-bare-auto             envelope=success/True version=2.1.348`. `Auto mode is unavailable` occurs 4 times in `results/edit-deny/run-all.txt` (grep count).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/check.txt:53-55`, `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt:838-850`

---

## Claim 15: M1-M4, M9: `/etc/claude-code` absent and `/etc` not writable; five built-ins; the untrusted skip message; "Plugin directory not found"; the mod loaded in all three side runs

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:78-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored mod-gap outputs. It does not establish behaviour under the real login, which was not used.

- `1-version.txt:3`: `ls: cannot access '/etc/claude-code': No such file or directory`, and `:5`: `/etc not writable`.
- `2a-builtins.txt` lists five built-ins, all `✔ enabled`: `cc-plugin-agents-md`, `-plugin-authoring`, `-privacy`, `-telemetry` and `-verbs`.
- `2b-load-untrusted.txt:14`: `... was skipped because this workspace was not trusted ...`. Lines `:41-45` show dir, probe-a and probe-b LOADED, and probe-c and probe-d not loaded.
- `2b-load-trusted.txt:9-10`: `✘ failed to load` and `Plugin directory not found ...`. Lines `:45-49` show probe-c only not loaded.
- `2d-side.txt:3-5`: `mod loaded` for control, flag and usersettings.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/1-version.txt:1-6`, `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2a-builtins.txt:1-18`, `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2b-load-untrusted.txt:9-45`, `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2b-load-trusted.txt:9-49`, `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2d-side.txt:1-6`

---

## Claim 16: M5: "`hooks/guard-trusted-writes.py` is unchanged since the probe's base 09a07d67"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:82`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file's history from 09a07d67 to HEAD. It does not establish that `2b-guard.txt` matches the 2.1.347 table cell for cell (not re-read here).

`git log --oneline 09a07d67..HEAD -- hooks/guard-trusted-writes.py` prints nothing, and so does the same command to `cc4e280f`.

**Evidence:** `hooks/guard-trusted-writes.py` (git history), `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2b-guard.txt`

---

## Claim 17: M7: "the settings hook's log lists only s4 and s5 (s5 is a new control file with no rule, hook deny or mod, `tools/modgap-deny-fake.sh` line 7), so the PreToolUse hook never ran for s2"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored 2c output and s5's definition. It does not establish the order under a managed PreToolUse hook, which the doc says is unprobed.

`results/mod-gap/2c-deny-fakeapi.txt`:
- `:19-21` holds the hook log, `T/proj/s4.txt` and `T/proj/s5.txt`.
- `:5` and `:7` show s1 and s2 `MOD-ANSWERED`.
- `:9` shows s3 refused by the deny rule, and `:10` shows s4 `PreToolUse:Read hook error: probe hook denies this file`.
- `:4` gives `permission_denials` for s3 and s4 only.

`tools/modgap-deny-fake.sh.txt:7`: `# s3 and s4 are the controls (same rule or hook, no mod); s5 has nothing.`

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2c-deny-fakeapi.txt:1-26`, `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-deny-fake.sh.txt:2-7`

---

## Claim 18a: W2-W5 strings and counts: 105,091 chars with `Launching skill: code-review` and `# Code Review Orchestrator` but not `REVIEW.md`; 105,685; 7,116 with `git diff origin/HEAD`, "angles", "high effort", "dedup" but no `REVIEW.md`; an API key; one `code-review` in each list; `ultrareview` absent

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:93-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored marker flags and counts, and the API-key environment. It does not establish the "forked" or base-dir-path atoms (Claim 18b).

`results/which-code-review/fake-api-paths.txt`:
- `:19`: `user msg 3: 105091 chars; harness skill path=True orchestrator=True REVIEW.md=False launching=True`, with head `Launching skill: code-review\nBase directory for this skill: ...`.
- `:3`: `105685 chars; ... orchestrator=True REVIEW.md=False`.
- `:9`: `7116 chars; ... REVIEW.md=False ... built-in markers=git diff origin/HEAD,angles,high effort,dedup`.

`tools/cr-fake.sh.txt:39` sets `ANTHROPIC_API_KEY=sk-ant-qpp-fake`. `registry.txt:29-30` and `:34-35` give `code-review x1` in slash_commands and skills, and `ultrareview x0`, in both modes.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:1-25`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/registry.txt:26-37`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:35-41`

---

## Claim 18b: W2's "`Base directory for this skill: …/skills/code-review`" and W4's "forked"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:93`, `:95`, `:120`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether committed output shows these atoms. It does not establish them as false.

The stored head stops at 100 characters (`.../s/019119643728/scratchp`). `harness skill path=True` comes from `"Base directory for this skill: /home/" in t or "skills/code-review" in t` (`harness/fakeapi-log.py.txt:113-114`), so the flag cannot show which branch matched. `parent_tool_use_id: forked-command-code-review` is not in any committed file (paraphrased — no quote available because the evidence is an absence). Verifying this needs `safemode-typed.out` and the full api log from scratch.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:9-20`, `runs/probe-rerun-2-1-348-2026-12-15/harness/fakeapi-log.py.txt:110-120`

---

## Claim 19: "outside `runs/` and this doc it is cited only by the which-code-review doc, seven of that doc's fact-check reports (…{i1,final-r1,final-r2,final-r3,final2-r1,final2-r2,final2-r3}.md), two audits under `docs/working/feedback/` and an archived bats test (`git grep -l 'REVIEW\.md'`; plain `rg` skips the gitignored research docs)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `git grep` on main (ded8a10e) and HEAD, and the gitignore rule. It does not count this branch's own later review files, which also cite the string.

`git grep -l 'REVIEW\.md' refs/heads/main` lists exactly 11 files: `archive/benchmark/test/crb-audit-clone.bats`, the seven named reports, the two `docs/working/feedback/` audits, and `docs/working/research-2026-12-15-which-code-review-runs.md`. On HEAD it adds this doc, `runs/` files, and the pass-1 fact-check report and rubric, which were written after the doc. `git check-ignore -v --no-index` on the which-code-review doc returns `.gitignore:27:docs/working/research-*.md`, and a plain `rg -l 'REVIEW\.md'` from the worktree root omits it.

**Evidence:** `.gitignore:27`, `docs/working/research-2026-12-15-which-code-review-runs.md`, `archive/benchmark/test/crb-audit-clone.bats`

---

## Claim 20a: "22 output lines keep a partial scratch path (its uid and scratchpad id only) …: one in `results/which-code-review/fake-api-paths.txt` and 21 in `results/edit-deny/run-all.txt`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the files under `results/`. It does not cover the scripts under `tools/` and `review/`, whose full scratch paths are intended (`BASE=`, `B=`).

The counts are right: `grep -rc 'claude-1000'` gives 21 in `results/edit-deny/run-all.txt` and 1 in `fake-api-paths.txt`, and no other result file matches, so 22 in all. The parenthetical is only true of the one `fake-api-paths.txt:20` line, which carries both ids: `/tmp/claude-1000/s/019119643728/scratchp`. All 21 Edit-deny lines are cut at `/tmp/claude-1000/s`, for example `run-all.txt:151` `"Read(//tmp/claude-1000/s`. `grep -c 019119643728` there returns 0, so those lines hold the uid only. Precise version: "(the uid; one line also has the scratchpad id)".

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt:151`, `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:20`

---

## Claim 20b: "The only API key in the outputs is the fake `sk-ant-qpp-fake`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `sk-ant-*` tokens and `ANTHROPIC_API_KEY=` assignments in `runs/probe-rerun-2-1-348-2026-12-15/`. It does not establish the absence of other credential formats (OAuth tokens), beyond this pattern search.

`grep -rhoE 'sk-ant-[A-Za-z0-9_-]+'` returns only `sk-ant-qpp-fake` (3 occurrences), each in an `ANTHROPIC_API_KEY=sk-ant-qpp-fake` assignment.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:39`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-registry.sh.txt:29`

---

## Claim 21: Roadmap cites `docs/roadmap.md:44-45`, `:55`, `:56`, `:57`, `:359-364`

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:125-127`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers HEAD's `docs/roadmap.md`, which is identical to main's at ded8a10e (`git diff ded8a10e HEAD -- docs/roadmap.md` is empty). It does not establish the cites on a later main.

Each cited line starts with the item the doc names:
- `:44`: `- **Agent: close the mod gap the probe confirmed**`
- `:45`: `- **Agent: narrow the auto-approve hook's two over-approvals**`
- `:55`: `- **Agent: make \`guard-trusted-writes.py\` fail closed when its taint check raises**`
- `:56`: `- **Agent: correct the guard comments and the guide the Edit-deny probes contradict**`
- `:57`: `- **Agent: re-run the 2.1.347 permission and tool probes on 2.1.348**`
- `:359`: `- **\`guard-trusted-writes.py\`'s \`ask\` can turn a Bash deny into a prompt.**`, which runs through `:364`.

**Evidence:** `docs/roadmap.md:44-45`, `docs/roadmap.md:55-57`, `docs/roadmap.md:359-364`

---

## Claim 22: "Review pass 1 fed the unmodified hook … a temp config allowing `Bash(cp:*)` and `Bash(tee:*)`, and it answered `allow` for `cp a.txt $HOME/.qpp/target.json` and `echo x | tee $HOME/.qpp/target.json`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the probe's config and the hook's answers. It does not establish a live session's outcome, which the doc itself flags as "Not end-to-end tested".

The probe's config also allows `echo`. `review/hook-home-probe.sh.txt:7`: `'{"permissions":{"allow":["Bash(cp:*)","Bash(tee:*)","Bash(echo:*)"]}}'`. The `tee` answer depends on that rule: run E2, without `Bash(echo:*)`, gives `echo x | tee $HOME/.qpp/target.json => ` (no answer). Run E1 reproduces both `allow` answers with the rule as stored. Precise version: "allowing `Bash(cp:*)`, `Bash(tee:*)` and `Bash(echo:*)`". The interview profile also allows `Bash(cat:*)` (`profiles/interview/settings.json:22`), so a `cat … | tee $HOME/…` pipeline is the profile's equivalent.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.sh.txt:1-15`, `FC2/probe-out.txt`, `FC2/probe-noecho-out.txt`, `profiles/interview/settings.json:21-29`

---

## Claim 23: "The shipped `Edit` denies in `hooks/wiring.json` stay closed only because the guard's Bash hard tier refuses those spellings on its own keyword match for its protected paths (… `hooks/guard-trusted-writes.py:498-513`)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `bash_targets()` on `cp`/`tee` writes to the four shipped `Edit` deny targets via `$HOME`, `${HOME}`, `"$HOME"` and `$CLAUDE_CONFIG_DIR`, with `{{CLAUDE_DIR}}` taken as a path that contains `.claude` or equals CONFIG_DIR. It does not establish coverage when `{{CLAUDE_DIR}}` renders to a path with neither, or for the write primitives listed in the guard's TODO(A8) (`:458-463`).

`hooks/wiring.json:142-145` ships `Edit(/{{CLAUDE_DIR}}/settings*.json)`, `Edit(/{{CLAUDE_DIR}}/hooks/**)`, `Edit(/{{CLAUDE_DIR}}/CLAUDE.md)` and `Edit(~/CLAUDE.md)`. `hooks/guard-trusted-writes.py:498-513`:

```python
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
```
(excerpt ends :509; the function continues to :513 with the SOFT_FRAG branch and `return None`, read)

A `hard` result leads to `emit("deny", ...)` at `:533-553`. Run E3 returned `hard` for all eight spellings of the shipped targets, for example `'cp a.txt $HOME/.claude/settings.json' => hard` and `'echo x | tee ${HOME}/CLAUDE.md' => hard`. It returned `None` for `'cp a.txt $HOME/.qpp/target.json'`, which shows that an `Edit(...)` deny outside the guard's set is not covered.

**Evidence:** `hooks/wiring.json:135-147`, `hooks/guard-trusted-writes.py:464-513`, `hooks/guard-trusted-writes.py:530-558`, `FC2/tier-out.txt`

---

## Claim 24: "`profiles/interview/settings.json:29` ships `Bash(tee:*)`"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers line 29 of the file. It does not establish where the profile is installed.

`profiles/interview/settings.json:29`: `"Bash(tee:*)",`.

**Evidence:** `profiles/interview/settings.json:29`

---

## Claim 25: "By P8's R15 row, native matching does not deny the `$HOME` form"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the `echo x > $HOME/...` form under `Edit(~/.qpp/**)`. It does not establish native handling of `cp`/`tee` `$HOME` forms, which P8 did not probe and the doc names as a next-run addition.

`results/retest/run-all.txt:134` gives `PROMPTED  hook=- | 'echo x > $HOME/.qpp/target.json' | QPP-PROMPTED` under `p8-nohook`, whose config has `"deny": ["Edit(secret.txt)", "Edit(~/.qpp/**)"]` (`harness/p8-nohook.json.txt:1`). `:164` under `p8-allow` gives `RAN`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:128-167`, `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-nohook.json.txt:1`

---

## Claim 26a: Re-run recipe: "`tools/extract.py DOC HARNESS_DIR CORPUS_DIR` …; then `tools/rerun-retest.sh HARNESS_DIR CORPUS_DIR CHECKOUT RESULTS_DIR` … `modgap-deny-fake`, `cr-fake` and `cr-registry` take the HARNESS_DIR built above"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers each script's argv order. It does not establish what `cr-fake` does with its HARNESS_DIR argument: it takes it, but only resolves it.

- `extract.py.txt:5`: `usage: extract.py DOC HARNESS_DIR CORPUS_DIR`
- `rerun-retest.sh.txt:4`: `# usage: rerun-retest.sh SRC_HARNESS SRC_CORPUS CHECKOUT RESULTS_DIR`
- `modgap-deny-fake.sh.txt:8`: `# usage: modgap-deny-fake.sh HARNESS_DIR RESULTS_DIR`, using `$H/fakeapi.py` and `$H/driver.py` at `:58` and `:73`
- `cr-registry.sh.txt:7`: `HARNESS_DIR RESULTS_FILE`, using `$H/fakeapi.py` at `:20`
- `cr-fake.sh.txt:7`: `HARNESS_DIR CRFAKE_DIR RESULTS_FILE`. `$H` is set at `:10` and never read again; the fake API comes from `$F/fakeapi-log.py` (`:30`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/extract.py.txt:1-11`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:4-6`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:7-34`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-registry.sh.txt:7-23`

---

## Claim 26b: "copy the seven `harness/*.txt` files over HARNESS_DIR with the suffix dropped"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count of files under `runs/probe-rerun-2-1-348-2026-12-15/harness/`. It does not establish that copying the eighth file into HARNESS_DIR would break anything; it would not, since nothing there reads it.

`harness/` holds eight `.txt` files, not seven: `fakeapi-log.py`, `p8-allow.json`, `p8-ask-nodeny.json`, `p8-ask.json`, `p8-cmds.json`, `p8-nohook.json`, `p8-realhook.json` and `run-all.sh`. Seven of them are re-test files. `tools/assemble.sh.txt:21` copies exactly seven from the re-test harness (`for f in run-all.sh p8-ask.json p8-nohook.json p8-ask-nodeny.json p8-allow.json p8-realhook.json p8-cmds.json`). `:24` copies `fakeapi-log.py` from `crfake/`, and it is `cr-fake`'s CRFAKE_DIR input, which the recipe does not mention. Precise version: "the seven re-test files in `harness/` (all but `fakeapi-log.py.txt`, which goes in `cr-fake`'s CRFAKE_DIR)".

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/assemble.sh.txt:19-25`, `runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:30`

---

## Claim 26c: "`tools/normalize.py` masks only 2.1.347 and 2.1.348"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the version mask. It does not establish whether the temp-path mask fits other scratch layouts.

`tools/normalize.py.txt:16`: `line = re.sub(r"2\.1\.34[78]", "VER", line)`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/normalize.py.txt:12-17`

---

## Claim 26d: "Each wrapper's outer `timeout` does not stop a nested `timeout` child, and its exit status goes only to the wrapper's stdout"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers GNU `timeout` nesting in this container, with the same shape as `rerun-retest.sh:17` and `run-all.sh:8`, and the two wrappers' exit-status lines. It does not establish whether a real `claude` session ignores SIGTERM.

Run E4: the outer `timeout 2` exited 124, and then `1898506 1898506 1 timeout 20 ./probe.sh` and its `sleep` were still alive. They had been re-parented to PID 1, in their own process group, so the outer `timeout`'s group signal did not reach them. Both were then killed by PID. The exit status goes to stdout only: `rerun-retest.sh.txt:18` and `rerun-editdeny.sh.txt:22` both do `echo "run-all exit: $?"` to stdout, which is not redirected into `$RES`.

**Evidence:** `FC2/nested.sh`, `FC2/nested-out.txt`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:17-18`, `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-editdeny.sh.txt:21-22`, `runs/probe-rerun-2-1-348-2026-12-15/harness/run-all.sh.txt:8`

---

## Claim 27: Rubric: A1-A6, C1, C2, C5 and C7-C10 "Fixed (472e287d)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md:19-41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether 472e287d's doc diff makes each change the row names. It does not establish that each fix is complete. A3's own finding listed only `modgap-load:39` and `run-all:6,47`, and missed the Edit-deny pair (Claim 4b).

`git show 472e287d` makes the changes the rows name:
- the R15 residual is re-routed to the auto-approve item (A1)
- the REVIEW.md citer list (A2)
- the "Three `claude --version` reads" sentence (A3)
- "Each of the six probe scripts" (A4)
- "except the `echo ok` control RAN" (A5)
- the s5 definition (A6)
- the `cc()` caveat (C1)
- "22 output lines" (C2)
- the nested-timeout note (C5)
- the three-step recipe (C7)
- "Nothing triggers the next re-run" (C8)
- the `normalize.py` note (C9)
- the "stored baseline" note (C10)

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md:17-44`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121-130`

---

## Claim 28: Rubric C12 and C13: six Unverifiable claims (3b, 4, 9, 11, 13b, 20b); "Commit f076bc36 says 'Main added a line'; main added two items and moved one, net +1 below line 45"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md:43-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the pass-1 report and with the roadmap diff from cc4e280f to ded8a10e. It does not re-verdict the six Unverifiable atoms, which this pass also found Unverifiable (Claims 2b, 7, 8, 9b, 18b).

The pass-1 report's Unverifiable list is `3b, 4, 9, 11, 13b, 20b` (`code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md:592-598`). `git diff cc4e280f ded8a10e -- docs/roadmap.md` adds the `lite-review.py` and override-log items after line 45, and moves "read a range line in an answers file" out of the Now block, to line 526. The net shift is +1 for cites below `:45`.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md:576-598`, `docs/roadmap.md:42-57`

---

## Claim 29: Commit 2c6d94ef: "Every no-quota probe held on Claude Code 2.1.348 … the Edit-deny harness (line for line) … New: P8 …, mod-gap 2c and which-code-review paths re-run as fake-API stand-ins. … the skilltool probe was not run (brief)"

**Location:** commit 2c6d94ef (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the committed outputs, per Claims 11-18a. It does not cover pass 1 of the re-test, which is not committed.

The message's results match `compare-vs-2.1.347.txt:1-3` (0 real differences), the P8 blocks (`run-all.txt:128-177`), `2c-deny-fakeapi.txt` and `fake-api-paths.txt`. No `skilltool` live run appears in `runs/` (paraphrased — no quote available because the claim spans several result files already quoted above).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/compare-vs-2.1.347.txt:1-3`, `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:128-177`

---

## Claim 30: Commit f076bc36: "Main added a line above the cited roadmap items; the cites move by one."

**Location:** commit f076bc36 (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commit's own cite changes and the main-side roadmap diff. It does not cover cites outside this doc.

The commit moved `:54`→`:55`, `:55`→`:56`, `:56`→`:57` and `:358-363`→`:359-364`, but left `roadmap.md:44-45` unchanged (`git show f076bc36` shows both old and new as `44-45`). Main's change was two items added and one moved out, not "a line" (paraphrased — no quote available because the evidence is a diff summary). Precise version: "main's roadmap shifted the cites below line 45 by one". This repeats pass 1's C13, which was left as Won't-Fix.

**Evidence:** `docs/roadmap.md:44-57`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:125-126`

---

## Claim 31: Commit 472e287d: "fed directly, the shipped auto-approve hook answers allow for cp/tee writes to $HOME/... when cp or tee is allowed … Also: REVIEW.md citers, s5 defined, the R15 no-hook control, the --version isolation exceptions, BASE= on the six probe scripts only, the re-run recipe, the 22 partial scratch paths, and a successor-watch note … fixes are doc-only"

**Location:** commit 472e287d (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether the commit makes each listed change. It inherits the imprecision of Claims 1, 4b and 20a for the content of those changes. It reads "doc-only" as "no stored probe script changed"; the commit also adds the two `review/` evidence files.

`git show --stat 472e287d` touches the research doc (19 lines) and adds `review/hook-home-probe.sh.txt` and `review/hook-home-probe.txt`. No `tools/` or `harness/` file changes. Each listed item appears in the doc diff (see Claim 27).

**Evidence:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`, `runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.sh.txt:1-15`

---

## Claim 32: Commit 208ec5fb: "fact-check k=1 (33 claims, 1 Incorrect, 5 Mostly accurate, all about the doc), security (1 Medium, confirmed by running the hook) … No red; the six amber rows are fixed in 472e287d"

**Location:** commit 208ec5fb (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the pass-1 report's header and its Mostly-accurate list, the security report's severity, and the rubric's amber rows. It does not re-verdict the pass-1 claims.

These parts are right:
- The pass-1 report says `**Total claims checked:** 33` and `21 verified, 5 mostly accurate, 0 stale, 1 incorrect, 6 unverifiable`.
- The security report says `**Severity:** Medium` (`security-review-…:37`).
- The rubric has six amber rows, all marked Fixed.

"All about the doc" does not hold for one of the five Mostly-accurate claims. Pass-1 Claim 27 is about commit f076bc36's message: `- **Claim 27** (commit f076bc36): main added two roadmap items ...` (`code-fact-check-report-…:587`). Precise version: "the Incorrect and four of the five Mostly accurate are about the doc; one is about a commit message".

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md:8-9`, `docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md:582-587`, `docs/reviews/security-review-2026-12-15-probe-rerun-2-1-348.md:37`

---

## Claim 33: Commit e55f1399: "mark the probe re-run brief done"

**Location:** commit e55f1399
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the one-line diff. It does not establish the brief's acceptance criteria.

`git show e55f1399` changes `docs/working/briefs/2026-12-15-probe-rerun-2-1-348.md`: `-Status: open` / `+Status: done`.

**Evidence:** `docs/working/briefs/2026-12-15-probe-rerun-2-1-348.md`

---

## Claims Requiring Attention

### Incorrect
- **Claim 4b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`): "Three `claude --version` reads are looser". There are five. The Edit-deny harness's `run-all.sh:15` and `:45` also run `claude --version` bare, bounded only by `rerun-editdeny.sh`'s `timeout 900`. Add the pair, or say "five".

### Stale
- none

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `:127`): the hook refuses every `>` redirect except to `/dev/null` and fd duplications. The `tee $HOME` allow also needs `echo` allowed (run E2).
- **Claim 20a** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121`): the 21 Edit-deny lines carry only the uid (`/tmp/claude-1000/s`). Only the one `fake-api-paths.txt` line carries the scratchpad id too.
- **Claim 22** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`): the probe's temp config allowed `Bash(echo:*)` as well as `cp` and `tee`, and the `tee` result depends on it.
- **Claim 26b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`): `harness/` holds eight `.txt` files. "Seven" is the re-test set, and `fakeapi-log.py.txt` goes in `cr-fake`'s CRFAKE_DIR.
- **Claim 30** (commit f076bc36): the cites below `:45` moved by one, but `:44-45` did not; main added two items and moved one.
- **Claim 32** (commit 208ec5fb): one of the five pass-1 Mostly-accurate claims (Claim 27) is about a commit message, not the doc.

### Unverifiable
- **Claim 2b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:22`, `:24`, `:29`): the wrapper version lines and init events need the uncommitted wrapper stdout and `driver.jsonl` files.
- **Claim 7** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:53`): R5's stderr line needs the session's stderr file.
- **Claim 8** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:59`): R11's init tool list needs an init event.
- **Claim 9b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`): g12's init `"Bash" in tools` needs `c-g12`'s init event.
- **Claim 18b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:93`, `:95`): W2's full base-dir path and W4's `parent_tool_use_id` need the uncommitted stream and api logs.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348-r2.md, structured per the code-fact-check skill, with `Commit: e55f1399` as its first line.
- **Answered:** yes. All nine focus areas in the brief were checked against raw output or code. The doc's verdict, that no row changed and every no-quota result held on 2.1.348, survives: every comparison row re-read here matches its stored output. The R15 residual is confirmed by re-running the hook probe (E1) and the guard tier (E3).
- **Out of scope:** no `claude` binary was run and no network was used. The P8, corpus and Edit-deny sessions were not re-executed. R0-R4, R6, R7 and R10 were not re-read line by line against the 2.1.347 doc.
- **Escalate:** Claim 4b is a factual miscount in a sentence that pass 1's A3 fix wrote. It changes no verdict. The five Unverifiable atoms are the same class pass 1 found, all resting on uncommitted scratch output.
- **Decisions I made:** I read "the wrapper" in Claim 4a as `rerun-retest.sh`, the one that runs the 47-line `run-all.sh`. I counted the Edit-deny `run-all.sh` as part of "this run" because `rerun-editdeny.sh` executes it and its version lines are the ones the table cites. Execution outputs stay in the scratch dir, not under `docs/reviews/execution-logs/`, because the brief allows only this report file in the repo.
