# Research: denying or flagging a build loop's writes to `.git/hooks` and `.git/config`

Date: 2026-12-03 · Brief: `docs/working/briefs/2026-12-03-git-hooks-config-writes-design.md` · Branch: `docs/git-hooks-config-writes-design` · Base: 6a62a204e4428ae9a43e3dc102bcf12b72cafa55

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'hook|git config|deny|plant|guard|bypass|text match|spelling'` matched 40-odd guard entries. Four bear on this design. FP-073 is a guard deferring to deny rules that were never wired, so a deny-rule option must be checked live, not assumed. FP-033 and FP-151 are a substring or path-keyed guard missing its subject under another spelling, the weakness of every text-matching option below. FP-113 is a new pre-run gate that refused every existing clone, the risk of refusing an owner's legitimate hooks.

Failure-pattern skip: this branch has no fix(...) commits; it adds one research doc.

Doc name: the brief asks for `docs/working/research-2026-12-03-git-hooks-config-writes.md`, but the merge gate reads the research doc as `docs/working/research-<brief file stem>.md`. This doc therefore carries the brief's full stem (`...-design.md`).

## Motive

The owner answered the 2026 Q4 threat-model walkthrough (questions entry Q-350, archived in `docs/working/questions-archive.md`). They kept residual R2 as accepted and asked, as follow-up [b], to deny or flag loop writes to `.git/hooks` and `.git/config`. R2 is "a loop steered by text in a brief or doc acts outside git". In the cc-isolated container its real bound is the container itself, `permissions.deny` and the PreToolUse hooks, because there is no Claude Code Bash sandbox there (decision-log rows 53 and 88 in `docs/decisions/log.md`). A hook file or config entry a loop writes is not a one-off action. It persists and runs in later git calls by other loops, by the orchestrator, by the owner's own sessions, and by the owner's host shell.

Constraint S1 in `docs/constraints.md` scopes defences to honest slips by a same-uid loop, not a hostile one. The honest-slip shapes that matter here:
- a loop "helpfully" runs `pre-commit install`, `npx husky install`, `git lfs install --local`, `nbstripout --install` or `git config core.hooksPath .githooks` in one of the owner's repos;
- a loop follows an instruction in repo text to set an alias, include, diff driver or filter;
- a loop edits `.git/config` to fix a remote (which is how `core.sshCommand`, `remote.*.uploadpack` or `credential.helper` get set);
- a loop appends a step to a hook that already exists.

Each leaves state that later git commands run. A planted hook gives an in-container loop nothing it could not run directly, so the harm is persistence into later, differently-steered contexts and onto the host.

State on 2026-12-03 (this checkout, git 2.39.5):
- `/workspace/.git/hooks` holds only `*.sample` files.
- `git config --get-regexp '^(core\.hookspath|core\.fsmonitor|include|filter\.|hook\.|alias\.)'` prints nothing (exit 1).

So nothing is planted today. The question is what notices the first plant.

## Sources read, and the commit each was read at

All were read from this branch at 6a62a204, the dispatch commit. The table gives the commit that last changed each:

| Source | Last changed | What it contributes |
|---|---|---|
| `hooks/guard-trusted-writes.py` (614 lines) | 95ec963b | The PreToolUse write guard. No rule names `.git` for the main checkout or a `.worktrees/` worktree: a file-tool write to `/workspace/.git/hooks/x` or `/workspace/.git/config` classifies as "none" (no opinion). The only `.git`-specific rule is a verified `.claude/` worktree's root `.git`, which is SOFT. Any `.git` inside a `.claude/` path is SOFT through the blanket `.claude` rule. SOFT asks only when the session is web-tainted. The Bash side classifies command text by co-occurrence and has no `.git` rule. It lists its own blind spots (TODOs N2 and A8: unrecognised write primitives, `python3 script.py`, `git config --global`, globbed or quote-split names). |
| `hooks/wiring.json` | 062acde2 | The hook wiring, plus the eight `permissions.deny` rules that `devcontainer-config/link-claude-home.sh` merges into `~/.claude/settings.json` at container start. None names `.git`. Its comment records a host test (Q-049): `Edit(/abs)` matched nothing, and only `Edit(//abs)` and `Edit(~/rel)` blocked. |
| Installed `~/.claude/settings.json` (this container) | n/a (live file) | The same eight deny rules, with `{{CLAUDE_DIR}}` substituted as `//home/node/.claude`. None names `.git`. |
| `scripts/build-loop.sh` header, `--main-log` and `--state` | 63a58e7a | `--main-log` classifies the commits that moved the default branch (gate, chore, answers, other). It reads commits, not working state, so it cannot see a hook or config entry, which is never committed. `--state` (and the first step of `--check`) runs `state_gate`. Since brief 2026-11-01-relax-gate-git-state, `state_gate` refuses only a partial or shallow clone: "other config (filters, merge and diff drivers, includes, hooks, fsmonitor, signing) is the owner's own setup and passes". |
| `scripts/lib/dev-cycle-read.sh` | (read at 6a62a204) | `HARDEN` pins `core.hooksPath=/dev/null`, `core.fsmonitor=false` and `core.attributesFile=/dev/null`, and drops global and system config. `build-loop.sh` and `dev-cycle.sh` apply it before any git call, so the gate runs no planted hook or fsmonitor command. It pins no filter driver, though: the gate's `git status` calls (`build-loop.sh:1642` in `checkout_gate`, `:2038` in the merge's W check) run a repository's clean filter. The code says so at `:971-973`, and the review probe confirmed it. `GATE_CODE` lists the paths whose change is gate code. |
| `docs/decisions/037-bare-host-copy-install.md`, residual "The checkout's git state", mitigated 2026-09-25 (reviews R1 and P2-R1) | 2298d18e | Prior art for the host path. Every git call on the checkout goes through `repo_git` (`--no-optional-locks`, `-c core.hooksPath=/dev/null`, `-c core.fsmonitor=false`), and the status calls skip submodules. `git_state_gate` reads config with `git config --file`, which runs nothing. It refuses a local `filter.*`, `core.fsmonitor`, `include*` or `hook.*` key, or a non-empty `info/attributes`. Hooks are neutralised, not refused, "because a clone commonly has legitimate hooks". |
| `devcontainer-config/install.sh` | 7caea26d | The code behind decision 037's mitigation: `repo_git`, and `GIT_EXEC_KEYS_RE='^(filter\.\|core\.fsmonitor\|include\|hook\.)'`. That list is scoped to what `install.sh`'s own hardened calls could run. It is not a general list of keys that make git run a command. |
| `devcontainer-config/cc-exit-scan.sh` | 5ec7b1ad | Prior art the brief did not name. When cc-isolated launches, `git_exec_snapshot` records content hashes, modes and symlink targets of what host git reads to decide what to run. That covers `config` and `config.worktree`, hook entries, `info/attributes`, every `core.hooksPath` and include target, `.git` and `commondir` pointers, `modules/**` and `worktrees/*` git dirs, and embedded repos. It hashes content on purpose: "not a list of dangerous keys: git grows exec-capable settings faster than any list". At exit it compares again. On a difference the launcher exits 3, and if the scan cannot complete it exits 4. A difference that is only a standard linked worktree added or removed is a note, and the session exits 0. It is a host tool that is not in the image payload (`/opt/claude-workflows` holds no `devcontainer-config/`). |
| `docs/constraints.md` | 2620b419 | H1 to H4 and S1 to S11, quoted in the dispatch prompt and applied below. |
| `docs/working/research-2026-11-01-relax-gate-git-state.md` | (read at 6a62a204) | Why the gate stopped refusing hooks and config: those checks defended against a hostile same-uid writer (out of scope under S1, owner 2026-10-30), and they refused common honest setups. Its row G4 accepted that "a filter runs only in `git status` and W's fast-forward, as the owner's own git would". |

## Where a write can come from

The write paths the brief names, and what each lands on:

- **Write and Edit tools**: `/workspace/.git/hooks/pre-commit`, `/workspace/.git/config`, `.git/config.worktree`, `.git/info/attributes`.
- **Bash redirects and copies**: `echo ... > .git/hooks/post-checkout; chmod +x ...`, `cp`, `install`, a script run by path.
- **`git config`**: `git config core.hooksPath x`, `git config include.path f`, `git config alias.st '!cmd'`, `core.sshCommand`, `diff.x.textconv`. Third-party installers (`pre-commit install`, husky, `git lfs install`, `nbstripout --install`) write a hook file, a filter or `core.hooksPath` themselves.
- **`git -C <dir>`**: the same commands aimed at another checkout, which no cwd-based rule sees.
- **A linked worktree's `.git` pointer and its common directory**: a build loop works in `/workspace/.worktrees/<name>`, whose `.git` is a one-line file pointing at `/workspace/.git/worktrees/<id>`. Hooks and `config` live in the common directory (`/workspace/.git`), outside the loop's cwd. A loop reaches them as `$(git rev-parse --git-common-dir)/hooks`, by absolute path, or by `git config` with no path at all. A rewritten `.git` pointer or `worktrees/<id>/commondir` file redirects every git call in that worktree; that is a hostile shape, not an honest slip, so it is out of scope under S1. It is listed here for completeness.

What runs a plant:
- a loop's or session's own `git commit` (pre-commit and commit-msg hooks);
- an unhardened `git checkout` or `git worktree add` (post-checkout);
- `git merge` (post-merge);
- `git status` (fsmonitor and clean filters);
- a pager, an editor, `diff` drivers and `credential.helper`, in whichever command uses them;
- on the host, any plain git command in the checkout.

What does not run one: `install.sh`'s git calls, and the gate's own git calls for hooks and fsmonitor. The gate's `git status` does run a repository clean filter (see the `dev-cycle-read.sh` row above).

## Divergent design

The design is seeded with `docs/constraints.md`:
- H1: code that gates runs from a copy the change cannot edit.
- H2: fail closed and loudly.
- H3: hermetic tests.
- H4: an LLM judgment is never enforcement.
- S1: proportionate measures, honest slips only, no restriction whose bypass is already allowed.
- S3: reuse the reviewed mechanism.
- S4: put mechanical steps in scripts.
- S5: the status quo is a valid outcome.
- S8: small units, under the cap, no growth of `install.sh` or `cc-isolated.sh`.
- S10: spend the owner's attention last.

It is also seeded with the brief's own requirements: catch the write paths above, and say what each option misses and what it costs the owner.

### Candidates

**A. A `permissions.deny` rule.** Add rules such as `Edit(//**/.git/hooks/**)`, `Edit(//**/.git/config)` and `Edit(//**/.git/config.worktree)` to `hooks/wiring.json`, and optionally `Bash(git config:*)`.
- Catches: Write and Edit tool calls to those paths, if the pattern matches.
  - A cwd-relative spelling (`Edit(.git/hooks/**)`) would miss the common directory from a linked worktree, because `/workspace/.git` is above the loop's cwd.
  - Only an absolute (`//`) spelling can reach it. Whether `//**/` matches any depth is unverified: Q-049 found a rule spelling that silently matched nothing (FP-073).
- Misses: every Bash route (redirects, `cp`, scripts, installers). `Bash(git config:*)` also blocks the many read-only `git config --get` calls that skills and scripts make. Repo evidence says Claude Code matches Bash rules by command text: host check Q-176 saw `git "push"` run against `Bash(git push:*)`. So `git -C x config ...` probably passes it, but that is unverified without a live test.
- Owner cost:
  - A deny cannot be approved in-session, so the owner's own sessions lose Edit on `.git/config` (rare).
  - A changed wiring entry strands the old one unless it is bumped with a linker run (wiring.json's own comment).
  - The rule's effect is not hermetically testable (H3; only its presence is), so it needs a live check in a running container.
- Verdict: fails S1. It is a restriction whose bypass (`git config` or a redirect through Bash) is already allowed, and the likeliest honest slip (an installer) is not a file-tool write at all.

**B. A `guard-trusted-writes.py` rule that refuses.**
- For the file tools: resolve the path, as the hook already does for symlinks and worktree pointers, and deny writes to any git dir's `hooks/`, `config`, `config.worktree` or `info/attributes`.
- For Bash: deny command text that pairs a write primitive with `.git/hooks`, `.git/config`, `core.hooksPath`, or `git ... config` setting a key that makes git run a command.
- Catches:
  - file-tool writes under every spelling the hook resolves, including the common directory from a worktree;
  - Bash commands that spell the target literally;
  - `git -C x config core.hooksPath ...`, if the regex allows options between `git` and `config`.
- Misses: Bash text the regex cannot see, the same family the hook's header already lists for its existing rules (N2, A8; FP-033, FP-151):
  - a variable or glob (`D=.git; echo > $D/hooks/x`);
  - `$(git rev-parse --git-path hooks)`;
  - a script run by path;
  - every installer above;
  - `git init --template`.
- Owner cost:
  - False denies in the owner's own sessions for prose that names these paths next to a write primitive (finding F-022 records this friction).
  - The hook is 614 lines, past the 400-line cap (S8), and would grow.
  - The roadmap treats a `hooks/` change as needing a `Live-verified:` trailer and a pre-mortem listing the bypass families. `hooks/live-verify-gate.sh` itself requires the trailer only for `devcontainer-config/` files, so that requirement comes from the plan, not the gate.
- Verdict: survives the hard constraints. But most of its Bash coverage is a restriction whose bypass is already allowed (S1), and it misses the likeliest honest slip.

**C. A flag at the cycle's start.** A read-only check runs from the image's copy each iteration. It snapshots the state git would act on, compares it with a stored baseline, and flags any difference.
- Where it lives:
  - The brief offered `--main-log`, but that reads commits, and a hook or config entry is never committed.
  - The check belongs in the digest (`scripts/dev-cycle.sh`), which runs through `d6.sh` from the root-owned image in every repository the cycle runs in.
  - It must not refuse in `--state`. The gate stopped refusing hooks and config on 2026-11-01 because they are often the owner's legitimate setup.
- What it snapshots: content, not a key list. A key list (`install.sh`'s, extended) would miss most keys that run a command; the review probe found it matched 4 of 13. The snapshot holds:
  - the whole of `config` and every `config.worktree`, as key=value pairs read with `--no-includes`;
  - each include target, resolved and hashed;
  - each hook entry (path, mode, sha256, or symlink target) in the common hooks dir and in every `core.hooksPath` directory, a relative one resolved per worktree;
  - `info/attributes`;
  - `modules/**` git dirs;
  - each worktree's `gitdir` and `commondir` pointers;
  - the container's own global config.
- Catches: every honest-slip write path above, because it reads the result rather than the command: file tools, redirects, `git config`, installers, scripted writes, and edits to an existing hook or include target.
- Misses:
  - the window between a plant and the next iteration (meanwhile a planted hook can run in loops' and sessions' own unhardened git calls, and a planted clean filter in the gate's `git status`);
  - a plant written and removed within one iteration;
  - `git -C` aimed at a repository where no cycle runs;
  - embedded repos in the working tree, unless the unit adds them.
- Owner cost: none while nothing changes. On a change, one questions entry (`you: fyi`, answered `seen`) naming the changed records. The flag repeats every iteration until that entry is answered, and only then does the cycle move the baseline, so a lost line cannot quietly absorb a plant. Building it costs one merge entry, because `scripts/dev-cycle.sh` and `scripts/lib/` are gate code. It takes effect at the next image release.
- Verdict: survives every hard constraint.
  - H1: it runs from the image copy and treats repo state as input.
  - H2: an unreadable dir, a config `git config --file` cannot parse, or a missing baseline prints "unchecked: WHY", never an empty result.
  - H3: it is testable with bats against temp repos.
  - H4: no LLM is involved.

**D. Both B and C.** The guard denies the literal spellings at write time, and the flag catches the rest at the next iteration.
- Gain over C: it closes the in-iteration window, but only for spellings B sees. It does not close the window for installers, which is how a clean filter (the one plant the gate itself runs) usually arrives.
- Owner cost: B's whole cost plus C's.
- Verdict: dominated by C. Its marginal benefit is the part of B that S1 discounts.

**E. Status quo.** Nothing new. What already covers the problem:
- the gate's git is hardened against hooks and fsmonitor;
- `install.sh` neutralises hooks and refuses local keys that run a command (decision 037);
- `cc-push` pushes from a separate host-only clone;
- `cc-exit-scan.sh` names any change to hooks, configs and attributes when a cc-isolated session exits;
- roadmap item 3 (from Q-350 R2 [a]) adds `.git/hooks` and `git config --show-origin -l` to the quarterly walkthrough's manual check.
- Misses: everything between a plant and the session's exit, and a /loop dev cycle can run for days. It also misses repos the owner opens without cc-isolated.
- Owner cost: zero now, plus a manual check each quarter.
- Verdict: valid (S5). But the owner already chose to tighten (Q-350 R2 [b]), and C turns part of the quarterly manual check into a scripted line each iteration (S4, S10).

### Comparison

C is caught "at the next iteration" in every column, and only in the repository where the cycle runs.

| Option | File tools | Bash redirect or script | `git config` / `git -C` | Installers | Owner cost |
|---|---|---|---|---|---|
| A deny rule | if the `//**` rule matches (unverified) | no | `git config` prefix only | no | live check; denies with no appeal |
| B guard refuse | yes | literal spellings only | with a key regex | no | false denies; live check; over-cap file grows |
| C cycle-start flag | yes, next iteration | yes, next iteration | yes, next iteration | yes, next iteration | merge entry; fyi entry per change |
| D both | B now, C later | B now, C later | B now, C later | C later | B's plus C's |
| E status quo | at session exit | at session exit | at session exit | at session exit | quarterly manual check |

### Decision: C, with one open sub-choice

C dominates A, B, D and E (Path A for that choice). It is the only option that catches every honest-slip write path, installers included, and the cheapest one that tightens anything:
- A fails S1 outright.
- B's Bash coverage is mostly a restriction whose bypass is already allowed, and it grows an over-cap file.
- D buys B's window at B's cost, and that window does not include installers.
- E is what the owner chose not to keep unchanged.

Inside C, the snapshot code has two viable sources, and neither dominates:

- **C1, a new library file in `scripts/lib/`** that hashes the state listed under C, with the baseline compare and a filter for loop worktrees being added and removed.
  - About 150 lines and gate code only.
  - It is a second implementation of what `git_exec_snapshot` does on the host, against S3.
- **C2, reuse `cc-exit-scan.sh`'s `git_exec_snapshot` and `git_exit_scan`**, whose standard-worktree note already absorbs loop worktrees.
  - It is reviewed, fail-closed and tested, and it is the one code path S3 asks for.
  - It is not in the image: `install.sh`'s `CLAUDE_HOME_SRC` would have to stage `cc-exit-scan.sh` and `cc-gitdir.sh`, so the unit changes `install.sh`. That is an enforcement file, which needs a `Live-verified:` trailer and a pre-mortem.
  - A host tool would become reachable from gate code. Any later change to it would need both its `Host-tool-tested:` trailer and a `GATE_CODE` entry for its path (H1's success line).
  - It also scans the whole working tree with `find` for embedded repos on every iteration.

**Tentative pick: C1**, by Path C. Tiebreaker: S8, a small dependency-free unit that one `git revert` undoes and that leaves `install.sh` and the host tools alone. C1 also keeps H1's interim exception (a self-merged `install.sh` reaching the host) out of this change. The cost is S3's second code path. The owner question is below.

Other choices, one line each:
- In the digest rather than in `--state`: `--state` only refuses, and refusing hooks was removed on 2026-11-01 for good reason. The digest is read-only and already runs each iteration (one option dominates).
- A script-written baseline, not a fingerprint the cycle copies into its record by hand: a missed or mis-copied line would reset the comparison silently (security review F5; one option dominates).
- Content hashes rather than a key list: git grows keys that run commands faster than a list, which is cc-exit-scan's own reason (security review F2; one option dominates).

Revisit trigger: reconsider B's file-tool half alone if the flag ever fires on a write a loop made by honest slip, and the plant ran in that iteration before the flag (seen in a loop's transcript or a hook's side effect). Resolving paths is the part of B that is sound.

### A residual this design does not close: the gate runs a repository's clean filter

`HARDEN` pins no filter driver. A local `filter.<x>.clean` together with `info/attributes`, the shape `nbstripout --install` and `git lfs install --local` leave, therefore runs in the gate's `git status` (`checkout_gate`, and the merge's W check). Its output decides whether the gate sees a dirty tracked file. The 2026-11-01 relax research (row G4) accepted this as "as the owner's own git would". The security review of this doc (F1) reads it as gate logic sourced from agent-writable config, which H1 forbids whatever the attacker. C surfaces a new filter at the next iteration but does not stop the gate from running it in between. Neither A, B nor D would catch an installer either, so the residual does not change the choice above. A narrow gate fix is a separate unit for the cycle to weigh. For example, the gate's two `git status` calls could pin each configured `filter.<name>.clean` and `.process` to empty, or run with an attributes file that unsets `filter`.

## For the dev cycle

**Recommendation.** Build a read-only "git exec state" section in the dev-cycle digest. Do not deny anything, and do not touch `--state`, `guard-trusted-writes.py` or `permissions.deny`.
- The section snapshots the state listed under C by content: config files as key=value with values, hook entries with mode and hash, include targets, `info/attributes`, `modules/**`, worktree `gitdir` and `commondir` pointers, and the container's global config.
- It compares the snapshot with a baseline file the script itself writes.
- On a difference it prints "changed" and each changed record. On any read failure, or when there is no baseline, it prints "unchecked: WHY".
- The cycle files one `you: fyi` entry per change, and the flag repeats every iteration until the entry is answered. Then the cycle runs the script's baseline mode, which rewrites the baseline from the current state.
- On the first run in a repository, the baseline mode records the current state. If that state is not empty, the cycle files one fyi entry so the owner sees what became the baseline.

**The unit (C1, the tentative pick).**
- Paths:
  - a new `scripts/lib/git-exec-state.sh` (about 150 lines);
  - its call and section in `scripts/dev-cycle.sh`, plus a baseline mode. That file is 784 lines, so the logic stays in the library file.
  - the baseline file's path added to the `--check-write` list;
  - two lines in `skills/dev-cycle/SKILL.md`: file the fyi entry on "changed", and run the baseline mode after it is answered;
  - `test/scripts/git-exec-state.bats`.
- Enforcement files: none under C1. `hooks/live-verify-gate.sh` gates only `devcontainer-config/` files, and C1 touches neither them nor `hooks/`, so it needs no `Live-verified:` trailer or bypass pre-mortem. C2 would change `install.sh` and need both.
- Gate code and instruction files: `scripts/dev-cycle.sh` and `scripts/lib/` match `GATE_CODE`, and `skills/dev-cycle/SKILL.md` is gate code and an instruction file. The unit therefore lands through a merge entry (owner review) and takes effect at the next image release.
- Tests (hermetic, bats against temp repos):
  - A clean repo against its own baseline prints no change.
  - Each of these is reported as a change: a new hook, an edited existing hook, a mode change, `core.hooksPath` pointing at a dir with a hook, an `include.path`, a changed include target, `filter.x.clean`, `core.sshCommand`, `diff.x.textconv`, a changed value of an existing key, a `config.worktree` key in a linked worktree, a non-empty `info/attributes`, and a changed `commondir`.
  - `*.sample` hooks are ignored. A loop worktree added or removed in git's own layout is not a change.
  - A missing baseline, an unreadable hooks dir and an unparseable config each print "unchecked: WHY" (H2).
  - The reads run nothing: a planted hook, fsmonitor or filter that writes a marker file must leave no marker.
  - The baseline mode writes only its own file.
- Live check for the owner: none beyond the routine release paste. The first digest after the release is the evidence.
- Related:
  - Once this lands, roadmap item 3's extended C2 check (quarterly, manual) can cite the digest's last result instead of re-running the command.
  - The clean-filter residual above is a separate candidate unit (gate code, merge entry).

**Owner question (for the cycle to file).** One decision: where the snapshot code for the new flag comes from. The two options differ in what the owner reviews and runs: C2 changes `install.sh`, an enforcement file that reaches the host at the next release.

The tentative pick is [1], by the tiebreaker of S8 (keep units small, one `git revert` undoes the change). Constraint S3 (reuse the reviewed mechanism) argues for [2]. Both are in `docs/constraints.md`. cc-exit-scan is cc-isolated's session-exit tripwire, `devcontainer-config/cc-exit-scan.sh`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] new library (pick)** | A new ~150-line file in `scripts/lib/` snapshots git's exec state | One merge review | Two snapshot codes drift; a key one knows, the other misses |
| **[2] reuse cc-exit-scan** | Ship cc-exit-scan and cc-gitdir in the image and call its snapshot | One merge review, plus reviewing an `install.sh` change and its live check | A host tool becomes gate code; its changes need two trailers |

- Interim: build [1]. Switching to [2] later replaces the library with a call, and the tests carry over.

## Review

The brief asks for one `code-fact-check` run over this doc's claims about the hooks and rules. The dispatch asks for the review-fix loop's `/code-review` passes, whose first stage is that fact-check.

**Pass 1 (loop pass, 2026-12-03, commit 47130810): one fact-check run (k=1) and the security critic.** Performance and API-consistency were skipped, since the doc is prose with no code or public surface.
- The fact-check checked 20 claims: 14 Verified, 3 Mostly accurate, 2 Incorrect, 1 Unverifiable.
  - Incorrect: "the gate's own git calls run no plant" is false for clean filters, and the cited "test that holds HARDEN equal across its copies" does not exist (HARDEN has one copy).
  - Mostly accurate: the guard's `.claude` blanket rule; `install.sh`'s one inert `git config --file` call outside `repo_git`; cc-exit-scan's exit codes and its worktree note.
  - Unverifiable: whether `Bash(git config:*)` stops `git -C x config`.
  - All are corrected above. The HARDEN precedent is gone, because content hashing replaced the key list it was cited for.
- The security critic raised five Medium findings and one Informational:
  - F1: the gate's `git status` runs a planted clean filter. Now stated, with its own residual section.
  - F2: the key list missed most keys that run a command. Replaced by content hashing.
  - F3: no content hashing of hooks and include targets. Now in the spec and tests.
  - F4: the coverage table overclaimed. Narrowed, and the locations added or listed as residuals.
  - F5: a hand-copied baseline. Replaced by a script-owned baseline that keeps flagging until answered.
  - F6 (Informational): a `commondir` rewrite is out of scope under S1. Now noted, and `commondir` is in the snapshot.
- Reusing cc-exit-scan's snapshot (F2's suggestion) turned out to need an `install.sh` change. That became the owner question above.
