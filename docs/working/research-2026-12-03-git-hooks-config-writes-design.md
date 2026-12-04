# Research: denying or flagging a build loop's writes to `.git/hooks` and `.git/config`

Date: 2026-12-03 · Brief: `docs/working/briefs/2026-12-03-git-hooks-config-writes-design.md` · Branch: `docs/git-hooks-config-writes-design` · Base: 6a62a204e4428ae9a43e3dc102bcf12b72cafa55

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'hook|git config|deny|plant|guard|bypass|text match|spelling'` matched 61 lines, 59 of them guard entries. Four bear on this design. FP-073 is a guard deferring to deny rules that were never wired, so a deny-rule option must be checked live, not assumed. FP-033 is a denylist guard that misses its subject through another API or spelling, and FP-151 a path-keyed guard disarmed when its file moved: these are the weaknesses of every text- or path-matching option below. FP-113 is a new pre-run gate that refused every existing clone, the risk of refusing an owner's legitimate hooks.

Failure-pattern skip: this branch has no fix(...) commits; it adds one research doc.

Doc name: the brief asks for `docs/working/research-2026-12-03-git-hooks-config-writes.md`, but the merge gate reads the research doc as `docs/working/research-<brief file stem>.md`. This doc therefore carries the brief's full stem (`...-design.md`).

## Motive

The owner answered the 2026 Q4 threat-model walkthrough (questions entry Q-350, archived in `docs/working/questions-archive.md`). They kept residual R2 as accepted and asked, as follow-up [b], to deny or flag loop writes to `.git/hooks` and `.git/config`. R2 is "a loop steered by text in a brief or doc acts outside git". In the cc-isolated container its real bound is the container itself, `permissions.deny` and the PreToolUse hooks, because there is no Claude Code Bash sandbox there (decision-log row 88 in `docs/decisions/log.md`; row 53 accepts the approve hook's gaps). A hook file or config entry a loop writes is not a one-off action. It persists and runs in later git calls by other loops, by the orchestrator, by the owner's own sessions, and by the owner's host shell.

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
| `hooks/guard-trusted-writes.py` (614 lines) | 95ec963b | The PreToolUse write guard. No rule names `.git` for the main checkout or a `.worktrees/` worktree: a file-tool write to `/workspace/.git/hooks/x` or `/workspace/.git/config` classifies as "none" (no opinion). The only `.git`-specific rule is a verified `.claude/` worktree's root `.git`, which is SOFT. Any other `.git` inside a `.claude/` path is SOFT through the blanket `.claude` rule, except below a verified worktree's root, where paths are judged relative to that root, so a nested `<wt>/sub/.git/config` gets "none". SOFT asks only when the session is web-tainted. The Bash side classifies command text by co-occurrence and has no `.git` rule. It lists its own blind spots (TODOs N2 and A8: unrecognised write primitives, `python3 script.py`, `git config --global`, globbed or quote-split names). |
| `hooks/wiring.json` | 062acde2 | The hook wiring, plus the eight `permissions.deny` rules that `devcontainer-config/link-claude-home.sh` merges into `~/.claude/settings.json` at container start. None names `.git`. Its comment records a host test (Q-049): `Edit(/abs)` matched nothing, and only `Edit(//abs)` and `Edit(~/rel)` blocked. |
| Installed `~/.claude/settings.json` (this container) | n/a (live file) | The same eight deny rules, with `{{CLAUDE_DIR}}` substituted as `//home/node/.claude`. None names `.git`. |
| `scripts/build-loop.sh` header, `--main-log` and `--state` | 63a58e7a | `--main-log` classifies the commits that moved the default branch (gate, chore, answers, other). It reads commits, not working state, so it cannot see a hook or config entry, which is never committed. `--state` (and the first step of `--check`) runs `state_gate`. Since brief 2026-11-01-relax-gate-git-state, `state_gate` refuses only a partial or shallow clone: "other config (filters, merge and diff drivers, includes, hooks, fsmonitor, signing) is the owner's own setup and passes". |
| `scripts/lib/dev-cycle-read.sh` | c25ece1a | `HARDEN` pins `core.hooksPath=/dev/null`, `core.fsmonitor=false` and `core.attributesFile=/dev/null`, and `git_harden` exports them and drops global and system config (`:370`). `build-loop.sh` and `dev-cycle.sh` apply it before any git call, so the gate runs no planted hook or fsmonitor command. It pins no filter driver, though: five of the gate's git calls run a repository's filters (listed in the residual section below). The comment at `build-loop.sh:971-973` names the status calls and the fast-forward (three of the five), and review probes confirmed all five. `GATE_CODE` lists the paths whose change is gate code. |
| `docs/decisions/037-bare-host-copy-install.md`, residual "The checkout's git state", mitigated 2026-09-25 (reviews R1 and P2-R1) | 2298d18e | Prior art for the host path. Every git call on the checkout but one goes through `repo_git` (`--no-optional-locks`, `-c core.hooksPath=/dev/null`, `-c core.fsmonitor=false`), and the status calls skip submodules. The exception is `git_state_gate`'s config read (`install.sh:231`), a `git config --file` that runs nothing. `git_state_gate` refuses four key families, a local `filter.*`, `core.fsmonitor`, `include*` or `hook.*` key, or a non-empty `info/attributes`; other keys that make git run a command are not refused. Hooks are neutralised, not refused, "because a clone commonly has legitimate hooks". |
| `devcontainer-config/install.sh` | 7caea26d | The code behind decision 037's mitigation: `repo_git`, and `GIT_EXEC_KEYS_RE='^(filter\.\|core\.fsmonitor\|include\|hook\.)'`. That list is scoped to what `install.sh`'s own hardened calls could run. It is not a general list of keys that make git run a command. |
| `devcontainer-config/cc-exit-scan.sh` | 5ec7b1ad | Prior art the brief did not name. When cc-isolated launches, `git_exec_snapshot` records content hashes, modes and symlink targets of what host git reads to decide what to run. That covers `config` and `config.worktree`, hook entries, `info/attributes`, every `core.hooksPath` and include target, `.git` and `commondir` pointers, `modules/**` and `worktrees/*` git dirs, and embedded repos. It hashes content on purpose: "not a list of dangerous keys: git grows exec-capable settings faster than any list". At exit it compares again. On a difference the launcher exits 3, and if the scan cannot complete it exits 4. A difference that is only a standard linked worktree added or removed is a note, and the launcher exits with claude's own status. It also covers rebase and sequencer todo files, legacy `remotes/` and `branches/` files, and local-path remotes walked as git dirs. Its records stay in memory; nothing is committed. It is a host tool: `install.sh`'s `PAYLOAD` stages it for the host launcher, but nothing puts it in the image (`/opt/claude-workflows` holds only the `CLAUDE_HOME_SRC` entries, no `devcontainer-config/`). |
| `docs/constraints.md` | 2620b419 | H1 to H4 and S1 to S11, quoted in the dispatch prompt and applied below. |
| `docs/working/research-2026-11-01-relax-gate-git-state.md` | 19d350b6 | Why the gate stopped refusing hooks and config: those checks defended against a hostile same-uid writer (out of scope under S1, owner 2026-10-30), and they refused common honest setups. Its row G4 accepted that "a filter or lfs runs only in `git status` and W's fast-forward, as the owner's own git would". |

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

What does not run one: `install.sh`'s git calls, and the gate's own git calls for hooks and fsmonitor. The gate does run a repository's filter drivers, in five calls (see the residual section below).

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
- Misses: every Bash route (redirects, `cp`, scripts, installers). (A Bash rule sees only the command text Claude sends, so the `git config` reads inside scripts would be unaffected; a `Bash(git config:*)` rule would also deny a `git config --get` Claude runs directly.) Repo evidence says Claude Code matches Bash rules by command text: host check Q-176 saw `git "push"` run against `Bash(git push:*)`. So `git -C x config ...` probably passes it, but that is unverified without a live test.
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
  - The roadmap treats a `hooks/` change as needing a `Live-verified:` trailer and a pre-mortem (this repo's `CLAUDE.md` adds that the pre-mortem lists the bypass families). `hooks/live-verify-gate.sh` itself requires the trailer only for `devcontainer-config/` files, so that requirement comes from the plan, not the gate.
- Verdict: survives the hard constraints. But most of its Bash coverage is a restriction whose bypass is already allowed (S1), and it misses the likeliest honest slip.

**C. A flag at the cycle's start.** A read-only check runs from the image's copy each iteration. It snapshots the state git would act on, compares it with a stored baseline, and flags any difference.
- Where it lives:
  - The brief offered `--main-log`, but that reads commits, and a hook or config entry is never committed.
  - The check belongs in the digest (`scripts/dev-cycle.sh`), which runs through `d6.sh` from the root-owned image in every repository the cycle runs in.
  - It must not refuse in `--state`. The gate stopped refusing hooks and config on 2026-11-01 because they are often the owner's legitimate setup.
- What it snapshots: content, not a key list. A key list (`install.sh`'s, extended) would miss most keys that run a command; the review probe found it matched 4 of 13. Each record is a path or key plus a hash of its value or content, never the value itself, because a remote URL or `http.extraHeader` can hold a token. The snapshot holds:
  - every key of `config` and every `config.worktree`, read with `--no-includes`, each include target resolved and recursed into;
  - each hook entry (path, mode, sha256, or symlink target) in the common hooks dir and in every `core.hooksPath` directory, a relative one resolved per worktree;
  - `info/attributes`, rebase and sequencer todo files, and the legacy `remotes/` and `branches/` files;
  - `modules/**` git dirs;
  - each worktree's `gitdir` and `commondir` pointers;
  - the container's global config files, read by path with `git config --file` (`~/.gitconfig` and `${XDG_CONFIG_HOME:-~/.config}/git/config`). Read through git, they would come back empty without error, because the digest's hardened environment sets `GIT_CONFIG_GLOBAL=/dev/null`.
- Catches: every honest-slip write path above, because it reads the result rather than the command: file tools, redirects, `git config`, installers, scripted writes, and edits to an existing hook or include target.
- Misses:
  - the window between a plant and the next iteration (meanwhile a planted hook can run in loops' and sessions' own unhardened git calls, and a planted filter in the gate's own git calls, see the residual section below);
  - a plant written and removed within one iteration;
  - `git -C` aimed at a repository where no cycle runs;
  - embedded repos in the working tree, and local-path remotes walked as git dirs (cc-exit-scan covers both; C1 below leaves them out, a stated residual).
- Owner cost: one questions entry (`you: fyi`, answered `seen`) per change to a record that is not on a short allowlist of data-only keys. Changes to allowlisted keys go to a digest line only. The allowlist holds IDE branch metadata such as `branch.*.vscode-merge-base` and `branch.*.github-pr-base-branch`, which this checkout already carries, and branch sections removed with their branch. Unknown keys always flag. Expected churn is therefore low but not zero. Building it costs one merge entry, because `scripts/dev-cycle.sh` and `scripts/lib/` are gate code. It takes effect at the next image release.
- How the flag ends: the fyi entry carries the snapshot's hash. After the owner answers `seen`, the cycle runs the script's baseline mode with that hash. The mode rewrites the baseline only if the current snapshot still hashes to it. Otherwise it prints "changed again" and the cycle files a new entry, so nothing planted between the entry and the answer is absorbed.
- Verdict: survives every hard constraint.
  - H1: it runs from the image copy and treats repo state as input.
  - H2: an unreadable dir, a config `git config --file` cannot parse, or a missing baseline prints "unchecked: WHY", never an empty result. A baseline that vanishes after the first run reads as a change, not as a first run.
  - H3: it is testable with bats against temp repos.
  - H4: no LLM is involved.

**D. Both B and C.** The guard denies the literal spellings at write time, and the flag catches the rest at the next iteration.
- Gain over C: it closes the in-iteration window, but only for spellings B sees. It does not close the window for installers, which is how a filter driver (the one plant the gate itself runs) usually arrives.
- Owner cost: B's whole cost plus C's.
- Verdict: dominated by C. Its marginal benefit is the part of B that S1 discounts.

**E. Status quo.** Nothing new. What already covers the problem:
- the gate's git is hardened against hooks and fsmonitor;
- `install.sh` neutralises hooks and refuses four local key families that run a command (decision 037);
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
  - From day one it covers less than cc-exit-scan: it leaves out embedded repos in the working tree and local-path remotes walked as git dirs (a push to one runs its hooks), stated as residuals.
- **C2, reuse `cc-exit-scan.sh`'s `git_exec_snapshot` and `git_exit_scan`**, whose standard-worktree note already absorbs loop worktrees.
  - It is reviewed, fail-closed and tested, and it is the one code path S3 asks for. Its coverage is the wider one.
  - It is not in the image. Either `install.sh`'s `CLAUDE_HOME_SRC` or a Dockerfile `COPY` would have to add `cc-exit-scan.sh` and `cc-gitdir.sh`. `install.sh` and the Dockerfile are enforcement files, so the change needs a `Live-verified:` trailer and a pre-mortem.
  - Its records carry config values, which is safe in memory but not in a committed entry or baseline. The digest would have to hash or redact them, and that means a change to the host tool (`Host-tool-tested:` trailer) or a wrapper around it.
  - A host tool would become reachable from gate code. Any later change to it would need both its `Host-tool-tested:` trailer and a `GATE_CODE` entry for its path (H1's success line).
  - It also scans the whole working tree with `find` for embedded repos on every iteration.

**Tentative pick: C1**, by Path C. Tiebreaker: S8, a small dependency-free unit that one `git revert` undoes and that leaves the image build and the host tools alone. C1 also keeps H1's interim exception (a self-merged `install.sh` reaching the host) out of this change. The cost is S3's second code path and the two residuals above. The owner question is below.

Other choices, one line each:
- In the digest rather than in `--state`: `--state` only refuses, and refusing hooks was removed on 2026-11-01 for good reason. The digest is read-only and already runs each iteration (one option dominates).
- A script-written baseline, not a fingerprint the cycle copies into its record by hand: a missed or mis-copied line would reset the comparison silently (security review F5; one option dominates).
- Content hashes rather than a key list: git grows keys that run commands faster than a list, which is cc-exit-scan's own reason (security review F2; one option dominates).

Revisit trigger: reconsider B's file-tool half alone if the flag ever fires on a write a loop made by honest slip, and the plant ran in that iteration before the flag (seen in a loop's transcript or a hook's side effect). Resolving paths is the part of B that is sound.

### A residual this design does not close: the gate runs a repository's filter drivers

`HARDEN` pins no filter driver. A repository filter (`filter.<x>.clean`, `.smudge` or `.process`) therefore runs in five of the gate's git calls in `scripts/build-loop.sh`:
- the two `git status` calls (`:1642` in `checkout_gate`, `:2038` in the merge's W check);
- `checkout-index -f` (`:2063`), which runs smudge;
- `merge --ff-only` in W (`:2073`);
- `worktree remove` in `free_one` (`:2261`).

The filter is assigned by `info/attributes` (as `nbstripout --install` writes it) or by a committed `.gitattributes` (as with `git lfs install --local`, which writes the filter config and hooks). In the status calls its output decides whether the gate sees a dirty tracked file. The 2026-11-01 relax research (row G4) accepted the status and fast-forward cases "as the owner's own git would".

The security review of this doc (pass 1 F1, pass 2 finding 1) reads this as gate logic sourced from agent-writable config, which H1 forbids whatever the attacker. C surfaces a new filter at the next iteration but does not stop the gate from running it in between. A, B and D would not catch an installer either, so the residual does not change the choice above.

The fix belongs in the gate, not in this flag: a separate unit, which this doc recommends the cycle put on the roadmap as an H1 item (gate code, merge entry). A probe showed that pinning a configured filter's `clean` and `process` to empty stops it. The unit pins `clean`, `smudge` and `process` to empty and `required` to false for every filter name the repository defines, includes and submodules counted, in all five calls. The `required=false` pin matters: `git lfs install --local` sets `filter.lfs.required=true`, and with only the three keys pinned a probe saw `git status` and `checkout-index -f` exit 128, which would refuse every lfs repository (the FP-113 shape). With the pin, the status calls read raw file content, so an lfs pointer file shows as modified only if its raw bytes differ. A `core.attributesFile` that unsets `filter` does not work: that file has the lowest precedence, below `info/attributes`, and a probe still ran the filter.

## For the dev cycle

**Recommendation.** Build a read-only "git exec state" section in the dev-cycle digest. Do not deny anything, and do not touch `--state`, `guard-trusted-writes.py` or `permissions.deny`.
- The section snapshots the state listed under C by content, as records of a path or key plus a hash, never a value. A key whose subsection holds a URL (`url.<base>.*`, `http.<url>.*`, `credential.<url>.*`) can carry a token in its name, so a subsection containing `@` or `://` is printed as its hash too.
- It compares the snapshot with a baseline the script itself writes. The baseline file is untracked: it lives in the repository's common git dir, a path git never reads. The cycle record keeps only the snapshot's overall hash, so a baseline that goes missing after the first run is reported as a change, not taken for a first run.
- On a difference it prints "changed", the snapshot hash and each changed record (key or path names only). On any read failure it prints "unchecked: WHY".
- A change to an allowlisted data-only key gets a digest line. The snapshot hash covers only records outside the allowlist, so an IDE checkout never changes it. Any other change gets one `you: fyi` entry carrying the snapshot hash, and the flag repeats every iteration until that entry is answered.
- After the answer, the cycle runs the baseline mode with the entry's ID. The mode reads the questions file and its archive itself, requires the entry's `Status: ANSWERED`, and takes the hash from the entry, not from the cycle. It refuses ("changed again") unless the current snapshot still has that hash, so a later plant is never absorbed.
- On the first run in a repository there is no baseline and no recorded hash. The baseline mode records the current state, and the cycle files one fyi entry listing every record outside git's defaults and the allowlist, so the owner sees what became the baseline.

**The unit (C1, the tentative pick).**
- Paths:
  - a new `scripts/lib/git-exec-state.sh` (about 150 lines);
  - its call and section in `scripts/dev-cycle.sh`, plus a baseline mode that takes the answered entry's ID. That file is 784 lines, so the logic stays in the library file.
  - three lines in `skills/dev-cycle/SKILL.md`: file the fyi entry on "changed", run the baseline mode with the entry's ID once it is answered, and copy the hash line the script prints into the record;
  - `test/scripts/git-exec-state.bats`.
- Enforcement files: none under C1. `hooks/live-verify-gate.sh` gates only `devcontainer-config/` files, and C1 touches neither them nor `hooks/`, so it needs no `Live-verified:` trailer or bypass pre-mortem. C2 would change the image build (`install.sh` or the Dockerfile) and need both.
- Gate code and instruction files: `scripts/dev-cycle.sh` and `scripts/lib/` match `GATE_CODE`, and `skills/dev-cycle/SKILL.md` is gate code and an instruction file. The unit therefore lands through a merge entry (owner review) and takes effect at the next image release.
- Tests (hermetic, bats against temp repos):
  - A clean repo against its own baseline prints no change.
  - Each of these is reported as a change:
    - a new hook, an edited existing hook, a hook's mode changed;
    - `core.hooksPath` pointing at a dir with a hook;
    - an `include.path`, or a changed include target;
    - `filter.x.clean`, `core.sshCommand`, `diff.x.textconv`, or a changed value of an existing key;
    - a `config.worktree` key in a linked worktree;
    - a non-empty `info/attributes`, or a rebase todo file;
    - a changed `commondir`;
    - a key written to `~/.gitconfig`, tested under the digest's real hardened environment (`GIT_CONFIG_GLOBAL=/dev/null`).
  - `*.sample` hooks are ignored. A loop worktree added or removed in git's own layout is not a change. A change to an allowlisted IDE branch key is a digest line, not a flag.
  - A secret value (`remote.origin.url` with a token in it) never appears in the output or the baseline, only its hash. Nor does a token in a key name (`url."https://x-access-token:T@host/".insteadOf`).
  - The baseline mode refuses when the entry is not `ANSWERED`, when it carries no hash, and when the current hash differs from the entry's. A baseline missing while the record holds a hash prints a change. An allowlisted key changed between filing and answer leaves the hash unchanged.
  - An unreadable hooks dir and an unparseable config each print "unchecked: WHY" (H2).
  - The reads run nothing: a planted hook, fsmonitor or filter that writes a marker file must leave no marker.
  - The baseline mode writes only its own file.
- Live check for the owner: none beyond the routine release paste. The first digest after the release is the evidence.
- Related:
  - Once this lands, roadmap item 3's extended C2 check (quarterly, manual) can cite the digest's last result instead of re-running the command.
  - The filter-driver residual above should go on the roadmap as its own H1 unit: pin every filter's `clean`, `smudge` and `process` empty and `required` false in the gate's five calls, and correct the "only" in the comment at `build-loop.sh:971-973` (gate code, merge entry).

**Owner question (for the cycle to file).** One decision: where the snapshot code for the new flag comes from. The two options differ in what the owner reviews and runs: C2 changes the image build (`install.sh` or the Dockerfile, both enforcement files) and needs its live check.

The tentative pick is [1], by the tiebreaker of S8 (keep units small, one `git revert` undoes the change). Constraint S3 (reuse the reviewed mechanism) argues for [2]. Both are in `docs/constraints.md`. cc-exit-scan is cc-isolated's session-exit tripwire, `devcontainer-config/cc-exit-scan.sh`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] new library (pick)** | A new ~150-line file in `scripts/lib/` snapshots git's exec state | One merge review | Covers less than cc-exit-scan from day one (embedded repos, local remotes), and the two drift |
| **[2] reuse cc-exit-scan** | Ship cc-exit-scan in the image, call its snapshot, hash its values | One merge review, plus an image-build change and its live check | A host tool becomes gate code; its changes need two trailers |

- Interim: build [1]. Switching to [2] later replaces the library with a call, and the tests carry over.

## Review

The brief asks for one `code-fact-check` run over this doc's claims about the hooks and rules. The dispatch asks for the review-fix loop's `/code-review` passes, whose first stage is that fact-check.

**Pass 1 (loop pass, 2026-12-03, commit 47130810): one fact-check run (k=1) and the security critic.** Performance and API-consistency were skipped, since the doc is prose with no code or public surface.
- The fact-check's header counted 20 claims (14 Verified); with its claim 10 split in two, that is 21 verdicts, 15 of them Verified, plus 3 Mostly accurate, 2 Incorrect and 1 Unverifiable.
  - Incorrect: "the gate's own git calls run no plant" is false for clean filters, and the cited "test that holds HARDEN equal across its copies" is really a pin test of HARDEN's one copy.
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
- Reusing cc-exit-scan's snapshot (F2's suggestion) turned out to need an image-build change. That became the owner question above.

**Pass 2 (intended as the confirming pass, 2026-12-03, commit 3d2fbca4): three fact-check runs (k=3) and the security critic.** It was not clean, so a further confirming pass follows.
- Fact-check, merged most-severe-wins: 2 Incorrect and 12 distinct Mostly accurate, all wording.
  - Incorrect: a `core.attributesFile` that unsets `filter` does not stop a repository filter (probe). `Bash(git config:*)` would not touch the `git config` reads inside scripts.
  - Mostly accurate: FP-151's nature; nested `.git` below a verified `.claude/` worktree root; `install.sh:231`; the launcher's exit status after the worktree note; the G4 quote; `install.sh`'s four key families; what `git lfs install --local` writes; two missing SHAs; the source of "listing the bypass families"; pass 1's claim count; cc-exit-scan being in `install.sh`'s `PAYLOAD` but not the image; rubric A1's wording.
  - All are corrected above.
- Security critic: four Medium and two Low findings, all fixed above.
  - 1: the filter residual named two of five gate call sites and offered a fix that does not work.
  - 2: the baseline mode adopted the current state at answer time. It is now bound to the acknowledged hash.
  - 3: global config read through git is empty under the hardened environment. It is now read by path, with a test.
  - 4: values in committed entries could carry tokens. Records now hold hashes only, and the baseline is untracked.
  - 5: churn from IDE branch keys. They are on a data-only allowlist that gets a digest line.
  - 6: C1's coverage gap against cc-exit-scan. Now stated in C, C1 and the owner question.

**Pass 3 (the final confirming pass, iteration 3 of the loop's 3, 2026-12-03, commit 23358c80): three fact-check runs (k=3) and the security critic.** It was not clean, so its findings were fixed in the next commit and the loop ended there by its first exit condition (every finding resolved), at its cap of three iterations.
- Fact-check, merged: 1 Incorrect, 1 Stale and 7 distinct Mostly accurate, all wording; no claim the decision rests on.
  - Incorrect: the failure-pattern grep prints 61 lines, not "40-odd".
  - Stale: the rubric's skipped-critics row still gave pass 1's diff size.
  - Mostly accurate: which files in C2 are enforcement files; decision-log row 53 vs 88; `git_harden`, not `HARDEN`, drops global config; the `:971-973` comment covers three calls; pass 1's test is a pin test; FP-033's nature; pass 2's list was short by two.
  - Unverifiable: what third-party installers write (none is installed here).
  - All are corrected above, each to the wording the fact-check gave.
- Security critic: two Medium, two Low, one out of scope under S1.
  - 1 (Medium): a token can sit in a key name (`url.<token URL>.insteadOf`). URL subsections are now hashed, with a test.
  - 2 (Medium): the baseline mode trusted the hash the cycle passed. It now takes the entry ID, checks `ANSWERED` and reads the hash from the entry.
  - 3 (Low): the filter pin breaks lfs's `required=true`. `required=false` is now pinned too.
  - 4 (Low): allowlisted keys changed the acknowledged hash. The hash now covers only records outside the allowlist.
  - 5: a loop that edits the baseline or forges a hash is hostile, out of scope under S1.
  - Untested candidates it named for the unit's tests: `includeIf` targets, include targets of the global files, the global attributes file, and submodule filter names under the pin.
