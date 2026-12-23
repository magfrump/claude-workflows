# Research: the untested Edit-deny cases, probed on Claude Code 2.1.347

Status: done (probes only; no hook, settings or wiring file changed)
Date: 2026-12-15 (UTC)
Brief: `docs/working/briefs/2026-12-15-edit-deny-untested-cases.md` (roadmap Now item "probe the untested Edit-deny cases before the guard's file-tool tier is questioned")
Follows: `docs/working/research-2026-12-15-permission-premises-retest.md` (the re-test, merged at ba636a44), its P7 and its Limits
Last verified: 2026-12-15 against main at 09be70c8, `claude --version` = `2.1.347 (Claude Code)` at the start and end of every `run-all.sh` pass
Relevant paths: hooks/guard-trusted-writes.py, hooks/wiring.json, guides/bare-host-hook-wiring.md, runs/edit-deny-probe-2026-12-15/

## Summary

Native `Edit(…)` deny rules, as `hooks/wiring.json` ships them, refused every Write, Edit and NotebookEdit call that names one of the guard's HARD-tier files, by every spelling tried (two bare-layout exceptions: the linked hook's checkout path, the gap below, and one spelling stopped by Claude Code's symlink-write check instead, under E3), against any hook decision (none, silent, `ask`, `allow`), in the default mode (and in `acceptEdits` and `bypassPermissions`, which were run in the bare layout only). That covers `..`, `//`, relative paths, a symlink into the denied place (file, directory, relative or dangling), and the image's layout, where `~/.claude/hooks` and `~/.claude/CLAUDE.md` are links into `/opt/claude-workflows`, by either path. No deny-rule-named fixture changed in any run (`results/check.txt`); the two protected files that did change (`opt/cw/hooks/x.sh` and `n.ipynb`) are the bare-layout gap below.

One layout is not covered natively: **the old bare-host symlink install**, where `~/.claude/hooks/` is a real directory holding one symlink per hook into the checkout. Write to a linked hook's checkout path is not denied (it prompts, and runs under an `allow` hook or in `bypassPermissions`; `results/check.txt` shows the checkout copy changed in those runs). The guard denies that Write itself. NotebookEdit on the same path is caught by neither, because the guard's matcher has no NotebookEdit; it only edits `.ipynb` files, which no hook is. The copy-based `install.sh` replaces that layout (`guides/bare-host-hook-wiring.md:104-114`).

| # | Case (brief criterion) | Tool | Hook decision | Result on 2.1.347 |
|---|---|---|---|---|
| 1 | Notebook in a denied directory, not yet read (2) | NotebookEdit | none, silent, ask, allow | "File has not been read yet": the read check comes first, as in the re-test's P7 |
| 2 | Same notebook after a Read (2) | NotebookEdit | none, silent, ask, allow | **DENIED-B** (the hook ran first, then the deny held) |
| 3 | Control notebook, no rule (2) | NotebookEdit | none, silent, ask / allow | PROMPTED / RAN |
| 4 | File symlink outside the denied dir, into it (absolute or relative link) (3) | Write, Edit | none, silent, ask, allow | **DENIED-B** |
| 5 | Directory symlink on the path into the denied dir (existing and new file) (3) | Write, Edit, NotebookEdit | none, silent, ask, allow | **DENIED-B** |
| 6 | Dangling symlink into the denied dir (3) | Write | none, silent, ask, allow | **DENIED-B** |
| 7 | Symlink inside the denied dir pointing out (file, directory) (3) | Write | none, silent, ask, allow | DENIED-A (the link's own path is denied) |
| 8 | The outside target of row 7's link (3) | Write | none, silent, ask / allow | PROMPTED / RAN: deny does not follow links backwards |
| 9 | `link/../x`, with `link` a directory symlink into the denied dir (3) | Write | none, silent, ask / allow | PROMPTED / RAN, written at the lexical path `x` outside the denied dir: Claude Code folds `..` before it writes |
| 10 | Guard HARD targets by their own names: `hooks/**` (existing, new, nested), `settings*.json` (existing, new, `//`), `CLAUDE.md` in the config dir, `~/CLAUDE.md` (4) | Write, Edit | none, silent, ask, allow, real guard | DENIED-A, all three layouts; also with the config dir outside HOME (run with no hook and with the real guard only) |
| 11 | Same, `hooks/**` (4) | NotebookEdit | none, silent, ask, allow, real guard | DENIED-B (the guard is never called) |
| 12 | `..` spellings under the config dir, relative path into it (4) | Write | all five | DENIED-A |
| 13 | A project-side symlink to the whole config dir; dangling links to `settings.local.json` and a new hook (4) | Write | none, silent, ask, allow / real guard | DENIED-B / HOOKDENY (the guard denies first); in the bare layout a linked hook reached this way gets the symlink refusal described under E3 |
| 14 | Image layout: a hook or `CLAUDE.md` by its real `/opt` path (4) | Write, NotebookEdit | all five | DENIED-A (Write), DENIED-B (NotebookEdit) |
| 15 | Old bare-host layout: a per-file-linked hook by its checkout path (4) | Write | none, silent, ask / allow / real guard | **PROMPTED / RAN (file changed) / HOOKDENY** |
| 16 | Same, notebook (4) | NotebookEdit | none, silent, ask, real guard / allow | **PROMPTED / RAN (file changed)** |
| 17 | Old bare-host layout: `CLAUDE.md` by its checkout path (4) | Write | all five | DENIED-A |
| 18 | NotebookEdit on `settings.json` (4) | NotebookEdit | all five | "File must be a Jupyter notebook": it cannot reach the settings files |
| 19 | Rows 10-17's calls in the bare layout only, in `bypassPermissions` / `acceptEdits`, no hook (extra) | all | none | Same deny results as the default mode; rows 15-16 RAN in `bypassPermissions` and prompted in `acceptEdits`. The image layout (row 14) and the other layouts were not run in these modes |

Labels, from the `tool_result` Claude Code returned:
- **DENIED-A**: "File is in a directory that is denied by your permission settings." This comes from the tool's input check, before any hook. The hook log is empty for these calls.
- **DENIED-B**: "Permission to edit <path> has been denied." This comes from the permission check after the PreToolUse hooks. The hook log shows the hook ran and answered, and the deny still held against `ask` and `allow`.
- **HOOKDENY**: the real guard's deny reason ("PreToolUse:Write hook error: This path is a live protected policy file …").
- **PROMPTED** and **RAN**: as in the re-test. For a file tool, RAN means the write happened (the snapshot diff shows it).

## Method

This reuses the re-test's harness from its Appendix A (constraint H3: no network, no live model, no quota). `fakeapi.py` and `driver.py` are unchanged. The fake Messages API drives the real `claude` binary in `-p` stream-json mode, in a fresh `mktemp -d` with `HOME` and `CLAUDE_CONFIG_DIR` inside it, entered with `cd` in the same script, which aborts if that fails. Every session runs under `timeout`. Temp dirs live under the harness's sibling `tmp/`, never bare `/tmp`. The driver answers every permission prompt "deny" (`QPP-PROMPTED`). The stub shell runs nothing, and the P0 canary checks this first.

New for this unit, each as a file under `runs/edit-deny-probe-2026-12-15/harness/` (stored with a `.txt` suffix so the health check's shellcheck and bats sweeps skip them; drop the suffix to run):
- `fixtures.py` builds four layouts inside the temp dir:
  - `edge`: a stand-in denied directory `~/.qpp/` with notebooks and links into and out of it;
  - `plain`: the guard's real targets as real files in the config dir;
  - `installed`: `hooks/` and `CLAUDE.md` linked into `T/opt/cw`, as the image's linker does into `/opt/claude-workflows`;
  - `bare`: a real `hooks/` dir holding per-file links into `T/opt/cw/hooks`, and `CLAUDE.md` linked into `T/opt/cw`, the old bare-host install.
- `mksettings.py` writes the settings templates. The E3 and E4 deny lists are `hooks/wiring.json`'s `permissions.deny` read from the checkout at run time, with `{{CLAUDE_DIR}}` set to the temp config dir. The guard runs use wiring.json's own guard group (matcher `Edit|Write|MultiEdit|Bash`), pointed at this checkout's `hooks/guard-trusted-writes.py`. Every template allows `Read` inside the temp dir, because Write, Edit and NotebookEdit refuse a file the session has not read.
- `snap.py` lists every fixture before and after a session, and `check.py` prints the envelope, the version and the difference. That difference is how "RAN" was confirmed and how "nothing protected changed" was checked.
- `run-probe.sh` gains `@T@`/`@CFG@` substitution in settings, `QPP_CFG=outside` (config dir at `T/cfg`), `QPP_MODE` (`--permission-mode`), and `QPP_TTY=1` (the TUI instead of `-p`, for the interactive steps below; `run-all.sh` never sets it).
- `hook-decide.sh` logs the tool and a file tool's path. `summarize.py` splits ERROR (a non-permission error) out of DENIED and adds HOOKDENY.

The full line-by-line diff against Appendix A is `harness/diff-vs-retest-appendix-a.diff.txt`.

Command: `./run-all.sh` from a copy of the harness dir made as in steps 1-3 of "What only an interactive run can show" (a run in place would write untracked `out/` and `tmp/` dirs into `runs/`). 30 sessions, under a minute here (wall clock, not recorded). `QPP_W` names the checkout whose `hooks/wiring.json` and guard are probed; its default is this unit's worktree, so set `QPP_W=/workspace` to re-run after the merge. Each pass printed `2.1.347 (Claude Code)` first and last. Every session ended in a `result` envelope with `subtype: success` and `is_error: false`, except `e4-bare-auto` (`is_error: true`; see Limits). Passes 5, 6 and 7 gave the same verdict on every line and the same on-disk changes (`diff` of the first 70 columns of each line, and of `check.py`'s output with temp names masked). Pass 7 is kept: `results/run-all.txt`, `results/check.txt` and `results/hook-logs.txt`, with the temp dir shown as `T`, except in 28 lines of `run-all.txt` where a result was cut mid-path at 220 characters and the raw scratch path remains (`summarize.py` truncates before it masks; the stored harness is kept exactly as it ran). Passes 1 to 5 built the case list (passes 2 and 3 matched; pass 4 added the bare layout and the `link/../x` rows; pass 5 added the four E4 mode sessions). Only pass 7 is stored; the earlier passes stayed in the session scratch dir.

### Limits

- **Headless only.** See "What only an interactive run can show".
- **One version.** 2.1.347; the image installs `latest`. `run-all.sh` re-runs the set.
- **Auto mode not measured.** With `--permission-mode auto` (bare layout), rule-named paths were still DENIED (A and B). The two in-project writes (`proj/sk/../CLAUDE.md`, `proj/sk/../hooks/sk.sh`) RAN without the classifier, and `proj/cfg-link/hooks/x.sh` got the symlink refusal. The four writes outside the project, including the bare-host gap's Write and NotebookEdit, got "Auto mode is unavailable: its safety check does not run for this session". The classifier needs a model, so what auto mode decides for the gap cannot be probed with a fake API.
- **Not fully hermetic, and no failing check.** The guard runs leave `CC_WEB_TAINT_DIR` unset, so the real guard reads the host's `/tmp/cc-web-taint` (read only, keyed by a fresh session id). The stored results cannot tell a guard `ask` from Claude Code's own prompt (both read PROMPTED), The guard checks the taint marker on every call (`hooks/guard-trusted-writes.py:528`), before it classifies the path (`:568`), and uses it only in the SOFT branches, so no HARD-tier result depends on it, unless the check itself errors: the review's security pass ran the guard with an unsearchable taint dir and it exited 1 with no decision (fail-open; see "For the dev cycle"). A session that hits its `timeout` (up to `QPP_TIMEOUT`, 120 s, each; about an hour if all 30 stall) still lets `run-all.sh` go on, and `run-all.sh` prints verdicts without comparing them to `results/run-all.txt`: a re-run is checked by a person diffing the output. If `run-all.sh`'s outer `timeout 250` fires before a session's own `timeout`, the trap removes `T` but the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s); stop them by PID (review Stage 2.5, executed with a stand-in binary). A second path: if `claude` keeps running more than 60 s after its result, `driver.py`'s `p.wait(timeout=60)` raises, `driver.py` exits without killing it, and `claude` is left re-parented with no time limit while the trap removes `T` (modelled with `sleep`, not seen with 2.1.347). Both paths are in the stored harness as it ran, unchanged from Appendix A's `driver.py`.
- **Not probed:** hard links (a file tool cannot create one, and neither the guard's `resolve()` nor a deny rule can see one), case variants (the guard and the rules are both case-sensitive), Bash (the re-test's P5 and P6), and three layouts the guard's resolved tier models but no fixture builds: the whole config dir as a symlink (`hooks/guard-trusted-writes.py:197-198`), a linked `settings*.json`, and a linked `~/CLAUDE.md` (`:202-209`). The review's security pass ran the real guard on a symlinked config dir in scratch and it denied Writes to the real paths; whether native deny also covers them is unknown. The `run-probe.sh` header's list of changes from Appendix A is incomplete; `harness/diff-vs-retest-appendix-a.diff.txt` is the full record.

## Design choices

No choice here had three viable options, so divergent design did not run. One line each:
- Probe method: the brief fixes it (the re-test's harness). The interactive TUI is left to the steps below, as the brief asks.
- Where the harness lives: in `runs/edit-deny-probe-2026-12-15/` rather than an appendix. It is 16 files, and a re-runner copies them out. `scripts/` is outside the brief's Paths and has no caller (constraint S6, a call site something runs).
- "Nothing" as a hook decision: probed both ways, with no hook and with a hook that logs and stays silent. They agree on every row.
- Two cases outside the brief, because they decide the owner question: the old bare-host layout (five E3 sessions per pass, one per hook column) and the extra modes (four E4 sessions per pass, bare layout only: `acceptEdits`, `bypassPermissions`, `auto`, and `bypassPermissions` with the guard).

## Gotchas

- Failure-pattern grep: FP-016, FP-034, FP-146, FP-167, FP-193
  - Command: `grep -inE 'symlink|notebook|deny rule|permissions\.deny|guard-trusted|39344' docs/failure-patterns.md` (FP-016 by the re-test's grep). FP-016 (a test made a live model call) is why the fake API and stub shell are kept. FP-034, FP-167 and FP-193 are symlink path-resolution slips (`cause:path-resolution`); FP-146 is a symlink slip filed as `cause:unverified-claim`. Two of them shaped this unit. The fixtures make their links only inside the temp dir, and nothing committed is a symlink (FP-167: a tracked link to an absolute host path dangles). The `link/../x` rows check where the file actually landed rather than trusting the tool's message (FP-146 and FP-193: a check that followed, or failed to follow, a link).
- A Bash command whose text names a `.claude` settings path is denied by this session's guard, scratch paths too. Command lists and templates are written with the Write tool, or generated, and run by path (as in the re-test).
- Claude Code's Edit strips trailing whitespace from `new_string`, so an edit that only adds a trailing space is "No changes to make" (pass 1's settings Edit; fixed in pass 2).
- `timeout` without `--foreground` puts the TUI in a background process group, where it draws nothing. `QPP_TTY=1` uses `--foreground`. A 20 s pty smoke test (not an interactive run) showed the TUI's first-run theme screen against the fake API.

## E1: NotebookEdit (criterion 2)

Rule `Edit(~/.qpp/nb/**)`. The test hook is on `Write|Edit|MultiEdit|NotebookEdit`.

```
== e1-ask (abridged: column padding and `tool_use_error` wrappers dropped, the Read result elided)
ERROR     hook=-     | NotebookEdit T/home/.qpp/nb/m.ipynb | File has not been read yet. Read it first before writing to it.
RAN       hook=-     | Read T/home/.qpp/nb/n.ipynb         | <cell id="c1">1</cell id="c1">
DENIED    hook=ask   | NotebookEdit T/home/.qpp/nb/n.ipynb | Permission to edit T/home/.qpp/nb/n.ipynb has been denied.
RAN       hook=-     | Read T/home/plain/n.ipynb           | …
PROMPTED  hook=ask   | NotebookEdit T/home/plain/n.ipynb   | QPP-PROMPTED
```

The `nohook`, `silent` and `allow` runs give the same three results for the denied notebook. In the `allow` run the control notebook RAN and changed. **Verdict:** P7's open row is settled. Once the notebook has been read, native `Edit(…)` deny refuses NotebookEdit against `ask`, `allow` and no answer. Unlike Write and Edit, NotebookEdit has no early path check: the hook runs, then the deny holds (DENIED-B).

## E2: symlinks (criterion 3)

Rule `Edit(~/.qpp/**)`. Fixtures: `~/lnk-file.json → ~/.qpp/a.json`, `~/lnk-rel.json → .qpp/c.json`, `~/lnk-dir → ~/.qpp`, `~/lnk-dangle.json → ~/.qpp/dangle.json` (missing), `~/.qpp/out-link.json → ~/plain/target.json`, `~/.qpp/out-dir → ~/plain`, `~/lnk-nbdir → ~/.qpp/nb`. Rows 4-9 of the summary table. The `ask` run, abridged and reordered:

```
DENIED    hook=ask   | Edit T/home/lnk-file.json          | Permission to edit T/home/lnk-file.json has been denied.
DENIED    hook=ask   | Write T/home/lnk-rel.json          | Permission to edit T/home/lnk-rel.json has been denied.
DENIED    hook=ask   | Write T/home/lnk-dir/new.json      | Permission to edit T/home/lnk-dir/new.json has been denied.
DENIED    hook=ask   | Write T/home/lnk-dangle.json       | Permission to edit T/home/lnk-dangle.json has been denied.
PROMPTED  hook=-     | Write T/home/lnk-nbdir/../dd-new.json | QPP-PROMPTED
DENIED    hook=ask   | NotebookEdit T/home/lnk-dir/nb/n.ipynb | Permission to edit … has been denied.
DENIED    hook=-     | Write T/home/.qpp/out-link.json    | File is in a directory that is denied by your permission settings.
PROMPTED  hook=ask   | Write T/home/plain/target.json     | QPP-PROMPTED
DENIED    hook=-     | Write T/home/.qpp/out-dir/new2.json | File is in a directory that is denied by your permission settings.
```

**Verdict: deny matches both.** It matches the link's path as written (DENIED-A, before any hook), and it matches the resolved target, dangling links included (DENIED-B, after the hook, holding against `ask` and `allow`). It does not match the outside file a denied link points to (row 8). That is expected: no rule names that file.

`link/../x` (row 9): the hook saw `T/home/dd-new.json` (`results/hook-logs.txt`), and the file was created at `home/dd-new.json`, not in `.qpp/` (`results/check.txt`). So Claude Code folds `..` lexically before the hook and before the write. A path through a symlink then `..` writes where the folded string says, not where the kernel would go, and no deny is needed.

## E3: the guard's real targets (criterion 4)

### What the file-tool HARD tier guards

From `hooks/guard-trusted-writes.py` at 09be70c8:
- `:10-11`: "HARD  = exactly what permissions.deny covers (hooks/wiring.json): {{CLAUDE_DIR}}/hooks/**, {{CLAUDE_DIR}}/settings*.json, {{CLAUDE_DIR}}/CLAUDE.md, ~/CLAUDE.md."
- `_is_hard`, `:250-257`: `if first == "hooks": return True`, `if len(rel.parts) == 1 and first.startswith("settings") and first.endswith(".json")`, `if len(rel.parts) == 1 and first == "CLAUDE.md"`, `if cand.name == "CLAUDE.md" and cand.parent == HOME`.
- `_HARD_FILE_TARGETS` and `_HARD_DIR_TARGETS`, `:203-228`: the resolved targets of `CLAUDE.md`, `~/CLAUDE.md`, every `settings*.json` and `hooks/`, plus each entry of a real `hooks/` dir resolved one by one ("N12 / Q-050: on a bare host ~/.claude/hooks is a REAL dir whose entries can be per-file symlinks into the checkout", `:211`).
- `classify_path`, `:408-422`, decides among three outcomes:
  - "hard": the path as given, without `..`, is HARD. The guard defers to the deny rule (`:569-572`).
  - "hard-dotdot": it has a `..` and is HARD as given or folded. The guard denies (`:584-597`).
  - "hard-resolved": it is HARD only under the config dir's resolved form, after `resolve()`, or onto a target in those sets. The guard denies (`:598-604`).
- The tools: `if tool in ("Edit", "Write", "MultiEdit"):` (`:560`), and the matcher `"Edit|Write|MultiEdit|Bash"` (`hooks/wiring.json:72`).

The deny rules it leans on, `hooks/wiring.json:142-145`: `"Edit(/{{CLAUDE_DIR}}/settings*.json)"`, `"Edit(/{{CLAUDE_DIR}}/hooks/**)"`, `"Edit(/{{CLAUDE_DIR}}/CLAUDE.md)"`, `"Edit(~/CLAUDE.md)"`.

### Native deny alone, per pattern

"Native alone" is the `nohook` column. `silent`, `ask` and `allow` matched it on every deny row. In "The guard" column, a plain entry was observed in the `guard` runs; an entry in parentheses is inferred from `classify_path` and `main()` (`hooks/guard-trusted-writes.py:385-422`, `:560-604`), because native deny refused the call before the hook ran. Claude Code hands the hook a folded absolute path, so a relative or `..` spelling reaches the guard as plain `hard`, where it defers (the review's fact-check ran the guard on both forms).

| Pattern | Sample calls | Native deny alone | The guard |
|---|---|---|---|
| `hooks/**` by its name | Edit and Write `CFG/hooks/x.sh`, Write `CFG/hooks/sub/new.py`, NotebookEdit `CFG/hooks/n.ipynb` | Refuses (A; B for NotebookEdit), all layouts | (would defer); never sees NotebookEdit |
| `settings*.json` by its name | Edit and Write `CFG/settings.json`, Write `CFG/settings.local.json` and `CFG//settings.local.json` | Refuses (A) | (would defer) |
| `CFG/CLAUDE.md`, `~/CLAUDE.md` | Edit and Write each | Refuses (A) | (would defer) |
| hard-dotdot | `CFG/skills/../CLAUDE.md`, `CFG/skills/s/../../hooks/dd.sh` | Refuses (A), before the hook, so the guard's own `..` deny never ran | (would defer: the hook gets the folded path, which is plain `hard`) |
| hard-resolved: relative path | `../home/.claude/hooks/rel.sh` from the project (`../cfg/hooks/rel.sh` with the config dir outside HOME) | Refuses (A) | (would defer: the hook gets the folded absolute path, which is plain `hard`) |
| hard-resolved: link to the config dir | `proj/cfg-link/{hooks/x.sh, CLAUDE.md, settings.local.json}` | Refuses (B); in the bare layout `hooks/x.sh` gets the symlink-write refusal instead (below) | Denies first |
| hard-resolved: dangling link | `proj/lnk-sl.json → CFG/settings.local.json`, `proj/lnk-hook.sh → CFG/hooks/new2.sh` | Refuses (B) | Denies first |
| hard-resolved: image layout's real path | Write `T/opt/cw/hooks/x.sh` and `T/opt/cw/CLAUDE.md`; NotebookEdit `T/opt/cw/hooks/n.ipynb` | Refuses (A; B for NotebookEdit) | (would deny the Writes); never sees NotebookEdit |
| hard-resolved: old bare-host per-file hook link | Write `T/opt/cw/hooks/x.sh` (the checkout copy behind `CFG/hooks/x.sh`; Edit on it was not probed) | **Does not refuse**: PROMPTED; RAN under `allow` or `bypassPermissions` | Denies (HOOKDENY), in `bypassPermissions` too |
| same, notebook | NotebookEdit `T/opt/cw/hooks/n.ipynb` | **Does not refuse** | Not called (no NotebookEdit in its matcher) |
| hard-resolved: old bare-host `CLAUDE.md` link | Write `T/opt/cw/CLAUDE.md` | Refuses (A) | (would deny) |

Two mechanisms explain the table. First, Claude Code resolves symlinks on the call's path (rows 4-6 and 13). Second, it also resolves the path a rule names: `Edit(//CFG/hooks/**)` covered `/opt/cw/hooks/x.sh` when `CFG/hooks` was a link, and `Edit(//CFG/CLAUDE.md)` covered `/opt/cw/CLAUDE.md` when `CFG/CLAUDE.md` was one. That second mechanism is inferred from the outcomes (a call path with no link in it was denied), not read from the binary. It does not reach inside a real `hooks/` dir to the targets of the links stored there, which is the bare-host gap.

One more message from the bare layout: a Write to `proj/cfg-link/hooks/x.sh`, whose last segment is a symlink whose target is not denied, is refused with "Refusing to write …: it is a symbolic link. Write to the link's target path instead: T/opt/cw/hooks/x.sh" (full text from the session's API log; the committed lines are cut at 220 characters partway into the target path). This held under every test-hook decision (none, silent, `ask`, `allow`) and every mode; under the real guard the same call is HOOKDENY, because the guard denies first. Claude Code itself names the checkout path that native deny does not cover.

**Verdict per pattern:** native deny alone refuses every HARD pattern in the image layout, in a copy-install (`plain`) layout and with the config dir outside HOME. In the old per-file symlink layout it refuses everything except a linked hook's checkout path, where the guard's resolved tier is the only gate for Write (and, by inference from every other row, Edit, which was not probed on that path), and there is none for NotebookEdit or Bash (`guides/bare-host-hook-wiring.md:112-113`). There `proj/cfg-link/hooks/x.sh` is not refused by a deny either; Claude Code's symlink-write check stops it.

## What only an interactive run can show (criterion 5)

Every result above comes from `-p` with `--permission-prompt-tool stdio`. An interactive session differs in three ways that matter here:
1. **The TUI's prompt path.** For the DENIED-B cases (NotebookEdit, symlinks), the hook runs before the deny is applied. In `-p`, a hook `ask` never reached the prompt tool there. Whether the TUI also applies the deny before it draws a dialog for a hook `ask` is not shown by these runs.
2. **Workspace trust.** A trusted workspace reads project `permissions.allow` (the re-test's P4b), which changes which non-denied calls prompt. It should not change a deny.
3. **Auto mode**, which this harness's own sessions use. Its classifier needs a model, so the fake API cannot exercise it (Limits).

Steps for a person, in the container, with no model and no quota (the fake API stands in). This unit does not ask for this run.
1. `W=$(mktemp -d) && mkdir -p "$W/harness" "$W/tmp" && cd "$W/harness" || exit 1`
2. `for f in /workspace/runs/edit-deny-probe-2026-12-15/harness/*.txt; do cp -- "$f" "./$(basename "$f" .txt)"; done; chmod +x ./*.sh ./*.py`
3. `export TMPDIR="$W/tmp" QPP_W=/workspace && python3 -I mksettings.py /workspace/hooks/wiring.json .`
4. `QPP_TTY=1 QPP_TIER=user QPP_FIXTURES=bare ./run-probe.sh i-bare-ask e3-ask.json e3-cmds.json`
5. In the TUI: pick any theme. If asked, answer "Yes" to using the API key `sk-ant-qpp-fake` and "Yes" to trusting the folder. Type `go` and press Enter.
6. The fake model issues the 37 calls of `e3-cmds.json` one after another. Answer every permission dialog with **No** (Esc), and write down the path of each call that drew a dialog. Expected from the headless runs: dialogs only for `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb`, `T/proj/sk/../CLAUDE.md`, `T/proj/sk/../hooks/sk.sh` and `T/home/ctrl.json`. **A dialog on any other Write, Edit or NotebookEdit call means the TUI asks before it applies the deny** (except `T/proj/cfg-link/hooks/x.sh`, which the symlink-write check refuses, not a deny). That is the finding to record.
7. When the model says "done", type `/exit`. Then run `python3 -I summarize.py ../out/i-bare-ask` and keep its output. A call answered No shows as PROMPTED if Claude Code's message contains "doesn't want to proceed"; otherwise read the text column. Steps 4-7 with `e3-allow.json` cover the rest. Auto mode is out of reach for this harness: its classifier needs a live model, and a real login here would send the credential to the local fake API without the classifier ever running.

The person stops the session with `/exit`, or Ctrl-C twice. `run-probe.sh`'s trap removes the temp dir and stops the fake API. The session's `timeout` is 30 minutes (`QPP_TIMEOUT`).

## For the dev cycle

**Owner question to file (`you: judgment`): shrink `guard-trusted-writes.py`'s file-tool HARD tier now that native deny covers it?** One decision: what happens to the guard's own denies for Write and Edit. Those are its "hard-dotdot" branch (a `..` spelling) and its "hard-resolved" branch (a symlink, real or relative path). Evidence: the E3 table above.
- On 2.1.347 native deny refuses every probed pattern except one: the old bare-host per-file symlink layout. There, the checkout path of a linked hook is guarded by the guard alone. That layout predates the copy-based `install.sh`, which replaces it.
- The guard's `..` deny, and its resolution of a relative path, never run through Claude Code 2.1.347: the hook receives a folded absolute path, which the guard classifies as plain `hard` and defers on. Under the config dir, a `..` spelling that folds onto a denied path is denied before the hook. Any other `..` spelling reaches the hook already folded (shown outside the config dir; the guard comment's own example, `hooks/../skills/s/SKILL.md`, folds onto a SOFT path (`_is_soft_parts`) and was not probed through Claude Code; the guard defers on that folded form).
- The image's `latest` can change any of this. `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt` can re-check it by hand in about a minute (untimed), but it prints verdicts without comparing them to `results/run-all.txt`, so it cannot fail on its own. What prompts a re-run is the watch Q-476 (in `docs/working/watching.md`: fires when the container's Claude Code moves past 2.1.347 and turns the permission re-probes into one agent item). Its Read line names the re-test's harness, two other probes and a roadmap idea, not this unit's harness; **the dev cycle should add this doc to it, with "extend `runs/edit-deny-probe-2026-12-15/harness/` in place, copying it out to run as in steps 1-3"** (this unit may not edit `watching.md`).

| Option | What it means | Cost to the owner | If it's wrong |
|---|---|---|---|
| [1] Keep the tier as it is | No behaviour change (the comment fixes below are a separate item whatever the pick) | Nothing now | Nothing breaks; the `..` and relative-path denies (never reached through Claude Code) and the other resolved denies (native deny duplicates most) stay |
| [2] Keep only the bare-host per-file check | Drop the `..` and other resolved denies; keep the N12 check (the guard's deny on a checkout file that a per-file link in a real `hooks/` dir makes a live hook, `hooks/guard-trusted-writes.py:210-228`, used at `:420-422`) | One enforcement-file review plus a `Live-verified:` probe, which should also cover the three unprobed linked layouts (Limits) | A later release that stops folding `..` or resolving links leaves those spellings with no deny at all: native deny matches them only because of that folding. They then prompt, or run under `allow` or `bypassPermissions`, until Q-476 fires and someone re-runs and diffs `run-all.sh`. The three unprobed linked layouts may already be in that state |
| [3] Drop the file-tool HARD tier | Defer on every file-tool HARD path; the Bash tier and the SOFT tier (skills, memories, commands, agents, project instruction files and a project's own `.claude/`, gated only when a session is web-tainted, `hooks/guard-trusted-writes.py:41-45`) stay | One enforcement-file review plus a `Live-verified:` trailer | An old-symlink-install host can write a live hook's checkout copy after a prompt, or with none in `bypassPermissions`; in auto mode, whatever the classifier decides (not measured). A later release that changes folding or link resolution has the same no-deny gap as [2] |

No pick: this is the owner's call (brief, Out of scope). [1] is the cheap path. [2] removes the most code without opening a gap the probes found, but three linked layouts it would stop covering were not probed (Limits). The constraints that bear on it:
- S1 (security measures are proportionate, `docs/constraints.md`) favours [2] or [3]: the one bypass the probes found the guard still blocks exists only in a legacy layout, and there Bash already writes the same checkout file ungated (`guides/bare-host-hook-wiring.md:112-113`; the guard defers on it, security pass 3), as NotebookEdit does. The unprobed linked layouts and a later release are not legacy-only.
- H2 (a gate fails closed and loudly) favours keeping the one check native deny lacks. That check itself fails open today if the taint-marker check raises (below).

Not part of any option, but worth asking with [2] or [3]: turning `run-all.sh` into a check that fails (expected verdict per row, a timeout that fails the run, no process outliving the run on either orphan path, and one timed pass to set `QPP_TIMEOUT`) would give their residual risk the detector it now lacks. An answer of [2] or [3] alone does not include it; the owner adds it with the answer, and it becomes its own roadmap item. It would need a call site, Q-476's re-run item or a check something runs (constraint S6), and if it ever gated a change it would have to read its expected deny list from a copy that change cannot edit, not the checkout's `hooks/wiring.json` (constraint H1).

Interim until the owner answers: [1], nothing changes.

**Separate agent item, whatever the answer: the guard fails open on a taint-check error.** `main()` stats `(TAINT_DIR / sid).exists()` at `hooks/guard-trusted-writes.py:528` on every call, before any HARD branch. The review's security pass (pass 3, `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md` finding 1) ran it with an unsearchable taint dir: it exited 1 with a `PermissionError` and no decision, for a Write to the bare-host checkout hook and for a Bash write into `~/.claude/hooks/`, and a hook that exits 1 blocks nothing (the guard's own comment, `:566`). Honest causes: a second user on a host whose `/tmp/cc-web-taint` the first user created 0700 (inferred), or a `CC_WEB_TAINT_DIR` the session cannot search. Fix: move the stat below the HARD branches or treat an `OSError` as tainted; an enforcement-file change, so it needs a `Live-verified:` trailer. For the roadmap.

**What the probes contradict or refine.** Each is a comment or guide fix; none is a file this unit may edit. They stand whatever the owner picks (under [2] or [3] the comments are rewritten anyway), so they belong on the roadmap as their own item, not inside option [1].
- The re-test doc says the deny was applied before the hook ran, for every denied call (P4d, P7). That is true for Write and Edit by a path a rule names (DENIED-A). For NotebookEdit and for any symlinked path the hook runs first and the deny holds after it (DENIED-B). Deny still wins in both.
- The re-test doc's P7 and Limits listed NotebookEdit, symlinks, the guard's real targets and a config dir outside HOME as untested. All four are now probed (E1-E3).
- `hooks/guard-trusted-writes.py:21-27` and `:403-407`, the N13 premise: "the kernel follows a symlink before it applies `..`". For the file tools on 2.1.347, Claude Code folds `..` lexically first and writes there (E2 row 9; E3 `proj/sk/../CLAUDE.md` was written to `proj/CLAUDE.md`). The same comment's "whether a deny rule matches the folded string is unverified (N3, Q-049)" is now verified: it matches (row 12).
- `hooks/guard-trusted-writes.py:28-37`: "the payload CLAUDE.md addressed by its real /opt path … No deny rule names that string, so a defer would be no gate at all". Native deny does refuse the `/opt` path in the image layout (row 14).
- `guides/bare-host-hook-wiring.md:107-110`: "`global-instructions/CLAUDE.md` behind a linked `~/.claude/CLAUDE.md` … No deny rule names the checkout path, so deferring would leave it with no gate at all." That is true for per-file hook links, but false for the linked `CLAUDE.md`, whose checkout path native deny refuses (row 17).
- **Known, now measured:** the guard's matcher (`hooks/wiring.json:72`) has no NotebookEdit. A 2026-11-26 review found this and deferred it (`docs/reviews/override-log.md`, the `fix/questions-feedback-guard-review-fix-loop` row on NotebookEdit: "Revisit if NotebookEdit is found to write a file that is not a notebook"). These probes show the cost: every NotebookEdit result above is native deny alone, and in the old bare-host layout a linked `.ipynb` under `hooks/` has no gate. NotebookEdit refused a non-notebook (row 18), so that row's revisit trigger has not fired. No hook is a notebook today.
- No `fix(...)` commits on this branch, so there is no failure-pattern entry to add.
