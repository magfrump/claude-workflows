Commit: 5949d959

# Security Review — fix/auto-approve-narrowing (whole branch, final pass)

**Scope:** `git diff main...HEAD`. I read `hooks/auto-approve-allowed-commands.sh` and the research doc whole, and ran the bats file without reviewing its text.
**Date:** 2026-12-21
**Based on:** `fc-summary.md` (Stage 1, three replicates), the threat-model lines in the brief (S1, H1, H2), and my own probes. Scripts and outputs are in `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/s2/` (`probe.sh`, `out.txt`, `probe2.sh`, `out2.txt`, `bats.txt`).

No HALT pattern matched.

## Trust Boundary Map

```
B1 (new):   [repo contents + git's answer about them] → [settings_files: key/root/proot, :196-220]     → [project rules counted as "allow"]
B2 (new):   [Claude Code's trust record]              → [workspace_trusted, :177-183]                  → [trust verdict]
B3 (moved): [settings files, trusted or not]          → [SETTINGS_RULES_JQ, :250-270]                  → [ALLOW_PREFIXES, EDIT_DENY]
B4 (moved): [model-written command]                   → [SHAPE_FILTER + writer rule, :688-790]         → [permissionDecision allow]
B5 (new):   [CLAUDE_PROJECT_DIR, GIT_* env, cwd]      → [settings_files folder discovery, :198-233]    → [which Edit denies are seen]
```

```
S1: files in a cloned repo   — runtime-mutable — UNTRUSTED for the approval decision, including files git itself
                               reads as repository metadata (HEAD, config, commondir, config.worktree)
S2: Claude Code trust record — runtime-mutable — trusted for approval (whoever writes it also sets Claude Code's trust)
S3: global settings file     — runtime-mutable — trusted for approval (the user's own)
S4: hook stdin (command)     — request-time    — UNTRUSTED (all sinks)
S5: environment, cwd         — session-time    — trusted against malice, not for completeness (honest slips)
```

The branch adds one real boundary, B1: a project's rules count only if the user trusted that workspace. The hook works out which workspace it is in by asking git from inside the untrusted folder, so the answer can come from files the repository shipped.

## Findings

#### 1. A cloned repository can still get its own allow rules used, by posing as a worktree of a trusted neighbour

**Severity:** Medium
**Location:** `hooks/auto-approve-allowed-commands.sh:203-220`; false statement at `docs/working/research-2026-12-22-auto-approve-narrowing.md:126`
**Boundary:** B1
**Move:** #2 implicit sanitization, #11 bypass enumeration
**Confidence:** High on the mechanism (executed through a real `git clone`). Medium on likelihood, because of the preconditions below.
**Legibility-target:** for-author

**Evidence:**
- hook `:208-211`: `if [[ "${info[1]}" != "${info[2]}" ]]; then` / `key=""` / `[[ "${info[2]}" == /*/.git ]] && key=${info[2]%/.git}` (excerpt is inside `settings_files`, which runs to :234, read)
- research doc `:126`: `An unpacked archive (not a clone) with a hand-made .git that names a repository the user trusts, by its path`
- `out2.txt`, with only `@T@/trusted` in the trust record and the session in `@T@/clone/evil`:
  ```
  trusted repo without worktreeConfig                  old/new: allow silent
  worktreeConfig after sparse-checkout: true
  trusted repo that used git sparse-checkout           old/new: allow allow
  @T@/clone/evil
  @T@/clone/evil
  @T@/trusted/.git
  control: no trusted neighbour                        old/new: allow silent
  ```

Git will not check in a `.git`, but it does accept any folder that looks like a bare repository. The clone ships these ordinary tracked files in `evil/`:
- `HEAD`, `objects/k` and `refs/k`;
- `commondir`, holding `../../trusted/.git`;
- `config.worktree`, with `worktree = .`;
- its own `.claude/` settings files.

Git then reports `evil` as the top level and the neighbour's `.git` as the common directory. The hook takes the trusted neighbour as the key, and `root == pdir == proot`, so the clone's own `Bash(mkdir:*)` rule approved `mkdir x`. A repository could ship any allow rule this way. This is case P4b, still approved.

Preconditions:
- The session starts in that subfolder. A session at the clone's root stayed silent (executed).
- The attacker guesses the path of a trusted repository; a relative path to a sibling is enough.
- That repository has `extensions.worktreeConfig` on, which `git sparse-checkout set` turns on by itself (executed).

A second form needs no `worktreeConfig`. If `evil/config` sets `core.worktree` to the trusted repository's path, the hook uses the *trusted* repository's `settings.local.json` in the untrusted folder (`out.txt`: `clone/evil start, trusted repo's local rule (touch)  old/new: allow allow`). Those are the user's own rules, so the harm is smaller.

Neither form is a regression; the old hook approved both. I did not measure what Claude Code does in such a folder. This is in scope because the brief makes an untrusted clone an untrusted input. It also bears on H1, since repository-supplied git metadata decides the trust key.

**Recommendation:**
- Pass `-c safe.bareRepository=explicit` on both `git rev-parse` calls (:196 and :203). With that option git refused the folder: `fatal: cannot use bare repository '@T@/clone/evil' (safe.bareRepository is 'explicit')`. With the same setting in the user's global config, the hook went silent.
- Land it together with the planned "an unanswering git is outside only if no parent holds a `.git`" fix, because this option makes git give no answer here.
- For git versions that do not know the option, also accept a differing common directory only when the git dir is under `<common>/worktrees/`. The forged one is not, as the output above shows. I have not run this second check.
- Add a bats case built from a real clone, and correct research doc :126.

#### 2. When the session's folders cannot be determined, their Edit denies are dropped silently and the write is approved

**Severity:** Medium
**Location:** `hooks/auto-approve-allowed-commands.sh:198-212, 225-233`
**Boundary:** B5
**Move:** #3 error path, #5 invert the access control model
**Confidence:** High on the mechanism. Low on likelihood: it needs a moved session plus an odd environment.
**Legibility-target:** for-author

**Evidence:**
- hook `:228`: `if [[ -n "$dir" && -z "${seen[$dir]:-}" ]]; then` (an unknown folder is skipped, with no other effect; the unit continues to :234, read)
- `out.txt`, command `cp a ${HOME}/.qpp/t`, deny in the starting repository, `Bash(cp:*)` allowed globally, cwd in another repository:
  ```
  moved session, start folder known (control)                    old/new: allow silent
  moved, CLAUDE_PROJECT_DIR empty                                old/new: allow allow
  moved, CLAUDE_PROJECT_DIR gone                                 old/new: allow allow
  moved, subfolder start, GIT_DIR set                            old/new: allow allow
  moved, subfolder start, ceiling                                old/new: allow allow
  ```

Stage 1 already has the `GIT_DIR` and newline-in-path cases. The empty or deleted starting folder and the ceiling case have the same cause. Not knowing the folder correctly narrows *trust*, but it widens the *deny* side: a deny nobody could look for is treated as no deny. H2 asks for the opposite ("degradation only ever narrows access"). The old hook read no Edit denies, so this is an incomplete improvement and not a regression.

**Recommendation:** Fix the class with one rule. When the starting folder or its repository root cannot be established, emit the `E` record anyway, so `EDIT_DENY` is true. The cost is a prompt for non-literal writes in those rare sessions only. Alternatively, list the class as a residual in the header.

#### 3. Only the exact text `Edit` or `Edit(` counts as an Edit deny, and near spellings were never compared with Claude Code

**Severity:** Informational
**Location:** `hooks/auto-approve-allowed-commands.sh:267`
**Boundary:** B3
**Move:** #11
**Confidence:** Low. The hook side is executed; Claude Code's side is unknown.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `(select(any((.deny // [])[]; type == "string" and test("^Edit(\\(|$)"))) | "E")`. `out2.txt` shows `cp a $X` still approved under denies spelled `' Edit(~/x)'` (leading space), `Write(~/x)`, `NotebookEdit(~/x)`, `Read(~/x)` and `*`.

This matters only if Claude Code applies one of those spellings to Bash writes. I found no measurement of that in the two earlier probe docs I searched, and I could not run the binary. It is a defect only if a probe shows Claude Code prompting there.

**Recommendation:** Add `Write(...)`, `Read(...)` and a leading-space rule to the next scheduled permission probe. Until then, a header line saying only `Edit` and `Edit(...)` are recognised is enough.

#### 4. Out of scope: hand-made git metadata written by a hostile loop

**Severity:** Informational, `out of scope (constraints S1)`
**Location:** `hooks/auto-approve-allowed-commands.sh:203-211`
**Boundary:** B1
**Move:** #1
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `mapfile -t info < <(git -C "$pdir" rev-parse --path-format=absolute \` (command continues to :204, read).

A deliberately hostile same-uid process could edit a checkout's git config to move the trust key. It could equally write the trust record. No action beyond Finding 1.

## Untested bypass candidates

- A `.git` *file* in an unpacked archive that points at a real `<trusted>/.git/worktrees/x`. The research doc already records the archive case. Neither fix in Finding 1 closes it; that would need a check that the worktree's back-link names this folder.
- Claude Code's own verdict in the Finding 1 folder, and for the deny spellings in Finding 3 (no live runs allowed).
- Whether Claude Code prompts for an unresolvable write target when *no* Edit deny exists. The hook approves there, and the branch's 57 write rows all have a deny. The brief limits the case to "while an `Edit(...)` deny rule exists", so this is a question and not a finding.
- Case-insensitive filesystems, and git older than 2.31, which does not know `--path-format`.

## Endorsement Claims

The trust gate (Finding 1) and the deny-folder search (Finding 2) are left out because they have open bypasses. The write-target rule is left out because of the untested candidates above.

- **Claim:** An untrusted ordinary clone, a clone whose parent folder is trusted, and a session started in a trusted project but now inside an untrusted clone each get no approval from the clone's rules.
  **Location:** `hooks/auto-approve-allowed-commands.sh:215-220`
  **Evidence:** executed
  **Verified:** `out.txt`: all three are `old/new: allow silent`; the trusted control is `allow allow`.
  **Not verified:** the same sessions inside a submodule.
  **route: code-fact-check**
- **Claim:** With `shfmt`, `perl` or `jq` missing from PATH, or a malformed project settings file, the hook prints no decision.
  **Location:** `hooks/auto-approve-allowed-commands.sh:399-402, 438-443, 344-347`
  **Evidence:** executed
  **Verified:** `out.txt`: `missing shfmt/perl/jq: rc=0 out=[]`; the malformed file changes `ls` from allow to silent.
  **Not verified:** a tool killed partway through by a signal or memory limit.
  **route: code-fact-check**
- **Claim:** The non-literal write spellings I tried under a global `Edit` deny were all refused, apart from the residual kinds the header names.
  **Location:** `hooks/auto-approve-allowed-commands.sh:721-736, 776-782`
  **Evidence:** executed
  **Verified:** `out.txt`: `${HOME}`, `"$HOME/…"`, `$X`, `$@`, `$1`, `${#X}`, `~+`, `~root`, globs, `$'…'`, `$"…"`, `--target-directory=$D`, `cd "-"`, `cd -P -`, `cd $D ; tee t`, and `sed` as `-ni`, `-zi`, `-Ei.bak`, `--in`, `-l5 -i` and trailing `-i` are silent. `git mv a $X` is still approved, which falls under the header's "other writers".
  **Not verified:** Claude Code's verdict on the spellings absent from `writes-before.txt`.
- **Claim:** The branch's test file passes at this commit.
  **Location:** `test/auto-approve-allowed-commands.bats`
  **Evidence:** executed
  **Verified:** exit 0, 47 `ok` lines (`bats.txt`).
  **Not verified:** the full health check.

## Primitive sweep

```
Primitive: git run inside a folder that may be untrusted
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| hook:196 `git rev-parse --show-toplevel` | S1, S5 | none | Finding 1 (sets root) |
| hook:203 `git -C "$pdir" rev-parse …`    | S1, S5 | GIT_* check at :215, `/*/.git` shape at :210 | Finding 1 (sets key and proot) |

Primitive: path taken from outside and opened
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| hook:181 jq on the trust record  | S2, S5 | exact key, exact `true`, one document | cleared — failure means untrusted |
| hook:199 `cd -- "$CLAUDE_PROJECT_DIR"` | S5 | absolute, no newline, `--` | Finding 2 (failure drops denies) |
| hook:301 jq on settings files    | S1, S3 | newline refused, one object per file, shape check | cleared — failure leaves no rules |

Primitive: command text reaching a parser
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| hook:407, 799, 814, 833, 882 | S4 | passed on stdin, no eval | cleared — text is parsed, never run |
```

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Clone poses as a worktree of a trusted neighbour; its own rules approve | Medium | B1 | hook:203-220; research doc:126 | High (mechanism), Medium (likelihood) |
| 2 | Undeterminable session folder drops its Edit denies | Medium | B5 | hook:198-212, 225-233 | High (mechanism), Low (likelihood) |
| 3 | Near spellings of an Edit deny not recognised, not measured | Informational | B3 | hook:267 | Low |
| 4 | Hostile-loop git metadata, out of scope (S1) | Informational | B1 | hook:203-211 | High |

## Overall Assessment

The change narrows approvals. In my probes no command went from silent to allow, which agrees with Stage 1. Both Medium findings are cases the old hook approved too, so the branch is an improvement as it stands, and both can be fixed in place. The most important one is Finding 1. The branch says a project's rules need trust, and a plain `git clone` can still get around that under narrow conditions, while the research doc says a clone cannot. The fix is one git option on two calls plus a shape check, and it should land with the planned change for an unanswering git. I do not give a "safe to merge" verdict while Finding 1 is open: it falls under the brief's own definition of a defect ("any of the three cases still approved").

## Goal-Alignment Note

- **Success criterion:** "A markdown security review structured per the security-reviewer skill, every finding with severity, location, verbatim evidence and confidence."
- **Answered:** yes
- **Out of scope:** hostile same-uid loops (S1); `ask` rules and exact `Bash(X)` rules (already routed); the docs/reviews records.
- **Escalate:** nothing to a human. Finding 1 should be fixed, or its residual restated correctly, before handoff.
- **Questions I would have asked:** Does Claude Code itself trust the Finding 1 folder? If it does, the hook only matches it and Finding 1 drops to a documentation error.
- **Decisions I made:** I treated the clone-shipped git metadata as in scope because the brief names untrusted clones as untrusted input. The write guard refused one inline command that named policy files, so I used the script-file route the brief prescribes. I changed nothing in the worktree, and my last process check found none of my probes running.
