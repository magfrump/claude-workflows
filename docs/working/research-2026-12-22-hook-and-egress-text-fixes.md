# Research: hook and egress text fixes

- Goal: correct the text in four files about what the auto-approve hook reads and what the front end behind `plugins-artifacts.gradle.org` does with another Host.
- Project state: branch `docs/hook-and-egress-text-fixes`, dispatched at b800499c; the hook narrowing (54f4eb4c) and the `init-firewall.sh` comment fix are already on main.
- Task status: implemented; reviewed through pr-prep's review-fix loop (rubric `docs/reviews/code-review-rubric-2026-12-22-hook-and-egress-text-fixes.md`).

Brief: `docs/working/briefs/2026-12-22-hook-and-egress-text-fixes.md`. Text and comments only.

## What the sources say

The hook, `hooks/auto-approve-allowed-commands.sh`:

| Statement now in the text | Where the hook does it |
|---|---|
| It checks whether an `Edit` deny rule exists | `SETTINGS_RULES_JQ` emits an `E` record for a deny string matching `^Edit(\(\|$)`; `load_rules` sets `EDIT_DENY`. `settings_files` also emits `assume-edit-deny` when the session's trust folder is unknown |
| Only to approve less | `EDIT_DENY` reaches only `SHAPE_FILTER`, whose one use of it returns a refusal |
| With one, no answer for a write by `cp`, `mv`, `install`, `ln`, `tee`, `sed -i` with a non-literal argument, or beside a `cd` that is non-literal or `cd -` (the guide names a few and points to the header) | `SHAPE_FILTER` (`writer`, `unresolved`, the `cd` clause); header WRITE TARGETS, which also lists the writers it does not cover |
| No approval from a project's allow rules in an untrusted workspace | `settings_files` marks project files `deny-only` unless `workspace_trusted`; header PROJECT RULES NEED TRUST lists further cases where it approves less |
| It does not apply Bash deny rules | `SETTINGS_RULES_JQ` only shape-checks the deny array; no Bash deny string becomes a record. "Apply", not "read", because of that shape check |

The Gradle name: the raw outputs are `docs/human-author/answers-11-7-26.txt` (under Q-255, the host probe of 2026-11-07) and `docs/human-author/answers-12-15-26.txt` (under Q-458, the paste that answered watch Q-393, the 2026-12-15 probe). Both request `/` only. 2026-12-15: `plugins.gradle.org` gave 200 with the title "Gradle - Plugins" both through the name and directly; `registry.npmjs.org`, `repo.maven.apache.org` and `www.cloudflare.com` gave 403 through it and 200 directly. 2026-11-07: four outside Hosts gave 403, with no direct column.

## Gotchas

Failure-pattern grep: FP-073

- FP-073 (a guard whose text deferred to deny rules that were never wired): prose about who enforces a deny rule must be checked against the code. Both hook statements were, in the table above. (Pattern: `fronting|gradle|auto-approve|deny-rule|doc-drift|stale-doc|comment-claim`. It also hits FP-190, a swallowed `awk` failure, which does not bear on this change.)

## Design choices

None has three or more viable options. One-line notes:

- The Gradle name gets its own bullet in the guide, not a place under "Routes by Host (fronting works)": that bullet lists names that reach sites outside the profile, and this one was not seen to.
- The guide points to the hook header for details rather than restating its residuals.

## Plan and pre-mortem

One commit for the four texts, then review. `hooks/wiring.json` and `devcontainer-config/egress/android.txt` are installed configuration, so a text edit could still change behaviour:

| Failure | Caught by |
|---|---|
| A broken JSON string or comma stops the wiring merge | `jq` parses the file; `test/link-claude-home-wiring.bats` |
| A comment edit spills into `hooks` or `permissions` | hash of the parsed file without `_comment`, before and after |
| A comment line in the profile loses its `#` and is read as a name, or a name is commented out | hash of the profile without comments and blank lines, before and after; the exact android list in `test/cc-isolated-functions.bats` |

Bypass families (ways a change here could loosen a boundary): a changed deny rule or hook entry, covered by the first hash; an added, removed or commented-out host, covered by the second; text that leads a reader to trust more than the code gives, not covered by a check, left to review.

Both hashes are equal before and after:

```
jq -S 'del(._comment)' hooks/wiring.json | sha256sum                                    a7c719226ec4...
sed 's/#.*//' devcontainer-config/egress/android.txt | grep -v '^[[:space:]]*$' | sha256sum   b2833367eed3...
```

`hooks/live-verify-gate.sh`: its enforcement pattern matches the android profile but not `hooks/wiring.json`, and it lets a comment-only diff through with no trailer. The commit carries `Live-verified: no` with the reason anyway, because the hook does not see commits made from another checkout and its header asks for the trailer on every such commit.

## For the dev cycle

Other current text checked for either claim (guides, comments, skills, tests, README, decisions). The hook's header and `init-firewall.sh` are already right. Outside this brief's Paths:

1. `test/auto-approve-allowed-commands.bats`, the test named "deny rules in the settings files no longer change the hook's decision (Q-092)": the name is too wide since the narrowing, because an `Edit` deny rule does change it. The test body uses Bash deny rules only, so "Bash deny rules" in the name would fix it.
2. `docs/decisions/log.md` row 76 (the decision that added `plugins-artifacts.gradle.org`) still calls the probe with a direct comparison "the open watch Q-393"; that watch was answered on 2026-12-15. The row also cites the profile's comment for the limit that no Host shown to be served was tried; the comment no longer says so, since one now was.
3. `docs/working/watching.md`, the entry Q-393 (the host probe of 2026-12-15): its closing line still says "The name does not front"; the dated correction lower in the entry reverses it. The profile and the guide both point readers to that entry.
4. `README.md` line 163, the entry on the hook: with an `Edit` deny rule it "gives no answer for a file write whose arguments are not all literal". The hook checks only `cp`, `mv`, `install`, `ln`, `tee` and `sed -i`, so the sentence should name them.
