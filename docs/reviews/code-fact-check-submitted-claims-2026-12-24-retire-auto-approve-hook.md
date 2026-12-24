Commit: 5e089c4a

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-24-retire-auto-approve-hook`)
**Scope:** submitted claims only, from the security review's `## Endorsement Claims`; branch `chore/retire-auto-approve-hook` against `main`
**Checked:** 2026-12-24
**Total claims checked:** 3
**Summary:** 3 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

All three claims come from the security-reviewer. None matches a pattern in `docs/reviews/hallucination-patterns.md`.

**Provenance for every `executed` claim below.** One script ran all of them.

- Command: `bash /tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/g-sub/run.sh`
- Working directory: `/workspace/.worktrees/wt-2026-12-24-retire-auto-approve-hook`
- Exit code: 0. Time: 2026-12-24T22:10:22Z. `jq` 1.6; HEAD 5e089c4a, `main` at ac85a317, merge base 810048f4.
- Captured output: `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/g-sub/run.out.txt`. It is in the session scratch directory because this task allows no worktree change except this report.

---

## Submitted Claims

## Claim 24: "Merging this branch's wiring into settings that main's wiring produced removes the auto-approve entry and leaves the guard, the commit gate and the `Bash(*.credentials.json*)` deny present once each."

**Submitted by:** security-reviewer
**Location:** `hooks/wiring.json:69-89`, `hooks/lib/wiring-merge.jq:40-46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers settings as main's wiring merges them into an empty file, then merged again through this branch's `link-claude-home.sh` with jq 1.6; does not establish the result where the user added a hook to our group, the entry names another config dir or spelling, or the merge does not run, nor a container started from an image built from this commit.

The linker ran on one scratch config dir, first with main's wiring and merge program, then twice with this branch's. Counts from the captured output:

| Entry | After main's wiring | After the branch's wiring |
|---|---|---|
| `auto-approve-allowed-commands` | 1 | 0 |
| `guard-trusted-writes` | 1 | 1 |
| `live-verify-gate` | 1 | 1 |
| `Bash(*.credentials.json*)` in `permissions.deny` | 1 | 1 |
| All hook commands | 9 | 8 |

The diff of the two results shows the one removed hook entry and nothing else, the `permissions` blocks are identical, and the second branch run changed nothing (`cmp exit 0`). All 18 cases of `test/link-claude-home-wiring.bats` passed.

The merge drops each group whose every command runs from our `hooks/`, then adds the current groups:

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

**Evidence:** `hooks/lib/wiring-merge.jq:35-69`, `hooks/wiring.json:70-88`, `devcontainer-config/link-claude-home.sh:91-125`, `test/link-claude-home-wiring.bats:213-243`, `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/g-sub/run.out.txt`

---

## Claim 25: "The diff changes no line of the write guard, the commit gate, `hooks/lib/`, `scripts/`, `install.sh`, `link-claude-home.sh` or `docs/constraints.md`."

**Submitted by:** security-reviewer
**Location:** branch diff (`git diff main...HEAD`)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the committed content of those seven paths at HEAD against the merge base and current `main`; does not establish that other files feeding these programs are unchanged (`hooks/wiring.json` and the Dockerfile do change), nor how the programs behave on the Claude Code release the next image build installs.

`git diff --stat main...HEAD` on the seven paths printed nothing, while the same command on `hooks/wiring.json`, run as a control, printed `46 +++++` / `21 insertions(+), 25 deletions(-)`. The git object ids of all seven paths are the same at the merge base, at HEAD and at `main`; for example `hooks/guard-trusted-writes.py` is f97995d5 and `hooks/live-verify-gate.sh` is 5c04de4b in all three. `git status --short` on the paths printed nothing, so the worktree copies match HEAD too (paraphrased — no quote available because the claim covers absence of changes; the ids are in the captured output).

**Evidence:** `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `hooks/lib/`, `scripts/`, `devcontainer-config/install.sh`, `devcontainer-config/link-claude-home.sh`, `docs/constraints.md`, `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/g-sub/run.out.txt`

---

## Claim 26: "The deleted hook's one decision output was `allow`."

**Submitted by:** security-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:504` at main (deleted here)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every line of the 1,073-line file at `main` (the same blob, f4daf863, as at the merge base), `load_rules` included, run the way the wiring ran it, with no arguments; does not establish that each `allow` was correct, how Claude Code combined it with deny and ask rules, or how Claude Code treats the non-zero exits on malformed input.

One line in the file writes a decision, and it runs only when every extracted command matched an allow rule:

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

(excerpt ends :509; enclosing `main()` runs :414-510 — read)

A search for decision, input-rewrite, context and stop fields finds no other emitter: its other two hits are a header comment (`:64`) and the builtin name `"continue"` in a list (`:744`).

`load_rules` (`:368-389`), which the submitting critic had not read, writes no decision. It only fills two variables:

```bash
# hooks/auto-approve-allowed-commands.sh:383-389 (at main)
  for rec in "${records[@]}"; do
    case $rec in
      A*) add_allow_rule "${rec#A}" ;;
      E) EDIT_DENY=true ;;
    esac
  done
}
```

(excerpt starts inside `load_rules()`, :368-389 — read)

Its messages go through `debug`, which writes to stderr (`echo "[DEBUG] $*" >&2`, `:173`), and what its readers print is captured by `mapfile -d '' records < <(read_settings_rules)` (`:377`).

Exit 2, which Claude Code reads as a block, is written once, in `check_deps` (`exit 2`, `:610`). Its only caller is `parse_commands` (`:1048`), a mode that needs the argument `parse_commands`; the wiring passed none.

Eleven runs of main's copy agree. An allowed pipe printed the `allow` object. Commands under a deny rule, under an ask rule, unlisted, with a substitution, or with a syntax error printed nothing on stdout and exited 0, and so did no command, empty stdin and a broken settings file. Input that is not JSON exited 4, and `tool_input` as a string exited 5, both with nothing on stdout. This matches the header's own statement: "exit 0 on any input Claude Code sends, else 0, 4 or 5, never 2" (`:55`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:171-175`, `hooks/auto-approve-allowed-commands.sh:368-389`, `hooks/auto-approve-allowed-commands.sh:414-510`, `hooks/auto-approve-allowed-commands.sh:602-612`, `hooks/auto-approve-allowed-commands.sh:1019-1073` (all at main), `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-retire-auto-approve-hook/g-sub/run.out.txt`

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
- **Answered:** all three claims, numbered 24 to 26, each Verified by execution; the security review's open point on claim 26 (`load_rules` not read) is closed.
- **Out of scope:** any claim not submitted, the image build, and settings the user has edited by hand.
- **Escalate:** nothing.
