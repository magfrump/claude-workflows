Commit: 5e026a41

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-24-retire-auto-approve-hook`)
**Scope:** submitted claims only, from the security review's `## Endorsement Claims`; branch `chore/retire-auto-approve-hook` against `main`
**Checked:** 2026-12-24
**Total claims checked:** 3
**Summary:** 3 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

The performance, API-consistency and tech-debt reviews hold no entry marked `[unverified — submitted as claim]`, so all three claims come from the security-reviewer. None matches a pattern in `docs/reviews/hallucination-patterns.md`.

**Provenance for every `executed` claim below.** One script ran all of them.

- Command: `bash /tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f-sub/run.sh`
- Working directory: `/workspace/.worktrees/wt-2026-12-24-retire-auto-approve-hook`
- Exit code: 0. Time: 2026-12-24T21:51:37Z. `jq` 1.6; `main` at 810048f4, merge base 105c7dc8.
- Captured output: `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f-sub/run.out.txt`. It is in the session scratch directory because this task allows no worktree change except this report.

---

## Submitted Claims

## Claim 36: "Merging this branch's wiring into settings that main's wiring produced removes the auto-approve entry and leaves the guard, the commit gate and the `Bash(*.credentials.json*)` deny present once each."

**Submitted by:** security-reviewer
**Location:** `hooks/wiring.json:70-88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers settings exactly as main's wiring merges them into an empty file, run through `link-claude-home.sh` with jq 1.6, and the permissions block being the same before and after; does not establish the result where the user added a hook to our group, the entry names another config dir or spelling, or the merge does not run, nor a container started from an image built from this commit.

The linker ran twice on one scratch config dir, first with main's `hooks/wiring.json` and merge program, then with this branch's. Counts from the captured output:

| Entry | After main's wiring | After the branch's wiring |
|---|---|---|
| `auto-approve-allowed-commands` | 1 | 0 |
| `guard-trusted-writes` | 1 | 1 |
| `live-verify-gate` | 1 | 1 |
| `Bash(*.credentials.json*)` in `permissions.deny` | 1 | 1 |

A diff of the two results shows one removed hook entry and nothing else. The `permissions` blocks are identical (`permissions diff exit 0`), and so are the `permissions` blocks of the two `wiring.json` files.

The mechanism is the provenance match, which drops a group whose every command runs from our `hooks/` and then adds the current groups:

```jq
# hooks/lib/wiring-merge.jq:40-46
    .hooks[$ev] = (((.hooks[$ev] // [])
                    | map(select(((.hooks // []) | length) > 0
                                 and ((.hooks // [])
                                      | all((.command // "")
                                            | contains($dir + "/hooks/")))
                                 | not)))
                   + $wiring.hooks[$ev])
```

(excerpt ends :46; the program continues to :69 — read)

`test/link-claude-home-wiring.bats` passed 18 of 18 under a neutral `TMPDIR` (`bats exit 0`). Its case 10 (`:213`) covers the same removal with a user's own Bash hook beside ours.

**Evidence:** `hooks/lib/wiring-merge.jq:33-69`, `hooks/wiring.json:70-88`, `hooks/wiring.json:134`, `devcontainer-config/link-claude-home.sh:91-125`, `test/link-claude-home-wiring.bats:213-243`, `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f-sub/run.out.txt`

---

## Claim 37: "The diff changes no line of the write guard, the commit gate, the merge program, `scripts/`, `install.sh`, `link-claude-home.sh` or `docs/constraints.md`."

**Submitted by:** security-reviewer
**Location:** branch diff (`main...HEAD`)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the committed diff `main...HEAD` at 5e026a41 and uncommitted changes in the worktree, for the seven named paths; does not establish that those files behave the same with the changed `hooks/wiring.json` as input, or on the Claude Code release the next image build installs.

`git diff --quiet main...HEAD` exits 0 on these paths together, and `--stat` prints nothing (paraphrased — no quote available because the claim covers absence of changes):

- `hooks/guard-trusted-writes.py`
- `hooks/live-verify-gate.sh`
- `hooks/lib/wiring-merge.jq`
- `scripts`
- `devcontainer-config/install.sh`
- `devcontainer-config/link-claude-home.sh`
- `docs/constraints.md`

Each path exists at `HEAD`, so the empty result is not from a misspelt path. The same command on `hooks/wiring.json`, which the branch does change, exits 1. The worktree has no uncommitted change to the seven paths either. `main` has moved since the merge base, but not in these paths, in `hooks/wiring.json` or in the deleted hook.

**Evidence:** `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f-sub/run.out.txt`

---

## Claim 38: "The deleted hook's one decision output was `allow`."

**Submitted by:** security-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:504` (at `main`; deleted on this branch)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the whole 1,073-line script at `main`, `load_rules` and everything it calls included, as wired (no arguments); does not establish that each `allow` was right, how Claude Code combines an `allow` with other rules, or an exit status on inputs not run.

The script was read whole. One line in it writes a hook decision:

```bash
# hooks/auto-approve-allowed-commands.sh:502-509 (at main)
  if $all_allowed; then
    debug "Decision: ALLOW (all commands passed)"
    echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}'
  else
    debug "Decision: BLOCK (falling through to normal permission check)"
  fi

  exit 0
```

(excerpt ends :509; enclosing `main()` runs from :414 to :510 — read)

A search for the other decision, input-rewrite, context and message fields finds only a header comment (`:64`) and the shell builtin name `"continue"` in a list (`:744`).

`load_rules` (`:368-389`), the part the critic had read only in part, prints nothing to standard output. It reads its records into an array and only sets variables from them:

```bash
# hooks/auto-approve-allowed-commands.sh:383-388 (at main)
  for rec in "${records[@]}"; do
    case $rec in
      A*) add_allow_rule "${rec#A}" ;;
      E) EDIT_DENY=true ;;
    esac
  done
```

(excerpt ends :388; enclosing `load_rules()` ends at :389 — read)

The text its helpers print is captured by `mapfile -d '' records < <(read_settings_rules)` (`:377`), and its messages go through `debug`, which writes to standard error.

Exit 2 is the other way a hook can block. The one literal `exit 2` (`:610`) is in `check_deps`, which only the `parse_commands` subcommand calls. The wiring passed no arguments, so the script ran `main "$@"` (`:1071`).

Eleven runs of the script at `main` agree. The two whose command and rules all matched printed the `allow` object, one of them with deny and ask rules that also matched. The other nine printed nothing to standard output. Exit codes were 0, except 4 and 5 for two malformed inputs that Claude Code does not send.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:368-389`, `hooks/auto-approve-allowed-commands.sh:414-510`, `hooks/auto-approve-allowed-commands.sh:602-612`, `hooks/auto-approve-allowed-commands.sh:1019-1073` (all at `main`), `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/f-sub/run.out.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a report at docs/reviews/code-fact-check-submitted-claims-2026-12-24-retire-auto-approve-hook.md with a `## Submitted Claims` section holding one verdict per claim, each naming its submitting critic.
- **Answered:** all three submitted claims, 36 to 38, each Verified by execution; claim 38 also by reading the whole deleted script.
- **Out of scope:** every other claim in the diff, the image build, and how Claude Code itself treats an `allow` or a missing hook file.
- **Escalate:** nothing.
