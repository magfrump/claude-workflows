Commit: d7a87e99

# API Consistency Review — feat/first-open-check (review-fix loop pass 3, final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (10 files), public surface only: `cc-isolated --trust-config DIGEST [REPO]` and its usage text, the `projects/<id>.first-open` record, the launch's printed lines and refusal reasons, the `FO_*` env knobs, the host-tool lists (install.sh `PAYLOAD`, `hooks/live-verify-gate.sh`, `cc-isolated.sh` including `--list`'s host-tool report) and `guides/cc-isolated-usage.md`. Pass-3 focus: the pass-2 fix commit cdc29a3d (`git diff 6f46d46a..d7a87e99`).
**Date:** 2026-12-06
**Based on:** the Stage-1 code-fact-check (k=3, pass 3, at d7a87e99), Claims Requiring Attention (`fc-summary.md` in the review scratch directory); pass-2 report `docs/reviews/api-consistency-review-2026-12-06-first-open-check.md`.

## Baseline Conventions

Unchanged from pass 2 (see that report), restated only where pass 3 relies on it:

- **`--list` mirrors each entry point.** `list_projects` computes, per entry point, the host tools that entry point refuses on, and prints "launches refuse: …" or "match the bless (…)". Its own comment states the contract: "Each entry point's file list: the launcher refuses on the two files it executes (and only warns on cc-push); cc-push refuses on itself and cc-gitdir.sh" (`devcontainer-config/cc-isolated.sh:521-526`). The launcher's real list is the `verify_host_tools` call at `:752`.
- **The guide's troubleshooting table** names, per error string, exactly what triggers it, and has a separate row for the cc-push warning (`guides/cc-isolated-usage.md:1169-1171`).
- **Refusal reasons** on the first-open screen are one parenthesised clause per item, naming why that item cannot be acknowledged; the guide's "What cannot be acknowledged" paragraph is the catalogue they are drawn from (`guides/cc-isolated-usage.md:269-282`).
- Action flags, exit codes 0/1/2, `printf %q` paste-ready hints, `CC_`-prefixed env knobs: as in pass 2.

## Pass-2 findings: status at d7a87e99

| Pass-2 | Status | Evidence |
|---|---|---|
| F1 `--list` broken by `.first-open` records | Fixed | `if [ ! -d "$pd" ] \|\| ! compgen -G "$pd/*.profile" > /dev/null; then` (`cc-isolated.sh:550`); test `test/cc-isolated-functions.bats:1460`. |
| F2 four names for one concept | Kept (rubric A11, revisit trigger: rename before the first acknowledgement outside this repo) | Unchanged; not re-filed. |
| F3 `FO_*` knobs unprefixed, printed, undocumented | Open (rubric C1, green) | `cc-first-open.sh:23-27` unchanged; a new printed line also names a knob: `reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)` (`:245`). Not re-filed. |
| F4 digest validated late, exit 2 without usage | Open (rubric C2, green) | `cc-isolated.sh:803-804`, `cc-first-open.sh:367` unchanged. Not re-filed. |
| F5 prose host-tool lists | Partly fixed; the fix to the guide's error row over-widened it, and the `--list` code list was never updated (new F1, F2 below) | gate header `live-verify-gate.sh:23-24`, guide `:4`, `:1058`, refusal text `cc-isolated.sh:841` now correct. |
| F6 printed/guide over-claims | Fixed for the items cited (on line `cc-first-open.sh:344`, "any YAML spelling" removed, headless sentence, step-3 order) | guide `:79-83`, `:232-235`, `:269-282`. |
| F7 `.first-open` unhashed beside `.profile` | Open (rubric C3, green) | Not re-filed. |

## Name-Pattern Audit

The pass-2 fix adds no new public names: no new flag, file, knob or function. It adds new printed reason strings, audited against the existing reason catalogue.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `(a relative path follows the session's current directory; anchor it at "$CLAUDE_PROJECT_DIR")` | refusal reason | `(not an in-checkout file, nor a reviewed interpreter running one)`, `(shell syntax the check does not model)`, `(a leading assignment)` | `devcontainer-config/cc-first-open.sh:80,96-107` | Inconsistent in scope: the clause is attached to words that are not relative paths (F3). Shape matches. |
| `(not a regular file)` (now also for devices/FIFOs/linked dirs) | refusal reason | `(a link or path leaving the checkout)` | `cc-first-open.sh:188-189,248` | Consistent; supersedes the now-unreachable linked-directory clause (F4). |
| `reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)` | incomplete-check reason | `the walk took longer than FO_TIMEOUT (${FO_TIMEOUT}s)` | `cc-first-open.sh:231,234` | Consistent with siblings (and so inherits pass-2 F3). |
| `refusing to launch, probe, register or acknowledge` | error text | `refusing to launch, probe or register` (main) | `cc-isolated.sh:841` | Consistent; names the new action as pass 2 asked. |

## Findings

#### F1. `--list` reports a changed `cc-first-open.sh` as "match the bless" while every launch refuses on it

**Severity:** Inconsistent
**Location:** `devcontainer-config/cc-isolated.sh:521-541` (`list_projects`'s host-tool report), against `:752`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High (code read in full; executed by fact-check r1, and flagged by all three replicates: r1 Claim 20, r2 Claim 20, r3 Claim 21)
**Legibility-target:** the owner who runs `cc-isolated --list` after a refused launch, as the guide's error row tells them to, and must see which entry points refuse and why.

Evidence (verbatim):
```
  # Each entry point's file list: the launcher refuses on the two files it
  # executes (and only warns on cc-push); cc-push refuses on itself and
  # cc-gitdir.sh. …
  lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh)" || true
  perr="$(verify_host_tools "$cfg_real" cc-push.sh cc-gitdir.sh)" || true
  if [ ! -e "$(host_tools_path)" ]; then
    echo "No blessed host tools (review them, then run: $(bless_cmd))."
  elif [ -z "$lerr" ] && [ -z "$perr" ]; then
    echo "Host tools — match the bless ($(host_tool_files | tr '\n' ' ' | sed 's/ $//'))"
```
versus the launcher's own check:
```
if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then
```
The branch added `cc-first-open.sh` to the launcher's refusal list (`:752`) and to `host_tool_files` (`:220`), but not to `lerr`. With only `cc-first-open.sh` changed, every launch, probe, register and acknowledge refuses, and `--list` prints "Host tools — match the bless (… cc-first-open.sh)", naming the very file that is causing the refusal as matching. The guide's error row sends the owner to `--list` for exactly this ("`--list` shows which entry points refuse", `guides/cc-isolated-usage.md:1169`). This is the asymmetry the `--list` design exists to prevent, and the comment ("the two files it executes") is stale.

**Recommendation:** add `cc-first-open.sh` to the `lerr` call, update the comment to "the three files it executes", and add a `--list` case with only `cc-first-open.sh` changed that expects "launches refuse: … cc-first-open.sh".

#### F2. The guide's host-tool error row names two tools that do not trigger it

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:1169`
**Move:** 3 (documentation drift; fact-check r1 Claim 40, r2 Claim 44, r3 Claim 21: Incorrect)
**Confidence:** High
**Legibility-target:** the owner decoding the refusal, who reviews the files the row names before re-blessing.

Evidence (verbatim): `| \`ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge\` | A host tool (\`cc-exit-scan.sh\`, \`cc-gitdir.sh\`, \`cc-push.sh\`, \`cc-verify.sh\` or \`cc-first-open.sh\`) changed since the last bless, …`

The launcher refuses only on `cc-exit-scan.sh`, `cc-gitdir.sh` and `cc-first-open.sh` (`cc-isolated.sh:752`). A changed `cc-push.sh` produces the warning documented two rows below (`:1171`, "The launch goes on"), and `cc-verify.sh` is not checked by the launcher at all (its only mention in `cc-isolated.sh` is `host_tool_files`, `:219`). The pass-2 F5 fix widened the row from two names to all five host tools instead of to the three the launcher checks. The row's last sentence, "`--list` shows which entry points refuse", is false for `cc-first-open.sh` until F1 is fixed.

**Recommendation:** list exactly `cc-exit-scan.sh`, `cc-gitdir.sh` or `cc-first-open.sh`; leave cc-push to its own row. Fixing F1 makes the last sentence true again.

#### F3. The new "anchor it" refusal reason is printed for words that are not relative paths

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:104-107` (`fo_cmd`)
**Move:** 4 (error consistency)
**Confidence:** High (code read; fact-check r3 Claim 8b, Incorrect; r2 Claim 10c)
**Legibility-target:** the owner reading the OFF screen, who uses each reason to decide what the repository's author would have to change.

Evidence (verbatim):
```
  t="${out[0]}"; [[ "$t" == */* ]] || t="${out[1]:-}"
  if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then FO_BAD+=("$2: $3 (a relative path follows the session's current directory; anchor it at \"\$CLAUDE_PROJECT_DIR\")"); return 0; fi
  fo_prog "$1" "$2" "$3" "${out[@]}"
```
Any hook, helper or status-line word that is not anchored gets this reason, including an absolute path outside `/workspace` (`/usr/bin/x`), a package runner (`npx foo`, where `t` becomes `foo`) and an interpreter option (`node -e …`, where `t` becomes `-e`). For those the catalogue reason is fo_prog's "not an in-checkout file, nor a reviewed interpreter running one" (`:80`), which the guide lists first under "What cannot be acknowledged" (`npx`, `uvx`, … `guides/cc-isolated-usage.md:269-272`). The printed advice "anchor it at $CLAUDE_PROJECT_DIR" is wrong for them: anchoring `npx` does not make it acknowledgeable. The refusal itself is correct; only the stated reason diverges, and only for hooks/helpers/status line (the `.mcp.json` path, which goes straight to `fo_prog`, gives the catalogue reason for the same command).

**Recommendation:** print the anchor reason only when `t` is a relative path (contains `/` or is a bare word that `fo_target` would resolve, and does not start with `/` or `-`); otherwise fall through to `fo_prog`, whose reason already fits.

#### F4. A printed refusal reason is now unreachable

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:259-260`
**Move:** 4 (error consistency; fact-check r1 Claim 16, r2 Claim 16, r3 Claim 11: Stale)
**Confidence:** High
**Legibility-target:** a maintainer matching a reason seen on a screen to the code and the guide.

Evidence (verbatim):
```
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue
        if [ -L "$FO_WS/$p" ] && [ -d "$FO_WS/$p" ]; then FO_BAD+=("$p (a linked directory the walk does not enter)")
```
`fo_rec` returns 1 for anything that is not a regular file (`:189`, `FO_BAD+=("$1 (not a regular file)")`), so a linked directory hits `continue` before the branch that names it. Such a link is now reported as "(not a regular file)", which is less specific than the clause the code still carries. Harmless to behaviour (it stays off), but the reason catalogue has a dead entry.

**Recommendation:** drop the dead branch, or check for a linked directory before `fo_rec` so the more specific reason is the one printed.

## What Looks Good

- The pass-2 `--list` fix (`compgen -G "$pd/*.profile"`) is minimal, keeps the "No projects registered" wording, and has a regression test.
- The refusal text now names the new action ("refusing to launch, probe, register or acknowledge"), the gate header, the guide's `Host-tool-tested:` list and `Relevant paths:` list `cc-first-open.sh`, appended in the same order as the machine lists.
- The new reasons ("(not a regular file)", the read-deadline reason) reuse the existing clause shapes and the `FO_TIMEOUT (${FO_TIMEOUT}s)` phrasing of their siblings.
- The guide's "What cannot be acknowledged" and "What turns settings off again" paragraphs were narrowed to what the code models, and the headless and step-3 sentences now match the code.
- `fo_trust`'s write path keeps the established error style (stderr, `ERROR:`, "Nothing recorded.") on every failure step.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `--list` omits `cc-first-open.sh` from the launcher's refusal list; prints "match the bless" while launches refuse | Inconsistent | `cc-isolated.sh:521-541` (vs `:752`) | High |
| 2 | Guide error row names `cc-push.sh` and `cc-verify.sh` as triggers; neither triggers it | Minor | `guides/cc-isolated-usage.md:1169` | High |
| 3 | "anchor it at $CLAUDE_PROJECT_DIR" reason printed for absolute paths, `npx`, `node -e` | Minor | `cc-first-open.sh:104-107` | High |
| 4 | "(a linked directory the walk does not enter)" reason unreachable | Informational | `cc-first-open.sh:259-260` | High |

Carried, not re-filed: pass-2 F2 (rubric A11, acknowledged with revisit trigger), F3/F4/F7 (rubric C1-C3, open green).

## Overall Assessment

The pass-2 fixes hold: `--list` no longer breaks on `.first-open` records, the new action is named in the refusal text, and the prose lists and guide paragraphs now match the code. One contract gap remains, and it is the one an owner meets first when the new tool changes: `--list`'s host-tool report was not taught that the launcher now refuses on `cc-first-open.sh`, so it says the tools match while every launch refuses (F1). It is a one-word fix plus a test, and the guide row that sends the owner to `--list` should name exactly the three refusing tools (F2). F3 and F4 are reason-string accuracy on the OFF screen. All four are fixable in place; none indicates the author skipped the surrounding conventions, and none is a breaking change for existing consumers.

## Goal-Alignment Note

The PR's goal is that a foreign checkout's project configuration does not load until the owner has read and acknowledged exactly what it holds, recorded outside the checkout. Nothing here weakens that: the fail-closed default, the digest re-check at acknowledgement, the record location and the refusal of unmodelled commands are all intact. F1 and F2 bear on a precondition of the goal, that the hash-checked tool performing the check is the blessed one: the launcher enforces this correctly, but the owner's diagnostic view (`--list`, and the guide row pointing at it) misreports it, which costs the owner a wrong review target when the check tool itself changes. F3 and F4 bear on whether the owner understands the OFF screen they read before acknowledging; the decisions it reports are right, only some reasons are imprecise.
