Commit: bee9faa8
Fact-check runs: 1 (replicate 2 of k=3, final confirming pass)
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (feat/first-open-host-tool)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (cc-first-open.sh, test/cc-first-open.bats, docs/failure-patterns.md, both research docs), plus `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md` and the branch's commit messages (`git log refs/heads/main..HEAD --no-merges`)
**Checked:** 2026-12-09
**Total claims checked:** 31
**Summary:** 23 verified, 5 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Execution provenance. Every command ran under `timeout`, with cwd `/workspace/.worktrees/wt-2026-12-09-first-open-host-tool` unless noted. Probe scripts and captured output are in `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f2fc2/` (written `F2/` below). Each probe makes its own temp dir under `F2/`, sources `devcontainer-config/cc-isolated.sh` and then the tool, and removes the temp dir afterwards.

- **E1** `LC_ALL=C timeout 600 bats test/cc-first-open.bats` and the same with `LC_ALL=C.UTF-8`. Started 2026-12-09T23:12:35Z. Exit 0 both times, 25/25 ok. Output: `F2/bats-C.txt`, `F2/bats-UTF8.txt`.
- **E2** `LC_ALL={C,C.UTF-8} timeout 60 bash F2/probe.sh <repo> <case>` for 22 fixture cases. Started (`F2/probe-ts.txt`). Every run exited 0. Output: `F2/probe-out.txt`.
- **E3** `timeout 60 bash F2/probe-cmd.sh <repo>` calls `fo_cmd` and `fo_prog` directly on 29 commands. Exit 0. Output: `F2/probe-cmd-out.txt`.
- **E4** `LC_ALL={C,C.UTF-8} timeout 300 bash F2/scan-owner.sh <repo> /workspace` is a read-only `fo_check` of the owner's checkout, with its record dir in a temp dir. Exit 0 both times. Output: `F2/scan-owner-out.txt`.
- **E5** Runs `git archive 4d48214a devcontainer-config test/cc-first-open.bats` into `F2/at4d`, then `timeout 600 bats test/cc-first-open.bats` with cwd `F2/at4d`. Exit 1. Output: `F2/bats-at-4d48214a.txt`.
- **E6** Mutation runs: one commit's tests against an older commit's tool. Each copies HEAD's `devcontainer-config` and swaps in the old `cc-first-open.sh`, with cwd `F2/mut-*`, run under `LC_ALL=C.UTF-8 timeout 600 bats`. Outputs:
  - tests@bee9faa8 on tool@ce4da075: `F2/bats-tests-bee9faa8-tool-ce4da075.txt`
  - tests@ce4da075 on tool@d5079cdb: `F2/bats-tests-ce4da075-tool-d5079cdb.txt`
  - tests@d33c68a1 on tool@90b2e60d: `F2/bats-tests-d33c68a1-tool-90b2e60d.txt`
- **E7** Static `git` measurements. The tool and test line counts and `@test` counts come from `git show <c>:<path> | wc -l`, at facc8648, 4d48214a, 90b2e60d, d33c68a1, eb704fa3, ce4da075 and bee9faa8. The changed-code-line counts come from `git diff --numstat refs/heads/main...<c> -- . ':!docs'`. Also run: `git diff --numstat 22e0d3bb facc8648 -- <path>`. Results are quoted inline.

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The closest prior class is "a specific measured value quoted from an artifact set that does not contain it" (test tallies). Every tally and size on this branch was re-measured and matched.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it"

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every non-doc file in the worktree, including main's `cc-isolated.sh`, `install.sh`, `cc-verify.sh` and the hooks; does not cover the tests, since `test/cc-first-open.bats` sources the tool, which the header implicitly excludes.
**Legibility-target:** for-orchestrator-synthesis

`grep -rln 'cc-first-open\|fo_launch\|fo_trust\|FO_CLAUDE' . --exclude-dir=.git --exclude-dir=docs` returns only `test/cc-first-open.bats` and the tool itself. The launcher sources only the scan:

```bash
# devcontainer-config/cc-isolated.sh:748-750
if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh)"; then
  # shellcheck source=cc-exit-scan.sh
  source "$CC_ISOLATED_DIR/cc-exit-scan.sh"
```
(excerpt ends :750; the if/else continues to :753 — read; the else only sets HOST_TOOLS_ERR)

`install.sh:121` `PAYLOAD=(... cc-verify.sh link-claude-home.sh egress claude-home)` has no `cc-first-open.sh`. `host_tool_files()` at `cc-isolated.sh:212-217` lists four tools without it. `hooks/live-verify-gate.sh:124` `host_tools=` omits it.

**Evidence:** `devcontainer-config/cc-isolated.sh:212-217`, `devcontainer-config/cc-isolated.sh:748-753`, `devcontainer-config/install.sh:121`, `hooks/live-verify-gate.sh:124`, `test/cc-first-open.bats:21-24`

---

## Claim 2: "Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5, research-2026-12-04-first-open-check-build.md" / "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:6`, `devcontainer-config/cc-first-open.sh:47`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both docs exist with a §5, and that the two functions are defined where named and are the only outside functions the tests need; does not establish that no other outside symbol (`config_dir` via `projects_dir`) is required, though it comes with `cc-isolated.sh`.
**Legibility-target:** for-orchestrator-synthesis

Both files exist. `research-2026-12-03-foreign-repo-first-open-check.md:67` is `## 5. The check, as one unit`. `cc-exit-scan.sh:1069` is `scan_vis() {` and `cc-isolated.sh:85` is `projects_dir() {`. E1 shows that sourcing `cc-isolated.sh` and then the tool is enough for 25/25. E5 shows that without the tool sourced every case fails.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069-1071`, `devcontainer-config/cc-isolated.sh:85-87`, `docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67`, F2/bats-C.txt

---

## Claim 3: "Off: claude starts with `--setting-sources user`, which drops the project's settings files (...), .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and in every subagent it starts (probed on Claude Code 2.1.336 ...)"

**Location:** `devcontainer-config/cc-first-open.sh:10-13`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the tool sets `FO_CLAUDE=(--setting-sources user)` when settings are off; does not establish what Claude Code does with the flag.
**Legibility-target:** for-orchestrator-synthesis

The tool's side holds: `cc-first-open.sh:374` sets `FO_CLAUDE=(--setting-sources user)` and only `:377` clears it. The flag's effect is a property of Claude Code. Checking it needs a logged-in Claude Code run, like the probe recorded in research doc §1. That run was not repeated here.

**Evidence:** `devcontainer-config/cc-first-open.sh:67`, `devcontainer-config/cc-first-open.sh:373-381`, `docs/working/research-2026-12-04-first-open-check-build.md:20-33`

---

## Claim 4a: "Settings are on when the walk counts nothing (in any spelling: .mcp.json, or a file under .claude but its rules and CLAUDE.md; ...)" — that every file under `.claude` except rules and CLAUDE.md is counted

**Location:** `devcontainer-config/cc-first-open.sh:14-16`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which plain files under `.claude/` the walk counts, under LC_ALL=C and C.UTF-8. It does not judge whether leaving those files uncounted is safe; the pre-mortem §4 item 4 records it as a residual.
**Legibility-target:** for-author

The walk takes a file under `.claude/` only by these names:

```bash
# devcontainer-config/cc-first-open.sh:257-260
      \( -ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*' \
         -o -ipath '*/.claude/agents/*' -o -ipath '*/.claude/commands/*' -o -ipath '*/.claude/workflows/*' \
         -o -path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md' -o \( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \) \
         -o -iname '.mcp.j*on' -o -ipath '*/.claude/*[! -~]*' -o -name CLAUDE.md ...
```
(excerpt ends :260; the find expression continues to :262 — read; the rest adds only non-.claude names and the type filter)

It also takes settings files, skills, agents, commands and workflows in any case, links, and non-ASCII paths. It does not take an ordinary ASCII file elsewhere under `.claude/`. E2 confirms this for each fixture below, under both locales: each one alone gave `state=on nconf=0`.
- `.claude/hooks/x.sh`
- `.claude/foo.txt`
- `.claude/settings.jsonc`
- `.claude/output-styles/s.md`
- `.claude/w/src/a.txt`, an ASCII file in a worktree under `.claude`

The commit before (d2810872) had the accurate list: "a settings file, .mcp.json, skill, subagent, command, workflow, link under .claude, another spelling of one, or a file that is not regular". The printed "on" line at `:379` still lists the narrow set correctly (Claim 14). The precise header would read: ".mcp.json, or a settings file, skill, subagent, command, workflow, link or non-ASCII path under .claude, in any spelling".

**Evidence:** `devcontainer-config/cc-first-open.sh:14-16`, `devcontainer-config/cc-first-open.sh:256-262`, `devcontainer-config/cc-first-open.sh:283-311`, `git show d2810872:devcontainer-config/cc-first-open.sh` lines 15-17, F2/probe-out.txt (cases hooks-only, other-file, keybindings, output-style, wt-file-plain)

---

## Claim 4b: the rest of the same list — ".mcp.json" in any spelling, "a linked instruction file", "a file that is not regular" — covers every FO_NCONF increment

**Location:** `devcontainer-config/cc-first-open.sh:14-16`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five `FO_NCONF` increments (`:244`, `:280`, `:285`, `:293`, `:310`) and their reachability from the walk; does not cover spellings that only a filesystem's own fold could produce beyond U+017F and U+212A (not testable here).
**Legibility-target:** for-orchestrator-synthesis

The increments:
- `:244` is `fo_linked` (a linked instruction file).
- `:280` is a walked path that `-e` and is neither `-f` nor `-d` (a not-regular file).
- `:285` is the exact settings/`.mcp.json` arm.
- `:293` is the generic `.claude` arm.
- `:310` is the fall-through:

```bash
# devcontainer-config/cc-first-open.sh:310
      *) FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (matched by the walk, not modelled: another case of a configuration name?)") ;;
```

Paraphrased (no quote available, because this concerns which walked names miss every earlier case arm): only case or Unicode variants of `.claude` and `.mcp.json` reach the fall-through, because every other walked name has an exact arm. E2 shows the probes:
- `.MCP.json`, `.mcp.jſon` and a `.CLAUDE` link: counted and refused.
- A FIFO `CLAUDE.md`: counted as "not a regular file".
- `.claude/rules/r.md`: listed, not counted.
- `.claude/Rules/r.md`: not walked.

All gave the same result under both locales.

**Evidence:** `devcontainer-config/cc-first-open.sh:242-245`, `devcontainer-config/cc-first-open.sh:279-310`, F2/probe-out.txt

---

## Claim 5: "instruction files and their @ imports are listed, not gated"

**Location:** `devcontainer-config/cc-first-open.sh:18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which imports reach FO_INSTR; does not establish anything about imports Claude Code resolves.
**Legibility-target:** for-author

Only imports that may leave the checkout are listed, and at most FO_SHOW of them per file:

```bash
# devcontainer-config/cc-first-open.sh:301-303
        # @ imports that may resolve outside the checkout: named, never read.
        while IFS= read -r d; do FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)"); done \
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500 || true) ;;
```

An in-checkout import such as `@docs/x.md` is not listed. A linked instruction file is gated, through `fo_linked`; the header names that case separately at `:16`. The precise version: "instruction files, and their @ imports that may leave the checkout (up to FO_SHOW each), are listed, not gated, unless the file is a link".

**Evidence:** `devcontainer-config/cc-first-open.sh:300-303`, `devcontainer-config/cc-first-open.sh:242-245`

---

## Claim 6: "FO_MAX_READ ... size of any checkout file the check reads"; "FO_TIMEOUT ... seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:52-54`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every read of a checkout file during `fo_check` (walked files at `:281`, named scripts and links through `fo_rec`'s `:218`), and the deadline checks at `:193`, `:277`, `:314` and `:319`; does not establish that a single read stops partway: the cap is checked before each read, and no individual jq, grep or sha256sum call is interrupted.
**Legibility-target:** for-orchestrator-synthesis

Size gates:
- `:281` checks every walked regular file: `[ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]`, then `FO_ERR=...; break`.
- `:218` checks every `fo_rec` target: `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR=...; return 1; }`.
- The FO_INSTALL loop at `:315-318` only tests `-e` and reads nothing.

Both walks run under `timeout "$FO_TIMEOUT"` (`:256`, `:265`). `FO_END=$((SECONDS + FO_TIMEOUT))` is set at `:274`, after the walks. `fo_due` is called per file (`:277`), per record (`:193`) and per named script (`:314`). `fo_screen`'s `jq .` at `:364` makes no such check. In E1, cases 12, 13 and 15 pass under both locales.

**Evidence:** `devcontainer-config/cc-first-open.sh:52-54`, `devcontainer-config/cc-first-open.sh:193`, `devcontainer-config/cc-first-open.sh:218`, `devcontainer-config/cc-first-open.sh:256-319`, `devcontainer-config/cc-first-open.sh:362-366`, F2/bats-C.txt, F2/bats-UTF8.txt

---

## Claim 7: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none)" and the reason "(not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)"

**Location:** `devcontainer-config/cc-first-open.sh:100-102`, `devcontainer-config/cc-first-open.sh:108`, `devcontainer-config/cc-first-open.sh:141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_prog` (both branches) and every path in `fo_cmd` that prints this reason; does not establish what Claude Code itself does with `node inspect`.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:105-110
  if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :
  elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :
  else
    FO_BAD+=("$label: $shown (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)")
    return 0
  fi
```
(excerpt ends :110; fo_prog continues to :113 — read; it records FO_RUN and FO_NAMED)

E3 results:
- `node tools/x.js` and `./run.py` are accepted.
- `node inspect tools/x.js`, `node x.js` and `run.py` are refused with this reason.
- Through `fo_cmd`, these are refused with the same reason: `/workspace/missing.py` (missing file), `/workspace/d` and `"$CLAUDE_PROJECT_DIR"/d` (directories), `node -e 1`, `npx ./x.js`, and `node --inspect "$CLAUDE_PROJECT_DIR"/tools/x.js`.

In each case the reason is literally true: the word in question is not an in-checkout regular file reached by the rule.

**Evidence:** `devcontainer-config/cc-first-open.sh:86-113`, `devcontainer-config/cc-first-open.sh:138-142`, F2/probe-cmd-out.txt

---

## Claim 8: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled ... A literal @ is refused before @R stands in ..., and so is a first word holding ="

**Location:** `devcontainer-config/cc-first-open.sh:116-120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three substitutions at `:124` and the word checks at `:125-134`, on the spellings probed; does not establish that `$CLAUDE_PROJECT_DIRX`-style prefixes are refused with an apt reason. They are refused, but with the allowlist reason.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:123-127
  if [[ "$c" == *@* ]]; then FO_BAD+=("$2: $3 (an @ the check does not model)"); return 0; fi
  c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"
  if [[ "$c" == *[$'\n\r\t']* ]]; then FO_BAD+=("$2: $3 (spans lines)"); return 0; fi
  read -ra w <<< "$c"
  if [[ "${w[0]:-}" == *=* ]]; then FO_BAD+=("$2: $3 (a leading assignment)"); return 0; fi
```
(excerpt ends :127; fo_cmd continues to :143 — read)

E3 results:
- Accepted: `"$CLAUDE_PROJECT_DIR"/run.py`, `${CLAUDE_PROJECT_DIR}/run.py`, `$CLAUDE_PROJECT_DIR/run.py`, `"${CLAUDE_PROJECT_DIR}/run.py"` and `"$CLAUDE_PROJECT_DIR/run.py"`.
- `"${CLAUDE_PROJECT_DIR}"/run.py` gets "shell syntax the check does not model".
- `X=1 ./run.py` gets "a leading assignment".

The `=` test runs after the substitution, so "so is" reads as "is also refused", which holds.

**Evidence:** `devcontainer-config/cc-first-open.sh:116-143`, F2/probe-cmd-out.txt

---

## Claim 9: the anchoring condition — "a relative path follows the session's current directory; anchor it" goes to a relative path or an interpreter's script, the rest get the allowlist reason (also research doc and rubric A6: "only a path with a slash, or an interpreter's script, gets it")

**Location:** `devcontainer-config/cc-first-open.sh:136-141`; `docs/working/research-2026-12-09-first-open-host-tool.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which unanchored words reach each reason; does not establish Claude Code's hook working directory, a claim about the product that comments `:136-137` make and that was not run here.
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:138-141
  t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"
  if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then
    if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* && ( "$t" == */* || "$t" != "${out[0]}" ) ]]; then FO_BAD+=("$2: $3 (a relative path follows the session's current directory; anchor it at \"\$CLAUDE_PROJECT_DIR\")")
    else FO_BAD+=("$2: $3 (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)"); fi; return 0; fi
```
(excerpt ends :141; fo_cmd continues to :143 — read; it calls fo_prog)

The "interpreter's script" is whatever word follows the interpreter. When that word is a subcommand or a `+` option, it still gets the anchoring advice, though it is not a path. E3 showed:
- `node inspect "$CLAUDE_PROJECT_DIR"/tools/x.js` and `node inspect x.js` print "a relative path follows the session's current directory; anchor it". The word is `inspect`, which `fo_prog`'s comment says "names none". The script is already anchored.
- `bash +x` prints the same advice.

`python3 run.py`, `./run.py` and `sh run.py` get the anchoring reason, which is apt. `run.py`, `node -e 1`, `npx ./x.js` and `/workspace/missing.py` get the allowlist reason. This is the A6 residual class (anchoring advice where anchoring cannot help) on a narrower input. The precise version would read: "the anchoring reason goes to a relative path or an interpreter's first argument, when that argument does not start with `-`".

**Evidence:** `devcontainer-config/cc-first-open.sh:136-142`, `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md` row A6, F2/probe-cmd-out.txt

---

## Claim 10: "fo_due: true, with FO_ERR set, once the check has failed or the reads are past FO_END" and "fo_due || true  # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:247-248`, `devcontainer-config/cc-first-open.sh:319`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the final call's effect on FO_ERR and the per-loop breaks; does not establish sub-second precision. `SECONDS` is whole seconds and the test is `-le`, so an overrun of less than about one second can go unreported.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:248
fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)}"; [ -n "$FO_ERR" ]; }
```

`:319` runs after the last walked file, the last `fo_jq` record and the last named script (`:314`), so an overrun in any of them sets FO_ERR. `fo_check:340` then returns with state off. E1 case 12 passes under both locales; its second half covers "the only file: a final check sees the overrun". E6 shows that case 12 fails against 90b2e60d's tool, which lacked `:319`.

**Evidence:** `devcontainer-config/cc-first-open.sh:248`, `devcontainer-config/cc-first-open.sh:314-319`, `devcontainer-config/cc-first-open.sh:339-341`, F2/bats-C.txt, F2/bats-tests-d33c68a1-tool-90b2e60d.txt

---

## Claim 11: the case and spelling rules — the walk takes names in any case, `.mcp.j*on` and non-ASCII paths under `.claude/`; the generic arm refuses "another case or spelling of a configuration name, or a non-ASCII name where one stands", only at the segment right after a `.claude/`; exact names, links under `.claude/` and files inside a worktree under `.claude/` stay acknowledgeable

**Location:** `devcontainer-config/cc-first-open.sh:256-262`, `devcontainer-config/cc-first-open.sh:292-299`; test `test/cc-first-open.bats:241-247`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 22 fixtures under LC_ALL=C and C.UTF-8. It does not cover the known residual (only the leftmost lowercase match is tested, which is recorded), nor files under `.claude` with names that are not valid UTF-8 under C.UTF-8. A worktree's advisory names and a `.devcontainer` directory are still counted or refused (C15, recorded).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:292-295
      */.claude/skills/*|*/.claude/agents/*|*/.claude/commands/*|*/.claude/workflows/*|*/.claude|*/.claude/*)
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue
        if [[ "/$p" == */.claude/*([!/])[!\ -~]* ]] || { [[ "/${p,,}" =~ (/\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$) ]] &&
             [[ "/$p" != *"${BASH_REMATCH[1]}"* ]]; }; then FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
```
(excerpt ends :295; the arm continues to :299 — read: workflows listed as runs, front matter, shell lines)

E2 results, the same under both locales:
- Refused by the generic arm: `.claude/Skills/...`, `.claude/Settings.Local.json`, `.claude/café/x.md` (non-ASCII first segment), `.claude/w/.claude/ſkills/...`, `.claude/w/.claude/Settings.json` and `.claude/w/sub/.MCP.json`.
- Refused by the fall-through: `.mcp.jſon`, `.MCP.json` and a `.CLAUDE` link.
- Counted and not refused: `.claude/skills/s/SKILL.md` (exact), a link `.claude/l.sh`, `.claude/w/docs/café.md` (a worktree's own non-ASCII file) and `.claude/skills/.git/x.md`.

`.git/.claude/settings.json` is pruned, so it is not walked. E1 case 14 passes under both locales.

**Evidence:** `devcontainer-config/cc-first-open.sh:256-262`, `devcontainer-config/cc-first-open.sh:283-311`, `test/cc-first-open.bats:241-247`, F2/probe-out.txt, F2/bats-C.txt, F2/bats-UTF8.txt

---

## Claim 12: A2 caps — "at most FO_SHOW matches per file are kept, each cut to 500 bytes"

**Location:** `devcontainer-config/cc-first-open.sh:302-307`; `docs/working/research-2026-12-09-first-open-host-tool.md:44`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three per-match loops (imports, `.gitattributes`, `.gitmodules`/`.lfsconfig`); does not establish a bound on grep's own scan time over a large file (C14, recorded), and `cut -c` is byte-based in GNU coreutils.
**Legibility-target:** for-orchestrator-synthesis

The imports loop pipes through `head -n "$FO_SHOW" | cut -c1-500` (`:303`). `.gitattributes` uses `grep -m "$FO_SHOW" ... | cut -c1-500` (`:305`), and `.gitmodules`/`.lfsconfig` use `grep -m "$FO_SHOW" -iE ... | cut -c1-500` (`:307`). E1 case 25 passes. Its assertions are `[ "${#FO_INSTR[@]}" -eq 24 ]` and `[ "${#FO_HIDE[@]}" -eq 20 ]`, plus `-le 520` on a 900-byte match. E6 shows that case 25 fails against 90b2e60d's tool.

**Evidence:** `devcontainer-config/cc-first-open.sh:300-307`, `test/cc-first-open.bats:400-402`, F2/bats-tests-d33c68a1-tool-90b2e60d.txt

---

## Claim 13: present-tense caller comments — "fo_launch WS PID: called by the launch action before the container starts", "FO_CLAUDE is read by cc-isolated.sh", fo_trust "the launcher calls this left of `||`"

**Location:** `devcontainer-config/cc-first-open.sh:369-372`, `devcontainer-config/cc-first-open.sh:417`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main and this branch; does not establish the second unit's wiring, which facc8648 shows doing exactly this (Claim 18).
**Legibility-target:** for-author

Paraphrased (no quote available, because this claim is about the absence of callers; the grep in Claim 1 found none): no launch action calls `fo_launch`, no code reads `FO_CLAUDE`, and no launcher calls `fo_trust` on main or this branch. The file's own header (`:3`, "NOT YET WIRED") supplies the missing qualifier, and facc8648's `cc-isolated.sh` does all three (Claim 18). This is rubric A5, acknowledged, with §9 listing the re-check (research `:173`). It is not re-raised as new. The precise wording would be "will be called" until the second unit lands.

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `devcontainer-config/cc-first-open.sh:369-372`, `devcontainer-config/cc-first-open.sh:417`, `docs/working/research-2026-12-04-first-open-check-build.md:173`

---

## Claim 14: "Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude)."

**Location:** `devcontainer-config/cc-first-open.sh:379`; test `test/cc-first-open.bats:59-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that whenever this line prints (FO_NCONF=0, no FO_ERR), none of the named kinds exists in a walked position; does not establish anything about paths under a pruned `.git` outside `.claude`, or at a depth past FO_MAX_DEPTH (that case is an error, not "on").
**Legibility-target:** for-orchestrator-synthesis

The line prints only in the `FO_DIGEST` empty branch of `FO_STATE=on`, and `fo_check:341` reaches that branch only when `FO_NCONF = 0`. Every settings file, `.mcp.json`, skill, agent, command, workflow or link under `.claude` that is walked increments FO_NCONF (Claim 4b). E2 shows `state=on` only for fixtures holding none of these. E1 case 1 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:341`, `devcontainer-config/cc-first-open.sh:376-380`, F2/probe-out.txt

---

## Claim 15: "Each step checked" (fo_trust's write sequence)

**Location:** `devcontainer-config/cc-first-open.sh:417-421`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mkdir, mktemp, printf and mv inside one `if ! { ... && ... }`; does not cover the caller half of the sentence (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:418-421
  if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp "$(projects_dir)/.first-open.XXXXXX")" \
         && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then
    [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write $(fo_vis "$rec"). Nothing recorded." >&2; return 1
  fi
```

E1 case 17 calls it left of `||` with `projects_dir` set to mode 555, and passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:400-424`, `test/cc-first-open.bats:277-290`, F2/bats-C.txt

---

## Claim 16: "`devcontainer-config/cc-isolated.sh` (+19 / -8 against its merge base after the pass-3 fixes)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numstat at facc8648 against 22e0d3bb; does not establish line-level content beyond Claim 18.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh` returns `19	8`. `git merge-base facc8648 refs/heads/main` is `22e0d3bb`.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:65`, `devcontainer-config/cc-isolated.sh` (E7)

---

## Claim 17: §9 "Inert on main" — nothing sources or runs it, PAYLOAD does not ship it, the bless does not hash it, no `claude` gets `FO_CLAUDE`; tests source `cc-isolated.sh` then the tool; cases otherwise as at facc8648 except the device-link `bash -c`

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:161`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's launcher, install, bless lists and the test diff facc8648..90b2e60d; does not cover the later review-loop test changes, which the paragraph hands off to the 12-09 doc.
**Legibility-target:** for-orchestrator-synthesis

`enforcement_files()` (`cc-isolated.sh:141-163`) and `host_tool_files()` (`:212-217`) both omit the tool, so the bless hashes neither. `git diff facc8648 90b2e60d -- test/cc-first-open.bats` shows three changes: the header, two `source` lines in setup, and `&& source "$1/cc-first-open.sh"` in the device-link case's `bash -c`. Nothing else changed.

**Evidence:** `devcontainer-config/cc-isolated.sh:141-163`, `devcontainer-config/cc-isolated.sh:212-217`, `devcontainer-config/install.sh:121`, `test/cc-first-open.bats:21-24`, `test/cc-first-open.bats:268`

---

## Claim 18: §9 "What the second unit wires" — item by item against `git diff 22e0d3bb facc8648 -- <path>`

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-172`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every item named for `cc-isolated.sh`, `install.sh`, the hook, the three test files and the guide's refusal row; does not re-verify the guide section's prose.
**Legibility-target:** for-orchestrator-synthesis

The `cc-isolated.sh` diff holds every listed change:
- `echo "cc-first-open.sh"` in `host_tool_files()`.
- `cc-first-open.sh` added to both `verify_host_tools` calls: `lerr=` in `--list` and the launch-time check.
- `source "$CC_ISOLATED_DIR/cc-first-open.sh"` after the scan.
- Usage lines and `--trust-config) ... action="trust"`, with `fo_trust "$ws" "$pid" "$fo_digest" || trc=$?`.
- `fo_launch "$ws" "$pid"` before `devcontainer up`.
- `claude "${FO_CLAUDE[@]}"` on the exec.
- "refusing to launch, probe, register or acknowledge".
- `compgen -G "$pd/*.profile"`.

Elsewhere:
- `install.sh` (1/1) adds the tool to PAYLOAD.
- The hook (3/3) changes `host_tools` and its header list.
- `test/cc-verify.bats` and `test/install-host.bats` change one line each.
- `test/cc-isolated-functions.bats` (+45/-7) has the stub in setup, the host-list pins, `--list`, the no-configuration launch and the narrowed launch. `grep -c trust-config` on it at facc8648 is 0, which matches "facc8648 adds no `--trust-config` case".
- The guide changes its refusal row to name `cc-first-open.sh`.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:165-172`, E7 (git diff output quoted in session), `git show facc8648:test/cc-isolated-functions.bats`

---

## Claim 19: "`devcontainer-config/cc-first-open.sh` itself, which facc8648's diff does not touch"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:173`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the literal diff named in the bullet list's lead-in; does not dispute the intended point, which is that facc8648 holds no header revert or wired-tense check.
**Legibility-target:** for-author

The section's own yardstick, `git diff --numstat 22e0d3bb facc8648 -- devcontainer-config/cc-first-open.sh`, returns `398	0`: facc8648's diff creates the file. What it does not hold is the second unit's edits: the header lines this branch added are absent at facc8648. The precise wording would be "which facc8648's diff adds in its pre-split form, so the edits below are new".

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:166`, `docs/working/research-2026-12-04-first-open-check-build.md:173`, E7

---

## Claim 20: 12-09 research bullets — the tool (398) and tests (388) at facc8648; main has not touched the hook since 22e0d3bb; "all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`)"; `test/hooks/live-verify-gate.bats:396` pins the regex

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:12-14`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the failure split at 4d48214a; does not establish the "both directions" half beyond reading the test at :396 and the per-entry test it references.
**Legibility-target:** for-orchestrator-synthesis

At facc8648, `wc -l` gives 398 and 388, with 24 `@test`. `git log 22e0d3bb..refs/heads/main -- hooks/live-verify-gate.sh` is empty. E5 ran 4d48214a's tests against main's launcher: 24 `not ok` and 23 `fo_launch: command not found`. Case 2 failed at ``[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]' failed``. `test/hooks/live-verify-gate.bats:396` reads `@test "the hook's host_tools regex names exactly host_tool_files, no more" {`.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:12-14`, `test/hooks/live-verify-gate.bats:396-400`, F2/bats-at-4d48214a.txt

---

## Claim 21: "24 pass at 90b2e60d; 25 after the pass-1 fixes and after the final-pass fixes"; "791 changed code lines against main at 90b2e60d (`cc-first-open.sh` 399, `test/cc-first-open.bats` 392); 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:25-26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line and case counts at each commit, and 25 passing at HEAD; does not re-run the 24-pass claim at 90b2e60d, which was counted, not run.
**Legibility-target:** for-orchestrator-synthesis

E7 gives these tool, test and case counts:

| Commit | Tool lines | Test lines | Cases |
|---|---|---|---|
| 90b2e60d | 399 | 392 | 24 |
| d33c68a1 | 396 | 404 | 25 |
| ce4da075 | 397 | 403 | 25 |
| bee9faa8 | 397 | 403 | 25 |

Changed non-doc lines against main are 791 at 90b2e60d, then 800, 800 and 800. E1 gives 25/25 at HEAD under both locales. "Final-pass fixes" means the pass-2 fixes (pass 2 was run as the final pass) and the pass-3 fixes; both leave 397 and 403.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:25-26`, E7, F2/bats-C.txt

---

## Claim 22: "no `docs/working/pre-mortem-*.md` for this branch; the one present belongs to another"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files present in this worktree; does not judge the step-1c reasoning.
**Legibility-target:** for-orchestrator-synthesis

The only match is `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`. §4 of the 12-04 doc is a bypass-family pre-mortem (`research-2026-12-04-first-open-check-build.md:71-85`).

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:71-85`

---

## Claim 23: pass records — pass 1 "One red, seven ambers, eleven greens", "ten override-log rows"; pass 2 "Two reds, five ambers, five greens", "Six override-log rows"; pass 3 "Four Incorrect claims", "The owner's checkout still scans as 34 counted, none refused"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:40-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts against the rubric, override log, p3 report and a live read-only scan; does not cover the sentence at :57 that the header "lists what the walk counts" (Claim 24).
**Legibility-target:** for-orchestrator-synthesis

Rubric pass 1 has R1, A1-A7 and C1-C11. Pass 2 has R2, R3, A8-A12 and C12-C16. The override log holds 16 `2026-12-09 | feat/first-open-host-tool` rows; `git show d33c68a1` adds 10 of them and `ce4da075` adds 6. The p3 report's summary is "29 verified, 5 mostly accurate, 0 stale, 4 incorrect". E4 scanned `/workspace` under both locales: `state=off nconf=34 bad=0`, about 3-6 s.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md`, `docs/reviews/override-log.md`, `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p3.md:9`, F2/scan-owner-out.txt

---

## Claim 24: "The header lists what the walk counts again, including linked instruction files" (research doc); "the header lists what the walk counts again" (commit bee9faa8); rubric A10 status "the header list ... completed in the pass-3 fix"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:57`; commit bee9faa8 message; `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:32`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the pass-3 header states what the walk counts; does not dispute that linked instruction files are now named.
**Legibility-target:** for-author

The pass-3 header (`cc-first-open.sh:15`) says that "a file under .claude but its rules and CLAUDE.md" counts. Claim 4a's probes show that plain files under `.claude/` (`hooks/`, `output-styles/`, `settings.jsonc`, a worktree's ASCII files) are not walked, and leave settings on. So the header does not list what the walk counts. All three records repeat the claim. The pre-fix header at d2810872 listed it accurately.

**Evidence:** `devcontainer-config/cc-first-open.sh:14-16`, F2/probe-out.txt, `git show bee9faa8 --format=%B`

---

## Claim 25: FP-210 entry, and "Pass 2's R2 and R3 are the same pattern ... so no new entry"

**Location:** `docs/failure-patterns.md:352`; `docs/working/research-2026-12-09-first-open-host-tool.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the entry exists in the file's grammar, with vocabulary used elsewhere and a ref that exists; does not judge the classification.
**Legibility-target:** for-orchestrator-synthesis

`- **FP-210** 2026-12-09 symptom:config-file-name-matched-case-sensitively-... cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-12-09-first-open-host-tool.md`. `cause:guard-misses-subject` occurs 25 times and `fix:fail-closed` 35 times in the file. No FP-211 exists.

**Evidence:** `docs/failure-patterns.md:352`

---

## Claim 26: rubric rows and statuses (docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md)

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:1`, `:14`, `:32`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row counts, fixed statuses against E6's mutation runs, and the provenance line; does not re-verify every critic citation.
**Legibility-target:** for-author

Most statuses hold. E6 shows that R1 (case 14), A1 (case 10), A2 (case 25), A6 (case 9) and C1 (case 12) each fail against 90b2e60d's tool. R3/R2 (case 14) fails against d5079cdb's tool. Three points are imprecise:
- R2's status reads "the generic arm refuses a non-ASCII path". The pass-3 fix narrowed that to the segment right after a `.claude/`. R3's status records the narrowing, but R2's does not.
- A10's status says the header list was "completed in the pass-3 fix". That list now overclaims (Claim 24).
- The provenance line `Commit: ce4da075` sits above a status that records the pass-3 fix at bee9faa8.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:1`, `:14-16`, `:32`, F2/bats-tests-d33c68a1-tool-90b2e60d.txt, F2/bats-tests-ce4da075-tool-d5079cdb.txt

---

## Claim 27: commit bee9faa8 — "The new assertion fails against ce4da075's tool; 25 cases pass under both LC_ALL=C and C.UTF-8; the owner's checkout still scans as 34 counted, none refused"; "Size: 800 code lines against main"; Notes "those outside the first segment are counted and digested, not refused"

**Location:** commit bee9faa8 message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated fact; does not cover the "header lists what the walk counts again" bullet (Claim 24).
**Legibility-target:** for-orchestrator-synthesis

E6 ran HEAD's tests against ce4da075's tool: case 14 fails, along with 9 and 10 from the reason-text change. E1 gives 25/25 under both locales, E4 gives 34 counted and 0 refused, and E7 gives 800. E2's `.claude/w/docs/café.md` gives `nconf=1` and no BAD.

**Evidence:** F2/bats-tests-bee9faa8-tool-ce4da075.txt, F2/bats-C.txt, F2/bats-UTF8.txt, F2/scan-owner-out.txt, F2/probe-out.txt

---

## Claim 28: commit ce4da075 — "Case 14 fails against d5079cdb's tool; 25 cases pass"; "the owner's checkout scans as before (34 counted, none refused)"; "Size: 800"

**Location:** commit ce4da075 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the failing case and the counts; does not re-check the 34-count at ce4da075's tool (it was checked at HEAD, where the pass-3 change only narrows refusals).
**Legibility-target:** for-orchestrator-synthesis

E6 ran ce4da075's tests on d5079cdb's tool: cases 1, 9, 10 and 14 fail. E7 gives 800 changed lines at ce4da075 and 25 `@test`.

**Evidence:** F2/bats-tests-ce4da075-tool-d5079cdb.txt, E7

---

## Claim 29: commit d33c68a1 — "Each fix has a case that fails against 90b2e60d's tool; 25 cases pass"; "Size: 800"

**Location:** commit d33c68a1 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers R1, A1, A2, A6 and C1; does not cover the doc-only fixes (A3-A5, A7), which have no case to fail.
**Legibility-target:** for-orchestrator-synthesis

E6 ran d33c68a1's tests on 90b2e60d's tool: 9 (A6), 10 (A1), 12 (C1), 14 (R1) and 25 (A2) fail, and 20 pass. E7 gives 800 at d33c68a1.

**Evidence:** F2/bats-tests-d33c68a1-tool-90b2e60d.txt

---

## Claim 30: commits 4d48214a ("files copied unchanged") and 90b2e60d ("The tool's header says it is not yet wired (399 lines)")

**Location:** commit 4d48214a message; commit 90b2e60d message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tool, the tests and the 12-04 doc at 4d48214a, and the tool's length at 90b2e60d; does not re-raise 90b2e60d's "otherwise unchanged" (rubric A12, accepted-immutable).
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat facc8648 4d48214a -- devcontainer-config/cc-first-open.sh test/cc-first-open.bats docs/working/research-2026-12-04-first-open-check-build.md` prints nothing. `git show 90b2e60d:devcontainer-config/cc-first-open.sh | wc -l` gives 399.

**Evidence:** E7

---

## Claims Requiring Attention

### Incorrect
- **Claim 4a** (`devcontainer-config/cc-first-open.sh:14-16`): the header says the walk counts "a file under .claude but its rules and CLAUDE.md". Plain files such as `.claude/hooks/x.sh`, `.claude/output-styles/s.md`, `.claude/settings.jsonc` and a worktree's ASCII files are not walked, and leave settings on. Restore the enumerated list: settings file, skill, subagent, command, workflow, link or non-ASCII path under .claude, in any spelling. Growth is about 0 lines.
- **Claim 24** (`docs/working/research-2026-12-09-first-open-host-tool.md:57`, commit bee9faa8, rubric A10 status): "the header lists what the walk counts again" rests on that overclaim.

### Stale
- None.

### Mostly Accurate
- **Claim 5** (`devcontainer-config/cc-first-open.sh:18`): only @ imports that may leave the checkout are listed, at most FO_SHOW of them, and a linked instruction file is gated.
- **Claim 9** (`devcontainer-config/cc-first-open.sh:138-141`; 12-09 doc `:44`): an interpreter's first word that is a subcommand or `+` option gets "a relative path ...; anchor it". This happens with `node inspect "$CLAUDE_PROJECT_DIR"/x.js` and `bash +x`, though that word is not a path.
- **Claim 13** (`devcontainer-config/cc-first-open.sh:369-372`, `:417`): present-tense callers that do not exist yet. Rubric A5 acknowledges this; it is not new.
- **Claim 19** (`docs/working/research-2026-12-04-first-open-check-build.md:173`): facc8648's diff does add the tool (`398 0`). What it lacks is the second unit's edits.
- **Claim 26** (rubric `:1`, `:14`, `:32`): R2's status still says "refuses a non-ASCII path", which the pass-3 fix narrowed. A10 endorses the overclaiming header. `Commit: ce4da075` predates the recorded pass-3 fix.

### Unverifiable
- **Claim 3** (`devcontainer-config/cc-first-open.sh:10-13`): what `--setting-sources user` drops in Claude Code. Checking it needs a logged-in Claude Code probe, as in research §1.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved at the output path below, structured per the code-fact-check skill, with `Commit: bee9faa8` as its first line.
- Answered: yes. All ten brief items were checked. Every executable claim was run: bats under both locales, fixture probes, a read-only scan of the owner's checkout, and mutation runs against the three earlier tools.
- Out of scope: Claude Code's own behaviour (the flag's effect, the hook cwd, filesystem Unicode folding). Re-raising A5, A9, A12, C15 or the leftmost-match residual. The docs/reviews copies from the earlier branch.
- Escalate: Claim 4a (header overclaim, introduced by the pass-3 fix) and its echo in Claim 24 (research doc, commit, rubric A10). The fix is comment-only and fits the 397-line tool by rewording.
- Decisions I made: I counted the tests' own sourcing of the tool as outside "nothing sources it" (Claim 1). I read §9's "facc8648's diff does not touch" literally against the diff the section names (Claim 19). I treated `node inspect @R/x.js` getting the anchoring reason as a residual of A6, not a new behavioural defect: the command is refused either way.
