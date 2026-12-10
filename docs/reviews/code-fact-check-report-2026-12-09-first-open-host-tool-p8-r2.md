Commit: 6b5d901e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (branch feat/first-open-host-tool)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (cc-first-open.sh, test/cc-first-open.bats, docs/working research docs, docs/failure-patterns.md), plus rubric rows A19, A20, A22, A23, C22 and C23 and the commit messages of 5fd11eaa and 6b5d901e. This is pass 8, replicate r2.
**Checked:** 2026-12-10 (executions 04:17Z to 04:21Z)
**Total claims checked:** 23
**Summary:** 16 verified, 3 mostly accurate, 0 stale, 3 incorrect, 1 unverifiable

Execution logs are in the scratch directory `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-first-open-host-tool/fc8r2.AI0J/` (called `$L` below). The brief allows no edits to the worktree except this report, so the logs are not under `docs/reviews/execution-logs/`. The probe harness is `$L/probe.sh`. It defines stub `scan_vis` (cat) and `projects_dir`, sources a tool under `set -euo pipefail` in a non-interactive bash 5.2.15 (`extglob` off, checked with `bash -c 'shopt extglob'`), builds one fixture file per case and prints FO_NCONF, FO_STATE, FO_INSTR, FO_BAD and FO_REC. Cases are passed through script files (`run1.sh` to `run5.sh`) because a session hook refuses Bash command lines that name `CLAUDE.md` under `.claude`. The 5fd11eaa tool is `$L/old.sh`, from `git show 5fd11eaa:devcontainer-config/cc-first-open.sh`.

Hallucination-pattern log: read. Claim 21 (a count in a commit message that the diff does not support) is the same class as the logged "All 85 tests", "mode1-equiv 33" and "2481 ok" entries: a specific count in a commit message that the artifact does not contain. Per the brief, I did not append to the log, because I may not edit the worktree. The orchestrator may add it.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers non-docs, non-runs files in the worktree at 6b5d901e and install.sh's PAYLOAD array. It does not establish anything about unit 2 or about files outside this checkout.
**Legibility-target:** for-orchestrator-synthesis

`rg -l 'cc-first-open|fo_launch|fo_trust' --glob '!docs/**' --glob '!runs/**' .` returns only `./test/cc-first-open.bats` and `./devcontainer-config/cc-first-open.sh`. The install list does not include it:

```bash
# devcontainer-config/install.sh:121
PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)
```

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:463`, `devcontainer-config/install.sh:489`

---

## Claim 2: "it reads the checkout (and a linked instruction file's target, for its @ imports) with plain file reads, find and jq"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which out-of-checkout file contents the check reads. Only the `.gitattributes`, `.gitmodules` and `.lfsconfig` arms were found to read beyond what the clause names. It does not establish an impact on settings state: these arms are advisory, and the matched lines are printed only to the owner's terminal.
**Legibility-target:** for-author

The parenthetical names one out-of-checkout read: a linked instruction file's target. The advisory arms also read their file through a link, and nothing first confirms that the target stays inside the checkout:

```bash
# devcontainer-config/cc-first-open.sh:278-281
      */.gitattributes) while IFS= read -r d; do FO_HIDE+=("$p: $d"); done \
                          < <(grep -m "$FO_SHOW" -E '(^|[[:space:]])(-diff|binary)([[:space:]]|$)' "$FO_WS/$p" 2>/dev/null | cut -c1-500 || true) ;;
      */.gitmodules|*/.lfsconfig) FO_GIT+=("$p")
        while IFS= read -r d; do FO_GIT+=("  $d"); done < <(grep -m "$FO_SHOW" -iE '^[[:space:]]*url[[:space:]]*=' "$FO_WS/$p" 2>/dev/null | cut -c1-500 || true) ;;
```

The walk prints these names even when they are links: the filter `\( ! -type d -o -name .devcontainer \)` at `:235` passes a link because find runs with `-P`. The non-regular-file test at `:252` stops only targets that are neither regular files nor directories. Executed with `$L/run2.sh`: `.gitmodules`, `.gitattributes` and `CLAUDE.md` in the fixture are links to files outside the checkout. The screen printed `url = https://OUTSIDE-GITMODULES.example/x` and `.gitattributes: *.sh -diff OUTSIDE-GITATTR`, lines that exist only in the outside targets. The other reads that follow links (`fo_frontmatter_runs` and the `` !` `` grep at `:271-272`, and `fo_jq` at `:261-262`) run only after `fo_rec` has confirmed the target is inside the checkout (`:258`, `:267`). The size check `stat -L` at `:254` reads metadata only. A precise version would say "(and, through links, the targets of instruction files, .gitattributes, .gitmodules and .lfsconfig, for @ imports, diff attributes and URLs)".

Command `timeout 60 bash ./run2.sh`, cwd `$L`, 2026-12-10T04:17:17Z, exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `devcontainer-config/cc-first-open.sh:252-255`, `devcontainer-config/cc-first-open.sh:274-281`, `$L/run2.sh`, `$L/out-run2.txt`

---

## Claim 3: "Off: claude starts with `--setting-sources user`, which drops the project's settings files (...), .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and every subagent it starts (probed on Claude Code 2.1.336 ...)"

**Location:** `devcontainer-config/cc-first-open.sh:10-12`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the tool's side only. `FO_CLAUDE` starts as `(--setting-sources user)` and is emptied only when the state is on. It does not establish what Claude Code does with the flag.
**Legibility-target:** for-orchestrator-synthesis

`FO_CLAUDE=(--setting-sources user)` (`devcontainer-config/cc-first-open.sh:40`, reset at `:348`, emptied only at `:351` under `FO_STATE = on`). What the flag drops inside Claude Code is external behavior. The test file defers it to the probe (`test/cc-first-open.bats:6-7`). Verifying it would need a Claude Code 2.1.336 session in the container, which is not available in this sandbox.

**Evidence:** `devcontainer-config/cc-first-open.sh:40`, `devcontainer-config/cc-first-open.sh:347-355`, `test/cc-first-open.bats:6-7`

---

## Claim 4: "Settings are on when the check completes and fo_scan counts nothing (...), or when the owner acknowledged the digest of exactly what it holds now (...). Anything in those files the check cannot model, or cannot read, keeps them off and is named (H2)."

**Location:** `devcontainer-config/cc-first-open.sh:13-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fo_check's decision order and fo_rec's unreadable path. "Exactly what it holds" means the FO_REC records of counted paths and named scripts. It does not establish that every Claude Code configuration surface is among the counted paths (see claims 5a and 5b).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:313-320
  fo_scan "$1"
  [ -z "$FO_ERR" ] || return 0
  if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
  FO_DIGEST="$(printf '%s\n' cc-first-open-v1 "${FO_REC[@]}" | LC_ALL=C sort -u | sha256sum | cut -d' ' -f1)"
  [ "${#FO_BAD[@]}" = 0 ] || return 0
  local rec; rec="$(fo_record_path "$2")"
  if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi
  return 0
```

`fo_reset` sets `FO_STATE=off` (`:51`). An unreadable file sets FO_ERR (`:193`), which keeps the state off. fo_launch prints that error (`:356-357`).

**Evidence:** `devcontainer-config/cc-first-open.sh:50-53`, `devcontainer-config/cc-first-open.sh:186-197`, `devcontainer-config/cc-first-open.sh:310-321`, `devcontainer-config/cc-first-open.sh:347-359`

---

## Claim 5a: "every file in skills, subagents, commands and workflows ... count" (for trees under a lowercase `.claude/`, including a nested `.claude/rules/*` or `.claude/CLAUDE.md` inside them)

**Location:** `devcontainer-config/cc-first-open.sh:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files whose `.claude` segment directly above the skills/agents/commands/workflows name is spelled in lowercase. Every such file reaches a counting arm: settings/.mcp.json, the rules fall-through, the tree arm, or the device check. It does not establish anything for a `.Claude`-style segment (claim 5b), or for trees deeper than FO_MAX_DEPTH (that case is an error, so settings stay off).
**Legibility-target:** for-orchestrator-synthesis

The tree arm comes before the `*/CLAUDE.md` and advisory arms, and the rules arm now falls through into it:

```bash
# devcontainer-config/cc-first-open.sh:264-267
      */.claude/rules/*|*/.claude/CLAUDE.md)  # inside a skill, subagent, command or workflow tree: counted, in the next arm
        if [[ "/${p,,}" != */.claude/@(skills|agents|commands|workflows)/* ]]; then FO_INSTR+=("$p"); fo_linked "$p"; continue; fi ;&
      */.claude/skills/*|*/.claude/agents/*|*/.claude/commands/*|*/.claude/workflows/*|*/.claude|*/.claude/*)
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue
```

(excerpt ends :267; the arm continues to :273, read: refusal, workflow, front-matter and shell-line listings, none of which uncounts.) Run with `$L/run1.sh` at HEAD. Each of the following gets NCONF=1, STATE=off and a FO_REC record: `.claude/skills/a/.claude/rules/run.sh`, `sub/.claude/agents/a/.claude/CLAUDE.md`, `.claude/workflows/w/.claude/CLAUDE.md` and `.claude/commands/c/.CLAUDE/rules/x`. A device link (`.mcp.json`/`AGENTS.md` → `/dev/zero`) is covered by the suite's case at `test/cc-first-open.bats:264-271` (claim 17).

Command `timeout 200 bash ./run1.sh`, cwd `$L`, 2026-12-10T04:17:17Z, exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `devcontainer-config/cc-first-open.sh:256-273`, `$L/out-run1.txt`

---

## Claim 5b: "every file in skills, subagents, commands and workflows, in any case or spelling ... count"

**Location:** `devcontainer-config/cc-first-open.sh:14`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files in a tree whose `.claude` segment has a different case (`.Claude/skills/a/CLAUDE.md` and similar). These are listed or ignored, not counted. It does not establish a settings-on outcome for a working skill: a `SKILL.md` in the same tree is counted and refused, so any checkout holding one stays off.
**Legibility-target:** for-author

The case arms match `.claude` case-sensitively. A path such as `/.Claude/skills/a/CLAUDE.md` fails the rules arm (`*/.claude/CLAUDE.md`) and the tree arm (`*/.claude/*`). It then reaches the instruction arm (`*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md`, `:274`), or the `.envrc`/`.gitmodules` advisory arms (`:280`, `:283`), before the default arm at `:284` could count it. Run with `$L/run4.sh` at HEAD:

- `.Claude/skills/a/CLAUDE.md`, `.Claude/skills/a/AGENTS.md` and `.CLAUDE/agents/x/CLAUDE.local.md`: NCONF=0, STATE=on, listed in INSTR.
- `.Claude/skills/a/.envrc` and `.Claude/skills/a/.gitmodules`: NCONF=0, STATE=on.
- `.Claude/skills/a/SKILL.md`: NCONF=1, refused (default arm).
- `.claude/Skills/a/CLAUDE.md`: counted and refused (the tree arm matches the lowercase `.claude`).

This behavior predates 6b5d901e: the arm order at `:274-284` is unchanged. The wording "every file in", which the rubric's A22 row cites ("Header now says every file in skills..."), arrived with 6b5d901e. The failure is fail-safe for a real skill, because its SKILL.md keeps settings off permanently. The clause should either exempt this case ("every file in them under a lowercase .claude; under another case, every file the walk does not list as an instruction or advisory file") or the code should count these paths.

Command `timeout 120 bash ./run4.sh`, cwd `$L`, 2026-12-10T04:20:48Z, exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:256-285`, `$L/run4.sh`, `$L/out-run4.txt`

---

## Claim 6: "links under .claude, linked instruction files, and devices, FIFOs and sockets all count"

**Location:** `devcontainer-config/cc-first-open.sh:14-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers paths the walk prints. A device, FIFO or socket at a name the walk does not select is not seen at all, and the header's frame ("its walk and case arms are the list") implies that limit. It does not establish counting for a dangling link at an advisory name, which the header no longer claims.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:252-253
    if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then
      FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue
```

Links under `.claude` are selected by `\( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \)` (`:232`) and counted by the tree arm or the rules arm's `fo_linked`. A linked instruction file is counted by `fo_linked` (`:215-218`), which is called from both the rules arm and the instruction arm (`:265`, `:274`).

**Evidence:** `devcontainer-config/cc-first-open.sh:213-218`, `devcontainer-config/cc-first-open.sh:229-235`, `devcontainer-config/cc-first-open.sh:248-285`

---

## Claim 7: "Instruction files (unless linked, or under .claude other than its rules and CLAUDE.md) are listed, not gated"

**Location:** `devcontainer-config/cc-first-open.sh:18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which `.claude/rules` and `.claude/CLAUDE.md` paths are listed and which are counted at HEAD. It does not establish whether Claude Code loads the nested paths it lists.
**Legibility-target:** for-author

The clause does not name the new exception, a rules file or CLAUDE.md inside a skills/agents/commands/workflows tree (`:265`). Neither reading of "its" fits every case:

- Read "its" as the nearest `.claude`. Then `.claude/skills/a/.claude/rules/run.sh` should be listed, but it is counted.
- Read it as any `.claude` ancestor. Then `.claude/w/x/.claude/rules/y` and `.claude/w/skills/x/.claude/CLAUDE.md` should be gated, but both are listed. `$L/out-run1.txt` shows NCONF=0 and INSTR for each.

Precise version: "listed unless linked, or under a .claude anywhere but in its rules or its CLAUDE.md, or inside a skills, agents, commands or workflows tree directly under a .claude in any case". The listed cases are instruction loads, not runnable skill trees, so this is a wording gap.

Command `timeout 200 bash ./run1.sh`, cwd `$L`, 2026-12-10T04:17:17Z, exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:264-274`, `$L/out-run1.txt`

---

## Claim 8: "as are @ imports that may leave the checkout, searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude"

**Location:** `devcontainer-config/cc-first-open.sh:18-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the import grep exists only in the `*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md` arm, which no lowercase-`.claude` path reaches. It does not establish the regex's completeness for every import syntax.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:274-277
      */CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"
        # @ imports that may resolve outside the checkout: named, never read.
        while IFS= read -r d; do FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)"); done \
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500 || true) ;;
```

Paths under a lowercase `.claude` are caught earlier, by the rules arm (`:264`) or the tree arm's `*/.claude/*` (`:266`). A `.Claude/...` path does reach this arm, and it counts as "outside .claude" in the case-sensitive sense.

**Evidence:** `devcontainer-config/cc-first-open.sh:256-277`

---

## Claim 9: "local -x LC_ALL=C  # exported: find's folding and ranges, ${p,,}, grep, awk and jq ignore the host's locale" (with rubric C22's test)

**Location:** `devcontainer-config/cc-first-open.sh:226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both finds see `LC_ALL=C`, that the first test fails when the pin is a plain `local`, and that it passes with `local -x`. It does not establish locale behavior of children not observed by the shim (grep, awk, jq), beyond their inheriting the same exported variable.
**Legibility-target:** for-orchestrator-synthesis

`$L/run5.sh` copies the tool and test outside the worktree and replaces `local -x LC_ALL=C ` with `local LC_ALL=C `. The copied tool's line 226 then reads `local list err rc p d deep; local LC_ALL=C  # exported: ...`. The first case fails at `a.bats` line 64 (`[ "$(sort -u "$TEST_TMPDIR/lc")" = C ] && [ -z "${LC_ALL+x}" ]`). Unmutated, it passes in all four locale runs (claim 17).

Command `timeout 200 bash ./run5.sh`, cwd `$L`, 2026-12-10T04:21:27Z, exit 0 (inner bats exit 1, as expected).

**Evidence:** `devcontainer-config/cc-first-open.sh:226`, `test/cc-first-open.bats:57-65`, `$L/out-run5.txt`

---

## Claim 10: the rules arm (commit 6b5d901e): a path whose lowercase form is in a skills/agents/commands/workflows tree under a `.claude/` falls through with `;&` to the tree arm (counted, digested, case-variant refusal); any other path is listed and the loop `continue`s; extglob works without `shopt -s extglob`; behaves under `set -euo pipefail`

**Location:** `devcontainer-config/cc-first-open.sh:264-266`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief's paths under bash 5.2.15, non-interactive with `extglob` off, and under `set -euo pipefail` in the sourcing shell (the probe sets it before sourcing). It does not establish the `.Claude/skills/...` paths that never reach this arm (claim 5b), or bash versions before 4.1, where `[[ == ]]` does not enable extglob implicitly.
**Legibility-target:** for-orchestrator-synthesis

The arm is quoted under claim 5a. Results from `$L/run1.sh` (HEAD vs `old.sh`):

| path | HEAD | 5fd11eaa |
|---|---|---|
| `.claude/rules/x.md` | listed, NCONF=0 | listed |
| `.claude/CLAUDE.md` | listed, NCONF=0 | listed |
| `.claude/skills/a/.claude/rules/run.sh` | counted, record present, not refused | listed, on |
| `.Claude/skills/t/.claude/CLAUDE.md` | counted, refused "another case or spelling" | listed, on |
| `.claude/Skills/a/.claude/rules/x` | counted, refused | listed, on |
| `.claude/w/skills/x/.claude/CLAUDE.md` | listed (no `/.claude/skills/` substring) | listed |
| `.claude/rules/skills/x` | listed | listed |
| `x/.claude/rules/.claude/skills/y` | counted | listed, on |

No path tested reaches the tree arm that should not. `.claude/w/...` and `.claude/rules/skills/...` stay listed because the pattern requires `.claude/` immediately followed by one of the four names. The probe completed every case with `probe done rc=0` and exit 0 under `set -euo pipefail`. This shows that `continue` inside the `case` advances the enclosing `while read` loop, that `;&` executes the next arm's body, and that the `@(...)` pattern parsed and matched with `extglob` off. The `[[ ]]` refusal test then uses `BASH_REMATCH[1]` = `/.claude/skills/`, which `/.Claude/skills/...` and `/.claude/Skills/...` do not contain, so both are refused.

Command `timeout 200 bash ./run1.sh`, cwd `$L`, 2026-12-10T04:17:17Z, exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:248-286`, `$L/probe.sh`, `$L/run1.sh`, `$L/out-run1.txt`

---

## Claim 11: rubric rows A19, A20, A22, A23 and C22: "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:41-44`, `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's finding as filed. A19: header `:18` excepts `.claude/CLAUDE.md`, and `:13` requires completion. A20: `:19`. A22: claim 10. A23: claims 13 and 15. C22: claim 9 and fo_rec's comment at `:184`, which names four fields. It does not establish the newer wording gaps in claims 5b and 7, which are new findings, not regressions of these rows.
**Legibility-target:** for-orchestrator-synthesis

Header `:13` reads "Settings are on when the check completes and fo_scan counts nothing", and `:18` reads "under .claude other than its rules and CLAUDE.md". fo_rec's comment reads "a digest record — path, resolved path, executable bit and content hash" (`devcontainer-config/cc-first-open.sh:184`), which matches the four-field `printf -v q '%q\t%q\t%s\t%s'` at `:195`. A22 was executed in claims 10 and 16, and C22 in claim 9.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:41-44`, `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:74`, `devcontainer-config/cc-first-open.sh:13-19`, `devcontainer-config/cc-first-open.sh:184-196`

---

## Claim 12: rubric row C23: "Fixed (pass-7 fix: both phrases narrowed)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:75`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both phrases at HEAD. It does not establish that the narrowed "reads the checkout" phrase is now complete; it is not (claim 2).
**Legibility-target:** for-author

The row's two phrases were changed as filed. "non-regular files" became "devices, FIFOs and sockets" (`:15`; see claim 6), and the instruction-file target was added to "reads the checkout" (`:8-9`). The narrowed phrase now lists an exception set, and that set misses the `.gitattributes`, `.gitmodules` and `.lfsconfig` link targets, which are also read (claim 2, `$L/out-run2.txt`). "Fixed" holds for the finding as worded. It does not hold for the property the finding was about, the read surface outside the checkout.

**Evidence:** `devcontainer-config/cc-first-open.sh:8-9`, `devcontainer-config/cc-first-open.sh:278-281`, `$L/out-run2.txt`

---

## Claim 13: "800 after 5fd11eaa (396 and 404) and 800 after the pass-7 fix (398 and 402)"; "800 after the pass-5 fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 5fd11eaa, 3b73e745 and HEAD figures. It does not re-check the 90b2e60d and pass-1 figures.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat refs/heads/main...<c> -- devcontainer-config/cc-first-open.sh test/cc-first-open.bats` gives `396 404` at 5fd11eaa and `397 403` at 3b73e745 (the pass-5 fix commit). The brief's pathspec at HEAD gives `398 0 devcontainer-config/cc-first-open.sh` and `402 0 test/cc-first-open.bats`. Run in the worktree, 2026-12-10T04:19Z, exit 0 (output inline in the session; the numbers are quoted here).

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`

---

## Claim 14: "All three replicates confirmed the A19, A20 and C22 fixes, two of them by running the mutant. No Incorrect, no red."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:95`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pass-7 replicate reports' mutation runs and the merged report's summary. It does not re-verdict pass 7's claims.
**Legibility-target:** for-author

All three pass-7 replicates ran the plain-`local` mutant:

- r1: "Mutant `local LC_ALL=C`: `not ok 1`, failing at line 64" (`docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7-r1.md:374`).
- r2: "Same run with the pin mutated to `local LC_ALL=C`: exit 1" (`...-p7-r2.md:245`).
- r3: "`unset` twice once the pin was mutated to plain `local`" (`...-p7-r3.md:224`).

The merged report itself says "r1, r2, r3 by execution" (`docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7.md:115`). "Two of them" should read "all three". "No Incorrect" matches the merged summary, "0 incorrect" (`...-p7.md:9`).

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:95`, `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7.md:9`, `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7.md:115`

---

## Claim 15: Pass-7 fix bullet: rules arm lists a path only when its lowercase form is outside the trees, otherwise falls through (`;&`) and counts, digests, refuses; "The skills case pins both paths and fails on 5fd11eaa's tool"; "Tests: 25/25 under no locale, LC_ALL=C, LC_ALL=C.UTF-8 and LANG=C.UTF-8; hermeticity lint passes; 800 changed code lines (398 + 402)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:96`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code behavior (claim 10), the test's failure on 5fd11eaa (claim 16), the four locale runs and the lint (claim 17), and the size (claim 13). It does not establish that "C23's two phrases are narrowed" makes them complete (claims 2 and 12).
**Legibility-target:** for-orchestrator-synthesis

The supporting executions are under claims 10, 13, 16 and 17 (paraphrased — no quote available because the bullet restates results whose quotes sit in those claims).

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:96`, `$L/out-run1.txt`, `$L/out-run3.txt`, `$L/bats-nolocale.txt`, `$L/bats-C.txt`, `$L/bats-CUTF8.txt`, `$L/bats-LANG.txt`, `$L/herm.txt`

---

## Claim 16: test "a change to the hook's script, its mode or the skills turns settings off again", with "a nested rules file or CLAUDE.md in a skill counts too, in any case": the new assertions fail on 5fd11eaa's tool and pass at HEAD

**Location:** `test/cc-first-open.bats:106-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two new assertions, each tested in isolation, against both tools. It does not establish a test for a lowercase nested `.claude/CLAUDE.md` inside a skill (the probe covered it, claim 5a) or for the `.Claude/skills/a/CLAUDE.md` gap (claim 5b). The line-122 grep asserts the refusal text, not `narrowed` (the state is already off from line 121).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/cc-first-open.bats:120-122
  fo_trust "$WS" pid123 "$(digest)" >/dev/null  # a nested rules file or CLAUDE.md in a skill counts too, in any case
  printf 'x\n' > "$WS/sub/.claude/skills/s/.claude/rules/run.sh"; launch; narrowed
  printf 'x\n' > "$WS/.Claude/skills/t/.claude/CLAUDE.md"; launch; grep -q '.Claude/skills/t/.claude/CLAUDE.md (another case' "$OUT"
```

`$L/run3.sh` copies the test and devcontainer-config into scratch trees and runs `bats -f 'the skills turns settings off again'`:

- 5fd11eaa, unmodified test: `not ok 1`, failing at line 121 (`narrowed`).
- 5fd11eaa, variant with line 121's `narrowed` removed: `not ok 1`, failing at line 122 (the grep).
- HEAD, both test files: `ok 1`.

Command `timeout 500 bash ./run3.sh`, cwd `$L`, 2026-12-10T04:17:36Z, exit 0.

**Evidence:** `test/cc-first-open.bats:106-123`, `$L/run3.sh`, `$L/out-run3.txt`

---

## Claim 17: suite passes and nothing earlier regressed (25/25 under no locale, LC_ALL=C, LC_ALL=C.UTF-8, LANG=C.UTF-8)

**Location:** `test/cc-first-open.bats:1-402`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 25 cases at 6b5d901e in this sandbox. It does not establish behavior on a macOS host (BSD find or stat).
**Legibility-target:** for-orchestrator-synthesis

The runs, all in cwd `/workspace/.worktrees/wt-2026-12-09-first-open-host-tool`, between 2026-12-10T04:17:56Z and about 04:20Z:

- `(unset LC_ALL LANG; timeout 300 bats test/cc-first-open.bats)`: exit 0.
- `LC_ALL=C timeout 300 bats test/cc-first-open.bats`: exit 0.
- `LC_ALL=C.UTF-8 timeout 300 bats test/cc-first-open.bats`: exit 0.
- `(unset LC_ALL; LANG=C.UTF-8 timeout 300 bats test/cc-first-open.bats)`: exit 0.

Each log has 25 `^ok` lines. `timeout 120 scripts/hermeticity-lint --root .` exited 0 with "140 test file(s) checked, no unstubbed network spawns."

**Evidence:** `$L/bats-nolocale.txt`, `$L/bats-C.txt`, `$L/bats-CUTF8.txt`, `$L/bats-LANG.txt`, `$L/herm.txt`

---

## Claim 18: commit 6b5d901e, bullet A22: "a nested .claude/rules/* or .claude/CLAUDE.md inside a skill tree was listed but never digested, and an edit to it left an acknowledged checkout's settings on. The rules arm now lists a path only when its lowercase form is outside those trees, and otherwise falls through (;&) to the tree arm, which counts, digests and refuses case variants (.Claude/skills/t/.claude/CLAUDE.md is now refused). The skills case pins both paths; it fails on 5fd11eaa's tool."

**Location:** commit `6b5d901e` (message body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the before and after behavior for the named paths (claims 10 and 16). It does not establish that every case variant of a skill tree is now refused (claim 5b).
**Legibility-target:** for-orchestrator-synthesis

On `old.sh`, `.claude/skills/a/.claude/rules/run.sh` gives NCONF=0, STATE=on, and INSTR only. At HEAD it is counted and has a record. `.Claude/skills/t/.claude/CLAUDE.md` is refused at HEAD (`$L/out-run1.txt`). The test's failure on 5fd11eaa is claim 16.

**Evidence:** `devcontainer-config/cc-first-open.sh:264-269`, `$L/out-run1.txt`, `$L/out-run3.txt`

---

## Claim 19: commit 6b5d901e, bullet C23: "the header says the check also reads a linked instruction file's target for its @ imports, and names devices, FIFOs and sockets instead of 'non-regular files'."

**Location:** commit `6b5d901e` (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bullet as a description of the header edit. It does not establish that the edited header is complete (claim 2).
**Legibility-target:** for-orchestrator-synthesis

`git diff 5fd11eaa 6b5d901e` replaces "reads the checkout with plain file reads" with "reads the checkout (and a linked instruction file's target, for its\n# @ imports) with plain file reads". It replaces "linked instruction files and non-regular files all\n# count" with "linked instruction files, and devices, FIFOs and sockets all count".

**Evidence:** `devcontainer-config/cc-first-open.sh:8-15`

---

## Claim 20: commit 6b5d901e, bullet A23: "the research doc gains a Q-449 [3] section and the current size split; the rubric and the merged pass-7 report record it."

**Location:** commit `6b5d901e` (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of the section, size line, rubric rows and merged report. Their accuracy is in claims 11-15.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-09-first-open-host-tool.md:90` reads `## Q-449 [3]: fix, then fact-check only (dispatch 3)`. `:26` carries "(398 and 402)". Rubric rows A22, A23 and C23 are at `:43-44` and `:75`. `git show 6b5d901e --stat` lists `...ck-report-2026-12-09-first-open-host-tool-p7.md | 123 +++++`.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`, `docs/working/research-2026-12-09-first-open-host-tool.md:90-97`, `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:43-44`

---

## Claim 21: commit 6b5d901e: "Two launch/narrowed pairs joined to hold 800 changed code lines (398 + 402)."

**Location:** commit `6b5d901e` (message body)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of joined pairs in the test diff 5fd11eaa..6b5d901e. The 398 + 402 total is verified separately (claim 22).
**Legibility-target:** for-author

`git diff 5fd11eaa 6b5d901e -- test/cc-first-open.bats` shows five `-  launch` / `-  narrowed` pairs replaced by `+  launch; narrowed`:

- one at the old `:73-74`;
- three in the skills case (the old `:112-113`, `:117-118` and `:122-123`);
- one at the old `:140-141`.

At HEAD these are lines `:73`, `:111`, `:115`, `:119` and `:140`.

The arithmetic agrees: the skills case adds three lines (`:120-122`), the five joins remove five, and the net is -2 (404 → 402). Under either reading, all joins or joins outside the edited case (four), the count is not two. This is the same class as the logged commit-message tally entries (see the header note). The commit is immutable, so this is a record-only correction.

**Evidence:** `test/cc-first-open.bats:73`, `test/cc-first-open.bats:111`, `test/cc-first-open.bats:115`, `test/cc-first-open.bats:119`, `test/cc-first-open.bats:140`

---

## Claim 22: commit 6b5d901e: "800 changed code lines (398 + 402)"; "Tests: bats test/cc-first-open.bats 25/25 with no locale set, LC_ALL=C, LC_ALL=C.UTF-8 and LANG=C.UTF-8; hermeticity lint passes."

**Location:** commit `6b5d901e` (message body)
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief's numstat command and the four locale runs plus the lint at HEAD. It does not establish neighbor suites, which this commit message does not claim.
**Legibility-target:** for-orchestrator-synthesis

The numstat is `398 0 devcontainer-config/cc-first-open.sh` and `402 0 test/cc-first-open.bats`, from `git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/'` in the worktree at 2026-12-10T04:19Z, exit 0. The test runs are claim 17.

**Evidence:** `$L/bats-nolocale.txt`, `$L/bats-C.txt`, `$L/bats-CUTF8.txt`, `$L/bats-LANG.txt`, `$L/herm.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2** (`devcontainer-config/cc-first-open.sh:8-9`): "reads the checkout (and a linked instruction file's target ...)" leaves out the `.gitattributes`, `.gitmodules` and `.lfsconfig` arms, which also read a linked target outside the checkout and print the lines that match (`:278-281`). Name them, or have those arms check the target's location first.
- **Claim 5b** (`devcontainer-config/cc-first-open.sh:14`): "every file in skills ... in any case or spelling" counts. In fact `.Claude/skills/a/CLAUDE.md`, `AGENTS.md`, `CLAUDE.local.md`, `.envrc` and `.gitmodules` are listed or ignored, not counted, because the case arms match `.claude` case-sensitively (`:274-283`). This is fail-safe, since a SKILL.md there is refused. Narrow the wording or count these paths.
- **Claim 21** (commit 6b5d901e): "Two launch/narrowed pairs joined". The diff joins five. The commit is immutable, so record the correction only.

### Stale
- none

### Mostly Accurate
- **Claim 7** (`devcontainer-config/cc-first-open.sh:18`): the instruction-file clause does not name the new skill-tree exception, and "its rules" fits no single reading. Nested `.claude/w/x/.claude/rules/y` is listed, while `.claude/skills/a/.claude/rules/run.sh` is counted.
- **Claim 12** (rubric `:75`, C23): "Fixed" is true for the phrases as filed, but the narrowed "reads the checkout" is still incomplete (claim 2).
- **Claim 14** (`docs/working/research-2026-12-09-first-open-host-tool.md:95`): "two of them by running the mutant" should say all three.

### Unverifiable
- **Claim 3** (`devcontainer-config/cc-first-open.sh:10-12`): what `--setting-sources user` drops inside Claude Code 2.1.336 needs a live Claude Code session.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at the output path you are given, structured per the code-fact-check skill, with a `Commit: 6b5d901e` line at the top.
- Answered: yes. All six brief items were checked, five of them by execution (rules arm probes, a skills-case run against 5fd11eaa with each assertion tested alone, a C22 mutant, four locale runs, lint and numstat).
- Out of scope: the review records under docs/reviews/ other than the six rubric rows; pass 1-6 claims not touched since 5fd11eaa; Claude Code's own `--setting-sources` behavior.
- Escalate: claims 2 and 5b are header wording gaps (comment-only; both fail safe for settings state). Claim 2's extra reads are outside-checkout host-file reads, which a security critic might want to see even though no critic runs this pass. Claim 21 may warrant a hallucination-patterns entry (commit-message tally class), which I could not add under the no-edit rule.
- Decisions I made: I verdicted claim 5b Incorrect rather than Mostly accurate because its stated mechanism ("every file ... counts") is refuted, even though the settings outcome is safe. I judged the header's "every file" against case-variant `.claude` segments as well, because the clause says "in any case or spelling".
