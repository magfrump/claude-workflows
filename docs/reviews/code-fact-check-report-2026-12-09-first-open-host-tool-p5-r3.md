Commit: 1fd5b8e8
Fact-check runs: 1 (replicate 3 of k=3, final confirming pass)
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (feat/first-open-host-tool)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/failure-patterns.md, the two research docs), plus the branch's commit messages (`git log refs/heads/main..HEAD --no-merges`) and the rows and statuses of docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md
**Checked:** 2026-12-09
**Total claims checked:** 29
**Summary:** 24 verified, 3 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) was read first. No claim here matches a logged pattern. The two Incorrect verdicts (Claims 12b and 24) are one defect: a mechanism misunderstanding about `local` and the environment, not an invented symbol.

Execution logs are in the replicate's working directory, `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f3fc3/` (called `F3/` below). The probes are `F3/probe1.txt`…`F3/probe5.txt`. Each one creates its own temp dir under `F3/`, aborts if that fails, and removes the dir afterwards.

| Id | Command (cwd `F3/` unless noted) | Exit | Time (UTC) | Output |
|---|---|---|---|---|
| E1 | `LC_ALL=C timeout 600 bats <wt>/test/cc-first-open.bats` | 0 (25/25) | 2026-12-09T23:37:01Z | `F3/bats-C.log` |
| E2 | `LC_ALL=C.UTF-8 timeout 600 bats <wt>/test/cc-first-open.bats` | 0 (25/25) | 2026-12-09T23:37:23Z | `F3/bats-U.log` |
| E3 | `timeout 120 bash probe1.txt` under `LC_ALL=C`, `LC_ALL=C.UTF-8`, and `env -u LC_ALL LANG=C.UTF-8` (28 fixtures) | 0, 0, 0; all three outputs identical | 2026-12-09T23:38:30Z | `F3/probe1-C.log`, `F3/probe1-U.log`, `F3/probe1-LANG.log` |
| E4 | `timeout 60 bash probe2.txt`: shims for `find`, `jq` and `grep` that log `LC_ALL`/`LANG`, then a `fo_check`. Run with `env -u LC_ALL LANG=C.UTF-8` and with `LC_ALL=C.UTF-8` | 0, 0 | 2026-12-09T23:39:41Z | `F3/probe2-LANG.log`, `F3/probe2-U.log` |
| E5 | `timeout 60 bash probe3.txt <tool>`: the pass-4 fixtures, run against bee9faa8's tool and HEAD's, under C and C.UTF-8 | 0 | 2026-12-09T23:40:3xZ | `F3/probe3.log` |
| E6 | `timeout 60 bash probe4.txt`: 21 `fo_cmd` spellings | 0 | 2026-12-09T23:43:06Z | `F3/probe4.log` |
| E7 | `timeout 200 bash probe5.txt`: a read-only `fo_check /workspace`, with its record dir in scratch, under C and C.UTF-8 | 0, 0 | 2026-12-09T23:43:14Z | `F3/probe5.log` |
| E8 | 4d48214a's tests against HEAD's launcher and tool, from a `git archive` copy | 1 | 2026-12-09T23:40:58Z | `F3/old24.log` |
| E9 | Cross-revision runs (tests@X against tool@Y; HEAD's other `devcontainer-config` files), copies under `F3/` | 1 each | 2026-12-09T23:41:07Z, 23:44:56Z | `F3/x-head-vs-bee-C.log`, `F3/x-head-vs-bee-C.UTF-8.log`, `F3/x-bee-vs-ce4-C.log`, `F3/x-bee-vs-ce4-C.UTF-8.log`, `F3/x-ce4-vs-d50-C.log`, `F3/x-d33-vs-90b-C.log` |
| E10 | `timeout 60 scripts/confine-tests.sh --probe` and `timeout 120 scripts/hermeticity-lint --root .` (cwd: the worktree) | 3; 0 | 2026-12-09T23:46Z | `F3/confine.log`, `F3/herm.log` |

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every tracked file at HEAD outside the tool, its tests and `docs/` (including `cc-isolated.sh`, `install.sh`, `cc-verify.sh`, `hooks/` and the other tests). It does not establish anything about installed copies on the owner's host.

`git grep -n 'cc-first-open\|fo_launch\|fo_trust\|FO_CLAUDE' HEAD -- ':!docs' ':!test/cc-first-open.bats' ':!devcontainer-config/cc-first-open.sh'` returns nothing (paraphrased — no quote available because the claim covers absence of code, no matching grep results). On main, the name appears only in `docs/roadmap.md`, the briefs and the 12-03 research doc. The branch does not change `cc-isolated.sh` or `install.sh` (`git diff --numstat refs/heads/main...HEAD -- . ':!docs'` lists only the tool and its tests).

**Evidence:** `git grep` at HEAD and `refs/heads/main`; `devcontainer-config/cc-first-open.sh:3`
**Legibility-target:** for-author

---

## Claim 2: "The second unit (Q-435 [3]; research doc §9) makes it a host tool (decision log row 71): installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing."

**Location:** `devcontainer-config/cc-first-open.sh:4-5`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the planned wiring as it stands at facc8648 and decision-log row 71's definition of a host tool. It does not establish that the second unit will land exactly that wiring.

At facc8648, `cc-isolated.sh` adds `echo "cc-first-open.sh"` to `host_tool_files()`. It sources the tool only inside `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then` (facc8648 `devcontainer-config/cc-isolated.sh:752-756`). `install.sh`'s `PAYLOAD=(… cc-verify.sh cc-first-open.sh link-claude-home.sh …)` gains the name. `docs/decisions/log.md:94` is row 71, "Host-only tools are their own trust category".

**Evidence:** `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh`; `docs/decisions/log.md:94`
**Legibility-target:** for-author

---

## Claim 3: "Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5, research-2026-12-04-first-open-check-build.md."

**Location:** `devcontainer-config/cc-first-open.sh:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both paths exist and that §5 exists. It does not establish that §5's content matches the tool.

Both files exist. The 12-03 doc has `## 5. The check, as one unit` (`docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67`).

**Evidence:** `docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67`; `docs/working/research-2026-12-04-first-open-check-build.md:1`
**Legibility-target:** for-author

---

## Claim 4: "Settings are on when the walk counts nothing (no settings file, .mcp.json, skill, subagent, command or workflow in any case or spelling, no link or non-ASCII name under .claude, no linked instruction file, no file that is not regular)"

**Location:** `devcontainer-config/cc-first-open.sh:14-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `FO_NCONF` increment (`:217`, `:253`, `:258`, `:266`, `:283`) against the list, using 28 fixtures in three locale settings. It does not establish the recorded leftmost-match residual, which is counted but not refused.

Every increment maps to an item on the list:
- `fo_linked`, `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true` (`:217`), is the linked instruction file.
- `if [ -e … ] && [ ! -f … ] && [ ! -d … ]; then FO_NCONF=…` (`:252-253`) is the non-regular file.
- The exact settings / `.mcp.json` arm (`:258`) is the settings file and `.mcp.json`.
- The generic `.claude` arm (`:265-266`) covers skills, agents, commands and workflows, links, non-ASCII names and variants under an exact `.claude/`.
- The fall-through arm, `*) FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (another case or spelling of a configuration name: not modelled)")` (`:283`), covers variants of `.mcp.json` and `.claude`.

Two items in the list are broader than the code:
- **"no … non-ASCII name under .claude".** E3 `rules_nonascii` (`.claude/rules/café.md`) gives `NCONF=0 STATE=on`. The rules arm, `*/.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p" ;;` (`:264`), precedes the generic arm, so a non-ASCII rules file is listed, not counted. The header's next clause, "instruction files (unless linked) … are listed, not gated" (`:19`), covers this case, so a careful reader can reconcile the two.
- **"no file that is not regular".** The test at `:252` sees only paths the walk prints. A FIFO with an unwalked name (for example under `.claude/hooks/`) is never seen. E3 shows that walked names are caught: `fifo_gitattr` and `fifo_envrc` each give `NCONF=1 BAD=1`.

The precise version would read: "no non-ASCII name under .claude outside its rules and CLAUDE.md", and "no walked name that is not a regular file". Both gaps leave settings on only for files Claude Code does not treat as configuration, so the outcome is fail-safe.

**Evidence:** `devcontainer-config/cc-first-open.sh:14-19`, `:217`, `:252-253`, `:258`, `:264-266`, `:283`; E3 (`F3/probe1-C.log`, `F3/probe1-U.log`, `F3/probe1-LANG.log`)
**Legibility-target:** for-author

---

## Claim 5: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the external function calls in the tool and where those functions are defined. It does not establish anything about `jq` or other binaries.

The only non-`fo_` names that look like function calls are `scan_vis`, `projects_dir`, and two names inside comments or jq (`source_lines_ok`, `to_entries`). `scan_vis() {` is defined at `devcontainer-config/cc-exit-scan.sh:1069` and `projects_dir() {` at `devcontainer-config/cc-isolated.sh:85`. Sourcing the tool alone defines neither (`type: scan_vis: not found`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069`, `devcontainer-config/cc-isolated.sh:85`, `devcontainer-config/cc-first-open.sh:47`, `:306`, `:337`, `:391`
**Legibility-target:** for-author

---

## Claim 6: "FO_MAX_READ … # size of any checkout file the check reads"

**Location:** `devcontainer-config/cc-first-open.sh:25`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every read in `fo_scan`, `fo_rec`, `fo_jq`, `fo_frontmatter_runs`, the three greps and `fo_screen`. It does not establish a bound against a file that grows between the `stat` and the read (TOCTOU).

There are two gates:
- **Walked files.** `elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then FO_ERR=…; break; fi` (`:254-255`) runs before the `case`, so it bounds every walked regular file that any arm then reads (jq, awk, grep, sha256sum).
- **Named scripts and linked files.** `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR=…; return 1; }` (`:191`) runs in `fo_rec` before `sha256sum`. This covers named scripts and linked instruction files, which the walk may not have printed.

`fo_screen`'s `jq .` reads only `FO_SETTINGS` entries, which already passed `FO_MAX_BYTES` (`:122`). The `FO_INSTALL` loop only runs `[ -e ]`. Bats case 15 ("a matched file over FO_MAX_READ is never read whole") passes in E1 and E2.

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `:254-255`, `:122`, `:288-291`; E1, E2
**Legibility-target:** for-author

---

## Claim 7: "FO_TIMEOUT … # seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:26-27`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both `find` runs, the deadline set after them, and the three `fo_due` checkpoints plus the final one. It does not establish how long a single operation between checkpoints can overrun (it is reported afterwards, not cut short), or the one-second granularity of `$SECONDS`.

- **Each walk.** Each `find` runs under `timeout "$FO_TIMEOUT"` (`:229`, `:238`).
- **The deadline.** `FO_END=$((SECONDS + FO_TIMEOUT))` (`:247`) is set after both walks.
- **Checkpoints.** `! fo_due || break` runs per walked file (`:250`) and per jq record (`:166`), and `for p in "${FO_NAMED[@]}"; do ! fo_due || break; …` covers each named script (`:287`).
- **The screen.** `fo_screen` (`:322-340`) calls no `fo_due`.

Bats cases 12 and 13 (the last file, one file's records, the named scripts) pass in E1 and E2.

**Evidence:** `devcontainer-config/cc-first-open.sh:166`, `:221`, `:229`, `:238`, `:247-250`, `:287`, `:292`; E1, E2
**Legibility-target:** for-author

---

## Claim 8: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none)."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both branches of `fo_prog` and `fo_target`'s resolution. It does not establish what an acknowledged script imports or reads (a stated residual).

```bash
# devcontainer-config/cc-first-open.sh:78-79
  if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :
  elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :
```
(excerpt ends :79; enclosing fo_prog() continues to :86 — read)

`fo_target` resolves the path with `readlink -f` and requires `case "$r" in "$FO_WSR"/*)` and `[ -f "$r" ]` (`:67-69`). E6: `node inspect "$CLAUDE_PROJECT_DIR"/x.js` is refused, `node "$CLAUDE_PROJECT_DIR"/x.js` resolves to `x.js`, and bats case 10's `node inspect tools/srv.js` is refused.

**Evidence:** `devcontainer-config/cc-first-open.sh:59-71`, `:76-86`; E6 (`F3/probe4.log`); E1
**Legibility-target:** for-author

---

## Claim 9: Reason text "(not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)"

**Location:** `devcontainer-config/cc-first-open.sh:81`, `:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the inputs probed in E6 and the bats lists in cases 9 and 10. It does not establish that the text is the most helpful one for every refused shape.

The text appeared only where it is true:
- an anchored missing file (`"$CLAUDE_PROJECT_DIR"/missing.sh`)
- a directory (`"$CLAUDE_PROJECT_DIR"/d`)
- `node /workspace/missing.js`
- `$CLAUDE_PROJECT_DIR_X/x.sh`
- an interpreter whose first argument is an option or a bare word with an anchored script after it (`bash +x "$CLAUDE_PROJECT_DIR"/x.sh`, `node inspect "$CLAUDE_PROJECT_DIR"/x.js`)
- bats case 9's second list (`/usr/local/bin/tool`, `node -e 1`, a URL, `run.py`, `npx some-tool`, `echo hi`, `npx ./x.js`)

**Evidence:** `devcontainer-config/cc-first-open.sh:81`, `:112-114`; E6; E1 (case 9)
**Legibility-target:** for-author

---

## Claim 10: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled … A literal @ is refused before @R stands in … and so is a first word holding ="

**Location:** `devcontainer-config/cc-first-open.sh:89-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three substitutions at `:97` and the word rules at `:98-107`, for the spellings in E6. It does not establish shell equivalence for a `$CLAUDE_PROJECT_DIR` value that holds blanks (bare expansion would split it).

The substitution order is `"$CLAUDE_PROJECT_DIR"` → `${CLAUDE_PROJECT_DIR}` → `$CLAUDE_PROJECT_DIR` (`:97`). E6 results:

| Spelling | Result |
|---|---|
| `"$CLAUDE_PROJECT_DIR"/x.sh`, `"$CLAUDE_PROJECT_DIR/x.sh"`, `${CLAUDE_PROJECT_DIR}/x.sh`, `"${CLAUDE_PROJECT_DIR}/x.sh"`, `$CLAUDE_PROJECT_DIR/x.sh` | resolve to `x.sh` |
| `"${CLAUDE_PROJECT_DIR}"/x.sh` | refused as shell syntax (it becomes `"@R"/x.sh`, and `"` is outside `[^A-Za-z0-9@._/+:,%=-]`) |
| `'$CLAUDE_PROJECT_DIR'/x.sh` | refused |
| `X=1 "$CLAUDE_PROJECT_DIR"/x.sh` | refused, `(a leading assignment)` |
| `"$CLAUDE_PROJECT_DIR"/x.sh a=b` (an `=` in a later word) | modelled |

The `@` check (`:96`) runs before the substitution.

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`; E6 (`F3/probe4.log`)
**Legibility-target:** for-author

---

## Claim 11: "Claude Code runs these in the session's current directory, which a cd moves: only a script anchored at the project root resolves to the file digested." The condition gives the anchoring reason to a relative path or an interpreter's unanchored script, and the allowlist reason to the rest.

**Location:** `devcontainer-config/cc-first-open.sh:109-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which reason each probed shape receives, and that every unanchored script word is refused. It does not establish Claude Code's hook cwd behaviour (taken from the 12-04 research). It also does not establish whether the advice can be followed for option-value shapes (`node inspect x.js` and `bash +x x.sh` get the anchoring advice, but the anchored forms are still refused: the recorded residual, rubric A16).

```bash
# devcontainer-config/cc-first-open.sh:111-114
  t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"
  if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then
    if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* && ( "$t" == */* || ( "$t" != "${out[0]}" && "${out[2]:-}" != @R/* && "${out[2]:-}" != /workspace/* ) ) ]]; then FO_BAD+=("… (a relative path follows the session's current directory; …)")
    else FO_BAD+=("… (not an in-checkout file named by a path with a slash, …)"); fi; return 0; fi
```
(excerpt ends :114; enclosing fo_cmd() continues to :116 — read)

E6 results:
- The anchoring reason went to `python3 x.sh`, `node inspect x.js` and `bash +x x.sh`. Bats case 9's first list (`python3 run.py`, `./run.py`, `bash scripts/../run.py`) also gets it.
- The allowlist reason went to an anchored third word (`node inspect "$CLAUDE_PROJECT_DIR"/x.js`, `bash +x "$CLAUDE_PROJECT_DIR"/x.sh`).
- Anchored forms (`@R/…`, `/workspace/…`) reach `fo_prog`.

**Evidence:** `devcontainer-config/cc-first-open.sh:109-116`; E6; E1 (case 9)
**Legibility-target:** for-author

---

## Claim 12a: "local … LC_ALL=C  # byte ranges and ${p,,} must not depend on the host's locale" (the bash-side tests)

**Location:** `devcontainer-config/cc-first-open.sh:226`, as used at `:266-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash's own `${p,,}`, `[!\ -~]` glob and `=~` regex inside `fo_scan`. It does not establish the same for the child processes `fo_scan` runs (Claim 12b).

A `local LC_ALL=C` switches bash's own locale for the function, even when `LC_ALL` is not exported. With `env -u LC_ALL LANG=C.UTF-8 bash -c 'p=É; f(){ local LC_ALL=C; echo "in:${p,,}"; …}; f; echo "after:${p,,}"'` the result is `in:É` and `after:é`. So the setting is in effect inside and is restored on return. E3 gives identical results under C, C.UTF-8 and LANG-only.

**Evidence:** `devcontainer-config/cc-first-open.sh:226`, `:266-268`; E3; inline bash check (output quoted above)
**Legibility-target:** for-author

---

## Claim 12b: The same comment, for the walk's byte range (`find … -ipath '*/.claude/*[! -~]*'`, and `-ipath`/`-iname` case folding)

**Location:** `devcontainer-config/cc-first-open.sh:226`, as applied to `:229-235`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what locale `find`, `jq` and `grep` see when `fo_scan` runs with `LC_ALL` absent from the caller's environment (the usual host shell, where only `LANG` or `LC_*` is set). It does not establish a concrete mis-walk. Only C and C.utf8 exist here, and `find` is bfs 4.1.1, so neither a `tr_TR` dotless-i fold nor GNU find's collating ranges could be run.

A bash `local` of a variable that is not already exported is not exported. `find` runs in a subshell as `timeout "$FO_TIMEOUT" find …` (`:229`), so it takes the caller's environment. E4 with `env -u LC_ALL LANG=C.UTF-8` logged `find LC_ALL=unset LANG=C.UTF-8`, `grep LC_ALL=unset LANG=C.UTF-8` and `jq LC_ALL=unset LANG=C.UTF-8`. With `LC_ALL=C.UTF-8` exported by the caller, the same shims logged `LC_ALL=C`. That is the only setting the branch's tests used ("the suite passes under C and C.UTF-8"), so the tests never exercised the unexported case.

The walk's own byte range `[! -~]` and its `-ipath`/`-iname` folding therefore still follow the host's `LANG`/`LC_CTYPE`/`LC_COLLATE`. Two exposures remain, both unverified here:
- The security pass-4 candidate: a dotless-i locale, where `-ipath '*/.claude/settings.json'` may not match `SETTINGS.json`.
- The GNU-find collation-range candidate.

A reader editing the find expression would believe it runs under C.

**Evidence:** `devcontainer-config/cc-first-open.sh:226`, `:229-238`; E4 (`F3/probe2-LANG.log`, `F3/probe2-U.log`); `docs/reviews/security-review-2026-12-09-first-open-host-tool-p4.md:75-76`
**Legibility-target:** for-author

---

## Claim 13: The case and spelling rules. The walk takes any case of the gated names, `.mcp.j*on`, and non-ASCII paths under `.claude/`. The generic arm refuses a lowercase gated segment its own spelling lacks, a non-ASCII character in the segment after any `.claude/` (lowercase path), and any `.mcp.j…on`. Exact names, links under `.claude/`, and files inside a worktree under `.claude/` stay acknowledgeable.

**Location:** `devcontainer-config/cc-first-open.sh:229-235`, `:265-268`, `:283`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 28 E3 fixtures and 4 E5 fixtures under C, C.UTF-8 and LANG-only, plus bats case 14. It does not establish the recorded leftmost-match residual: E3 `deep_variant_after_exact` (`.claude/skills/a/.CLAUDE/Skills/x`) and `variant_then_exact` (`.claude/Skills/a/.claude/skills/b/x`) are counted (`NCONF=1`) but not refused (`BAD=0`). It also does not establish behaviour on a folding filesystem, or the walk's locale (Claim 12b).

```bash
# devcontainer-config/cc-first-open.sh:267-268
        if [[ "/${p,,}" == */.claude/*([!/])[!\ -~]* || "/${p,,}" == */.mcp.j*([!/])on ]] || { [[ "/${p,,}" =~ (/\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$) ]] &&
             [[ "/$p" != *"${BASH_REMATCH[1]}"* ]]; }; then FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
```
(excerpt ends :268; enclosing case arm continues to :272 — read)

E3, identical under all three settings:

| Fixtures | Result |
|---|---|
| exact `settings.json`; a link `.claude/hooks/l.sh`; `.claude/worktrees/w/docs/café.md`; `.claude/worktrees/w/.claude/settings.json`; a link inside a worktree; `.claude/w/É`; `workflows/w.js` | counted, not refused |
| `.claude/Settings.local.json`, `.CLAUDE/settings.json`, `.Claude` (a link), `.MCP.json`, `.mcp.jsxon`, `sub/.mcp.jſon`, `.claude/é/x`, `.claude/lock-é`, `.claude/w/.claude/Skills/x`, `.claude/w/.claude/Éx`, `.claude/w/.CLAUDE/éx` | refused |

E5 at HEAD refuses `.claude/w/.Claude/ſettings.json` and `.claude/w/.mcp.jſon`. Bats case 14 passes (E1, E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `:265-272`, `:283`; E3, E5, E1, E2
**Legibility-target:** for-author

---

## Claim 14: The A2 caps. At most FO_SHOW matches per file are kept, each cut to 500 bytes.

**Location:** `devcontainer-config/cc-first-open.sh:276`, `:278`, `:280`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three greps (imports, `.gitattributes`, `.gitmodules`/`.lfsconfig`). It does not establish the time `grep` spends scanning a file up to FO_MAX_READ before the cap applies (rubric C14, Won't-Fix).

- **Imports.** `grep -oE '…' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500` (`:276`) caps the total number of matches, including several on one line.
- **`.gitattributes` and `.gitmodules`/`.lfsconfig`.** Each uses `grep -m "$FO_SHOW" … | cut -c1-500` (`:278`, `:280`).
- **Bytes.** GNU `cut -c` counts bytes.

Bats case 25 asserts `"${#FO_INSTR[@]}" -eq 24` (2 files + 2 + 20 imports), `"${#FO_HIDE[@]}" -eq 20`, and a 900-byte line kept at ≤ 520 with its prefix. It passes in E1 and E2.

**Evidence:** `devcontainer-config/cc-first-open.sh:273-280`; `test/cc-first-open.bats:400-402`; E1, E2
**Legibility-target:** for-author

---

## Claim 15: "fo_due || true  # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:292`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the final call sets `FO_ERR` once `SECONDS > FO_END`, and that `fo_check` then returns with the settings off. It does not establish detection of an overrun under one second (`$SECONDS` is whole seconds).

`fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-reading …}"; [ -n "$FO_ERR" ]; }` (`:221`). `fo_check` then runs `[ -z "$FO_ERR" ] || return 0` (`:313`). Bats case 12's second half (the only file is slow) and case 13 pass (E1, E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:221`, `:287-292`, `:309-320`; E1, E2
**Legibility-target:** for-author

---

## Claim 16: Present-tense caller comments: `fo_launch` "called by the launch action before the container starts", `FO_CLAUDE` "is read by cc-isolated.sh", `fo_trust` "the launcher calls this left of `||`"

**Location:** `devcontainer-config/cc-first-open.sh:342`, `:345`, `:390`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comments against main (nothing calls the tool) and against facc8648's wiring. It does not establish the second unit's final wiring.

On main nothing calls these functions (Claim 1). The header's "NOT YET WIRED" (`:3`) qualifies them. At facc8648 all three hold:
- `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` runs before `devcontainer up`.
- `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"` reads `FO_CLAUDE`.
- `fo_trust "$ws" "$pid" "$fo_digest" || trc=$?` calls `fo_trust` left of `||`.

These line numbers are facc8648 `devcontainer-config/cc-isolated.sh:927`, `:1018` and `:887`. The precise version is the future tense ("will be called"). This is the open rubric row A5 (acknowledged; §9 lists the re-check).

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `:342-346`, `:390`; facc8648 `devcontainer-config/cc-isolated.sh:887`, `:927`, `:1018`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "Each step checked" (fo_trust's record write)

**Location:** `devcontainer-config/cc-first-open.sh:390-393`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `mkdir`, `mktemp`, the `printf` redirect and `mv` under a caller where errexit is off. It does not establish cleanup if the process is killed mid-write.

```bash
# devcontainer-config/cc-first-open.sh:391-393
  if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp "$(projects_dir)/.first-open.XXXXXX")" \
         && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then
    [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write $(fo_vis "$rec"). Nothing recorded." >&2; return 1
```
(excerpt ends :393; enclosing fo_trust() continues to :397 — read)

Bats case 18 calls `fo_trust … || trc=$?` against a read-only `projects_dir`. It gets `trc=1`, the `ERROR: could not write` message, no `Acknowledged`, and no record (E1, E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:373-397`; `test/cc-first-open.bats:277-290`; E1, E2
**Legibility-target:** for-author

---

## Claim 18: "The first-open check (devcontainer-config/cc-first-open.sh), not yet wired: tests source cc-isolated.sh (scan_vis, projects_dir), then the tool."

**Location:** `test/cc-first-open.bats:3-4`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `setup()` and the device-link case. It does not establish anything beyond this file.

`setup()` runs `source "$CONFIG_SRC/cc-isolated.sh"` and then `source "$CONFIG_SRC/cc-first-open.sh"` (`test/cc-first-open.bats:24-28`). The device-link case's `bash -c` sources both, in the same order (`:268`).

**Evidence:** `test/cc-first-open.bats:3-4`, `:24-28`, `:268`
**Legibility-target:** for-author

---

## Claim 19: "Inert on main. Nothing sources or runs cc-first-open.sh … the bless does not hash it … the cases are otherwise as at facc8648, except the device-link case's bash -c, which sources the tool too."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:161`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's launcher, installer, bless list and the test diff 4d48214a..90b2e60d. It does not establish later changes, which the paragraph attributes to the 12-09 doc.

- **Bless list.** HEAD's `cc-isolated.sh` is main's, and its `host_tool_files()` does not name the tool (Claim 1).
- **Test copy.** `git diff --stat facc8648 4d48214a -- test/cc-first-open.bats devcontainer-config/cc-first-open.sh` is empty.
- **Test changes.** 4d48214a..90b2e60d changes only the header comment, one `source` line in setup, and the `bash -c` at the device-link case (paraphrased — no quote available because the claim is about a diff's extent; the diff is three hunks).

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:161`; `git diff 4d48214a 90b2e60d -- test/cc-first-open.bats`
**Legibility-target:** for-author

---

## Claim 20: "What the second unit wires … cc-isolated.sh (+19 / -8): …" (and the bullets for install.sh, the hook, the tests and the guide)

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-175`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed item against `git diff 22e0d3bb facc8648 -- <path>`. It does not establish that the list is all the second unit must do beyond what it names.

`git diff --numstat` gives `19 8 devcontainer-config/cc-isolated.sh`. Every item in the cc-isolated.sh bullet is in that diff:
- `host_tool_files()`
- both `verify_host_tools` calls
- sourcing after `cc-exit-scan.sh`
- `--trust-config DIGEST [WS]` in usage and parsing, and the `fo_trust` dispatch
- `fo_launch` before `up`
- `"${FO_CLAUDE[@]}"`
- "or acknowledge" in the refusal text
- `compgen -G "$pd/*.profile"` for `--list`

The other bullets hold too. `install.sh`'s PAYLOAD and the hook's `host_tools` regex and header list each change by one name. The tests' diff has the stub, the pins, the `--list` cases, the no-configuration case and the narrowed-launch case, and no `--trust-config` case. The guide diff adds the section and the refusal row.

**Evidence:** `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh test/cc-isolated-functions.bats test/cc-verify.bats test/install-host.bats guides/cc-isolated-usage.md`
**Legibility-target:** for-author

---

## Claim 21: "On main it does not, so all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset FO_CLAUDE)."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 4d48214a's tests run against HEAD's (= main's) launcher. It does not cover any other test file.

E8: 24 `not ok`, 23 occurrences of `fo_launch: command not found`, and case 2 failing on `` `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]' failed``.

**Evidence:** E8 (`F3/old24.log`)
**Legibility-target:** for-author

---

## Claim 22: Verification section. The `confine-tests` probe exits 3; the hermeticity lint passes on 140 files; there are 24 cases at 90b2e60d and 25 after; size 791 (399 + 392), then 800 (396 + 404), then 800 (397 + 403).

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24-26`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts by `wc -l` and `grep -c '^@test'` at each revision, and the probe and lint today. It does not establish pr-prep step 1a's exact counting rule beyond the fact that it matches the sum of the two files' lines.

- **Probe and lint (E10).** `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` with exit 3, and `hermeticity-lint: 140 test file(s) checked`.
- **Line counts.** 90b2e60d has 399 + 392, d33c68a1 has 396 + 404, and ce4da075, bee9faa8 and 1fd5b8e8 have 397 + 403.
- **Cases.** `@test` counts are 24 at facc8648, 4d48214a and 90b2e60d, and 25 from d33c68a1 on.

**Evidence:** E10 (`F3/confine.log`, `F3/herm.log`); `git show <rev>:<file> | wc -l` per revision
**Legibility-target:** for-author

---

## Claim 23: "… no docs/working/pre-mortem-*.md for this branch; the one present belongs to another …"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files present at HEAD. It does not establish whether pr-prep's R2 note supports skipping a rerun.

The only match is `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` (paraphrased — no quote available because the claim is about directory contents). §4 of the 12-04 doc is the bypass-family pre-mortem.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:83-97`
**Legibility-target:** for-author

---

## Claim 24: "fo_scan runs with LC_ALL=C, so the byte ranges and ${p,,} do not depend on the host's locale". Same claim: rubric C19 "Fixed … fo_scan runs with LC_ALL=C" (for "the walk's byte ranges"), and commit 1fd5b8e8 Notes: "A local LC_ALL=C in fo_scan also applies to the jq and grep it runs".

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:63`; `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:64`; commit 1fd5b8e8 message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case where the caller has not exported `LC_ALL`, which is the normal host case. It does not establish a concrete mis-walk in any locale available here (none differed: E3 LANG-only matches C).

This is the same defect as Claim 12b. E4 shows `find`, `grep` and `jq` running with `LC_ALL=unset LANG=C.UTF-8` while `fo_scan`'s `local LC_ALL=C` is in effect, so the commit's "also applies to the jq and grep it runs" is false in that case. The rubric's C19 names "the walk's byte ranges", which are `find`'s and are not fixed. The doc's supporting evidence, "the suite passes under C and C.UTF-8", came from runs that exported `LC_ALL`, which masks the gap.

**Evidence:** E4 (`F3/probe2-LANG.log` vs `F3/probe2-U.log`); `devcontainer-config/cc-first-open.sh:226-235`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: "one refusal text for every variant". Same claim: rubric C17 "Fixed (pass-4 fix): one text", and commit 1fd5b8e8 "one refusal text for every variant".

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:64`; `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:62`; commit 1fd5b8e8
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two arms that refuse variants. It does not judge whether two phrasings are acceptable.

Two texts remain, and they share a lead:
- The generic arm: `(another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)` (`:268`).
- The fall-through arm: `(another case or spelling of a configuration name: not modelled)` (`:283`).

E3 shows both on one kind of input: `.claude/w/.MCP.json` gets the first and `.MCP.json` the second. The pass-4 fix did remove the old question-form text ("matched by the walk … another case of a configuration name?"), which was F1's complaint. The precise version is "one lead text (a shared prefix) for every variant".

**Evidence:** `devcontainer-config/cc-first-open.sh:268`, `:283`; `git diff bee9faa8 1fd5b8e8 -- devcontainer-config/cc-first-open.sh`; E3
**Legibility-target:** for-author

---

## Claim 26: FP-210 entry, and "Failure-pattern entry: FP-210 (a configuration name matched in one case while its consumer may match in any)"

**Location:** `docs/failure-patterns.md:352`; `docs/working/research-2026-12-09-first-open-host-tool.md:67`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the ID is unique, that the cause and fix vocabulary are in the file's tables, and that the `ref:` path exists. It does not establish whether a separate pattern was warranted.

The entry reads `- **FP-210** 2026-12-09 symptom:config-file-name-matched-case-sensitively-… cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-12-09-first-open-host-tool.md`. Main has no FP-210. `guard-misses-subject` is defined at `docs/failure-patterns.md:61` and `fail-closed` at `:88`. The doc's failure-pattern grep, re-run against main's file, gives the 15 IDs it lists.

**Evidence:** `docs/failure-patterns.md:61`, `:88`, `:352`; `docs/working/research-2026-12-09-first-open-host-tool.md:7`, `:67`
**Legibility-target:** for-author

---

## Claim 27: Rubric rows and statuses. Pass tallies 1/7/11 and 2/5/5; pass 4 found no red and four ambers (A13-A16). A14 says "two fixtures, both acknowledgeable at bee9faa8". The pass-3 fact-check found four Incorrect. Five override-log rows were added in pass 4.

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:14-66`; `docs/working/research-2026-12-09-first-open-host-tool.md:36-65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row counts, the A14 premise, the pass-3 summary line and the override-log count. C17 and C19's "Fixed" statuses are verdicted separately (Claims 25 and 24).

- **Pass tallies.** Pass 1 has R1, A1-A7 and C1-C11; pass 2 has R2, R3, A8-A12 and C12-C16; pass 4 has A13-A16 and C17-C20.
- **Pass 3.** The pass-3 report's header reads `**Summary:** 29 verified, 5 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable`.
- **Override log.** The log has 21 rows naming `feat/first-open-host-tool`, and bee9faa8..1fd5b8e8 adds 5.
- **A14 premise.** E5 with bee9faa8's tool gives `.claude/w/.Claude/ſettings.json NCONF=1 BAD=0` and `.claude/w/.mcp.jſon NCONF=1 BAD=0` under C and C.UTF-8. At HEAD both give `BAD=1`.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p3.md:9`; `docs/reviews/override-log.md`; E5 (`F3/probe3.log`)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: The commit messages' test and scan claims

**Location:** commits d33c68a1, ce4da075, bee9faa8, 1fd5b8e8, 90b2e60d
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each fix commit's "fails against <previous> tool", its "25 cases pass" and "Size: 800", and "the owner's checkout still scans as 34 counted, none refused". The scan is time-varying: it is true as of 2026-12-09T23:43Z. This claim does not establish the scan at each commit's own time.

- **"Fails against" (E9).** d33c68a1's tests against 90b2e60d's tool fail cases 9, 10, 12, 14 and 25, which are A6, A1, C1, R1 and A2: "each fix has a case". ce4da075's tests against d5079cdb's tool fail case 14 (also 1, 9 and 10, on changed texts). bee9faa8's tests against ce4da075's tool fail case 14 at the worktree-file assertion (`run ! grep -Eq '(agents/a|docs/caf.*)\.md \(another'`), "the new assertion".
- **1fd5b8e8's fixtures.** HEAD's tests against bee9faa8's tool fail case 14 at its first line, because of the new fall-through text. E5 confirms the two named fixtures directly.
- **25 cases pass (E1, E2).** Under C and C.UTF-8. In E9, case 12 failed once under C.UTF-8 against bee9faa8 (timing, under load), which no commit claims otherwise.
- **The owner's checkout (E7).** `NCONF=34 STATE=off ERR= BAD=0` under both locales, in 3 s.
- **Size.** 397 + 403 = 800.
- **90b2e60d.** "the 24 cases are otherwise unchanged" omits the `bash -c` edit (rubric A12, accepted as immutable).

**Evidence:** E1, E2, E5, E7 (`F3/probe5.log`), E9 logs; `git log refs/heads/main..HEAD --no-merges`
**Legibility-target:** for-author

---

## Claims Requiring Attention

### Incorrect
- **Claim 12b** (`devcontainer-config/cc-first-open.sh:226`): `local LC_ALL=C` is not exported when the caller has not exported `LC_ALL`, so `find` (its `[! -~]` range and its `-ipath`/`-iname` folding), `grep` and `jq` still run under the host's `LANG`/`LC_*`. Either export it inside the function (`local -x LC_ALL=C`, or `export` after the `local`; 0 lines) or narrow the comment to bash's own tests.
- **Claim 24** (`docs/working/research-2026-12-09-first-open-host-tool.md:63`; rubric C19 `:64`; commit 1fd5b8e8 Notes): this is the same defect stated in the docs. "the walk's byte ranges" and "also applies to the jq and grep it runs" are false in the unexported case. The tests always exported `LC_ALL`, which masked the gap.

### Mostly Accurate
- **Claim 4** (`devcontainer-config/cc-first-open.sh:14-16`): "non-ASCII name under .claude" excludes rules and `.claude/CLAUDE.md`, and "file that is not regular" applies only to walked names.
- **Claim 16** (`devcontainer-config/cc-first-open.sh:342`, `:345`, `:390`): the present-tense caller comments hold only for facc8648's wiring. This is open rubric row A5, deferred to the second unit.
- **Claim 25** (`docs/working/research-2026-12-09-first-open-host-tool.md:64`; rubric C17; commit 1fd5b8e8): two refusal texts remain, with a shared lead. It is not one text.

## Escalations

- **Claims 12b and 24, to the orchestrator and the security-reviewer.** The pass-4 C19 fix (the Turkish-locale and collating-range candidates) reaches bash's `${p,,}` and glob, but not the walk. On a host whose shell sets only `LANG`/`LC_CTYPE`, the walk's `find` folds and ranges by that locale. Under `tr_TR.UTF-8` with GNU find, `-ipath '*/.claude/skills/*'` may not match `.claude/SKILLS/…`. Nothing else walks that path, so it would count as no configuration, which matches the shape of the R1 premise. This could not be run here (no tr_TR locale, and bfs rather than GNU find). A one-word fix (`local -x LC_ALL=C`) costs 0 lines; a test that runs `fo_check` under `env -u LC_ALL` would cost about 1 line. The tool is at 397 of ~400 lines and the unit at 800 of ~800.
- **Claim 25, to api-consistency-reviewer, if a text judgement is wanted.** C17's "one text" is two texts.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved at the output path below, structured per the code-fact-check skill, with `Commit: 1fd5b8e8` as its first line.
- Answered: yes. All ten brief items were checked: items 1-8 against code, bats under C and C.UTF-8 (and LANG-only for the probes), fixture probes and `fo_cmd` probes; items 9-10 against `git diff 22e0d3bb facc8648`, line and test counts per revision, cross-revision bats runs, and a read-only `fo_check` of `/workspace`.
- Out of scope: Claude Code's own behaviour (what `--setting-sources user` drops, hook cwd, whether a filesystem folds names), which comes from the 12-04 probe and was not re-run here. Locales other than C and C.utf8, and GNU find, are not available here.
- Escalate: Claims 12b/24 (the unexported `LC_ALL`), to the orchestrator and security-reviewer; Claim 25, to api-consistency-reviewer.
- Decisions I made: I split the `:226` comment into 12a (bash side, Verified) and 12b (walk side, Incorrect), and counted Claim 24 separately because it is stated in three other artifacts. I did not add a hallucination-pattern entry, since no symbol or API was invented.
