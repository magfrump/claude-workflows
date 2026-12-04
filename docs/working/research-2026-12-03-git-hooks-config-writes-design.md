# Research: denying or flagging a build loop's writes to `.git/hooks` and `.git/config`

Date: 2026-12-03 · Brief: `docs/working/briefs/2026-12-03-git-hooks-config-writes-design.md` · Branch: `docs/git-hooks-config-writes-design` · Base: 6a62a204e4428ae9a43e3dc102bcf12b72cafa55

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'hook|git config|deny|plant|guard|bypass|text match|spelling'` matched 40-odd guard entries; four bear on this design: FP-073 (a guard deferring to deny rules that were never wired, so a deny-rule option must be live-checked, not assumed), FP-033 and FP-151 (a substring or path-keyed guard misses its subject under another spelling, the weakness of every text-matching option below), and FP-113 (a new pre-run gate refused every existing clone, the risk of refusing an owner's legitimate hooks).

Failure-pattern skip: this branch has no fix(...) commits; it adds one research doc.

Doc name: the brief asks for `docs/working/research-2026-12-03-git-hooks-config-writes.md`; the merge gate reads the research doc as `docs/working/research-<brief file stem>.md`, so this doc carries the brief's full stem (`...-design.md`). Same content, gate's name.

## Motive

The owner's answer to the 2026 Q4 threat-model walkthrough (questions entry Q-350, archived in `docs/working/questions-archive.md`) kept residual R2 as accepted and asked, as follow-up [b], to deny or flag loop writes to `.git/hooks` and `.git/config`. R2 is "a loop steered by text in a brief or doc acts outside git"; its real bound in the cc-isolated container is the container, `permissions.deny` and the PreToolUse hooks, because there is no Claude Code Bash sandbox there (decision-log rows 53 and 88 in `docs/decisions/log.md`). A hook file or config entry a loop writes is not a one-off action: it persists and runs in later git calls by other loops, the orchestrator, the owner's own sessions, and the owner's host shell.

The honest-slip shapes that matter (constraint S1 in `docs/constraints.md` scopes defences to honest slips by a same-uid loop, not a hostile one): a loop that "helpfully" runs `pre-commit install`, `npx husky install` or `git config core.hooksPath .githooks` while working in one of the owner's repos; a loop that follows an instruction in repo text to set an alias, include or filter; a loop that edits `.git/config` to fix a remote. Each leaves state that later git commands run. A planted hook gives an in-container loop nothing it could not run directly, so the harm is persistence into later, differently-steered contexts and onto the host.

State on 2026-12-03 (this checkout, git 2.39.5): `/workspace/.git/hooks` holds only `*.sample` files; `git config --get-regexp '^(core\.hookspath|core\.fsmonitor|include|filter\.|hook\.|alias\.)'` prints nothing (exit 1). So nothing is planted today; the question is what notices the first plant.

## Sources read, and the commit each was read at

All read from this branch at 6a62a204 (the dispatch commit). The commit that last changed each:

| Source | Last changed | What it contributes |
|---|---|---|
| `hooks/guard-trusted-writes.py` (614 lines) | 95ec963b | The PreToolUse write guard. No rule names `.git` for the main checkout: a file-tool write to `/workspace/.git/hooks/x` or `/workspace/.git/config` classifies as "none" (no opinion). Only a `.git` at the root of a verified worktree under `.claude/` is SOFT (asks when the session is web-tainted). Its Bash side classifies command text by co-occurrence and lists its own blind spots (TODO N2 and A8: unrecognised write primitives, `python3 script.py`, `git config --global`, globbed or quote-split names). |
| `hooks/wiring.json` | 062acde2 | The hook wiring and the eight `permissions.deny` rules merged into `~/.claude/settings.json` at container start by `devcontainer-config/link-claude-home.sh`. None names `.git`. Its comment records that `Edit(/abs)` matched nothing and only `Edit(//abs)` and `Edit(~/rel)` blocked (host test, Q-049). |
| Installed `~/.claude/settings.json` (this container) | n/a (live file) | The same eight deny rules, with `{{CLAUDE_DIR}}` substituted as `//home/node/.claude`. None names `.git`. |
| `scripts/build-loop.sh` header, `--main-log` and `--state` | 63a58e7a | `--main-log` classifies commits that moved the default branch (gate, chore, answers, other); it reads commits, not working state, so it cannot see a hook or config entry, which is never committed. `--state` (and `--check`'s first step) runs `state_gate`, which since brief 2026-11-01-relax-gate-git-state refuses only a partial or shallow clone; "other config (filters, merge and diff drivers, includes, hooks, fsmonitor, signing) is the owner's own setup and passes". |
| `scripts/lib/dev-cycle-read.sh` | (read at 6a62a204) | `HARDEN` pins `core.hooksPath=/dev/null`, `core.fsmonitor=false`, `core.attributesFile=/dev/null` and drops global and system config for every git call the gate makes, so the gate itself never runs a planted hook. `GATE_CODE` lists the paths whose change is gate code. |
| `docs/decisions/037-bare-host-copy-install.md`, residual "The checkout's git state", mitigated 2026-09-25 (reviews R1 and P2-R1) | 2298d18e | Prior art for the host path: every `install.sh` git call runs with `--no-optional-locks`, `-c core.hooksPath=/dev/null`, `-c core.fsmonitor=false`, and status calls skip submodules; `git_state_gate` refuses a local `filter.*`, `core.fsmonitor`, `include*` or `hook.*` key or a non-empty `info/attributes`. Hooks are neutralised, not refused, "because a clone commonly has legitimate hooks". |
| `devcontainer-config/install.sh` | 7caea26d | The code behind decision 037's mitigation (`repo_git`, `GIT_EXEC_KEYS_RE='^(filter\.\|core\.fsmonitor\|include\|hook\.)'`). |
| `devcontainer-config/cc-exit-scan.sh` | 5ec7b1ad | A second piece of prior art the brief did not name: cc-isolated snapshots what host git reads to decide what to run (configs, hooks dir entries, `info/attributes`, every `core.hooksPath` and include target, every linked worktree's git dir) at launch, compares at exit, names every difference and exits 3. It is a tripwire for the host, run once per session. |
| `docs/constraints.md` | 2620b419 | H1 to H4 and S1 to S11, quoted in the dispatch prompt and applied below. |
| `docs/working/research-2026-11-01-relax-gate-git-state.md` | (read at 6a62a204) | Why the gate stopped refusing hooks and config: those checks defended against a hostile same-uid writer (out of scope under S1, owner 2026-10-30) and refused common honest setups. |

## Where a write can come from

The write paths the brief names, and what each lands on:

- **Write and Edit tools**: `/workspace/.git/hooks/pre-commit`, `/workspace/.git/config`, `.git/config.worktree`, `.git/info/attributes`.
- **Bash redirects and copies**: `echo ... > .git/hooks/post-checkout; chmod +x ...`, `cp`, `install`, a script run by path.
- **`git config`**: `git config core.hooksPath x`, `git config include.path f`, `git config alias.st '!cmd'`; also third-party installers (`pre-commit install`, husky) that write a hook file or set `core.hooksPath`.
- **`git -C <dir>`**: the same commands aimed at another checkout, which no cwd-based rule sees.
- **A linked worktree's `.git` pointer and its common directory**: a build loop works in `/workspace/.worktrees/<name>`, whose `.git` is a one-line file pointing at `/workspace/.git/worktrees/<id>`. Hooks and `config` live in the common directory (`/workspace/.git`), outside the loop's cwd, and are reached as `$(git rev-parse --git-common-dir)/hooks`, by absolute path, or by `git config` with no path at all. A rewritten `.git` pointer redirects every git call in that worktree to a directory of the loop's choosing.

What runs a plant: a loop's or session's own `git commit` (pre-commit, commit-msg hooks), `git checkout` and `git worktree add` without hardening (post-checkout), `git merge` (post-merge), `git status` (fsmonitor, clean filters), and on the host any plain git command in the checkout. The gate's own git calls do not (HARDEN above), and neither do `install.sh`'s or `cc-push`'s.

## Divergent design

Seeded with `docs/constraints.md` (H1 gating code runs from a copy the change cannot edit; H2 fail closed and loudly; H3 hermetic tests; H4 an LLM judgment is never enforcement; S1 proportionate, honest slips only, no restriction whose bypass is already allowed; S3 reuse the reviewed mechanism; S4 mechanical steps in scripts; S5 status quo is valid; S8 small units, no growth of files past the cap; S10 spend the owner's attention last) and the brief's own: catch the write paths above, say what each option misses and what it costs the owner.

### Candidates

**A. A `permissions.deny` rule.** Add rules such as `Edit(//**/.git/hooks/**)`, `Edit(//**/.git/config)`, `Edit(//**/.git/config.worktree)` to `hooks/wiring.json`, optionally `Bash(git config:*)`.
- Catches: Write and Edit tool calls to those paths, if the pattern matches. A cwd-relative spelling (`Edit(.git/hooks/**)`) would miss the common directory from a linked worktree, because `/workspace/.git` is above the loop's cwd; only an absolute (`//`) spelling can reach it, and whether `//**/` matches any depth is unverified (Q-049 showed a rule spelling that silently matched nothing; FP-073).
- Misses: every Bash route (redirects, `cp`, scripts, installers). `Bash(git config:*)` is a prefix match on the command string: `git -C x config ...` and `G=git; $G config` pass it, and it blocks the many read-only `git config --get` calls skills and scripts make.
- Owner cost: a deny cannot be approved in-session, so the owner's own sessions lose Edit on `.git/config` (rare). A wiring change strands old entries unless bumped with a linker run (wiring.json's own comment). The rule's effect is not hermetically testable (H3: only its presence is); a live check in a running container is needed.
- Verdict: fails S1. It is a restriction whose bypass (`git config` or a redirect through Bash) is already allowed, and the likeliest honest slip (an installer) is not a file-tool write at all.

**B. A `guard-trusted-writes.py` rule that refuses.** For the file tools, resolve the path (the hook already resolves symlinks and verifies worktree pointers) and deny writes to any git dir's `hooks/`, `config`, `config.worktree`, `info/attributes`, and to a worktree's `.git` file. For Bash, deny command text that pairs a write primitive with `.git/hooks`, `.git/config`, `core.hooksPath`, or `git ... config` setting an exec-capable key.
- Catches: file-tool writes under every spelling the hook resolves (including the common directory from a worktree); Bash commands that spell the target literally; `git -C x config core.hooksPath ...` if the regex allows options between `git` and `config`.
- Misses: Bash text the regex cannot see, which the hook's own header already lists for its existing rules (N2, A8): a variable or glob (`D=.git; echo > $D/hooks/x`), `$(git rev-parse --git-path hooks)`, a script run by path, `pre-commit install` and husky (they write the hook themselves), `git init --template`. FP-033 and FP-151 are this family.
- Owner cost: false denies in the owner's own sessions for prose that names the paths with a write primitive (this doc's heredoc-free writing is the workaround the hook already prescribes; F-022 shows the friction). The hook is 614 lines, past the 400-line cap (S8), and grows. The roadmap treats a `hooks/` change as needing a `Live-verified:` trailer and a pre-mortem listing the bypass families; note that `hooks/live-verify-gate.sh` itself only requires the trailer for `devcontainer-config/` files, so the requirement here is the plan's, not the gate's.
- Verdict: survives the hard constraints, but most of its Bash coverage is a restriction whose bypass is already allowed (S1), and it misses the most likely honest slip.

**C. A flag at the cycle's start.** A read-only check, run from the image's copy each iteration, that lists the state git would act on: non-sample entries in the common hooks directory and in any directory `core.hooksPath` names; exec-capable keys (`core.hooksPath`, `core.fsmonitor`, `include*`, `filter.*`, `hook.*`, `alias.*` with a leading `!`) in the common `config` and every worktree's `config.worktree`, read with `--no-includes`; a non-empty `info/attributes`; and each linked worktree whose `.git` file does not point back at its own `worktrees/<id>` directory. It prints one fingerprint line plus the entries, compares the fingerprint with the one in the newest cycle record, and flags a change; the cycle carries the flag into its record and final message. The brief offered `--main-log` as one place for it; `--main-log` reads commits, and a hook or config entry is never committed, so the check belongs in the digest (`scripts/dev-cycle.sh`, run through `d6.sh` from the root-owned image in every repository the cycle runs in), not in `--main-log`. It must not refuse in `--state`: the gate deliberately stopped refusing hooks and config on 2026-11-01 because they are often the owner's legitimate setup.
- Catches: every write path above, because it reads the result rather than the command: file tools, redirects, `git config`, `git -C`, installers, a scripted write, a rewritten worktree pointer.
- Misses: the window between a plant and the next iteration (a planted hook can run in loops' and sessions' own unhardened git calls meanwhile; never in the gate's); a plant written and removed within one iteration; the container's own global git config, unless the check also reads it (cheap to add; whether that file persists across container restarts was not established here).
- Owner cost: none while nothing changes. On a change, one line in the cycle's final message naming the entries (the owner removes or keeps them; nothing waits). Building it costs one merge entry, because `scripts/dev-cycle.sh` and `scripts/lib/` are gate code (`GATE_CODE` in `scripts/lib/dev-cycle-read.sh`), and it takes effect at the next image release, which is already routine.
- Verdict: survives every hard constraint. H1: it runs from the image copy and treats the repo state as input. H2: an unreadable directory or a config `git config --file` cannot parse prints an "unchecked: WHY" line rather than an empty list. H3: fully testable with bats against temp repos. H4: no LLM.

**D. Both B and C.** The guard denies the literal spellings; the flag catches the rest at the next iteration.
- Catches: the union. Its only gain over C is closing the in-iteration window for the spellings B sees.
- Owner cost: B's whole cost plus C's. The window it closes matters little under S1: inside the container a planted hook runs as the same uid that wrote it, and the host side is already covered (next candidate).
- Verdict: dominated by C on cost; its marginal benefit is the part of B that S1 discounts.

**E. Status quo.** Nothing new. What already covers the problem: the gate's git is hardened; `install.sh` neutralises hooks and refuses exec-capable local keys (decision 037); `cc-push` never runs git in the checkout; `cc-exit-scan.sh` names any change to hooks, configs and attributes when a cc-isolated session exits; and roadmap item 3 (from Q-350 R2 [a]) adds `.git/hooks` and `git config --show-origin -l` to the quarterly walkthrough's manual check.
- Misses: everything between a plant and the session's exit (a /loop dev cycle can run for days), and repos the owner opens without cc-isolated. The quarterly check is owner attention spent four times a year.
- Owner cost: zero now; a manual check each quarter.
- Verdict: valid (S5), but the owner already chose to tighten (Q-350 R2 [b]), and C costs little more than E while turning part of the quarterly manual check into a per-iteration scripted line (S4, S10).

### Comparison

| Option | File tools | Bash redirect / script | `git config` / `git -C` | Installers | Worktree pointer, common dir | Owner cost |
|---|---|---|---|---|---|---|
| A deny rule | yes, if the `//**` spelling matches (unverified) | no | `git config` prefix only; `-C` passes | no | common dir only with an absolute rule | live check; unappealable denies |
| B guard refuse | yes | literal spellings only | yes, with a key regex | no | yes for file tools | false denies; live check; hook grows past cap |
| C cycle-start flag | yes, next iteration | yes, next iteration | yes, next iteration | yes, next iteration | yes, next iteration | one merge entry; a final-message line on change |
| D both | B now, C later | B now, C later | B now, C later | C later | B now, C later | B's plus C's |
| E status quo | at session exit (cc-exit-scan) | at session exit | at session exit | at session exit | at session exit | quarterly manual check |

### Decision

Path A (one option dominates): **C, a flag at the cycle's start, in the digest**. It is the only option that catches every write path, including the likeliest honest slip (an installer writing a hook), and it is the cheapest one that tightens anything. A fails S1 outright; B's Bash coverage is mostly a restriction whose bypass is already allowed and it grows an over-cap file; D buys B's window at B's cost; E is what the owner already declined to keep unchanged. No owner question: the surviving options do not differ in what they cost the owner in a way the owner needs to weigh (C costs one merge review; D adds B's false denies and live check for a window S1 discounts).

Revisit trigger: if the flag ever fires on a write a loop made in an honest slip, and the plant ran in that iteration before the flag (seen in a loop's transcript or a hook's side effect), reconsider B's file-tool half alone (resolving paths is the part of B that is sound).

Other choices, one line each:
- Placement in the digest rather than `--state`: `--state` only refuses, and refusing hooks was removed on 2026-11-01 for good reason; the digest is read-only and already per-iteration (one option dominates).
- Baseline by comparing with the newest cycle record's fingerprint line, rather than flagging every non-empty state: a repo with legitimate hooks would otherwise flag every iteration, the overbroad shape of FP-113 (one option dominates).
- Key list: reuse `install.sh`'s `GIT_EXEC_KEYS_RE` set plus `core.hooksPath` and `alias.*`, with a test that pins the overlap, the precedent being the test that holds `HARDEN` equal across its copies (S3; one viable option, since `install.sh` is a bare-host copy and cannot source `scripts/lib/`).

## For the dev cycle

**Recommendation.** Build a read-only "git exec state" section in the dev-cycle digest: one small library file under `scripts/lib/` that lists, from plain reads and `git config --file ... --no-includes`, the non-sample hooks in the common hooks directory and any `core.hooksPath` directory, the exec-capable keys in the common config and every worktree's `config.worktree`, a non-empty `info/attributes`, and each linked worktree whose `.git` pointer does not point back; prints a fingerprint line and the entries; and compares the fingerprint with the newest cycle record's line, printing "changed" with the entries when they differ. The cycle copies the fingerprint line into its record and, on "changed", adds one line to its final message. Do not deny anything and do not touch `--state`, `guard-trusted-writes.py` or `permissions.deny`.

**The unit.**
- Paths: a new `scripts/lib/git-exec-state.sh` (about 80 lines), its call and section in `scripts/dev-cycle.sh` (a few lines; the file is 784 lines, so keep the logic in the new library file), one line in `skills/dev-cycle/SKILL.md`'s record step naming the fingerprint line and the final-message line, and `test/scripts/git-exec-state.bats`.
- Enforcement files: none. `hooks/live-verify-gate.sh` gates only `devcontainer-config/` files, and this unit touches no `hooks/` file, so no `Live-verified:` trailer or bypass pre-mortem is needed.
- Gate code and instruction files: `scripts/dev-cycle.sh` and `scripts/lib/` match `GATE_CODE`, and `skills/dev-cycle/SKILL.md` is gate code and an instruction file, so the unit lands through a merge entry (owner review), and takes effect at the next image release.
- Tests (hermetic, bats against temp repos): a clean repo prints the empty fingerprint; each of a hook file, a `core.hooksPath` directory with a hook, an `include.path`, a `filter.x.clean`, an `alias.x=!cmd`, a `config.worktree` key in a linked worktree, a non-empty `info/attributes` and a rewritten worktree `.git` pointer is listed and changes the fingerprint; `*.sample` files are not listed; an unreadable hooks directory or an unparseable config prints "unchecked: WHY" (H2), never an empty list; a fingerprint equal to the newest record's prints no "changed"; the reads run nothing (a planted hook that writes a marker file must leave no marker); a test pins the key list to `install.sh`'s `GIT_EXEC_KEYS_RE` plus the two additions.
- Live check for the owner: none beyond the routine release paste; the check runs in the next iteration after the release and its first line is the evidence.
- Owner question: none (Path A).
- Related: roadmap item 3's extended C2 check (quarterly, manual) can cite the records' fingerprint lines instead of re-running the command, once this lands.

## Review

The brief asks for one `code-fact-check` run over this doc's claims about the hooks and rules; the dispatch asks for the review-fix loop's `/code-review` passes, whose first stage is that fact-check. Findings and what changed are recorded below after each pass.
