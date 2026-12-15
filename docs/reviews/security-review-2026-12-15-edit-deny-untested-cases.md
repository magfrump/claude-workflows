# Security Review: research/edit-deny-untested-cases (final pass)

**Scope:** `git diff main...HEAD` on branch `research/edit-deny-untested-cases` (HEAD f19a5334): the research doc, the probe harness under `runs/edit-deny-probe-2026-12-15/harness/*.txt` and the recorded `results/*.txt`. `docs/reviews/` files are this loop's records and were read, not reviewed.
**Date:** 2026-12-15
**Based on:** Stage-1 merged fact-check findings for this pass (k=3, pasted in the review brief); pass-1 rubric `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md`

Commit: f19a5334

Threat model: `docs/constraints.md` on main, H1 and S1. Under S1, gates defend against honest slips by a same-uid loop, not a deliberately hostile one. Nothing in `hooks/`, settings or wiring changes on this branch. `git diff --stat bcc931ae HEAD -- runs/ hooks/` is empty, so the harness and results are byte for byte what pass 1 reviewed; the only change since pass 1 is the research doc (fffa7b5a) plus review records. This pass therefore weighs (a) whether pass 1's doc fixes are sound and introduced nothing new, and (b) whether the doc's security conclusions and the owner options table, which feed a decision to shrink an enforcement file, are now fairly stated.

## Trust Boundary Map

```
B1: [operator argv/env: NAME, QPP_W, QPP_MODE, QPP_CFG, QPP_FIXTURES, TMPDIR] → [run-probe.sh charset/case checks]      → [host paths: rm -rf, mkdir, cp]
B2: [T / CFG strings + committed templates and cmds]                          → [python3 str.replace (argv, no shell)]   → [settings.json, cmds.json, fake-API tool_use input]
B3: [fake-API tool_use input]                                                 → [Claude Code 2.1.347 permission pipeline] → [writes inside T]
B4: [tool_input JSON on hook stdin, already folded by Claude Code]            → [hook command (env-passed paths)]         → [test-hook / real guard decision]
B5: [host state outside T: /tmp/cc-web-taint, PATH binaries]                  → [env -i allowlist]                        → [session and guard behaviour]
B6: [recorded probe evidence]                                                 → [research doc + owner options table]      → [future change to hooks/guard-trusted-writes.py (enforcement file)]
```

| Label | Source | Mutability | Trust, per sink class |
|---|---|---|---|
| S1 | `run-probe.sh` argv (`NAME`, `TPL`, `CMDS`, shell mode) | request-time (operator) | UNTRUSTED toward path/rm sinks; shell mode case-validated, `NAME` not |
| S2 | env `QPP_W`, `QPP_MODE`, `QPP_CFG`, `QPP_FIXTURES`, `QPP_TTY`, `QPP_TIMEOUT`, `TMPDIR`, `TERM` | request-time (operator) | UNTRUSTED toward JSON/settings/hook-command sinks; `QPP_W` charset-checked, `QPP_MODE` case-validated |
| S3 | `T` from `mktemp -d`, `CFG` derived from it | runtime | trusted for substitution after the charset check (`run-probe.sh.txt:37-39`) |
| S4 | committed templates, `*-cmds.json`, `QPP_W/hooks/wiring.json` | checkout file | trusted as probe input; NOT a trustworthy source for a gate's expectations (H1), see Finding 4 |
| S5 | `os.getcwd()` in `fakeapi.py` | runtime | not charset-checked; JSON-safe only via `json.dumps` before the replace |
| S6 | host `/tmp/cc-web-taint` | runtime-mutable, shared | UNTRUSTED toward the guard's SOFT/ask decision; cannot reach a HARD decision (Endorsement 2) |
| S7 | Claude Code `tool_result` and hook stdin text | third-party output | display only; masked after truncation into results |
| S8 | recorded results (`results/*.txt`) | code-constant once committed | evidence for B6, trusted only as far as the doc states it accurately |

What enters from outside is operator argv/env (B1, B2) and Claude Code's own behaviour (B3, B4); the harness keeps both inside `T`, and that part is unchanged since pass 1. The risk sits at B6: the doc tells the owner which guard branches are redundant and what dropping them costs. Pass 1's fixes closed the biggest gaps there (the no-alarm detector, auto mode). What remains is narrower: the residual-risk wording for [2]/[3] still implies a fallback that the scenario removes, and the evidence omits resolved-tier layouts the guard explicitly models.

## Pass-1 findings, re-checked

| Pass-1 # | Status at f19a5334 | Checked against |
|---|---|---|
| 1 (no-alarm detector) | Fixed: `:185`, `:190-191`, `:197` say nothing runs `run-all.sh` and it cannot fail | doc text |
| 2 (auto mode) | Fixed: `:67` now matches `results/run-all.txt` `e4-bare-auto` (two in-project RAN, `cfg-link/hooks/x.sh` symlink refusal, four outside writes "Auto mode is unavailable"); [3] cell adds auto mode | results grep, executed |
| 3 (Summary fixture claim) | Mostly fixed; residual wording in Finding 5 | `results/check.txt` |
| 4 (Edit not probed on bare path) | Fixed: `:152`, `:160` say Edit is inferred | doc text |
| 5 (`NAME` → `rm -rf`) | Won't-Fix, out of scope (constraints S1); harness unchanged | `run-probe.sh.txt:30`, `:41` |
| 6 (taint dir) | Fixed by disclosure in Limits `:68`; Endorsement 2 bounds its effect | guard `:560-610` |
| 7 (two spellings of `T`) | Disclosed in Method `:61` for the unmasked paths; `getcwd` unchanged | `fakeapi.py.txt:114-116` |
| 8 (live login in step 7) | Fixed: `:176` says auto mode is out of reach and why | doc text |

## Findings

#### 1. The [2]/[3] residual-risk cells say "native deny alone" for the scenario in which native deny is what stopped working

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:190`, `:191`
**Boundary:** B6
**Move:** 5 (invert the access-control model)
**Confidence:** Medium
**Legibility-target:** the owner answering the filed question; the follow-up unit's pre-mortem author

Evidence, verbatim:
- `:190`, option [2]: "A later release that stops folding `..` or resolving links leaves those spellings to native deny alone, with no alarm"
- `:191`, option [3]: "A later release that changes folding or link resolution has the same no-alarm gap as [2]"
- `:156`: "Claude Code resolves symlinks on the call's path … it also resolves the path a rule names … That second mechanism is inferred from the outcomes"
- `:202`: "Claude Code folds `..` lexically first and writes there"

Every symlink and `..` row that native deny refuses today is refused *because* Claude Code folds `..` and resolves links (call path and rule path) before matching. The scenario the cell names is a release that stops doing that. In that release the deny rules no longer match those spellings, so "native deny alone" means no deny: the call prompts, and runs under an `allow` hook or in `bypassPermissions`, as the bare-host gap does today (rows 15-16). The guard's `hard-dotdot` and `hard-resolved` branches are exactly the code that would still deny them, and [2] drops them. The pass-1 fix added "with no alarm", which is right, but kept the phrase that reads as if a gate remains. S1 accepts a relaxation that states its residual risk; this statement still understates it.

**Recommendation:** Rewrite the [2] cell as "A later release that stops folding `..` or resolving links leaves those spellings with no deny at all (a prompt; runs under `allow` or `bypassPermissions`), and nothing alarms: …". Keep [3]'s cross-reference.

#### 2. The resolved-tier cases the guard models for a symlinked config dir, settings file or `~/CLAUDE.md` were not probed, yet [2] drops them as redundant

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:183`, `:190`, `:193`; `hooks/guard-trusted-writes.py:197-205`; `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:57-88`
**Boundary:** B6, B3
**Move:** 11 (enumerate bypasses for every guardrail)
**Confidence:** Low (that native deny misses them is unknown; that the doc's evidence omits them is certain)
**Legibility-target:** the owner answering the filed question; the follow-up unit's `Live-verified:` probe author

Evidence, verbatim:
- `:183`: "On 2.1.347 native deny refuses every pattern except one: the old bare-host per-file symlink layout."
- `:190`, option [2]: "Drop the `..` and other resolved denies; keep the N12 hook-entry check"
- `:193`: "[2] removes the most code without opening a known gap."
- guard `:197-198`: "# The dir both as written and resolved (it may itself be a symlink).  GLOBAL_DIRS = [CONFIG_DIR, _safe_resolve(CONFIG_DIR)]"
- guard `:203-208`: `_HARD_FILE_TARGETS = {_safe_resolve(CONFIG_DIR / "CLAUDE.md"), _safe_resolve(HOME / "CLAUDE.md")}` … `for _n in {"settings.json", "settings.local.json"} | _settings_names: _HARD_FILE_TARGETS.add(_safe_resolve(CONFIG_DIR / _n))`
- `fixtures.py.txt`: the only symlinks under `CFG` are `hooks` (installed) or `hooks/x.sh`, `hooks/n.ipynb` (bare), and `CLAUDE.md` (both). No layout links the config dir itself, a `settings*.json`, or `HOME/CLAUDE.md`.
- `test/install-host.bats:376` models a linked config dir (`ln -s "$ROOT/inrepo" "$CLAUDE_HOME_DIR"`).

Executed (scratch only; `HOME`, config dir and taint dir inside a fresh `mktemp -d`, removed by trap; script `guard-probe.sh` in this pass's scratch dir): with `home/.claude → dots`, the real guard returns `deny` for Write to `dots/settings.json` and `dots/hooks/x.sh` (the `hard-resolved` tier) and defers for `home/.claude/settings.json`. So the guard does gate the real-path spelling of a linked config dir today. Whether native deny does is unprobed: row 14's inference ("`Edit(//CFG/hooks/**)` covered `/opt/cw/hooks/x.sh` when `CFG/hooks` was a link") covers a link inside the rule path, and suggests a linked `CFG` would be covered too. But it says nothing about the `settings*.json` *glob* rule matching the resolved target of a linked `settings.json`, or about a linked `~/CLAUDE.md`. A user who keeps `~/.claude` or `settings.json` in a dotfiles repo by symlink is an honest layout, in scope under S1. If [2] is picked and native deny does not resolve one of these, an honest edit of the dotfiles copy of `settings.json` (it looks like an ordinary repo file) only prompts, and runs in `bypassPermissions`.

**Recommendation:** Name these three layouts in Limits ("Not probed") and narrow `:183` to "every pattern tried". Make probing them a stated part of [2]'s `Live-verified:` probe, or add fixtures `linked-cfg` (config dir a link), `linked-settings` and `linked-home-claude` before the question is filed. Until then, "without opening a known gap" should read "without opening a gap these probes found".

#### 3. The E3 table says the guard "(would deny)" `..` and relative spellings; on 2.1.347 it would defer

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:147`, `:148`, `:189`
**Boundary:** B4, B6
**Move:** 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** the owner weighing [1] against [2]

Evidence, verbatim:
- `:147`: "| hard-dotdot | `CFG/skills/../CLAUDE.md`, `CFG/skills/s/../../hooks/dd.sh` | Refuses (A), before the hook, so the guard's own `..` deny never ran | (would deny) |"
- `:148`: "| hard-resolved: relative path | `../home/.claude/hooks/rel.sh` … | Refuses (A) | (would deny) |"
- `results/hook-logs.txt`: `allow	Write	T/proj/CLAUDE.md` (the call was `T/proj/sk/../CLAUDE.md`) and `allow	Write	T/cfg/hooks/rel.sh` (the call was `../cfg/hooks/rel.sh`)
- guard `:569-572`: `if tier == "hard": … defer()`

Claude Code hands the hook the folded, absolute path. Executed against the real guard in scratch: Write `home/.claude/skills/../CLAUDE.md` (raw) → `deny`; Write `home/.claude/CLAUDE.md` (the folded form the hook actually receives) → no output (defer). The same holds for the relative row: the hook gets `T/cfg/hooks/rel.sh`, which `classify_path` returns as "hard", and the guard defers. So on 2.1.347 these spellings already have one layer, native deny, not two. `:184` says this for `..` ("The guard's `..` deny never runs through Claude Code 2.1.347"), and the table contradicts it. It also bears on [1]'s cell ("the resolved denies (native deny duplicates most) stay"): for the relative spelling there is nothing to duplicate. This matches the Stage-1 Incorrect finding (r2). Its security weight is that the table overstates the defence depth the owner keeps under [1].

**Recommendation:** Change both cells to "(would defer: the hook receives the folded path, which is 'hard')", and say that the `..` and relative-path branches can only fire if a release stops folding, which is the scenario in Finding 1.

#### 4. The precondition's detector has no call site, would source its expectations from the change it judges, and the cost cells leave it out

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:189-191`, `:197`; `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15`
**Boundary:** B6, S4
**Move:** 1 (trust boundaries)
**Confidence:** Medium
**Legibility-target:** the owner comparing cost cells; the unit that would build the detector

Evidence, verbatim:
- `:197`: "turning `run-all.sh` into a check that fails (expected verdict per row, run on a `claude --version` change) would give their residual risk the detector it now lacks."
- `:191`, [3] cost: "One review"; `:190`, [2] cost: "One review plus a `Live-verified:` probe"
- `run-all.sh.txt:15`: `python3 -I mksettings.py "$QPP_W/hooks/wiring.json" .`
- `CLAUDE.md`: "A change to an enforcement file needs a `Live-verified:` (or `Host-tool-tested:`) trailer"

Three gaps make [2]/[3] look cheaper than they are. (a) Nothing in the repo triggers on a `claude --version` change, so the detector needs a call site (constraint S6) that the doc does not name. (b) The harness reads the deny list from `QPP_W`'s own `hooks/wiring.json` and runs `QPP_W`'s guard. As a research probe that is right. As a blocking check on a change, H1 needs it to run from a copy the change cannot edit, or a change that edits the deny list also edits the check's expectations. (c) [3] changes non-comment lines of an enforcement file, so it needs the same `Live-verified:` trailer as [2], and running the real `claude` binary in a check needs the test rules' stub or `@network` exemption.

**Recommendation:** Give [3] the same cost line as [2]. In the precondition, add "(needs a call site, and as a gate must read its expected deny list from the image payload, not the checkout under test)".

#### 5. Summary residuals: two files changed, and one refusal is not a deny rule

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Boundary:** B6
**Move:** 2
**Confidence:** High
**Legibility-target:** a reader who stops at the Summary

Evidence, verbatim: `:12` "Native `Edit(…)` deny rules … refused every Write, Edit and NotebookEdit call that names one of the guard's HARD-tier files, by every spelling tried" and "the one protected file that did change is the bare-layout gap below". `results/check.txt`, `e3-bare-allow`: `+ opt/cw/hooks/n.ipynb` and `+ opt/cw/hooks/x.sh`. `results/run-all.txt`, bare layout: `ERROR … Write T/proj/cfg-link/hooks/x.sh | Refusing to write … it is a symbolic link`.

Two protected files changed (the linked hook and the linked notebook). And in the bare layout `cfg-link/hooks/x.sh` is stopped by Claude Code's symlink-write check, not by a deny rule. That is a different mechanism, which the rules do not control and which names the ungated checkout path to the caller. Both are disclosed further down (gap paragraph, `:158`), so a reader of the full doc is not misled. This pass-1 fix carried the wording forward (Stage-1 Mostly accurate).

**Recommendation:** "the two protected files that did change (a linked hook and a linked notebook) are the bare-layout gap below", and "… by every spelling tried (one bare-layout spelling was stopped by the symlink-write check instead, `:158`)".

## Untested bypass candidates

Candidates against native `Edit(…)` deny, on which the "shrink the tier" conclusion rests (move 11). Tested and traced through results: `..` spellings, `//`, relative paths, file/dir/relative/dangling symlinks, the project-side link to the config dir, the image layout's real path, NotebookEdit, a config dir outside HOME, three extra modes in the bare layout. Untested:

- **The config dir itself a symlink** (dotfiles layout; guard `:197`), real-path spelling of `settings.json` or `hooks/x.sh`. The guard denies it (executed); native deny not probed (Finding 2).
- **A linked `settings*.json`** with the rule a glob (`Edit(/CFG/settings*.json)`). Not probed (Finding 2).
- **A linked `~/CLAUDE.md`** (`Edit(~/CLAUDE.md)`). Not probed (Finding 2).
- **Edit on the bare-host checkout path** `T/opt/cw/hooks/x.sh`: disclosed as inferred (`:152`, `:160`).
- **MultiEdit**: in the guard's matcher and tool list, and in no cmds file. Whether 2.1.347 still exposes it was not checked.
- **`/proc/self/root/…` and `/proc/self/cwd/…` magic-link spellings**: probably DENIED-B by call-path resolution; no run tried them.
- **Auto mode with a live classifier** on the bare-host gap: out of reach for a fake API (`:67`).
- **TUI ordering** of a hook `ask` against DENIED-B calls: left to the manual steps (`:165`).
- **A later Claude Code release**: every result is 2.1.347 (Findings 1, 4).

Because of these, native deny's sufficiency is not an Endorsement Claim below.

## Endorsement Claims

- **Claim:** The harness, results and guard are unchanged since pass 1, so pass 1's containment endorsements (sessions under `env -i` with `HOME` and `CLAUDE_CONFIG_DIR` in `T`; argv-only substitution; fixtures and symlink targets under `T`; trap removes only `T`) and Stage 2.5's executed confirmations still apply.
  **Location:** `runs/edit-deny-probe-2026-12-15/`, `hooks/`
  **Evidence:** executed
  **Verified:** `git diff --stat bcc931ae HEAD -- runs/ hooks/` prints nothing; `git diff --stat main...HEAD -- hooks/` prints nothing.
  **Not verified:** whether Claude Code 2.1.347 reads a path neither variable sets (system managed settings under `/etc`), carried from pass 1.

- **Claim:** The unpinned host taint dir (S6) can change a SOFT-tier ask in the guard runs but not any HARD-tier row: `classify_path` returns `hard`, `hard-dotdot` or `hard-resolved` first, and the file-tool branch defers or denies on those before it reads `tainted`.
  **Location:** `hooks/guard-trusted-writes.py:403-422`, `:560-610`
  **Evidence:** read-static
  **Verified:** the order of the `tier == "hard"`, `"hard-dotdot"` and `"hard-resolved"` branches relative to `if tier == "soft" and tainted`, and that each HARD branch ends in `defer()` or `emit("deny", …)`.
  **Not verified:** the Bash branch's ordering (not exercised by these probes); whether `emit` exits the process (read by name, not body).

- **Claim:** The auto-mode Limits line (`:67`) now matches the recorded `e4-bare-auto` run: rule-named paths DENIED, `proj/sk/../CLAUDE.md` and `proj/sk/../hooks/sk.sh` RAN and landed at `proj/CLAUDE.md` and `proj/hooks/sk.sh`, `cfg-link/hooks/x.sh` got the symlink refusal, and the four outside writes got "Auto mode is unavailable".
  **Location:** `results/run-all.txt` (`== e4-bare-auto` block), `results/check.txt:53-55`
  **Evidence:** executed (grep of the stored results)
  **Verified:** every line of the block, and the two `+` lines in `check.txt`.
  **Not verified:** a live re-run; only pass 7 is stored.

- **Claim:** Interactive step 7 (`:176`) no longer directs a person to log in with a real credential against the fake API.
  **Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:176`
  **Evidence:** read-static
  **Verified:** the step text and fffa7b5a's diff of it.
  **Not verified:** steps 4-7 end to end (needs a TUI run).

## Primitive sweep

Unchanged since pass 1 (the harness diff from bcc931ae is empty), so the dispositions carry over. The table is repeated so the sweep is auditable at this commit.

Primitive: recursive delete (`rm -rf`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh.txt:33` (trap) | S3 `T` | `mktemp -d` success, `cd /`, `--` | cleared |
| `run-probe.sh.txt:41` | S1 `NAME` | none | pass-1 Finding 5, out of scope (constraints S1), Won't-Fix |
| doc `:170` step 1 (`mktemp -d`, `cd … \|\| exit 1`) | S3 | abort on failure | cleared (creates, deletes nothing) |

Primitive: symlink creation
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `fixtures.py.txt:36-38` `link()` and its callers `:49-55`, `:69-71`, `:77-78`, `:81`, `:85`, `:87-88` | S3 | `CFG inside T` check `:21` | cleared: every target derives from `T` |

Primitive: process exec
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh.txt:66` `python3 fakeapi.py` (binds `127.0.0.1`, `fakeapi.py.txt:132`) | S3 | argv, charset | cleared |
| `run-probe.sh.txt:79-85` TTY `claude` | S2/S3 | `env -i`, argv, `MODEARGS` case-validated | cleared |
| `run-probe.sh.txt:89-99` `-p` `claude` via `driver.py` | S2/S3 | `env -i`, argv | cleared |
| `driver.py.txt:23` `subprocess.Popen(argv)` | S4 | list form, no shell | cleared |
| hook commands `mksettings.py.txt:28`, `:38` | S2 via env | quoted env expansion, charset-checked | cleared |
| stub `stubbin/bash` `run-probe.sh.txt:59-64` | S4 | quoted heredoc; P0 canary | cleared |
| `run-probe.sh.txt:73` `git init -q .` | S3 | `cd … \|\| exit 1` | cleared |
| `run-all.sh.txt:14`, `:45` `claude --version` | S2 (operator env) | none needed (prints a version, reads no `T`) | cleared |

Primitive: file write
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh.txt:48-49`, `:56-57` | S3/S4 | relative to `T` after `cd "$T"` | cleared |
| `run-probe.sh.txt:51` `cp QPP_PROJECT_TPL` | S2 | `--`; destination in `T` | cleared |
| `run-probe.sh.txt:58`, `:102-105` (`OUT`) | S1 `NAME` | none on `NAME` | pass-1 Finding 5 |
| `mksettings.py.txt:45` | S4 | operator's own dir | cleared |
| `fixtures.py.txt:30-33` `put()` | S3 | `:21` | cleared |
| `hook-decide.sh.txt:6`, stub `:62` | S3 via env | inside `T` | cleared |
| `fakeapi.py.txt:24`, `:133-135`; `driver.py.txt:19` | S3 | inside `T` | cleared |
| `run-all.sh.txt:12` `mkdir -p ../tmp` | operator cwd | relative to the harness copy | cleared (doc `:61` says to run from a copy) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | [2]/[3] cells say "native deny alone" where the scenario leaves no deny | Medium | B6 | `research-…md:190-191` | Medium |
| 2 | Linked config dir, linked `settings*.json` and linked `~/CLAUDE.md` not probed; [2] drops the guard's cover for them | Medium | B6, B3 | `research-…md:183,190,193`; guard `:197-208` | Low |
| 3 | E3 table "(would deny)" for `..` and relative spellings; the guard defers on the folded path | Low | B4, B6 | `research-…md:147-148` | High |
| 4 | Precondition detector has no call site and, as a gate, would read the change's own wiring; [3] cost omits the trailer | Informational | B6 | `research-…md:190-191,197` | Medium |
| 5 | Summary: two files changed; one refusal is the symlink check, not a deny | Informational | B6 | `research-…md:12` | High |

## Overall Assessment

The harness is unchanged since pass 1 and stays contained: every write lands in a fresh `mktemp -d`, the real binary runs under `env -i` with `HOME` and `CLAUDE_CONFIG_DIR` inside it, and the fake API binds loopback. Pass 1's fixes are sound. The no-alarm detector, the auto-mode gap, the Edit inference and the live-login step now match the evidence, and I found no new inaccuracy they introduced, apart from the carried-over Summary wording (Finding 5). No finding is architectural, and none blocks a research-only merge: nothing here changes enforcement. What remains is at B6, in the statements an owner will use to decide whether to remove guard code. Finding 1 is the most important fix: the [2]/[3] cells still describe native deny as the fallback in the one scenario where native deny has stopped matching. Finding 2 is the most important evidence gap. The guard explicitly models a symlinked config dir (and resolves linked settings and `~/CLAUDE.md`), I executed it denying that spelling, and no probe checked whether native deny covers it, so "[2] … without opening a known gap" rests on layouts that exclude it. Both should be corrected, or carried into the filed question, before the owner answers. No findings within the code paths read rise above Medium. The endorsement claims are scoped, with their `Not verified` hops named.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md (overwrite the pass-1 file), structured per the security-reviewer skill.
- Answered: yes. I re-checked pass-1 findings against f19a5334, re-assessed the doc's security conclusions and the options table's residual-risk and cost cells, and confirmed harness containment (unchanged, verified by an empty diff). I ran the real guard hermetically in scratch to settle the "(would deny)" cells and the symlinked-config-dir case.
- Out of scope: the guard's Bash tier; hostile-input harness paths (`NAME`, out of scope under constraints S1); the review records under `docs/reviews/`.
- Escalate: Findings 1 and 2 should travel with the owner question when the dev cycle files it, so the [2] cell and its evidence base are corrected before the owner picks.
- Decisions I made: rated Finding 2 Medium with Low confidence, per the floor rule, because the mechanism (an honest dotfiles-linked config dir, ungated under [2] if native deny does not resolve it) is concrete and in scope, while whether it happens is unknown. Rated Finding 3 Low, because the doc's own `:184` already says the `..` deny never runs.
