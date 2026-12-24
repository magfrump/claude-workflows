Commit: 2ba463f6

Summary: 2 submitted claims, 2 Verified, both executed. Checked 2026-12-24. Neither matches an entry in `docs/reviews/hallucination-patterns.md`.

## Submitted Claims

## Claim 28: "In this container the installed skill, pattern, guide and workflow paths resolve to root-owned directories."

**Submitted by:** security-reviewer
**Location:** `/home/node/.claude/{skills,patterns,guides,workflows}`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the current resolution target, owner and mode of the four paths, plus the owner and writability of everything under them; does not establish that the paths themselves are tamper-proof (the four symlinks and their parent directory belong to `node`, the user agents run as), that the installed content is correct or current, or that other hosts or containers are set up the same way.

Each path is a symlink into `/opt/claude-workflows/`. The captured `stat` output shows, for `skills`:

```
# ownership.log
node:node 777 /home/node/.claude/skills
root:root 555 /opt/claude-workflows/skills
non-root entries: 0; writable by node: 0
```

The other three paths give the same owners, modes and zero counts. The parents are `root:root 755 /opt` and `root:root 555 /opt/claude-workflows`.

The links sit in `node:node 755 /home/node/.claude`. By ordinary directory permissions, `node` could therefore repoint a link, though not edit the files behind it. This is inferred from the modes; I did not try it.

**Provenance:**
- Command: for each path, `readlink -f`, `stat -c '%U:%G %a %n'`, `timeout 60 find -L <path>/ ! -user root | wc -l` and `timeout 60 find -L <path>/ -writable | wc -l`
- Cwd: `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3`
- Exit: 0
- Time: 2026-12-24T08:09:39Z. This is container state and is true as of then.

**Evidence:** `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/ownership.log`

---

## Claim 29: "The suite passes on this HEAD. It fails when the submitted-claims dispatch loses 'installed', or when code-review's rule loses 'the branch could have edited it'."

**Submitted by:** security-reviewer
**Location:** `test/skills/subagent-context-delivery.bats:63-145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one bats file at 2ba463f6 and those two exact deletions in `skills/code-review/SKILL.md`, each applied alone; does not establish that rewordings which keep the phrases but change the meaning are caught, that the same deletions in `skills/draft-review/SKILL.md` were tried, that other suites pass, that uncommitted edits in the worktree pass, or that agents obey the text.

All three parts hold, so the claim is not split. The worktree's HEAD was 2ba463f6 when checked. I ran the suite on `git archive` exports of that commit, not on the working copy.

| Tree | Result | Exit |
|---|---|---|
| Unmodified (`export`) | `1..9`, all ok | 0 |
| `mA`: "installed" removed at `skills/code-review/SKILL.md:1077` | only test 9 fails | 1 |
| `mB`: "the branch could have edited it" removed at `skills/code-review/SKILL.md:56` | only test 6 fails | 1 |

Each mutation made exactly one replacement, confirmed by `diff`.

`mA` trips this assertion:

```bash
# test/skills/subagent-context-delivery.bats:141-142
  tr -s '[:space:]' ' ' < "$ROOT/skills/code-review/SKILL.md" | grep -q 'give it the installed `code-fact-check` skill file by path' \
    || { echo "code-review: the submitted-claims dispatch does not say installed"; return 1; }
```
(excerpt ends :142; the enclosing test ends at :143 — read)

`mB` trips the check for this required phrase, and the log says ``skills/code-review/SKILL.md: rule lacks: `; the branch could have edited it` ``:

```bash
# test/skills/subagent-context-delivery.bats:105-106
      '`; the branch could have edited it`'; do
      [[ "$rule" == *"$want"* ]] || { echo "$p: rule lacks: $want"; echo "rule: $rule"; return 1; }
```
(excerpt ends :106; the enclosing test continues to :109 — read)

Location note: the file has 143 lines, so the cited range `63-145` runs two lines past its end. This does not affect the verdict.

**Provenance:**
- Command (all three runs): `timeout 100 bats test/skills/subagent-context-delivery.bats`
- Cwd: `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/export`, then `.../sub3/mA`, then `.../sub3/mB`
- Exit: 0, 1, 1
- Time: 2026-12-24T08:09:35Z, 08:09:37Z, 08:09:38Z

**Evidence:** `test/skills/subagent-context-delivery.bats:63-143`, `skills/code-review/SKILL.md:41-57`, `skills/code-review/SKILL.md:1077`, and these logs:
- `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/run-export.log`
- `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/run-mA.log`
- `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-briefs-installed-skills/sub3/run-mB.log`

## Claims Requiring Attention

None.

## Goal-Alignment Note

- **Success criterion:** a "## Submitted Claims" section, structured per the code-fact-check skill, returned as your final message.
- **Answered:** Both claims are Verified by execution. I followed the installed skill file, changed nothing in the repo, and everything I started has exited.
- **Out of scope:** I harvested no other claims. I did not test the worktree's uncommitted edits or run other suites.
- **Escalate:**
  - Do not cite Claim 28 as "an agent cannot change which skill files are followed": the targets are root-owned, but the links are owned by `node`.
  - Claim 29 holds only for 2ba463f6. While I ran, another process was editing the worktree, including `skills/draft-review/SKILL.md` and this bats file, so re-run the suite on the final commit.
