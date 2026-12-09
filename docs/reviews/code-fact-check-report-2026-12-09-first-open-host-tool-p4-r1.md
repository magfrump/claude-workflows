Commit: bee9faa8
Fact-check runs: 1 (replicate 1 of 3)
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (feat/first-open-host-tool)
**Scope:** final confirming pass, full branch `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/failure-patterns.md, the two research docs), plus the branch's commit messages (`git log refs/heads/main..HEAD --no-merges`) and the rows of docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md
**Checked:** 2026-12-09
**Total claims checked:** 40
**Summary:** 28 verified, 6 mostly accurate, 1 stale, 4 incorrect, 1 unverifiable

The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) was read first. Its relevant entries are commit-message test tallies that proved wrong; every tally on this branch (24, 25, 23-of-24, 34 counted, 140 files, line counts) was therefore re-derived by execution or `wc`/`git diff --numstat`, and all held.

Execution provenance. Every command below ran under `timeout`, cwd `/workspace/.worktrees/wt-2026-12-09-first-open-host-tool` unless noted; probes made their own `mktemp -d` dir under the working dir below, `cd`'d into it or exited, sourced `devcontainer-config/cc-isolated.sh` and then the tool (the bats setup's order), and removed the dir. `F2FC1` = `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f2fc1`.

| Run | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `LC_ALL=C timeout 600 bats test/cc-first-open.bats` | worktree | 0 (25/25 ok) | E1 and E2 ran in sequence between 2026-12-09T23:12:02Z and 23:13:04Z | `F2FC1/bats-C.txt` |
| E2 | `LC_ALL=C.UTF-8 timeout 600 bats test/cc-first-open.bats` | worktree | 0 (25/25 ok) | (see E1) | `F2FC1/bats-UTF8.txt` |
| E3 | `LC_ALL=C timeout 120 bash probe1.sh <worktree>/devcontainer-config` and the same with `LC_ALL=C.UTF-8` (outputs identical, `diff` empty) | F2FC1 | 0, 0 | 2026-12-09T23:15:27Z | `F2FC1/probe1-C.txt`, `F2FC1/probe1-UTF8.txt`; script `F2FC1/probe1.sh` |
| E4 | `timeout 300 bash probe2.sh <worktree>/devcontainer-config /workspace` (read-only `fo_check` of the owner's checkout, record dir in a temp dir) | F2FC1 | 0 | 2026-12-09T23:15:50Z | `F2FC1/probe2-workspace.txt`; script `F2FC1/probe2.sh` |
| E5 | `git archive 4d48214a devcontainer-config test/cc-first-open.bats \| tar -x; timeout 600 bats test/cc-first-open.bats` | `F2FC1/old` | 1 (24 not ok) | 2026-12-09T23:15:59Z | `F2FC1/bats-4d48214a.txt` |
| E6 | `timeout 300 scripts/hermeticity-lint --root .`; `timeout 60 scripts/confine-tests.sh --probe` | worktree | 0; 3 | 2026-12-09T23:16:04Z | `F2FC1/hermeticity.txt`, `F2FC1/confine.txt` |
| E7 | `bash cross.sh TESTS_REV TOOL_REV OUT` for (bee9faa8, ce4da075), (ce4da075, d5079cdb), (d33c68a1, 90b2e60d): TESTS_REV's tests and launcher, TOOL_REV's tool | F2FC1 (temp dirs) | 1, 1, 1 | 2026-12-09T23:16:48Z | `F2FC1/x-bee-vs-ce4.txt`, `F2FC1/x-ce4-vs-d507.txt`, `F2FC1/x-d33-vs-90b.txt`; script `F2FC1/cross.sh` |
| E8 | `bash mutant.sh OUT`: HEAD's tool with the fall-through arm's `FO_NCONF` increment deleted, `bats -f 'another case'` | F2FC1 (temp dir) | 1 (case fails) | 2026-12-09T23:17:23Z | `F2FC1/mutant-fallthrough.txt`; script `F2FC1/mutant.sh` |

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main at 31511770 (the branch's merge base): no non-docs file names the tool or its functions, and the launcher alone does not define them; does not establish anything about the second unit's wiring.
**Legibility-target:** for-orchestrator-synthesis

`git grep -n 'cc-first-open\|fo_launch\|FO_CLAUDE\|fo_trust' refs/heads/main -- . ':!docs'` returned no lines (paraphrased — no quote available because the claim covers absence of code: zero grep matches across `cc-isolated.sh`, `install.sh` PAYLOAD, `cc-verify.sh`, `hooks/`, `test/`). E5 ran facc8648's tests against main's `cc-isolated.sh` with no direct source of the tool: 24 of 24 fail, 23 with `fo_launch: command not found`, which shows sourcing `cc-isolated.sh` does not load it. On HEAD only the tests source it:

```bash
# test/cc-first-open.bats:27-28
  # shellcheck source=../devcontainer-config/cc-first-open.sh
  source "$CONFIG_SRC/cc-first-open.sh"
```

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `test/cc-first-open.bats:27-28`, `F2FC1/bats-4d48214a.txt`

---

## Claim 2: "research doc §9 ... (decision log row 71) ... Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5, research-2026-12-04-first-open-check-build.md." / "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:4-6`, `:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of both research docs, their §5 and §9, decision-log row 71, and the definitions of `scan_vis` and `projects_dir` in the named files; does not establish that the tool needs nothing else defined (it also reads `$SECONDS` and calls `jq`, `find`, `timeout`, which are external).
**Legibility-target:** for-author

`docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67` reads `## 5. The check, as one unit`; the 12-04 doc holds `## 9. Unit 1 of the split` (diff block). Decision log row 71 is "Host-only tools are their own trust category" (`docs/decisions/log.md:94`). The two functions:

```bash
# devcontainer-config/cc-exit-scan.sh:1069-1071
scan_vis() {
  LC_ALL=C tr -c '[:print:]\n' '?'
}
# devcontainer-config/cc-isolated.sh:85-87
projects_dir() {
  echo "$(config_dir)/projects"
}
```

The tool calls them at `:47` (`printf '%s\n' "$s" | scan_vis`) and `:306` (`fo_record_path() { echo "$(projects_dir)/$1.first-open"; }`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069-1071`, `devcontainer-config/cc-isolated.sh:85-87`, `docs/decisions/log.md:94`, `docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67`

---

## Claim 3a: "Settings are on when the walk counts nothing (in any spelling: .mcp.json, ...; a linked instruction file; a file that is not regular)": every FO_NCONF increment falls inside the list

**Location:** `devcontainer-config/cc-first-open.sh:14-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five `FO_NCONF` increments (`:217`, `:253`, `:258`, `:266`, `:283`) and the on-decision at `:314`: each increment is a kind the parenthesis names; does not establish the converse (that everything the parenthesis names is counted), which Claim 3b refutes.
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:314
  if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
```

The increments: `:217` in `fo_linked` (a linked instruction file); `:253` (`FO_BAD+=("$p (not a regular file)")`, any walked path that exists but is neither a file nor a directory); `:258` (exact settings files and `.mcp.json`); `:266` (the generic `.claude` arm); `:283` (the fall-through: other cases and spellings, `.MCP.json`, `.mcp.jſon`, `.CLAUDE/...`). E3 exercised each: `.claude/Settings.json`, `.CLAUDE/settings.json`, `.mcp.jſon`, a link under `.claude/hooks/`, a FIFO `.gitattributes` all gave `NCONF=1 STATE=off`. E8 deletes the `:283` increment and the lone `.MCP.json` assertion fails, so that increment is tested.

**Evidence:** `devcontainer-config/cc-first-open.sh:215-218`, `:248-292`, `:314`, `F2FC1/probe1-C.txt`, `F2FC1/mutant-fallthrough.txt`

---

## Claim 3b: "... (in any spelling: .mcp.json, or a file under .claude but its rules and CLAUDE.md; ...)": a file under .claude, other than rules and CLAUDE.md, is counted

**Location:** `devcontainer-config/cc-first-open.sh:15`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers checkouts whose only `.claude/` content is a plain file outside the walked names (`hooks/`, `output-styles/`, a top-level note); does not establish whether any such file loads in Claude Code without a settings file (that is a design question, not this claim's).
**Legibility-target:** for-author

The walk selects only these names under `.claude/`:

```bash
# devcontainer-config/cc-first-open.sh:230-233
      \( -ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*' \
         -o -ipath '*/.claude/agents/*' -o -ipath '*/.claude/commands/*' -o -ipath '*/.claude/workflows/*' \
         -o -path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md' -o \( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \) \
         -o -iname '.mcp.j*on' -o -ipath '*/.claude/*[! -~]*' -o -name CLAUDE.md ...
(excerpt ends :233; the find expression continues to :235 — read: the remaining names are outside .claude)
```

So a regular ASCII-named file under `.claude/` outside settings, skills, agents, commands and workflows is never listed and never counted. E3, under both locales:

```
hooks script only                        NCONF=0 STATE=on ERR= BAD=0
output style only                        NCONF=0 STATE=on ERR= BAD=0
plain file under .claude                 NCONF=0 STATE=on ERR= BAD=0
```

(`.claude/hooks/x.sh`, `.claude/output-styles/s.md`, `.claude/notes.txt`.) The header was rewritten in bee9faa8; the ce4da075 version listed "a settings file, .mcp.json, skill, subagent, command, workflow, link under .claude, another spelling of one, or a file that is not regular", which matched the walk. A precise version: "a settings file or .mcp.json, a file under .claude's skills, agents, commands or workflows, a link or a non-ASCII name under .claude, each in any case; a linked instruction file; a file that is not regular". A reader of the current header would believe a `.claude/` holding anything at all keeps settings off; the launch line at `:352` states the narrower, correct set.

**Evidence:** `devcontainer-config/cc-first-open.sh:15`, `:229-235`, `:352`, `F2FC1/probe1-C.txt`, `F2FC1/probe1-UTF8.txt`; `git diff ce4da075 bee9faa8 -- devcontainer-config/cc-first-open.sh`

---

## Claim 4: "FO_MAX_READ ... # size of any checkout file the check reads"

**Location:** `devcontainer-config/cc-first-open.sh:25`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every walked regular file (checked before any arm reads it) and every named script (checked in `fo_rec`); does not establish a bound on a file that grows between the `stat` and the read, and the advisory install list (`:288-291`) is only tested with `-e`, never read.
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:254-255
    elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then
      FO_ERR="$p is larger than FO_MAX_READ ($FO_MAX_READ)"; break; fi
# devcontainer-config/cc-first-open.sh:191
  [ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR="$1 is larger than FO_MAX_READ ($FO_MAX_READ)"; return 1; }
```

The `:254` check precedes the case arms, so `fo_rec`, `fo_jq`, `fo_frontmatter_runs`, the `grep` calls and the screen's `jq .` only see files under the cap; named scripts (`:287`) pass through `fo_rec`'s check at `:191`. The bats case "a matched file over FO_MAX_READ is never read whole" passes (E1, E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `:248-292`, `test/cc-first-open.bats:249-254`, `F2FC1/bats-C.txt`

---

## Claim 5: "FO_TIMEOUT ... # seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)" and "fo_due || true  # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:26-27`, `:292`
**Type:** Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both walks' `timeout`, the deadline checks before each listed file, each jq record and each named script, and the final check; does not establish that one slow step is interrupted (the deadline is tested between steps, so one `sha256sum` or `grep` can run past it), nor any bound on `fo_screen`.
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:221
fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)}"; [ -n "$FO_ERR" ]; }
```

Both finds run under `timeout "$FO_TIMEOUT"` (`:229`, `:238`); `FO_END=$((SECONDS + FO_TIMEOUT))` is set after them (`:247`); `fo_due` is called per file (`:250`), per record (`:166`), per named script (`:287`), and once more at `:292` after the loops. `fo_screen` (`:323-340`) calls no `fo_due`. The bats cases "reading the matched files past FO_TIMEOUT" (its second half is the only-file case that needs `:292`) and "the deadline holds inside one file's records and over the named scripts" pass (E1, E2), and E7 shows case 12 fails against 90b2e60d's tool, which lacked `:292`.

**Evidence:** `devcontainer-config/cc-first-open.sh:26-27`, `:165-166`, `:221`, `:229-247`, `:287`, `:292`, `test/cc-first-open.bats:215-239`, `F2FC1/bats-C.txt`, `F2FC1/x-d33-vs-90b.txt`

---

## Claim 6: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none)." and the reason text "(not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)"

**Location:** `devcontainer-config/cc-first-open.sh:73-75`, `:81`, `:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_prog`'s two accepting branches and both places that print the allowlist reason; does not establish what an interpreter does with later arguments (`bash ./x.sh` with options after the script is digested as `./x.sh` only).
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:78-83
  if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :
  elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :
  else
    FO_BAD+=("$label: $shown (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)")
    return 0
  fi
```

`fo_target` (`:59-71`) accepts only a path resolving to a regular file inside the checkout. `node inspect tools/srv.js`: `$2` is `inspect`, no slash, so the reason prints; the bats MCP case asserts `MCP server d (.mcp.json): node inspect tools/srv.js  (not an in-checkout file` (E1). In `fo_cmd`, the same reason prints for a missing or absolute target (`/usr/local/bin/tool`, `node -e 1`, `run.py`, `npx ./x.js`; bats lines 171-176), each of which is indeed not an in-checkout file named that way.

**Evidence:** `devcontainer-config/cc-first-open.sh:59-86`, `:114`, `test/cc-first-open.bats:171-176`, `:185-197`, `F2FC1/bats-C.txt`

---

## Claim 7: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled ... A literal @ is refused before @R stands in ... and so is a first word holding ="

**Location:** `devcontainer-config/cc-first-open.sh:89-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three substitutions and the word filter in `fo_cmd`; does not establish that every refused shape is refused for the reason the comment names (`sh -c "./x.sh"` passes the word filter and is refused by the allowlist instead, still refused), and a prefix such as `$CLAUDE_PROJECT_DIRX/` becomes `@RX/`, which is refused, not modelled.
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:96-107
  if [[ "$c" == *@* ]]; then FO_BAD+=("$2: $3 (an @ the check does not model)"); return 0; fi
  c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"
  if [[ "$c" == *[$'\n\r\t']* ]]; then FO_BAD+=("$2: $3 (spans lines)"); return 0; fi
  read -ra w <<< "$c"
  if [[ "${w[0]:-}" == *=* ]]; then FO_BAD+=("$2: $3 (a leading assignment)"); return 0; fi
  for t in "${w[@]}"; do
    [[ "$t" =~ ^\"[^\"]*\"$ ]] && t="${t:1:${#t}-2}"
    if [[ "$t" =~ [^A-Za-z0-9@._/+:,%=-] ]]; then
      FO_BAD+=("$2: $3 (shell syntax the check does not model)"); return 0
    fi
    out+=("$t")
  done
(excerpt ends :107; enclosing fo_cmd continues to :116 — read)
```

`"${CLAUDE_PROJECT_DIR}"/x` becomes `"@R"/x`: not wholly quoted, so the `"` fails the character class and it is refused. `"${CLAUDE_PROJECT_DIR}/x"` becomes `"@R/x"`, which is wholly quoted, stripped and modelled; `"$CLAUDE_PROJECT_DIR"/x` and bare `$CLAUDE_PROJECT_DIR/x` become `@R/x`. The @-before-substitution and leading-assignment refusals are the bats case "a command whose digested file is not the one that runs" (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`, `test/cc-first-open.bats:292-310`

---

## Claim 8: The anchoring condition: a relative path, or an interpreter's script, gets the anchoring reason; the rest the allowlist reason

**Location:** `devcontainer-config/cc-first-open.sh:111-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the selection of `t` and the two-way reason choice for unanchored commands; does not establish the degenerate case where an interpreter's argument equals the interpreter's own name (`node node`), which the `t != out[0]` proxy sends to the allowlist reason.
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:111-114
  t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"
  if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then
    if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* && ( "$t" == */* || "$t" != "${out[0]}" ) ]]; then FO_BAD+=("$2: $3 (a relative path follows ...)")
    else FO_BAD+=("$2: $3 (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)"); fi; return 0; fi
```

`t` is the first word, or an interpreter's first argument. The anchoring reason needs `t` non-empty, not starting `-`, `/` or `@`, not a URL, and either holding a slash (a relative path) or differing from the first word (an interpreter's script). The bats case's two loops pin both sides: `python3 run.py`, `./run.py`, `bash scripts/../run.py` get the anchoring reason; `/usr/local/bin/tool`, `node -e 1`, a URL, `run.py`, `npx some-tool`, `echo hi`, `npx ./x.js` get the allowlist reason and not the anchoring one (E1, E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:108-116`, `test/cc-first-open.bats:162-183`, `F2FC1/bats-C.txt`

---

## Claim 9: "Claude Code runs these in the session's current directory, which a cd moves: only a script anchored at the project root resolves to the file digested."

**Location:** `devcontainer-config/cc-first-open.sh:109-110`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing in this repo's code; the claim is about Claude Code's hook runner, which neither the tool nor its tests exercise.
**Legibility-target:** for-orchestrator-synthesis

The claim's subject is Claude Code's behaviour (paraphrased — no quote available because the hook runner is not in this repository; the 12-04 research doc's decision 3 cites security pass 2 and Claude Code's hook documentation for it). Verifying it needs a live Claude Code session that `cd`s and then fires a project hook with a relative command. It errs toward refusal, so it cannot make a checkout acknowledgeable that should not be.

**Evidence:** `devcontainer-config/cc-first-open.sh:109-110`, `docs/working/research-2026-12-04-first-open-check-build.md` §7 decision 3

---

## Claim 10: "A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block."

**Location:** `devcontainer-config/cc-first-open.sh:251-253`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers walked paths (the test before every case arm); does not establish the same for a named script, which `fo_rec` refuses with `[ -f "$r" ]` before hashing (`:190`), nor for a path that is swapped between the test and a read.
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:252-253
    if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then
      FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue
```

The bats device-link case passes under a 20 s `timeout` (E1); E3 adds a FIFO `.gitattributes`: `NCONF=1 STATE=off BAD=1 .gitattributes (not a regular file)`, finishing without blocking.

**Evidence:** `devcontainer-config/cc-first-open.sh:248-255`, `test/cc-first-open.bats:264-275`, `F2FC1/probe1-C.txt`

---

## Claim 11: The walk's case and spelling rules: `-ipath` for gated names, `-iname '.mcp.j*on'`, and `-ipath '*/.claude/*[! -~]*'` take other cases and Unicode-fold spellings

**Location:** `devcontainer-config/cc-first-open.sh:229-235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ASCII case variants, U+017F (long s) and U+212A (Kelvin sign) spellings, and an invalid UTF-8 byte, under `LC_ALL=C` and `C.UTF-8`; does not establish which spellings a given filesystem folds (R2's premise, untestable here), nor spellings of `.claude` itself, whose letters have no non-ASCII fold to ASCII.
**Legibility-target:** for-author

The expression is quoted under Claim 3b. E3, identical in both locales: `.claude/ſkills/s/SKILL.md`, `.claude/sKills/s/SKILL.md` (U+212A), `.mcp.jſon`, `.CLAUDE/settings.json`, `sub/.Claude/skills/x.md`, `.claude/settings.JSON`, `.claude/.mcp.JSON` and `.claude/\xffkills/s/SKILL.md` all gave `NCONF=1 STATE=off BAD=1`. `.git` is pruned only outside `.claude/` (`\( -name .git ! -ipath '*/.claude/*' \) -prune`), and the bats case "a skill under a directory named .git inside .claude is walked" passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `test/cc-first-open.bats:241-247`, `:256-262`, `F2FC1/probe1-C.txt`, `F2FC1/probe1-UTF8.txt`

---

## Claim 12: The generic `.claude` arm refuses "another case or spelling of a configuration name, or a non-ASCII name where one stands", while exact names, links under `.claude/` and files inside a worktree under `.claude/` stay acknowledgeable

**Location:** `devcontainer-config/cc-first-open.sh:265-272`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the non-ASCII test on the segment right after a `.claude/` and the lowercase gated-segment test, under both locales; does not establish the recorded residual (only the leftmost lowercase match is compared, so `.claude/skills/a/.claude/Skills/b.md` is counted and digested but not refused: E3 `residual leftmost NCONF=1 BAD=0`), nor names whose first segment is non-ASCII but not a configuration name (`.claude/café.md`, refused, as the message's "where one stands" allows).
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:265-268
      */.claude/skills/*|*/.claude/agents/*|*/.claude/commands/*|*/.claude/workflows/*|*/.claude|*/.claude/*)
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue
        if [[ "/$p" == */.claude/*([!/])[!\ -~]* ]] || { [[ "/${p,,}" =~ (/\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$) ]] &&
             [[ "/$p" != *"${BASH_REMATCH[1]}"* ]]; }; then FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
(excerpt ends :268; the arm continues to :272 — read)
```

`*([!/])` is an extended pattern; bash 5.2.15 here matches it inside `[[ ]]` with `extglob` off (checked: `.claude/w/docs/café.md` no match, `.claude/café.md` match). E3, both locales: refused — `.claude/Settings.json`, `settings.JSON`, `.claude/.mcp.JSON`, `ſkills`, Kelvin `sKills`, `.claude/café.md`, `.claude/worktrees/w/.claude/Agents/a.md`; counted, not refused — `.claude/hooks/café.sh`, `.claude/worktrees/w/docs/café.md`, `.claude/worktrees/w/.claude/agents/a.md`, a link `.claude/hooks/l.sh`. The bats case "a configuration name in another case or spelling" pins both sides, including `run ! grep -Eq '(agents/a|docs/caf.*)\.md \(another'`.

**Evidence:** `devcontainer-config/cc-first-open.sh:256-284`, `test/cc-first-open.bats:241-247`, `F2FC1/probe1-C.txt`, `F2FC1/probe1-UTF8.txt`

---

## Claim 13: The A2 caps: at most FO_SHOW matches per file kept, each cut to 500 bytes (imports, .gitattributes, .gitmodules/.lfsconfig)

**Location:** `devcontainer-config/cc-first-open.sh:275-280`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three greps' per-file match caps and per-match cut; does not establish a bound on grep's own scan time over one long line (rubric C14, declined).
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:276
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500 || true) ;;
# :278
                          < <(grep -m "$FO_SHOW" -E '(^|[[:space:]])(-diff|binary)([[:space:]]|$)' "$FO_WS/$p" 2>/dev/null | cut -c1-500 || true) ;;
# :280
        while IFS= read -r d; do FO_GIT+=("  $d"); done < <(grep -m "$FO_SHOW" -iE '^[[:space:]]*url[[:space:]]*=' "$FO_WS/$p" 2>/dev/null | cut -c1-500 || true) ;;
```

GNU `cut -c` counts bytes. The bats advisory case asserts 24 `FO_INSTR` entries for 200 imports in `AGENTS.md` plus 2 in `CLAUDE.md` (2 files + 2 + 20), 20 `FO_HIDE` entries for 201 matching lines, and a 900-byte line kept at ≤ 520 with its prefix (E1); E7 shows it fails against 90b2e60d's tool.

**Evidence:** `devcontainer-config/cc-first-open.sh:273-280`, `test/cc-first-open.bats:384-403`, `F2FC1/bats-C.txt`, `F2FC1/x-d33-vs-90b.txt`

---

## Claim 14: "fo_launch WS PID: called by the launch action before the container starts" and "FO_CLAUDE is read by cc-isolated.sh"

**Location:** `devcontainer-config/cc-first-open.sh:342`, `:345`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the callers on main and at facc8648; does not establish what the second unit will build.
**Legibility-target:** for-orchestrator-synthesis

On main nothing calls `fo_launch` or reads `FO_CLAUDE` (Claim 1's grep). At facc8648 both are true: `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` before `devcontainer up`, and `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"` (`git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh`). The header's "NOT YET WIRED" (`:3`) qualifies them, and rubric A5 acknowledges this with §9's to-do line. Precise version: "to be called by the launch action".

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `:342-346`; `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh` (hunks `@@ -914,6` and `@@ -1004,7`)

---

## Claim 15a: "Each step checked" (fo_trust's record write)

**Location:** `devcontainer-config/cc-first-open.sh:390-394`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `mkdir`, `mktemp`, the write and the `mv` and the temp-file cleanup; does not establish atomicity across filesystems (the temp file is created in the same directory, so `mv` is a rename).
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:391-394
  if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp "$(projects_dir)/.first-open.XXXXXX")" \
         && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then
    [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write $(fo_vis "$rec"). Nothing recorded." >&2; return 1
  fi
```

The bats case "--trust-config says so and records nothing when the record cannot be written" calls it left of `||` with a read-only projects dir: status 1, the error printed, no "Acknowledged", no record (E1, E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:373-397`, `test/cc-first-open.bats:277-290`, `F2FC1/bats-C.txt`

---

## Claim 15b: "the launcher calls this left of `||`, where errexit is off"

**Location:** `devcontainer-config/cc-first-open.sh:390`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's launcher and facc8648's; does not establish the second unit's eventual call.
**Legibility-target:** for-orchestrator-synthesis

On main no launcher calls `fo_trust` (Claim 1). At facc8648: `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi` — left of `||`, so the present tense is true only of that wiring (rubric A5, acknowledged). Precise version: "the launcher will call this left of `||`".

**Evidence:** `devcontainer-config/cc-first-open.sh:390`; `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh` (hunk `@@ -876,6`)

---

## Claim 16: FP-210 entry "config-file-name-matched-case-sensitively ... ref:docs/working/research-2026-12-09-first-open-host-tool.md"

**Location:** `docs/failure-patterns.md:352`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry's presence, its ref path, and that the research doc's review section names it; does not establish that no older FP entry already describes the class.
**Legibility-target:** for-author

`docs/failure-patterns.md:352` holds `- **FP-210** 2026-12-09 symptom:config-file-name-matched-case-sensitively-...` and the ref file exists; its pass-3 paragraph ends "Failure-pattern entry: FP-210 (a configuration name matched in one case while its consumer may match in any)".

**Evidence:** `docs/failure-patterns.md:352`, `docs/working/research-2026-12-09-first-open-host-tool.md` (last paragraph)

---

## Claim 17: §3 and §9: "`devcontainer-config/cc-isolated.sh` (+19 / -8 ...)" and the item-by-item list of what the second unit wires

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md` §3 item 2; §9 "What the second unit wires"
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every bullet's content against `git diff 22e0d3bb facc8648 -- <path>`; does not establish that the list is everything the second unit will need beyond facc8648 (it says the `--trust-config` parsing needs a new case).
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat 22e0d3bb facc8648` gives `19 8 devcontainer-config/cc-isolated.sh`, `1 1 install.sh`, `3 3 hooks/live-verify-gate.sh`, `1 1 test/cc-verify.bats`, `1 1 test/install-host.bats`, `45 7 test/cc-isolated-functions.bats`, `90 5 guides/cc-isolated-usage.md`. The cc-isolated hunks hold each named part: `echo "cc-first-open.sh"` in `host_tool_files()`; `verify_host_tools ... cc-first-open.sh` in both the `--list` and launch calls; `source "$CC_ISOLATED_DIR/cc-first-open.sh"` after `cc-exit-scan.sh`; `--trust-config` in usage, parsing and `fo_trust` dispatch; `fo_launch` before `devcontainer up`; `claude "${FO_CLAUDE[@]}"`; "refusing to launch, probe, register or acknowledge"; `compgen -G "$pd/*.profile"`. The functions-test diff holds the stub file in setup, the five-tool pins, the `--list` refusal and no-projects cases and the no-configuration/narrowed launch cases, and no `--trust-config` case; the guide diff adds "## Project settings: the first-open check" and the refusal row naming three tools.

**Evidence:** `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh test/cc-isolated-functions.bats test/cc-verify.bats test/install-host.bats guides/cc-isolated-usage.md`

---

## Claim 18: §9 "`devcontainer-config/cc-first-open.sh` itself, which facc8648's diff does not touch"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md` §9, second-to-last bullet
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-first-open.sh` shows; does not establish anything about the intended edits.
**Legibility-target:** for-author

Under the bullet list's own stated command, facc8648's diff does touch the file: it creates it (`398 0 devcontainer-config/cc-first-open.sh` in `--numstat`). The intended meaning, that facc8648 carries no wiring-time edit to the header and caller comments this unit added, holds. Precise version: "which facc8648's wiring does not edit (its diff only adds the pre-split file)".

**Evidence:** `git diff --numstat 22e0d3bb facc8648 -- devcontainer-config/cc-first-open.sh`

---

## Claim 19: §9 "Branch ... from main at b716675e, brings over from facc8648 only [the tool, tests, this doc, the review records it cites] and the override-log rows"; "the cases are otherwise as at facc8648, except the device-link case's `bash -c`"; and commit 4d48214a "files copied unchanged ... The override-log rows are appended after main's newer rows; nothing else in that file changes."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md` §9 first two paragraphs; commit 4d48214a message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 4d48214a's 20 files against facc8648 and the 4d48214a..90b2e60d test diff; does not establish the later merge of main (d5079cdb), which the doc does not describe.
**Legibility-target:** for-author

`git merge-base --is-ancestor b716675e HEAD` holds and 4d48214a's parent is b716675e. Each of the 19 non-override files in 4d48214a is identical to facc8648 (`git diff --quiet facc8648 4d48214a -- <file>` for each); the override-log change is 13 added lines and 0 removed. `git diff 4d48214a 90b2e60d -- test/cc-first-open.bats` changes only the header comment, the setup `source` lines, and the device-link case's `bash -c` (adds `&& source "$1/cc-first-open.sh"`).

**Evidence:** `git diff --stat 4d48214a^ 4d48214a`, `git diff 4d48214a 90b2e60d -- test/cc-first-open.bats`, `test/cc-first-open.bats:268`

---

## Claim 20: §9 "`test/hooks/live-verify-gate.bats` ... pins `hooks/live-verify-gate.sh`'s `host_tools` regex to `cc-isolated.sh`'s `host_tool_files()`", 12-09 doc "`test/hooks/live-verify-gate.bats:396` pins ... in both directions"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md` §9; `docs/working/research-2026-12-09-first-open-host-tool.md` Research bullet 3
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test's location and name; does not establish its internals beyond the comment.
**Legibility-target:** for-author

`test/hooks/live-verify-gate.bats:396` reads `@test "the hook's host_tools regex names exactly host_tool_files, no more" {`, with the comment "The direction the per-entry test above cannot see", so the two tests pin both directions.

**Evidence:** `test/hooks/live-verify-gate.bats:390-400`

---

## Claim 21: §6 decision 3 "since review pass 1 of the 2026-12-09 unit (rubric A1), a bare `node srv.js` is refused" and §7 "The anchoring reason is printed only for relative words"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md` §7 Decision 3 and pass-3 bullets
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the code paths in Claims 6 and 8; does not establish anything beyond them.
**Legibility-target:** for-author

`fo_prog` requires `[[ "${2:-}" == */* ]]` for an interpreter's argument (`devcontainer-config/cc-first-open.sh:79`), so `node srv.js` is refused; the anchoring reason requires `t` not to start with `-`, `/` or `@` and not to be a URL (`:113`), i.e. a relative word.

**Evidence:** `devcontainer-config/cc-first-open.sh:79`, `:113`

---

## Claim 22: 12-09 doc failure-pattern grep "matched FP-029, 072, 073, 075, 118, 119, 120, 132, 144, 157, 164, 170, 178, 202, 205"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md` (Failure-pattern grep paragraph)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep over `docs/failure-patterns.md` as of b716675e (the brief's read point); does not establish the two-of-fifteen relevance judgment.
**Legibility-target:** for-author

Running the doc's pipeline over `git show b716675e:docs/failure-patterns.md` printed `FP-029 FP-072 FP-073 FP-075 FP-118 FP-119 FP-120 FP-132 FP-144 FP-157 FP-164 FP-170 FP-178 FP-202 FP-205`, the same fifteen (paraphrased — no quote available because the output is a single generated ID list, reproduced here in full).

**Evidence:** `docs/failure-patterns.md` at b716675e

---

## Claim 23: 12-09 doc "At facc8648 ... the tool (398 lines), its tests (388) ...; the old branch's 13 rows" and "Main has not touched `hooks/live-verify-gate.sh` since 22e0d3bb"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md` Research bullet 1
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line counts, the row count, and the hook's history to b716675e and to current main; does not establish the row ordering inside override-log beyond "appended".
**Legibility-target:** for-author

`git show facc8648:<path> | wc -l` gives 398 and 388; 4d48214a adds 13 override-log rows naming `feat/first-open-check`; `git log 22e0d3bb..b716675e -- hooks/live-verify-gate.sh` and `git log 22e0d3bb..refs/heads/main -- hooks/live-verify-gate.sh` both print nothing (paraphrased — no quote available because the claim covers absence: empty `git log` output).

**Evidence:** `devcontainer-config/cc-first-open.sh` at facc8648, `test/cc-first-open.bats` at facc8648, `docs/reviews/override-log.md`

---

## Claim 24: 12-09 doc "all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md` Research bullet 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 4d48214a's tests and launcher (main's `cc-isolated.sh`) as run in E5; does not establish behaviour on another bash version.
**Legibility-target:** for-author

E5: 24 `not ok`, 23 occurrences of `fo_launch: command not found`, and `not ok 2 FO_CLAUDE starts narrowed once the tool is sourced, before any launch` failing on `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]`.

**Evidence:** `F2FC1/bats-4d48214a.txt`

---

## Claim 25: 12-09 doc Verification: "`scripts/confine-tests.sh --probe` exit 3 ... `scripts/hermeticity-lint --root .` (passes, 140 files)"; suites "24 pass at 90b2e60d; 25 after the pass-1 fixes and after the final-pass fixes"; Size "791 ... (399, 392); 800 ... (396 and 404), and 800 ... (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md` Verification bullets
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two tools' exits, the test counts at 90b2e60d, d33c68a1, ce4da075 and bee9faa8, and the per-file line counts; does not establish the neighbouring suites the doc names (not run here).
**Legibility-target:** for-author

E6: confine exit 3 with "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."; lint exit 0, "hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns." `@test` counts: 24 at 90b2e60d, 25 at d33c68a1, ce4da075, bee9faa8; E1/E2 pass 25. `wc -l` at 90b2e60d: tool 399, tests 392 (791); d33c68a1: 396, 404 (800); bee9faa8: 397, 403 (800). `git diff --stat refs/heads/main...HEAD -- . ':!docs/reviews'` shows 397 + 403 insertions outside `docs/`.

**Evidence:** `F2FC1/confine.txt`, `F2FC1/hermeticity.txt`, `F2FC1/bats-C.txt`

---

## Claim 26: 12-09 doc "Pre-mortem fallback": "over 500 lines, and no `docs/working/pre-mortem-*.md` for this branch; the one present belongs to another"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md` (Pre-mortem fallback)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file listing and the size; does not judge whether reusing §4 of the 12-04 doc satisfies step 1c.
**Legibility-target:** for-orchestrator-synthesis

`ls docs/working/pre-mortem-*` lists only `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`; the unit is 800 lines (Claim 25); §4 of the 12-04 doc is the bypass-family pre-mortem.

**Evidence:** `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`, `docs/working/research-2026-12-04-first-open-check-build.md` §4

---

## Claim 27: 12-09 doc pass records: pass 1 "One red, seven ambers, eleven greens ... ten override-log rows"; pass 2 "Two reds, five ambers, five greens ... Six override-log rows"; pass 3 "Four Incorrect claims"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md` Review-fix loop
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts against the rubric, the override log and the pass-3 report; does not re-verdict the passes' findings.
**Legibility-target:** for-orchestrator-synthesis

Rubric: pass 1 R1, A1-A7, C1-C11; pass 2 R2, R3, A8-A12, C12-C16. Override-log: 16 added rows naming `feat/first-open-host-tool` (10 + 6). The pass-3 report: `**Summary:** 29 verified, 5 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable` (`docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p3.md:9`), its Incorrect list naming claims 3b, 4b, 8b, 12 as the doc describes.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:13-72`, `docs/reviews/override-log.md`, `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p3.md:9`, `:653-657`

---

## Claim 28: 12-09 doc pass 1 A6: "the anchoring reason is printed only for a path with a slash or an interpreter's script"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md` Pass 1, A6 bullet (also rubric row A6 status)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the condition quoted in Claim 8; does not concern the later reason texts.
**Legibility-target:** for-author

The condition at `devcontainer-config/cc-first-open.sh:113` excludes words starting `/`, `-` or `@` and URLs, so an absolute path (`/usr/local/bin/tool`, which has a slash) gets the allowlist reason; the bats case asserts that. Precise version: "only for a relative path or an interpreter's relative script" (the 12-04 doc's §7 wording, "relative words").

**Evidence:** `devcontainer-config/cc-first-open.sh:113`, `test/cc-first-open.bats:171-176`

---

## Claim 29: 12-09 doc pass 3: "The header lists what the walk counts again, including linked instruction files." and commit bee9faa8 "the header lists what the walk counts again, including linked instruction files"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md` Pass 3 paragraph; commit bee9faa8 message, second bullet
**Type:** Reference / Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header text at bee9faa8 against the walk; does not concern the rest of the pass-3 paragraph (Claims 27, 30).
**Legibility-target:** for-author

The rewritten header lists "a file under .claude but its rules and CLAUDE.md" (`devcontainer-config/cc-first-open.sh:15`), which the walk does not count (Claim 3b: E3 shows `.claude/hooks/x.sh`, `.claude/output-styles/s.md` and `.claude/notes.txt` each `NCONF=0 STATE=on`). The list does include linked instruction files, as stated.

**Evidence:** `devcontainer-config/cc-first-open.sh:14-16`, `F2FC1/probe1-C.txt`

---

## Claim 30: 12-09 doc pass 3 "Both reds held under LC_ALL=C and C.UTF-8" ... "The owner's checkout still scans as 34 counted, none refused"; rubric R3 "(the owner's checkout scans as before: 34 counted, none refused)"; commits ce4da075 and bee9faa8 "34 counted, none refused"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md` Pass 3; `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:15`; commits ce4da075, bee9faa8
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's tool over `/workspace` at 2026-12-09T23:15:50Z and the R2/R3 fixtures under both locales; does not establish the count at ce4da075's own time (the checkout changes).
**Legibility-target:** for-orchestrator-synthesis

E4: `secs=5 NCONF=34 STATE=off ERR= BAD=0 REC=34 RUN=0`. E1/E2 and E3 pass and match in both locales.

**Evidence:** `F2FC1/probe2-workspace.txt`, `F2FC1/bats-C.txt`, `F2FC1/bats-UTF8.txt`, `F2FC1/probe1-C.txt`, `F2FC1/probe1-UTF8.txt`

---

## Claim 31: Rubric R3 status "A worktree holding a `.devcontainer` directory is refused, an older behaviour (C15)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arm order and `fo_rec`'s regular-file test; not executed.
**Legibility-target:** for-orchestrator-synthesis

The walk lets a `.devcontainer` directory through (`\( ! -type d -o -name .devcontainer \)`, `devcontainer-config/cc-first-open.sh:235`); for `.claude/worktrees/w/.devcontainer` the generic arm `*/.claude/*` (`:265`) matches before `*/.devcontainer)` (`:281`), and `fo_rec` refuses it: `[ -f "$r" ] || { FO_BAD+=("$1 (not a regular file)"); return 1; }` (`:190`).

**Evidence:** `devcontainer-config/cc-first-open.sh:190`, `:235`, `:265-281`

---

## Claim 32: Rubric A10 status "Fixed (pass-2 fix; the header list and the quoted-and-braced comment completed in the pass-3 fix)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:31`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "header list" half; the quoted-and-braced comment half is correct (Claim 7).
**Legibility-target:** for-orchestrator-synthesis

The pass-3 fix replaced a header list that matched the walk with one that overclaims (Claim 3b; `git diff ce4da075 bee9faa8 -- devcontainer-config/cc-first-open.sh` lines 14-16). The header list is not "completed": it now names files the walk never counts.

**Evidence:** `devcontainer-config/cc-first-open.sh:14-16`, `F2FC1/probe1-C.txt`

---

## Claim 33: Rubric A11 status "a lone `.MCP.json` case; the mutant now fails"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fall-through increment mutant on HEAD's tool; does not establish mutant coverage of other increments.
**Legibility-target:** for-author

E8: with `FO_NCONF=$((FO_NCONF + 1)); ` removed from the `*)` arm, `not ok 1 a configuration name in another case or spelling is walked and cannot be acknowledged`, failing at `printf 'x\n' > "$WS/.MCP.json"; launch; narrowed; ...`.

**Evidence:** `F2FC1/mutant-fallthrough.txt`, `test/cc-first-open.bats:242`

---

## Claim 34: Rubric C10 status "the fixes were fitted (tool 396 lines, unit 800)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:51`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tool's line count at HEAD; the unit total (800) still holds.
**Legibility-target:** for-author

True at d33c68a1 (396); the tool is 397 lines at ce4da075 and bee9faa8 (`wc -l`). The 12-09 doc's Size bullet already records 397.

**Evidence:** `devcontainer-config/cc-first-open.sh:397`

---

## Claim 35: Commit bee9faa8: "The new assertion fails against ce4da075's tool; 25 cases pass under both LC_ALL=C and C.UTF-8" and Notes "the walk still takes every non-ASCII path under .claude ...; those outside the first segment are counted and digested, not refused"

**Location:** commit bee9faa8 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tallies and the Notes' behaviour; does not verify "find's -path cannot stop at one segment" beyond find's glob `*` crossing `/` (a `-regex` could).
**Legibility-target:** for-author

E7 (bee9faa8 tests, ce4da075 tool): case 14 fails (also 9 and 10, on the changed reason text). E1/E2: 25/25 in both locales. E3: `.claude/hooks/café.sh` and `.claude/worktrees/w/docs/café.md` give `NCONF=1 BAD=0`.

**Evidence:** `F2FC1/x-bee-vs-ce4.txt`, `F2FC1/bats-C.txt`, `F2FC1/bats-UTF8.txt`, `F2FC1/probe1-C.txt`

---

## Claim 36: Commit ce4da075: "Case 14 fails against d5079cdb's tool; 25 cases pass" and "Links and worktrees under .claude stay acknowledgeable; a case pins that"

**Location:** commit ce4da075 message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The tallies are Verified (E7: case 14 fails, with 1, 9, 10 on text changes); the Incorrect verdict is carried by the worktree half, true neither at ce4da075 (any non-ASCII file in a worktree was refused) nor for a worktree holding a `.devcontainer` directory; already recorded by pass 3 (claim 12) and immutable.
**Legibility-target:** for-orchestrator-synthesis

At ce4da075 the arm read `if [[ "$p" == *[!\ -~]* ]] || ...` (`git diff ce4da075 bee9faa8`), refusing every non-ASCII path under `.claude/`; bee9faa8 narrowed it. Not a new finding.

**Evidence:** `F2FC1/x-ce4-vs-d507.txt`; `git diff ce4da075 bee9faa8 -- devcontainer-config/cc-first-open.sh`

---

## Claim 37: Commit d33c68a1: "Each fix has a case that fails against 90b2e60d's tool; 25 cases pass" and "a variant (.MCP.json, Settings.json, a .Claude directory) counts as configuration"

**Location:** commit d33c68a1 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The tally half is Verified (E7: R1→case 14, A1→10, A2→25, A6→9, C1→12 fail); the "a .Claude directory" half is imprecise: a `.Claude` directory counts only when it holds a gated name or a link.
**Legibility-target:** for-author

The walk's `.claude` clauses are `-ipath '*/.claude/<gated>'` or `-type l` (`devcontainer-config/cc-first-open.sh:230-233`), so `.Claude/notes.txt` is never listed (paraphrased — no quote available because this is the same expression quoted under Claim 3b; E3's `sub/.Claude/skills/x.md` is counted, a `.Claude` with only plain files would not be). Precise version: "a gated name under a `.Claude` directory".

**Evidence:** `F2FC1/x-d33-vs-90b.txt`, `devcontainer-config/cc-first-open.sh:229-235`

---

## Claim 38: Commit 90b2e60d: "the 24 cases are otherwise unchanged and pass ... The tool's header says it is not yet wired (399 lines)"

**Location:** commit 90b2e60d message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test diff and the line count; already recorded as rubric A12 (accepted-immutable).
**Legibility-target:** for-orchestrator-synthesis

`wc -l` at 90b2e60d: 399. The test diff also changes the device-link case's `bash -c` (Claim 19), which "otherwise unchanged" omits.

**Evidence:** `git diff 4d48214a 90b2e60d -- test/cc-first-open.bats`

---

## Claims Requiring Attention

### Incorrect
- **Claim 3b** (`devcontainer-config/cc-first-open.sh:15`): the header says the walk counts "a file under .claude but its rules and CLAUDE.md"; it counts only settings files, skills/agents/commands/workflows contents, links and non-ASCII names there. `.claude/hooks/x.sh`, `.claude/output-styles/s.md` and `.claude/notes.txt` each leave settings on (E3). A bee9faa8 regression of a list that was right at ce4da075. Fix: restore an accurate list, e.g. "a settings file or .mcp.json, a file under .claude's skills, agents, commands or workflows, a link or a non-ASCII name under .claude, each in any case" (no line growth).
- **Claim 29** (12-09 research doc pass-3 paragraph; commit bee9faa8): "the header lists what the walk counts again" — it lists more than the walk counts (Claim 3b). The doc line needs correcting with the header; the commit message is immutable.
- **Claim 32** (`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:31`, A10): "the header list ... completed in the pass-3 fix" — the pass-3 fix made it overclaim.
- **Claim 36** (commit ce4da075): "worktrees under .claude stay acknowledgeable" was false at that commit; already recorded by pass 3 and fixed in code by bee9faa8. No action beyond the existing record.

### Stale
- **Claim 34** (rubric C10): "tool 396 lines" — 397 since ce4da075.

### Mostly Accurate
- **Claim 14** (`devcontainer-config/cc-first-open.sh:342`, `:345`): present-tense callers true only of facc8648's wiring (rubric A5, acknowledged).
- **Claim 15b** (`devcontainer-config/cc-first-open.sh:390`): "the launcher calls this" — same as Claim 14.
- **Claim 18** (12-04 research §9): "facc8648's diff does not touch" `cc-first-open.sh` — that diff creates it; meant "does not edit".
- **Claim 28** (12-09 research pass-1 A6; rubric A6): "a path with a slash" — absolute paths with slashes get the allowlist reason; "relative path" is precise.
- **Claim 37** (commit d33c68a1): "a .Claude directory counts" — only one holding a gated name or a link.
- **Claim 38** (commit 90b2e60d): "otherwise unchanged" omits the `bash -c` change (rubric A12, accepted).

### Unverifiable
- **Claim 9** (`devcontainer-config/cc-first-open.sh:109-110`): Claude Code running hooks in the session's current directory needs a live Claude Code session; the code errs toward refusal either way.

No Incorrect verdict is a fabricated symbol, API or option, so nothing was added to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved at the output path below, structured per the code-fact-check skill, with `Commit: bee9faa8` as its first line.
- Answered: yes — all ten named claim groups checked, most by execution (bats under both locales, cross-revision runs, a mutant, fixture probes, a read-only scan of the owner's checkout).
- Out of scope: the imported 12-04 research doc's §1-§8 history beyond the lines §9 and the brief name; the docs/reviews copies from the earlier branch; Claude Code's own loading behaviour (Claim 9).
- Escalate: the header list at `devcontainer-config/cc-first-open.sh:14-16` overclaims what keeps settings off (Claim 3b), introduced by this pass's predecessor fix and echoed by the 12-09 research doc and rubric A10 (Claims 29, 32); a comment-and-doc fix, no line growth needed.
- Decisions I made: read "a file under .claude but its rules and CLAUDE.md" as a statement of what the walk counts (the sentence's own frame) rather than of what a configuration file may be; gave the present-tense caller comments Mostly accurate, as rubric A5 did, because the header's "NOT YET WIRED" qualifies them.
