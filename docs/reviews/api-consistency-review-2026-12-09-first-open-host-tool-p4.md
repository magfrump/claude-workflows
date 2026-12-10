Commit: bee9faa8

# API Consistency Review — feat/first-open-host-tool (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at bee9faa8: `devcontainer-config/cc-first-open.sh` (397 lines), `test/cc-first-open.bats`, `docs/failure-patterns.md` (FP-210), both research docs. Public surface: the owner-facing screen and refusal reasons, the printed `cc-isolated --trust-config DIGEST REPO` hint, the `<project-id>.first-open` record, the `fo_launch` / `fo_trust` entry points with `FO_CLAUDE`, and the `FO_*` knobs.
**Date:** 2026-12-09
**Based on:** the Stage 1 fact-check merge for this pass (three replicates, in the brief), plus this unit's pass-1 and pass-2 API reports and override-log rows dated 2026-12-07 and 2026-12-09.

## Baseline Conventions

- **Host-tool function names** (`devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/cc-gitdir.sh`): each tool has a lowercase prefix (`scan_*`, `_snap_*`, `gitdir_*`), with a few public entry points (`git_exit_scan`, `launch_gitdir_ok`, `scan_vis`). `fo_*` follows this shape. The `FO_` prefix was declined as a rename on 2026-12-07 (C1).
- **Errors** (`devcontainer-config/cc-isolated.sh:175-191`, `:302`, `:351-376`, `:770`): `ERROR: <sentence>` goes to stderr. Exit codes are 0 ok, 1 refused, 2 bad usage (`cc-isolated.sh:41`, `:813`). `fo_trust` matches: 2 for a malformed digest, 1 for every refusal, `ERROR:` on stderr.
- **Per-project state** (`cc-isolated.sh:85`, `:404`, `:483`): `$(projects_dir)/<project-id>.<suffix>`. `.first-open` follows it.
- **Paste hints:** arguments are quoted with `printf %q` (`cc-isolated.sh:778-784`). The tool's hint (`cc-first-open.sh:367`) does the same.
- **Refusal list lines** (within this tool, the nearest precedent): `<subject> (<reason>)`, as in `(not a regular file)` at `:253`, `(a link or path leaving the checkout)` at `:189`, and `(front matter names hooks or mcpServers)` at `:270`. Command rows use `<label> (<file>): <command> (<reason>)` (`:81`, `:96-98`, `:113-114`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `fo_launch`, `fo_trust`, `fo_check`, `fo_scan`, `fo_screen` | functions | `git_exit_scan`, `launch_gitdir_ok`, `scan_git_dirs` | `devcontainer-config/cc-exit-scan.sh:139`, `:1048`, `:1284` | Consistent: a per-tool lowercase prefix. Which functions are entry points is unmarked (declined, C5 2026-12-09) |
| `fo_record_path` | function | `projects_dir`, `project_id` | `devcontainer-config/cc-isolated.sh:85`, `:404` | Consistent |
| `FO_CLAUDE`, `FO_STATE`, `FO_DIGEST`, `FO_ERR` | output globals | `HOST_TOOLS_ERR` | `devcontainer-config/cc-isolated.sh` (read in `test/cc-first-open.bats:26`) | Consistent: the `*_ERR` suffix matches |
| `FO_MAX_DEPTH/FILES/BYTES/READ`, `FO_TIMEOUT`, `FO_JQ` | env knobs | `CC_VERIFY_ROOT`, `CC_EGRESS_DIR`, `CC_FIREWALL_LOCK` | `devcontainer-config/cc-verify.sh:27`, `init-firewall.sh:45-448` | Not `CC_`-prefixed, and the size names differ from siblings. Both declined (2026-12-07 C1; 2026-12-09 C4). Not re-raised |
| `--trust-config DIGEST [REPO]` (printed only; parsed in unit 2) | CLI flag | `--probe-only [WS]`, `--bless`, `--list` | `devcontainer-config/cc-isolated.sh:17` | Consistent in form. The four names for one concept are acknowledged (A11) |
| `<project-id>.first-open` | state file | `<project-id>.profile` | `devcontainer-config/cc-isolated.sh:404`, `:483` | Consistent |
| `cc-first-open-v1` (digest domain tag) | format tag | none — searched `devcontainer-config/*.sh` for `-v1` | none — searched `devcontainer-config/*.sh` | New: a versioned tag, set deliberately |
| Reason `(another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)` | refusal text | `(matched by the walk, not modelled: another case of a configuration name?)` | `devcontainer-config/cc-first-open.sh:283` | Inconsistent: one condition with two phrasings, and the older phrasing is now wrong for one of its inputs (F1) |
| Reason `(not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)` | refusal text | the same string, at both sites | `devcontainer-config/cc-first-open.sh:81`, `:114` | Consistent: pass 3 changed both sites and the test in step |
| Labels `hooks.<Event>: …` and `hook <Event> (<file>)` | refusal text labels | `hook <Event> (<file>)` | `devcontainer-config/cc-first-open.sh:136` | Inconsistent: two labels for one hook event on one screen (F2) |

## Findings

#### F1. A case or spelling variant of a configuration name still gets two reason texts, and the older one is wrong for the Unicode spellings R2 routed to it

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:283` (against `:268`); `test/cc-first-open.bats:242`, `:244`
**Move:** 2 (naming against the grain), 4 (error consistency)
**Confidence:** High

Precedent: `(another case or spelling of a configuration name, …: not modelled)` used in `devcontainer-config/cc-first-open.sh:268`

The refusal *outcome* for a variant name is now uniform: R3 fixed the third outcome, which pass-2 F1 reported. The *text* still depends on which `case` arm catches the path. A variant below an exact `.claude/` gets `:268`. A variant anywhere else gets `:283`, `(matched by the walk, not modelled: another case of a configuration name?)`. The probe (`f2api/probe/p1.txt`) shows both on one screen: `.claude/…` variants carry the `:268` text, while `.MCP.json`, `x/.Claude/skills/s/SKILL.md` and `.mcp.jſon` carry the `:283` text. Two changes since pass 2 widened the gap. R2 added `-iname '.mcp.j*on'` (`:233`), so the U+017F spelling `.mcp.jſon` now reaches `:283`, which calls it "another case". It is not a case variant; it is exactly the "spelling" the `:268` text names. Pass 3 then extended the `:268` text to say "or spelling … or a non-ASCII name", but left `:283` as it was. An owner reading why `.mcp.jſon` cannot be acknowledged gets a hedged question with the wrong category. Nothing is let through, so the risk is confusion, not safety.

**Recommendation:** make `:283` print the same reason as `:268`, or a shortened version that keeps "case or spelling", and drop the trailing `?`. Update the two `matched by` greps at `test/cc-first-open.bats:242` and `:244`. Line cost: 0 in the tool, 0 in the tests (string edits only).

#### F2. One screen lays out the label/file/reason triple three ways, and names a hook event two ways

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:133-136`, `:148`, `:152`, `:178` (layout of jq-emitted BAD rows); `:108`, `:173` (reasons without parentheses)
**Move:** 2, 7 (asymmetry)
**Confidence:** High

Precedent: `<label> (<file>): <value> (<reason>)` with label `hook <Event>` used in `devcontainer-config/cc-first-open.sh:136` and `:96-114`

Command rows read `hook Stop (.claude/settings.json): <cmd> (<reason>)`. Shape refusals for the same event, which the jq program emits and `:178` (`FO_BAD+=("$l ($f)")`) appends to, read `hooks.Stop: a hook that is not a plain command: {…} (.claude/settings.json)`. In those rows the file comes last, after the reason, and the event is labelled `hooks.Stop`, not `hook Stop`. Two more rows put the reason after a colon with no parentheses: `hook Stop (.claude/settings.json): empty command` (`:108`) and `… : an argument list jq could not read` (`:173`). MCP rows split the same way: `MCP server a (.mcp.json): node  (…)` against `MCP server b: keys or shapes the check does not model (.mcp.json)`. The probe output shows all of these together under one "Cannot be acknowledged" heading. The text has been unchanged since facc8648 and no earlier pass raised it. It is the screen the owner reads before acknowledging, and the second unit's guide will quote it. Searching a long screen for one hook event or one file means matching two shapes.

**Recommendation:** at minimum, label the BAD rows `"hook "+$e` so they match `:136` (0 lines). If the layout is also unified, emit the reason in the third field of the BAD record and change `:178` to `FO_BAD+=("$l ($f): $v")`. That is string edits inside the existing jq program, about 0 net lines. No test greps these BAD texts except `'Cannot be acknowledged'`, so no test changes. Accepting it as-is is reasonable at the 397-line cap.

#### F3. The "anchor it at $CLAUDE_PROJECT_DIR" advice goes to commands that are already anchored

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:111-114`
**Move:** 4 (are error messages helpful and consistent)
**Confidence:** High

This builds on the fact-check's Mostly Accurate verdict for `:111-113`. The probe (`f2api/probe/p2.txt`) confirms the consumer-facing effect:

- `node inspect "$CLAUDE_PROJECT_DIR"/x.js` and `bash +x "$CLAUDE_PROJECT_DIR"/x.js` both get `(a relative path follows the session's current directory; anchor it at "$CLAUDE_PROJECT_DIR")`. Their scripts are already anchored, so following the advice changes nothing.
- `bash -x "$CLAUDE_PROJECT_DIR"/x.js` gets the allowlist reason.

So two option spellings of the same shape get different reasons, and pass 1's A6 rule ("the anchoring reason only where anchoring can help") does not hold for an interpreter's first word when that word is an option or subcommand value. It fails closed. The cost is an owner sent round a loop the advice cannot close.

**Recommendation:** in the existing `:113` condition, give the anchoring reason for an interpreter's slash-less first argument only when the word after it is not already anchored. For example, change `"$t" != "${out[0]}"` to `( "$t" != "${out[0]}" && "${out[2]:-}" != @R/* && "${out[2]:-}" != /workspace/* )`. Line cost: 0 (same line). A test case would add about 1 line to `test/cc-first-open.bats:171`'s loop list (0 net if appended to the existing `for` list).

## What Looks Good

- **Pass-3 reason change made in step:** the allowlist reason is identical at both emitting sites (`:81`, `:114`) and in both tests that grep it (`test/cc-first-open.bats:174`, `:196`). No stale copy remains.
- **`fo_trust`'s contract matches the launcher:** 0, 1 and 2 exit codes; `ERROR:` on stderr with "Nothing recorded"; each write step checked; a `%q`-quoted withdraw hint (`:395-396`). The "Nothing to acknowledge" path returns 0 on stdout, which matches cc-isolated's no-op actions.
- **State shape:** `.first-open` sits beside `.profile` under `projects_dir`, keyed by project id. The digest carries a version tag (`cc-first-open-v1`), so a later format change can invalidate old acknowledgements deliberately.
- **Fail-closed default:** `FO_CLAUDE` is narrowed when the file is sourced (`:40`) and widened only in `fo_launch`, so a caller's mistake leaves settings off.
- **No breaking change:** the tool is inert on main (nothing sources it), so it has no existing consumer to break. The test setup sources it in the order the wiring will use.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Variant-name refusal has two texts; the `:283` one calls the Unicode spelling `.mcp.jſon` "another case?" | Minor | `devcontainer-config/cc-first-open.sh:283` vs `:268`; `test/cc-first-open.bats:242,244` | High |
| F2 | BAD rows put the file after the reason and label hooks `hooks.<E>` while command rows use `hook <E> (<file>):` | Minor | `devcontainer-config/cc-first-open.sh:133-136,148,152,178,108,173` | High |
| F3 | Anchoring advice printed for already-anchored commands (`node inspect @R/x.js`, `bash +x @R/x.js`) | Minor | `devcontainer-config/cc-first-open.sh:111-114` | High |

## Overall Assessment

The unit is consistent with the launcher's and sibling host tools' conventions: entry-point naming, exit codes, `ERROR:` style, state-file location and paste-ready hints. It breaks no consumer, because nothing on main calls it. The pass-3 fixes kept the allowlist reason identical everywhere it is emitted or tested. What remains is owner-facing message text: one condition with two phrasings (F1, now wrong for a Unicode spelling), three layouts of the refusal triple (F2, inherited), and anchoring advice for an already-anchored command (F3, which the fact-check also notes). All three fail closed, are fixable in place at 0 lines in the tool, and are best settled before the second unit's guide quotes the screen. None blocks merge.

Endorsement claims routed to code-fact-check: none new. F3 is the API-facing half of the fact-check's Mostly Accurate verdict on `:111-113`.

Probes: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f2api/probe/p1.txt` and `p2.txt`, each run under `timeout`, each in a temp dir it removes. Neither left anything running.
