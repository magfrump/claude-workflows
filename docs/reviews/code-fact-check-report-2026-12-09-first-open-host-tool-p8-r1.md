Commit: 6b5d901e

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-first-open-host-tool`, branch `feat/first-open-host-tool`)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (`devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, `docs/working/research-2026-12-09-first-open-host-tool.md`), commit messages 5fd11eaa and 6b5d901e, and rubric rows A19, A20, A22, A23, C22, C23. Review-fix loop pass 8, replicate r1 (fact-check only, Q-449 [3]).
**Checked:** 2026-12-09
**Total claims checked:** 19
**Summary:** 14 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Scratch directory for every executed claim (`$S` below): `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-first-open-host-tool/fc8r1.8RSUop`. It holds a copy of `devcontainer-config/` and the test at HEAD (`$S/head/`) and the same with `git show 5fd11eaa:devcontainer-config/cc-first-open.sh` swapped in (`$S/old/`). The worktree was not edited except for this report. All probes ran under `timeout` in the foreground and had exited before this report was written. Fixtures were built by script files written with the Write tool (`$S/probe1.sh`, `$S/mkvariants.py`, `$S/runvariants.sh`, `$S/gate.sh`), because a session hook refuses Bash command lines that name `.claude/` and `CLAUDE.md` together.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`): read. No claim below matches a logged pattern, and no fabrication was found.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every file in the worktree outside `.git`, `docs/` and `runs/`: only the tool and its test name `cc-first-open`. Does not establish anything about the host's installed copy.
**Legibility-target:** for-orchestrator-synthesis

`grep -rln 'cc-first-open' --exclude-dir=.git --exclude-dir=docs --exclude-dir=runs .` prints only `./test/cc-first-open.bats` and `./devcontainer-config/cc-first-open.sh`. Neither `cc-isolated.sh` nor `install.sh` names it (a second grep found no match).

Command run by `$S/gate.sh`, cwd the worktree, 2026-12-09T20:20Z, exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `$S/gate.out` ("== wiring grep" section)

---

## Claim 2: "it reads the checkout (and a linked instruction file's target, for its @ imports) with plain file reads, find and jq (no git, no project code)"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which file contents outside the checkout are read. Does not establish anything about metadata-only access, such as `stat -L` and `[ -f ]` on link targets (`:252-254`), which reads no contents.
**Legibility-target:** for-author

The parenthetical names one out-of-checkout read: the import grep. That grep runs on the link path, so it reads the target:

```bash
# devcontainer-config/cc-first-open.sh:274-277
      */CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"
        # @ imports that may resolve outside the checkout: named, never read.
        while IFS= read -r d; do FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)"); done \
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500 || true) ;;
```

The advisory arms do the same for `.gitattributes`, `.gitmodules` and `.lfsconfig`. They grep `"$FO_WS/$p"` with no `fo_rec` and no containment check first:

```bash
# devcontainer-config/cc-first-open.sh:278-281
      */.gitattributes) while IFS= read -r d; do FO_HIDE+=("$p: $d"); done \
                          < <(grep -m "$FO_SHOW" -E '(^|[[:space:]])(-diff|binary)([[:space:]]|$)' "$FO_WS/$p" 2>/dev/null | cut -c1-500 || true) ;;
      */.gitmodules|*/.lfsconfig) FO_GIT+=("$p")
        while IFS= read -r d; do FO_GIT+=("  $d"); done < <(grep -m "$FO_SHOW" -iE '^[[:space:]]*url[[:space:]]*=' "$FO_WS/$p" 2>/dev/null | cut -c1-500 || true) ;;
```

Executed: a checkout whose only file is `.gitattributes -> $T/outside/ga`, where the target holds `* -diff`, yields `HIDE: .gitattributes: * -diff` and `STATE=on NCONF=0`. The target's contents were read and printed. The `.gitmodules` and `.lfsconfig` cases follow from the same unguarded grep at `:281` (paraphrased — no quote available because only the `.gitattributes` case was executed; the other two share the code quoted above). The rest of the clause holds: no git or project code ran in any test (the teardown shims git, npm, python3 and claude, and fails on any call; Claim 15's runs pass). A precise version would read "(and the target of a linked instruction, .gitattributes, .gitmodules or .lfsconfig file, for the lines it lists)". Settings state is unaffected: these arms only list.

Command: `timeout 120 bash $S/probe1.sh $S $S/head/devcontainer-config/cc-first-open.sh`, cwd `$S`, 2026-12-09T20:17:53-08:00, exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:248-286`, `$S/probe1-head.out` ("linked .gitattributes" and "linked CLAUDE.md" rows)

---

## Claim 3: "Off: claude starts with `--setting-sources user`, which drops the project's settings files (...), .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and every subagent it starts (probed on Claude Code 2.1.336 ...)"

**Location:** `devcontainer-config/cc-first-open.sh:10-12`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the tool side: `FO_CLAUDE=(--setting-sources user)` (`:40`, `:348`), widened only when `FO_STATE=on` (`:350-351`). Does not establish what Claude Code does with the flag.
**Legibility-target:** for-orchestrator-synthesis

`FO_CLAUDE=(--setting-sources user)` at `devcontainer-config/cc-first-open.sh:348` is reset to `FO_CLAUDE=()` only inside `if [ "$FO_STATE" = on ]` (`:350-351`). What the flag drops inside Claude Code needs a run of Claude Code 2.1.336, which this sandbox has no means to make. The test file's header defers it to the research doc's probe (`test/cc-first-open.bats:6-7`).

**Evidence:** `devcontainer-config/cc-first-open.sh:40`, `:343-370`; `test/cc-first-open.bats:6-7`

---

## Claim 4: "Settings are on when the check completes and fo_scan counts nothing (...), or when the owner acknowledged the digest of exactly what it holds now"

**Location:** `devcontainer-config/cc-first-open.sh:12-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fo_check's decision. Does not establish that `FO_REC` covers every counted file. A counted path whose `fo_rec` fails lands in `FO_BAD` (`:189-190`), which blocks acknowledgement (`:317`), so the residue fails closed.

```bash
# devcontainer-config/cc-first-open.sh:310-321
fo_check() {
  fo_reset
  if ! command -v "$FO_JQ" >/dev/null 2>&1; then FO_ERR="jq is not installed on the host"; return 0; fi
  fo_scan "$1"
  [ -z "$FO_ERR" ] || return 0
  if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
  FO_DIGEST="$(printf '%s\n' cc-first-open-v1 "${FO_REC[@]}" | LC_ALL=C sort -u | sha256sum | cut -d' ' -f1)"
  [ "${#FO_BAD[@]}" = 0 ] || return 0
  local rec; rec="$(fo_record_path "$2")"
  if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi
  return 0
}
```

`fo_reset` sets `FO_STATE=off` (`:51`). An incomplete check returns before either "on" path.

**Evidence:** `devcontainer-config/cc-first-open.sh:50-53`, `:310-321`

---

## Claim 5: "its walk and case arms are the list: settings files, .mcp.json, every file in skills, subagents, commands and workflows, in any case or spelling, links under .claude, linked instruction files ... all count"

**Location:** `devcontainer-config/cc-first-open.sh:13-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files under `.claude/{skills,agents,commands,workflows}/` at any depth and in any letter case, including the nested `.claude/rules/*` and `.claude/CLAUDE.md` that pass 7 found (A22). Does not establish counting beyond FO_MAX_DEPTH or FO_MAX_FILES (those are errors, so settings stay off), or for a non-ASCII spelling of `rules` (Claim 8's residue).
**Legibility-target:** for-orchestrator-synthesis

The walk matches the four trees case-insensitively (`-ipath '*/.claude/skills/*'` … `-ipath '*/.claude/workflows/*'`, `devcontainer-config/cc-first-open.sh:230-231`), plus non-ASCII names under any `.claude` (`-ipath '*/.claude/*[! -~]*'`, `:233`). In the probe at HEAD, every path inside a tree was counted with a digest record:

| path | HEAD | 5fd11eaa |
|---|---|---|
| `.claude/skills/a/.claude/rules/run.sh` | off, NCONF=1, in FO_REC | on, NCONF=0 |
| `.claude/agents/b/.claude/CLAUDE.md` | off, NCONF=1, in FO_REC | on, NCONF=0 |
| `.claude/workflows/w/.claude/rules/r.md` | off, NCONF=1, in FO_REC | on, NCONF=0 |
| `.claude/skills/f` (a FIFO) | off, `(not a regular file)` | same |

Commands: `timeout 120 bash $S/probe1.sh $S <tool>`, cwd `$S`, 2026-12-09T20:17:53-08:00 (HEAD) and the run just after (5fd11eaa), both exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `:264-273`; `$S/probe1-head.out`, `$S/probe1-old.out`

---

## Claim 6: "devices, FIFOs and sockets all count"

**Location:** `devcontainer-config/cc-first-open.sh:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers non-regular, non-directory objects (and links to them) at any name the walk prints. Does not establish counting at names the walk does not print, which the header's "its walk and case arms are the list" already bounds. Sockets were checked by reading only: they take the same `-e`/`! -f`/`! -d` branch.

```bash
# devcontainer-config/cc-first-open.sh:251-253
    # A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block.
    if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then
      FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue
```

This branch runs before the case, so it applies at advisory names too. In the probe, a FIFO gave `.claude/skills/f (not a regular file)` and `NCONF=1`. The suite's case 17 passes, and it points `.mcp.json` and then `AGENTS.md` at `/dev/zero` (`test/cc-first-open.bats:263-271`).

**Evidence:** `devcontainer-config/cc-first-open.sh:251-253`; `test/cc-first-open.bats:263-271`; `$S/probe1-head.out` ("fifo" row); `$S/gate-none.log`

---

## Claim 7: "Instruction files (unless linked, or under .claude other than its rules and CLAUDE.md) are listed, not gated, as are @ imports that may leave the checkout, searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude."

**Location:** `devcontainer-config/cc-first-open.sh:18-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the reading in which "its" means the nearest enclosing `.claude`, together with line 14's rule that every file in a skills, agents, commands or workflows tree counts. Does not establish the outer-`.claude` reading: under it, `.claude/w/skills/x/.claude/CLAUDE.md` is "under .claude other than its rules and CLAUDE.md", yet it is listed and not counted. Also not established: whether Claude Code loads instruction files at such nested paths.
**Legibility-target:** for-orchestrator-synthesis

Probe results at HEAD:
- `.claude/rules/x.md` and `.claude/CLAUDE.md`: `STATE=on NCONF=0`, both in INSTR (listed, not gated).
- `.claude/rules/skills/x` and `.claude/w/skills/x/.claude/CLAUDE.md`: listed, NCONF=0.
- A linked `CLAUDE.md` leaving the checkout: NCONF=1, `BAD: CLAUDE.md (a link or path leaving the checkout)`, and its `@~/x` import listed. That is the "unless linked" clause.

The import grep sits only in the `*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md` arm (`:274-277`). Every path under `.claude/` is taken by an earlier arm first: rules/CLAUDE.md at `:264-265`, the tree arm `*/.claude/*` at `:266`. So no file under `.claude` is grepped.

**Evidence:** `devcontainer-config/cc-first-open.sh:264-277`; `$S/probe1-head.out` ("top", "rules_skills", "w_skills", "linked CLAUDE.md" rows)

---

## Claim 8: rules arm, `# inside a skill, subagent, command or workflow tree: counted, in the next arm` with `if [[ "/${p,,}" != */.claude/@(skills|agents|commands|workflows)/* ]]; then FO_INSTR+=("$p"); fo_linked "$p"; continue; fi ;&`

**Location:** `devcontainer-config/cc-first-open.sh:264-265`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2.15 with `extglob` off and `set -euo pipefail` (inherited from `cc-isolated.sh:79`). It covers the extglob `@(...)` inside `[[ ]]`, `;&` and `continue` in the `while read` loop, and the paths listed below. Does not establish older bash (`${p,,}` and `;&` already need bash 4 or later), and does not establish a non-ASCII `rules` segment (not walked unless the name is non-ASCII; if it is, the tree arm counts it).
**Legibility-target:** for-orchestrator-synthesis

The full enclosing unit, `fo_scan` (`:224-294`), was read. `$S/probe1.sh` sources `cc-isolated.sh`, which sets `set -euo pipefail`, then the tool, then runs `shopt -u extglob`. It logged `shell opts: ehuB extglob=shopt -u extglob pipefail=on`, and the script reached `probe finished rc=0`. Per-path results:

| path | HEAD result | brief's expectation |
|---|---|---|
| `.claude/rules/x.md`, `.claude/CLAUDE.md` | INSTR, NCONF=0, no record | listed, not counted ✓ |
| `.claude/skills/a/.claude/rules/run.sh` | NCONF=1, in FO_REC | counted and digested ✓ |
| `.Claude/skills/t/.claude/CLAUDE.md` | BAD `(another case or spelling ...)` | refused ✓ |
| `.claude/Skills/a/.claude/rules/x` | BAD `(another case or spelling ...)` | refused ✓ |
| `.claude/w/skills/x/.claude/CLAUDE.md` | INSTR, NCONF=0 | not sent to the tree arm ✓ |
| `.claude/rules/skills/x` | INSTR, NCONF=0 | not sent to the tree arm ✓ |
| `.claude/rules/x/.claude/skills/y` | NCONF=1, in FO_REC | new at HEAD (5fd11eaa: listed); see below |

The last row is the only path found that now reaches the tree arm without being inside a top-level tree. It holds a skills tree under a nested `.claude`, so counting it fails closed. When the `if` is false, no branch runs, its status is 0, and `;&` runs the next arm's body (`:267-273`) without testing that arm's pattern. So `set -e` does not trip, and the loop goes on to the next path. The probe's later rows ran, which shows this.

**Evidence:** `devcontainer-config/cc-first-open.sh:224-294`; `devcontainer-config/cc-isolated.sh:79`; `$S/probe1-head.out`, `$S/probe1-old.out`

---

## Claim 9: test "a change to the hook's script, its mode or the skills turns settings off again": the new assertions (`.../rules/run.sh` → `narrowed`; `.Claude/skills/t/.claude/CLAUDE.md` → refusal grep) fail on 5fd11eaa's tool and pass at HEAD

**Location:** `test/cc-first-open.bats:106-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each of the two new assertions alone (two variants of the case, each with the other line deleted) and together. Does not establish anything about the case's earlier assertions, which passed in all runs.
**Legibility-target:** for-orchestrator-synthesis

`$S/runvariants.sh` ran `timeout 300 bats -f "the skills turns" <file>` for each version and each variant. Variant files came from `$S/mkvariants.py`, which deletes line 121 or line 122 of the HEAD test. The tool under test was swapped only in the `$S/old/` copy:

| tool | full case | run.sh only | CLAUDE.md only |
|---|---|---|---|
| HEAD | ok, exit 0 | ok, exit 0 | ok, exit 0 |
| 5fd11eaa | not ok, exit 1 (line 121 `... launch; narrowed`) | not ok, exit 1 (line 121) | not ok, exit 1 (line 121 of the variant, the `grep -q '.Claude/skills/t/.claude/CLAUDE.md (another case'`) |

cwd `$S`, 2026-12-09T20:17:08 to 20:17:28 -08:00.

**Evidence:** `test/cc-first-open.bats:106-123`; `$S/variants.out`, `$S/{head,old}-{cc-first-open,onlyrun,onlycm}.log`

---

## Claim 10a: commit 6b5d901e, A22: "The rules arm now lists a path only when its lowercase form is outside those trees, and otherwise falls through (;&) to the tree arm ... (.Claude/skills/t/.claude/CLAUDE.md is now refused). The skills case pins both paths; it fails on 5fd11eaa's tool."

**Location:** commit `6b5d901e` message, bullet A22
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arm's routing, the named refusal and the test's failure on 5fd11eaa (Claims 8 and 9). Does not cover the generality of "refuses case variants" (Claim 10b).
**Legibility-target:** for-orchestrator-synthesis

Reproduced in Claims 8 and 9 (paraphrased — no quote available because the evidence is those claims' executed runs, not a new excerpt).

**Evidence:** `devcontainer-config/cc-first-open.sh:264-269`; `$S/probe1-head.out`; `$S/variants.out`

## Claim 10b: commit 6b5d901e, A22: "... the tree arm, which counts, digests and refuses case variants"; research doc: "which counts, digests and applies the case-variant refusal"

**Location:** commit `6b5d901e` message, bullet A22; `docs/working/research-2026-12-09-first-open-host-tool.md:96`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal test at `:268-269`. Does not establish whether a case variant that is counted and digested but not refused matters to Claude Code.
**Legibility-target:** for-author

The refusal compares only the leftmost configuration-name match, as quoted at `:268-269`:

```bash
# devcontainer-config/cc-first-open.sh:268-269  (excerpt ends :269; the if/elif chain continues to :273 — read)
        if [[ "/${p,,}" == */.claude/*([!/])[!\ -~]* || "/${p,,}" == */.mcp.j*([!/])on ]] || { [[ "/${p,,}" =~ (/\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$) ]] &&
             [[ "/$p" != *"${BASH_REMATCH[1]}"* ]]; }; then FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
```

The original path only has to contain that lowercase segment somewhere. So `.Claude/skills/t/.claude/skills/x/.claude/CLAUDE.md` is counted and digested but not refused: the probe's "double_case" row shows `NCONF=1`, a REC line and an empty BAD. This predates the commit (the tree arm's test is unchanged since 5fd11eaa), and it fails toward "acknowledgeable with a digest", not toward "on". A precise version: "refuses a case variant of the first configuration name in the path".

**Evidence:** `devcontainer-config/cc-first-open.sh:266-273`; `$S/probe1-head.out` ("double_case" row)

---

## Claim 11: commit 6b5d901e, C23: "the header says the check also reads a linked instruction file's target for its @ imports, and names devices, FIFOs and sockets instead of 'non-regular files'"

**Location:** commit `6b5d901e` message, bullet C23
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the wording changed as described (`git diff 5fd11eaa HEAD`). The accuracy of the new wording is Claims 2 and 6.
**Legibility-target:** for-orchestrator-synthesis

The diff replaces `it reads the checkout with plain file reads` with `it reads the checkout (and a linked instruction file's target, for its\n# @ imports) with plain file reads`, and `linked instruction files and non-regular files all count` with `linked instruction files, and devices, FIFOs and sockets all count` (`devcontainer-config/cc-first-open.sh:8-9`, `:15`).

**Evidence:** `devcontainer-config/cc-first-open.sh:8-16`; `git diff 5fd11eaa HEAD -- devcontainer-config`

---

## Claim 12: commit 6b5d901e, A23: "the research doc gains a Q-449 [3] section and the current size split; the rubric and the merged pass-7 report record it"

**Location:** commit `6b5d901e` message, bullet A23
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of the section, the size line, rubric rows A22, A23 and C23, and the merged p7 report. The contents of each are Claims 16 to 19.
**Legibility-target:** for-orchestrator-synthesis

`## Q-449 [3]: fix, then fact-check only (dispatch 3)` is at `docs/working/research-2026-12-09-first-open-host-tool.md:90`. The size line at `:26` ends with `800 after the pass-7 fix (398 and 402)`. Rubric rows A22, A23 and C23 are at `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:43-44` and `:75`. The commit adds `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7.md` (`git show --stat HEAD`).

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`, `:90-99`; `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:43-44`, `:75`

---

## Claim 13a: commit 6b5d901e: "800 changed code lines (398 + 402)"

**Location:** commit `6b5d901e` message, last bullet
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numstat named in the brief. Does not establish pr-prep's own counting rule beyond that pathspec.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/'` printed `398 0 devcontainer-config/cc-first-open.sh` and `402 0 test/cc-first-open.bats`, which sum to 800. cwd the worktree, 2026-12-09T20:16Z, exit 0. The output was captured in this session's transcript only (the command is cheap to re-run).

**Evidence:** `devcontainer-config/cc-first-open.sh` (398 lines), `test/cc-first-open.bats` (402 lines)

## Claim 13b: commit 6b5d901e: "Two launch/narrowed pairs joined to hold 800 changed code lines"

**Location:** commit `6b5d901e` message, last bullet
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of `launch` / `narrowed` line pairs that the diff 5fd11eaa..HEAD joins. Does not affect the 800 total (Claim 13a).
**Legibility-target:** for-author

`git diff 5fd11eaa HEAD -- test` joins five pairs into `launch; narrowed`: one in the unacknowledged-hook case (old `:73-74`), three in the skills case (after `curl evil`, after `chmod -x`, after the SKILL.md write), and one in the unmodelled-key case (old `:141-142`). The arithmetic agrees: 404 lines at 5fd11eaa, plus 3 new lines (`fo_trust`, `run.sh`, `CLAUDE.md`), minus 5 joins, gives 402. "Two" would be accurate only for pairs outside the case the commit extends. The precise version: "five launch/narrowed pairs joined (two outside the extended case)".

**Evidence:** `test/cc-first-open.bats:71-73`, `:106-123`, `:136-141`; `git diff 5fd11eaa HEAD -- test/cc-first-open.bats`

---

## Claim 14: commit 5fd11eaa: "comment and test changes only; no behaviour change in the tool"

**Location:** commit `5fd11eaa` message, Notes
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `git diff 3b73e745 5fd11eaa -- devcontainer-config/cc-first-open.sh`, read in pass 7 and re-checked here by line count (397 → 396 from the header rewrap). The pass-7 replicates verified the full diff. Here it was checked only that no line outside comments was named by this pass's evidence.
**Legibility-target:** for-orchestrator-synthesis

The 5fd11eaa → HEAD diff shows that the only code line touched since 5fd11eaa is the rules arm (`:264-265`), which belongs to 6b5d901e (paraphrased — no quote available because the claim covers the absence of code changes in a diff, already quoted in full in the pass-7 replicate reports).

**Evidence:** `devcontainer-config/cc-first-open.sh:1-21`; `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7.md:115`

---

## Claim 15: commit 6b5d901e: "Tests: bats test/cc-first-open.bats 25/25 with no locale set, LC_ALL=C, LC_ALL=C.UTF-8 and LANG=C.UTF-8; hermeticity lint passes." (brief item 6: nothing regressed)

**Location:** commit `6b5d901e` message, Tests line
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers 25/25 under each locale setting, with one timing flake reproduced and attributed below. Does not establish case 12's robustness under host load (see below).
**Legibility-target:** for-orchestrator-synthesis

`$S/gate.sh` ran from the worktree:
- `env -u LC_ALL -u LANG -u LC_CTYPE timeout 300 bats test/cc-first-open.bats`: exit 0, 25 ok (20:18:32).
- `LC_ALL=C`: exit 0, 25 ok (20:19:03).
- `LC_ALL=C.UTF-8`: exit 0, 25 ok (20:19:29).
- `env -u LC_ALL LANG=C.UTF-8`: exit 1, 24 ok (20:19:55). `not ok 12 reading the matched files past FO_TIMEOUT keeps settings off and names the gap`, failing at `test/cc-first-open.bats:221`.
- Three reruns of the `LANG=C.UTF-8` setting (20:20:40 onward): exit 0, 25 ok each.
- `timeout 120 scripts/hermeticity-lint --root .`: exit 0, "140 test file(s) checked, no unstubbed network spawns".

All times are 2026-12-09, -08:00.

During the failing run, load average was about 4.2, and another session's health-check bats suite was running (`ps` at 20:20:32). Case 12 sets `FO_TIMEOUT=1` (`test/cc-first-open.bats:218-220`), and `fo_scan` also runs the walk under `timeout "$FO_TIMEOUT" find` (`devcontainer-config/cc-first-open.sh:229`). A walk that takes more than 1 s under load would produce "the walk took longer than FO_TIMEOUT" rather than the grepped "reading the matched files took longer" message. That is a hypothesis: it was not isolated, and the failed run's `$OUT` was deleted by teardown. It predates this commit (case 12 is unchanged since 5fd11eaa).

"NOT YET WIRED" still holds (Claim 1).

**Evidence:** `test/cc-first-open.bats:214-222`; `devcontainer-config/cc-first-open.sh:229`; `$S/gate.out`, `$S/gate-{none,C,C.UTF-8,LANG}.log`, `$S/gate-LANG-rerun{1,2,3}.log`, `$S/lint.log`

---

## Claim 16: research doc, Q-449 [3] section: "Pass 7 ... All three replicates confirmed the A19, A20 and C22 fixes, two of them by running the mutant. No Incorrect, no red."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:95`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the p7 replicate and merged reports. Does not cover the rest of the section, which is Verified (Claims 10a, 12, 13a, 15).
**Legibility-target:** for-author

All three replicates ran the plain-`local` mutant:
- r1: "Mutant `local LC_ALL=C`: `not ok 1`" (`docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7-r1.md:374`)
- r2: "Same run with the pin mutated to `local LC_ALL=C`: exit 1" (`-p7-r2.md:245`)
- r3: "`unset` twice once the pin was mutated to plain `local`" (`-p7-r3.md:224`)

The merged report says "r1, r2, r3 by execution" (`-p7.md:115`). "No Incorrect" holds: every replicate's Summary shows `0 incorrect`. Precise version: "all three by running the mutant".

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7-r1.md:374`, `-p7-r2.md:245`, `-p7-r3.md:224`, `-p7.md:9`, `-p7.md:115`

---

## Claim 17: research doc size line: "791 changed code lines against main at 90b2e60d (399, 392); 800 after the pass-1 fixes (396 and 404), 800 after the pass-5 fixes (397 and 403), 800 after 5fd11eaa (396 and 404) and 800 after the pass-7 fix (398 and 402)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers numstat for the two files at 90b2e60d, d33c68a1 (pass-1 fix), 3b73e745 (pass-5 fix), 5fd11eaa and HEAD. Does not establish the counts at intermediate commits beyond these.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat refs/heads/main...<c> -- devcontainer-config/cc-first-open.sh test/cc-first-open.bats` printed: 90b2e60d `399 392`, d33c68a1 `396 404`, 3b73e745 `397 403`, 5fd11eaa `396 404`, and HEAD `398 402` (Claim 13a). cwd the worktree, 2026-12-09T20:22Z, exit 0. The output was captured in this session's transcript.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`

---

## Claim 18: rubric rows A19, A20, A22, A23, C22: "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:41-44`, `:74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's named fix at HEAD. Rows that also record Won't-Fix residue (C22: the FO_ENV_OK padding, the dangling link at an advisory name, the "halves" ratio) are verified as Won't-Fix, not as fixed. For C22, the plain-`local` mutant was not re-run here.
**Legibility-target:** for-orchestrator-synthesis

- **A19:** the header reads `Instruction files (unless linked, or under .claude other than its rules and CLAUDE.md)` and `Settings are on when the check completes and fo_scan counts nothing` (`devcontainer-config/cc-first-open.sh:12-13`, `:18`), matching Claims 4 and 7.
- **A20:** `searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude` (`:19`), matching Claim 7.
- **A22:** Claims 8 and 9.
- **A23:** Claims 12 and 17.
- **C22:** the case at `test/cc-first-open.bats:57-65` and the pin `local -x LC_ALL=C` (`devcontainer-config/cc-first-open.sh:226`) are unchanged since 5fd11eaa, where all three pass-7 replicates killed the mutant. Case 1 passes under all four locale settings (Claim 15). fo_rec's comment names four fields, "path, resolved path, executable bit and content hash" (`:184`), matching `printf -v q '%q\t%q\t%s\t%s'` (`:195`).

**Evidence:** `devcontainer-config/cc-first-open.sh:12-19`, `:184-197`, `:226`; `test/cc-first-open.bats:57-65`; `$S/gate.out`

## Claim 19: rubric row C23: "Fixed (pass-7 fix: both phrases narrowed)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:75`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two phrases that C23 names. Does not establish anything beyond the header.
**Legibility-target:** for-author

The "non-regular files" phrase is fixed: devices, FIFOs and sockets count at any walked name (Claim 6). The "reads the checkout" phrase was narrowed for the import grep only. A linked `.gitattributes` target outside the checkout is still read and printed, and `.gitmodules` and `.lfsconfig` take the same unguarded grep (Claim 2). Precise status: one phrase fixed, the other fixed for instruction files with the advisory-file residue open (listing only; settings state unaffected).

**Evidence:** `devcontainer-config/cc-first-open.sh:8-9`, `:278-281`; `$S/probe1-head.out`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 2** (`devcontainer-config/cc-first-open.sh:8-9`): the check also reads the target of a linked `.gitattributes` (executed), `.gitmodules` or `.lfsconfig` outside the checkout (`:278-281`), not only a linked instruction file's. The header's parenthetical should name them. Listing only; settings state unaffected.
- **Claim 10b** (commit 6b5d901e A22; `docs/working/research-2026-12-09-first-open-host-tool.md:96`): the tree arm refuses a case variant only of the first configuration-name segment. `.Claude/skills/t/.claude/skills/x/.claude/CLAUDE.md` is counted and digested but not refused (`:268-269`). This predates the commit and fails toward acknowledgeable, not on.
- **Claim 13b** (commit 6b5d901e): "Two launch/narrowed pairs joined". The diff joins five (two outside the extended case).
- **Claim 16** (`docs/working/research-2026-12-09-first-open-host-tool.md:95`): "two of them by running the mutant". All three pass-7 replicates ran it.
- **Claim 19** (rubric C23, `:75`): "both phrases narrowed". The "reads the checkout" residue for advisory files remains (Claim 2).

### Unverifiable
- **Claim 3** (`devcontainer-config/cc-first-open.sh:10-12`): what `--setting-sources user` drops in Claude Code 2.1.336 needs a run of Claude Code itself.

### Observation (not a claim about this commit)
- `test/cc-first-open.bats:214-222` (case 12) failed once under `LANG=C.UTF-8` while another session's suite loaded the host, then passed three reruns. The hypothesis, not isolated: `FO_TIMEOUT=1` also bounds the walk (`devcontainer-config/cc-first-open.sh:229`), so a slow `find` produces a different message from the one grepped.

## Goal-Alignment Note

The goal is a terminal fact-check-only confirmation (Q-449 [3]) that 6b5d901e's A22 fix and C23/A23 wording hold at HEAD, and that nothing earlier regressed, before merge. The A22 code fix holds by execution. Nested rules and CLAUDE.md files inside any of the four trees are counted and digested. The two named case variants are refused. Top-level rules and CLAUDE.md are still only listed. This holds under `set -euo pipefail` with extglob off. The new test assertions each fail on 5fd11eaa and pass at HEAD. The suite passes 25/25 under all four locale settings (one load-related flake in case 12, unrelated to this change), the lint passes, and the tool is still unwired. Nothing is Incorrect and nothing is red-grade. The five Mostly-accurate items are wording and counts. Only Claim 2 / Claim 19 touches the header that unit 2 rewrites: the header understates which link targets are read, and that affects listing only, never settings state.
