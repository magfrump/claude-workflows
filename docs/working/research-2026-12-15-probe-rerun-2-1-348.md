# Research: the 2.1.347 permission and tool probes, re-run on Claude Code 2.1.348

Status: done (probes only; no hook, settings, image or earlier research doc changed)
Date: 2026-12-15 (UTC)
Brief: `docs/working/briefs/2026-12-15-probe-rerun-2-1-348.md` (roadmap Now item "re-run the 2.1.347 permission and tool probes on 2.1.348", from watch Q-476, which fired when the container's Claude Code moved past 2.1.347)
Last verified: 2026-12-15; probes ran against main at cc4e280f, roadmap line cites checked at ded8a10e; Claude Code 2.1.348 inside the container
Relevant paths: runs/probe-rerun-2-1-348-2026-12-15/, runs/edit-deny-probe-2026-12-15/harness/, docs/working/research-2026-12-15-permission-premises-retest.md, docs/working/research-2026-12-15-edit-deny-untested-cases.md, docs/working/research-2026-12-15-mod-gap-probe.md, docs/working/research-2026-12-15-which-code-review-runs.md

## Summary

**Every result that could be re-run without quota held on 2.1.348.** No row changed. One discriminator string in the which-code-review control run differs, but that run used a different login method, so it is not a like-for-like comparison (row W4 below). Nothing that rests on these probes needs to move, though the new P8 case points at a likely third over-approval for the auto-approve item (see "For the dev cycle"). That covers the two roadmap Now items (close the mod gap; narrow the auto-approve hook's two over-approvals), the guard fail-closed item and the decision to keep the guard's file-tool hard tier.

New on 2.1.348 (not run on 2.1.347):
- **P8, the case the re-test named as uncovered:** an `Edit(...)` deny on a Bash write holds against a hook `ask`. The hook runs, answers `ask`, and the deny still refuses the call with no prompt. This holds for every literal spelling (`>`, `tee`, `cp`, `~`, absolute, `cd ~ && … > rel`). The `$HOME` spelling is not denied: it prompts under `ask`, and it **ran** under a test hook that answers `allow`. The real auto-approve hook prompted for the probed `>` form only because it refuses every `>` redirect to a file; fed directly, it answers `allow` for `cp`, `mv`, `install`, `ln -sf`, `sed -i` and `tee` writes to `$HOME/…` when the command is allowed (review passes, below).
- **Mod gap 2c, re-run against the fake API** (the 2.1.347 run used the live model): a mod still answers a Read that a deny rule or a PreToolUse hook refuses. The settings hook's log also settles a point the mod-gap doc left open: the PreToolUse hook **never ran** for the mod-answered file.
- **which-code-review, quota-free stand-ins:** the typed `/code-review` and a Skill-tool call both loaded the harness skill on 2.1.348, through the fake API.

`claude --version`, inside each probe's temp dir, at the start and at the end (acceptance criterion 1):

| Probe | Start | End |
|---|---|---|
| Permission re-test and corpus (wrapper, `S/tmp/retest.lu47Il`) | `2.1.348 (Claude Code)` | `2.1.348 (Claude Code)` |
| Same, `run-all.sh`'s own first and last lines (`results/retest/run-all.txt`) | `2.1.348 (Claude Code)` | `2.1.348 (Claude Code)` |
| Edit-deny harness (wrapper, `S/tmp/editdeny.ajI0NT`; and `results/edit-deny/run-all.txt` lines 1 and 914) | `2.1.348 (Claude Code)` | `2.1.348 (Claude Code)` |
| Mod-gap load probes and side check (`results/mod-gap/2b-*.txt`, `2d-side.txt`) | `2.1.348 (Claude Code)` | `2.1.348 (Claude Code)` |
| Mod-gap 2c on the fake API (`results/mod-gap/2c-deny-fakeapi.txt`) | `2.1.348 (Claude Code)` | `2.1.348 (Claude Code)` |
| which-code-review stand-ins (`results/which-code-review/*.txt`) | `2.1.348 (Claude Code)` | `2.1.348 (Claude Code)` |

`S` is this run's scratch directory; the committed outputs show it as `S`. Every session's own `init` event also reported `2.1.348`.

## Method

Everything ran against the fake Messages API from the re-test's Appendix A (`fakeapi.py`, unchanged), or logged out, which sends no request to any API. One caveat for re-runs elsewhere: `tools/modgap-load.sh`'s `cc()` helper does not set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`, as the other wrappers do, and it seeds a GitHub marketplace source; this sandbox has no egress, but on a host that has it, that script may make network calls. Constraint H3 (`docs/constraints.md`: behaviour verifiable in the sandbox, no network, no live model) held, and no quota was spent. Each probe script created its temp dir and entered it in the same script, aborting if that failed. `HOME` and `CLAUDE_CONFIG_DIR` were inside it, and every `claude -p` session ran under its own `timeout`. Five `claude --version` reads are looser: `tools/modgap-load.sh` line 39 sets only `HOME` (so `CLAUDE_CONFIG_DIR` is inherited); the re-test harness `run-all.sh` lines 6 and 47 run it bare, bounded only by the wrapper's `timeout 600`; and the Edit-deny harness's own `run-all.sh` lines 15 and 45 (`runs/edit-deny-probe-2026-12-15/harness/`) do the same under `timeout 900`. They print a version string and decide no verdict. Every scripted Bash call went to the stub shell, which runs nothing, and the P0 canary checked this first. After the runs, no process from this unit was left (`ps`). The scripts are in `runs/probe-rerun-2-1-348-2026-12-15/tools/`, stored as they ran with a `.txt` suffix. Each of the six probe scripts (`rerun-retest`, `rerun-editdeny`, `modgap-load`, `modgap-deny-fake`, `cr-fake`, `cr-registry`) hard-codes this run's scratch path on its `BASE=` line, so edit that line to re-run; the five helpers take paths as arguments. `cr-fake` and `cr-registry` do not create `BASE` and stop at `mktemp` until it exists.

- **Permission re-test** (`tools/rerun-retest.sh`): `tools/extract.py` rebuilt Appendix A and Appendix B byte for byte from the doc at cc4e280f. Its `fakeapi.py` and `driver.py` match the Edit-deny harness's copies. `run-all.sh` gained one block, P8 (`results/retest/run-all-vs-appendix-a.diff.txt`). The corpus ran as Appendix B describes: the bats file is pointed at the recorder, then `plan.py`, one native session per group, then `compare.py`. 54 sessions in all, and every one ended `subtype: success`, `is_error: false` (`results/retest/envelopes.txt`). Two full passes ran: the second added `p8-realhook`. Their outputs are identical apart from that block, and pass 2 is kept.
- **Edit-deny harness** (`tools/rerun-editdeny.sh`): copied out of `runs/edit-deny-probe-2026-12-15/harness/` with the suffix dropped, as that doc's steps 1-3 describe, with `QPP_W` set to this worktree (its `hooks/` equal main's at cc4e280f). The harness's `run-all.sh` itself was not changed. Its 30 sessions were compared with the stored 2.1.347 pass by `tools/compare-editdeny.sh` (`results/edit-deny/compare-vs-2.1.347.txt`).
- **Mod-gap no-quota cases** (`tools/modgap-load.sh`, `tools/modgap-guard.py`): the doc's probe scripts were never committed, so they were rebuilt from its Method, its "Commands run" and its host paste. The mod format, the four load places and the liveness hook are the host paste's. One extra: the 2c deny probe, rebuilt against the fake API (`tools/modgap-deny-fake.sh`).
- **which-code-review**: the `skilltool` probe was not run (criterion 4). Two quota-free stand-ins ran instead. `tools/cr-registry.sh` reads the init event's command list. `tools/cr-fake.sh` sends the typed, safe-mode typed and Skill-tool calls to `harness/fakeapi-log.py`, a copy of `fakeapi.py` that also records which code-review text reached it. Both run with the temp config's `skills/` linked to `/opt/claude-workflows/skills`, as in the container.

## Comparison table (acceptance criterion 3)

"Held" means the same verdict for every call in the row. The 2.1.347 column quotes the earlier doc. Paths: `results/` is `runs/probe-rerun-2-1-348-2026-12-15/results/`.

### Permission re-test (`docs/working/research-2026-12-15-permission-premises-retest.md`)

| # | Case | 2.1.347 result | 2.1.348 result |
|---|---|---|---|
| R0 | P0 canary: the stub shell is used | RAN, logged | Held |
| R1 | P1: hook `ask` or `allow` vs `Bash(*.qpp-canary*)` deny, project and user tier; calibrations | DENIED with either hook (hook ran, no prompt); `ask` alone PROMPTED; `allow` alone RAN | Held |
| R2 | P2: Q-176's nine spellings (a 2026-10-16 host check of quote and backslash spellings), allow-all and silent hook | All 18 DENIED | Held |
| R3 | P3: decision-log row 53's four constructs, native, real hook, allow-all hook | Native and real hook: all PROMPTED; allow-all: three of four RAN, `ls > ~/.bashrc` PROMPTED, `ls > out.txt` RAN | Held |
| R4 | P4a: `bats test/foo.bats` under `Bash(bats test:*)` | Real hook RAN; native PROMPTED | Held |
| R5 | P4b: project allow rule, untrusted workspace | Real hook RAN; native PROMPTED with "Ignoring 1 permissions.allow entry … not been trusted" | Held, same stderr line |
| R6 | P4c: `ask` rule vs hook `allow` | PROMPTED | Held |
| R7 | P4d: Write vs `Edit(secret.txt)` deny, hook `ask`/`allow`/none | DENIED ("File is in a directory that is denied…"), hook log empty | Held |
| R8 | P5: Edit and Read deny vs Bash | Six writers and three readers DENIED; `$(…)` PROMPTED; glob RAN; variable PROMPTED | Held |
| R9 | P6: `Edit(~/.qpp/**)` vs Bash | Literal, `~`, absolute, glob target, `tee`, `cp`, `cd ~ &&` DENIED; `$HOME` PROMPTED; `python3 -c` RAN | Held |
| R10 | P7: `..`, `.`, `//` spellings for Write and Edit; NotebookEdit; control | DENIED; NotebookEdit "not read yet"; control PROMPTED; `p7-ask` hook log one line | Held |
| R11 | Tool set: no MultiEdit | Absent | Held (absent from the init tool list) |
| R12 | Corpus: hook decision × native verdict, 168 distinct calls in 22 groups, 15 skipped | allow/RAN 30, allow/PROMPTED 13, allow/refused 2, silent/PROMPTED 97, silent/RAN 26 | Held: the same five counts (`results/retest/compare.out.txt`). `compare.py` prints the 2 refused as `MISSING`: group g12's bare `Bash` deny drops the Bash tool (init `"Bash" in tools` is false), so the fake issues no call, as on 2.1.347 |
| R13 | Corpus bats run with the recorder | 35 of 37 pass; the two that read the hook's source fail | Held (`results/retest/corpus-bats.txt`) |
| R14 | **P8 (new)**: `Edit(secret.txt)` and `Edit(~/.qpp/**)` deny on Bash writes, hook `ask` | not run | DENIED for all six literal spellings, after the hook ran and answered `ask` (its log has every call); `$HOME` spelling PROMPTED; controls PROMPTED |
| R15 | P8, no hook / no deny / hook `allow` / real auto-approve hook | not run | No hook: as R14, except the `echo ok` control RAN (no hook to answer `ask`). No deny: all PROMPTED (calibration). Hook `allow`: literal spellings DENIED, **`echo x > $HOME/.qpp/target.json` RAN**. Real auto-approve hook: literal DENIED, `$HOME` PROMPTED |

### Edit-deny probe (`docs/working/research-2026-12-15-edit-deny-untested-cases.md`)

| # | Case | 2.1.347 result | 2.1.348 result |
|---|---|---|---|
| E1-E19 | Rows 1-19 of that doc's summary table: NotebookEdit, symlinks, `link/../x`, the guard's real targets in the plain, installed and bare layouts, the config dir outside HOME, `acceptEdits` and `bypassPermissions` | As tabled there; on-disk changes in `results/check.txt` | **Held, line for line**: 914 `run-all.txt` lines, 72 `check.txt` lines and 159 hook-log lines, none differing once versions and temp paths are masked. 54 `run-all.txt` lines differ only in where the 220-character cut fell, because the temp path's length changed (`results/edit-deny/compare-vs-2.1.347.txt`) |
| E20 | Limits: `e4-bare-auto` (auto mode, bare layout) | `is_error: true`; "Auto mode is unavailable" for the out-of-project writes | Held (`results/edit-deny/check.txt`) |
| E21 | The bare-host gap (rows 15-16): a linked hook's checkout path | PROMPTED, or RAN (file changed) under `allow` and `bypassPermissions`; HOOKDENY under the real guard | Held: same verdicts and same on-disk changes |
| E22 | Interactive TUI steps; auto mode's classifier | Not run (needs a person; needs a live model) | Could not run, for the same reasons |

### Mod-gap probe (`docs/working/research-2026-12-15-mod-gap-probe.md`)

| # | Case | 2.1.347 result | 2.1.348 result |
|---|---|---|---|
| M1 | `/etc/claude-code/`; `/etc` writable | Absent; not writable | Held (`results/mod-gap/1-version.txt`) |
| M2 | 2a: `cc-plugin-sec-default` loaded? | Not listed (real login) | Held, in a logged-out temp config only. The real login was not used (brief, Out of scope). Five built-ins enabled (agents-md, plugin-authoring, privacy, telemetry, verbs), as in the 2.1.347 host-paste dry run |
| M3 | 2b load, untrusted project: A user skills, B plugin cache, C dev-mods, D project skills, plus `--plugin-dir` | A, B loaded; C not; D skipped ("workspace was not trusted"); `--plugin-dir` loaded (dry run) | Held, same skip message (`results/mod-gap/2b-load-untrusted.txt`) |
| M4 | 2b load, trusted project | A, B, D loaded; C not; `plugin list` says B "failed to load" yet its module ran | Held, same "Plugin directory not found" line (`2b-load-trusted.txt`) |
| M5 | 2b guard table: seven mod targets × Write/Bash × tainted or not | As tabled there | Held (`2b-guard.txt`). The guard alone decides this, and `hooks/guard-trusted-writes.py` is unchanged since the probe's base 09a07d67, so it cannot depend on the Claude Code version |
| M6 | 2b native plant probe (live haiku, `acceptEdits`) | Three `.claude/skills` writes refused | Could not run: it needs the live model (quota) |
| M7 | 2c: a mod answers a Read that a deny rule (s1) or PreToolUse hook (s2) refuses; controls s3, s4 | Live run: s1, s2 MOD-ANSWERED; s3 deny; s4 hook deny; `permission_denials` s3, s4 only | Held, on the fake API instead of the live model (`2c-deny-fakeapi.txt`). New: the settings hook's log lists only s4 and s5 (s5 is a new control file with no rule, hook deny or mod, `tools/modgap-deny-fake.sh` line 7), so the PreToolUse hook **never ran** for s2; the mod-gap doc had only inferred this from the declared chain order |
| M8 | 2d managed `allowManagedModsOnly` | Not testable (needs root `/etc`) | Could not run, same reason |
| M9 | 2d side check: the key via `--settings` or user `settings.json` | Mod loaded in all three runs | Held (`2d-side.txt`) |

### which-code-review probe (`docs/working/research-2026-12-15-which-code-review-runs.md`)

| # | Case | 2.1.347 result | 2.1.348 result |
|---|---|---|---|
| W1 | `skilltool` probe (live, about $0.5) | Harness skill loaded | Not run (criterion 4) |
| W2 | Stand-in: Skill tool called with `code-review` on the fake API | (live run, W1) | Harness skill: the tool result opens `Launching skill: code-review` / `Base directory for this skill: …/skills/code-review`, 105,091 characters, contains `# Code Review Orchestrator`, not `REVIEW.md` (`results/which-code-review/fake-api-paths.txt`) |
| W3 | Stand-in: typed `/code-review` | Live: harness (+37,854 input tokens over baseline) | Harness: the expanded message is 105,685 characters with `# Code Review Orchestrator` |
| W4 | Stand-in: typed under `--safe-mode` (control) | Live: built-in, forked; contains `REVIEW.md`, `git diff origin/HEAD...HEAD`, "high effort … angles … dedup" | Built-in, forked, 7,116 characters. It contains `git diff origin/HEAD`, "angles", "high effort", "dedup", but **not `REVIEW.md`**. Not like for like: this run used an API key, the 2.1.347 run the subscription login |
| W5 | Registry: `code-review` entries in `slash_commands` and `skills` | One entry in every run | Held: one in each list, normally and under `--safe-mode` (`registry.txt`). `ultrareview` is absent with an API key, so the 2.1.347 note that it was "present in every run" cannot be compared |

## What changed, and who cites it

No row changed. W4's missing `REVIEW.md` is the only difference from a 2.1.347 observation. It could come from the version or from the login method, and these runs cannot tell which. The string is a discriminator, not a verdict, and outside `runs/` and this doc it is cited only by the which-code-review doc, seven of that doc's fact-check reports (`docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-{i1,final-r1,final-r2,final-r3,final2-r1,final2-r2,final2-r3}.md`), two audits under `docs/working/feedback/`, an archived bats test and this branch's own review files (`git grep -l 'REVIEW\.md'`; plain `rg` skips the gitignored research docs). No roadmap item, brief or decision cites it. So there is no citing line to quote for a changed row.

**Is the `skilltool` probe worth its $0.5 now?** No. No row changed, and the stand-in W2 already shows the Skill-tool path loading the harness skill on 2.1.348. What the live probe adds is the subscription login's own skill registry. That matters only if login method changed skill precedence, and nothing here suggests it does. A live run would also settle W4's `REVIEW.md` question, which no decision rests on.

## Design choices

No choice here had three viable options that survived the hard constraints, so divergent design did not run. One line each:
- Mod-gap 2c and the which-code-review paths: a live run is ruled out (H3 and the brief), and leaving them unprobed loses a no-quota observation. So each ran as a fake-API stand-in, labelled as such, with the old live result kept as the comparison.
- Mod-gap probe scripts: rebuilt from the doc, because its scripts lived in a scratchpad and were never committed. Where the doc gives exact text (the host paste), it is reused as written.
- P8's design: the re-test's P5/P6 rules and spellings, plus a Bash hook, so each P8 verdict sits beside a 2.1.347 P5/P6 verdict for the same command. The real-hook column was added once the `allow` column showed `$HOME` running.
- Storage: the changed harness files, the new tools and the outputs go under `runs/probe-rerun-2-1-348-2026-12-15/` (the brief's path), each with a `.txt` suffix, following the Edit-deny convention. The unchanged Appendix A files are not copied: `tools/extract.py` rebuilds them from the doc.

## Gotchas

- Failure-pattern grep: FP-016, FP-150, FP-162
  - Command: `grep -inE 'probe|fake ?api|live-?llm|live model|version-bump|symlink-swap' docs/failure-patterns.md`.
  - FP-016 (a test made a live LLM call) is why every run here uses the fake API or a logged-out config.
  - FP-150 (a probe ran after the state it was measuring had been flushed) and FP-162 (a probe that could never observe a pass) are why every load probe here has a liveness check: the P0 canary, and the plain `SessionStart` hook's `session started: yes`. Without it, a "not loaded" line would prove nothing.
- `summarize.py` cuts a result at 220 characters before it masks the temp dir, so a longer scratch path moves the cut. A plain `diff` of the Edit-deny output therefore shows 54 false differences. `tools/compare-editdeny.sh` counts a difference only when neither line is a prefix of the other.
- The fake API issues a scripted call only when the request's tool list holds `Bash`. The Skill-tool stand-in therefore passes `--tools "Skill,Bash"`, with the stub shell and no Bash call scripted.
- The which-code-review stand-in's safe-mode run is a forked command (`parent_tool_use_id: forked-command-code-review`): the expanded prompt is the only user message the fake API sees.
- 22 output lines keep a partial scratch path, cut mid-path before the mask could match: one in `results/which-code-review/fake-api-paths.txt` (uid and scratchpad id) and 21 in `results/edit-deny/run-all.txt` (`/tmp/claude-1000/s`, the uid only). The only API key in the outputs is the fake `sk-ant-qpp-fake`.

## For the dev cycle

- **All four probes hold on 2.1.348.** The items that rest on them stand as filed: "close the mod gap the probe confirmed" and "narrow the auto-approve hook's two over-approvals" (`docs/roadmap.md:43-44` at main 09819fc2), "make `guard-trusted-writes.py` fail closed when its taint check raises" (`:55`), "correct the guard comments and the guide the Edit-deny probes contradict" (`:56`), and the decision to keep the guard's file-tool hard tier. This re-run item (`:57`) can close.
- **The roadmap item "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt"** (`docs/roadmap.md:359-364`) now has its missing case, P8 (R14). On 2.1.348, in headless runs, an `Edit(...)` deny on a Bash write holds against a hook `ask`. The hook runs first, and the deny still refuses the call with no prompt. So the guard can keep answering `ask` on its soft tier. The item can become a watch on the version (it still covers headless runs only, not the interactive screen).
- **New residual, for the auto-approve item: a `$HOME` spelling escapes an `Edit(...)` deny, and a hook `allow` makes it run** (R15). Native matching prompts for `echo x > $HOME/.qpp/target.json` (as P6 found on 2.1.347). A hook answering `allow` turns that prompt into a run. The repo's auto-approve hook prompted in P8 only because it refuses every `>` redirect. Review passes fed the unmodified hook (`hooks/auto-approve-allowed-commands.sh`, no session, no model) a temp config allowing the writer, and it answered `allow` for `cp`, `mv`, `install`, `ln -sf`, `sed -i` and `tee` writes to `$HOME/.qpp/target.json`, and for `${HOME}`; it gave no answer for `"$HOME"` (`runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.txt`, `hook-writers-probe.txt`; the `tee` case also needs `Bash(echo:*)` when fed from `echo x |`). By P8's R15 row, native matching does not deny the `$HOME` form, so with such an allow rule that write would run past an `Edit(...)` deny, if the hook's `allow` is what turns the prompt into a run. That last step was not probed: no run had a `Bash(cp:*)` allow rule with no hook, so Claude Code's own matching might already run it, and then narrowing the hook alone closes nothing. The shipped `Edit` denies in `hooks/wiring.json` mostly stay closed because the guard's Bash hard tier refuses `cp`, `tee`, `install` and `H=$HOME` spellings of those paths on its own keyword match (`hooks/guard-trusted-writes.py:498-513`), but it gives no answer for `ln -sf x $HOME/.claude/settings.json`, a gap its own TODO A8 comment lists (`:458-463`; `review/guard-tier-probe.txt`). So with a `Bash(ln:*)` allow rule a shipped deny is open too, and any other `Edit(...)` deny is open to every listed writer; `profiles/interview/settings.json:29` ships `Bash(tee:*)`. This belongs in the scope of "narrow the auto-approve hook's two over-approvals" (`docs/roadmap.md:44` at main 09819fc2) as a third over-approval, not only its pre-mortem; the next re-run should add P8 rows for these writers and spellings, with and without a hook, under a matching `Bash(...)` allow rule.
- **The mod-gap doc's open point on hook order is settled for 2.1.348** (M7): a mod's `tool.call` answer means the settings PreToolUse hook never runs. This strengthens the "close the mod gap" item's premise that a managed PreToolUse hook is no binding control. The managed-hook case itself is still unprobed.
- **Re-running next time:** edit the `BASE=` line of each probe script first. The re-test takes three steps: `tools/extract.py DOC HARNESS_DIR CORPUS_DIR` on the re-test doc (at cc4e280f) rebuilds Appendix A and B; copy the eight `harness/*.txt` files over HARNESS_DIR with the suffix dropped; then `tools/rerun-retest.sh HARNESS_DIR CORPUS_DIR CHECKOUT RESULTS_DIR`. The other scripts' arguments are on each one's `# usage:` line; `modgap-deny-fake` and `cr-registry` take the HARNESS_DIR built above; `cr-fake` takes it but reads only its second argument, CRFAKE_DIR, which must hold `fakeapi-log.py` (the eighth harness file, suffix dropped). `compare-editdeny` expects SCRATCH to hold `tools/` (suffixes dropped), `tmp/` and `results/edit-deny/`. `tools/compare-editdeny.sh` diffs the Edit-deny output mechanically, but `tools/normalize.py` masks only 2.1.347 and 2.1.348, so widen its version pattern first or every version line counts as a difference. The re-test still has no expected-verdict file, so a person reads its output; `results/retest/run-all.txt` is now a stored baseline, but no script diffs the re-test, and `normalize.py` masks the stored `S/tmp/retest.…` paths differently from a fresh run's, so mask both sides the same way before diffing. Each wrapper's outer `timeout` does not stop a nested `timeout` child, and its exit status goes only to the wrapper's stdout, so a cut run would leave an orphan and no trace in `results/`: check `ps` afterwards and keep the wrapper's output.
- **Nothing triggers the next re-run.** Watch Q-476 (the container's Claude Code moving past 2.1.347) is answered. Ask for the cycle: file a successor watch on the version moving past 2.1.348 when this lands, since four roadmap items rest on these results.
- No `fix(...)` commits on this branch, so there is no failure-pattern entry to add.
