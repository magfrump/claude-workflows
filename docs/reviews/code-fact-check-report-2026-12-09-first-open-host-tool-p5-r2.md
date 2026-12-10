Commit: 1fd5b8e8
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (claude-workflows)
**Scope:** branch feat/first-open-host-tool at 1fd5b8e8, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/failure-patterns.md, docs/working/research-2026-12-04-first-open-check-build.md, docs/working/research-2026-12-09-first-open-host-tool.md), plus the rubric docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md and the branch's commit messages (`git log refs/heads/main..HEAD --no-merges`). Final confirming pass, replicate 2 of 3.
**Checked:** 2026-12-09
**Total claims checked:** 35
**Summary:** 26 verified, 5 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

Hallucination log read (`docs/reviews/hallucination-patterns.md`); no claim matched a logged pattern. Execution logs live in the scratch dir `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f3fc2/` (written `$W/` below); every probe ran under `timeout`, in a temp dir created and entered in the same script, and none is still running. Line numbers are those of the file at 1fd5b8e8 (the shared block's diff line minus 27).

Executions (all exit codes and outputs in the named files):
- E1 `timeout 600 bats test/cc-first-open.bats` in the worktree, 2026-12-09T23:37Z, three runs: host default (C.UTF-8) rc=0 25/25 (`$W/bats-default.txt`); `LC_ALL=C.UTF-8` rc=0 (`$W/bats-cutf8.txt`); `LC_ALL=C` rc=1, case 12 failed at `:222` (`$W/bats-c.txt`). Reruns of case 12 alone under `LC_ALL=C`: 9 of 9 pass (`$W/bats-c-t12.txt`, `$W/p6/t12-*.txt`). A timing flake under load (FO_TIMEOUT=1 also bounds the walk), not a locale failure.
- E2 `$W/p4/probe-arms.sh` (sources HEAD's cc-isolated.sh and tool, builds 26 one-path fixtures, runs `fo_check`), under `LC_ALL=C` and `LC_ALL=C.UTF-8`, 23:40:04Z, rc=0 both: `$W/probe-arms-out.txt`. Same script on bee9faa8's tool: `$W/probe-arms-bee9faa8-out.txt`.
- E3 `$W/p1/probe-export.sh` (does `local LC_ALL=C` reach a child?) under `env -u LC_ALL`, rc=0; and `$W/p5/probe-locale.sh` (PATH shims for `find` and `jq` record their LC_ALL during a real `fo_check`) under `env -u LC_ALL LANG=C.UTF-8`, 23:40:23Z, rc=0: `$W/probe-locale-out.txt`.
- E4 `$W/p9/probe-cmd.sh` (fo_cmd / fo_prog on 26 command spellings), 23:42:32Z, rc=0: `$W/probe-cmd-out.txt`.
- E5 `$W/p8/probe-owner.sh` (read-only `fo_check /workspace`, record dir in scratch), 23:42:15Z, rc=0: `$W/probe-owner-out.txt`.
- E6 `$W/p10/cross.sh` (one commit's tests against another commit's tool), 23:43:56Z: `$W/cross-out.txt`, per-run `$W/p10/bats-tests-*-tool-*.txt`.
- E7 facc8648's test file run against HEAD's tool directory, which main's cc-isolated.sh does not source: `$W/bats-facc-tests-on-main-tool.txt`.
- E8 `scripts/confine-tests.sh --probe` and `scripts/hermeticity-lint --root .` in the worktree: `$W/gates-out.txt`.
- E9 GNU `find` 4.9.0 byte-range walk on `\xff`, `é` and `ſ` names, `LC_ALL=C` and `C.UTF-8`: `$W/probe-findrange-out.txt`.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every non-docs file in the worktree at 1fd5b8e8 (cc-isolated.sh, install.sh, cc-verify.sh, hooks/, every test but the tool's own); does not establish anything about the owner's installed copy on the host.

`rg -n 'cc-first-open|fo_launch|fo_trust|FO_CLAUDE' --glob '!docs/**' .` finds nothing outside the tool and `test/cc-first-open.bats` (paraphrased; no quote available because the claim is an absence of matches). The only caller is the test's setup: `source "$CONFIG_SRC/cc-first-open.sh"` (`test/cc-first-open.bats:28`).

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `test/cc-first-open.bats:24-28`

---

## Claim 2: "The second unit (Q-435 [3]; research doc §9) makes it a host tool (decision log row 71) ... Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5, research-2026-12-04-first-open-check-build.md."

**Location:** `devcontainer-config/cc-first-open.sh:4-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that both docs exist, that the first has a §5 "The check, as one unit", and that decision-log row 71 is the host-tool category; does not establish that §5's design matches the code.

`docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67` is `## 5. The check, as one unit`; `docs/decisions/log.md:94` is row 71, "Host-only tools are their own trust category"; §9 of the 12-04 doc exists (`research-2026-12-04-first-open-check-build.md:156`); Q-435 is `docs/human-author/answers-12-09-26.txt:14` (`Q-435: [3]`).

**Evidence:** `docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67`, `docs/decisions/log.md:94`, `docs/human-author/answers-12-09-26.txt:14`

---

## Claim 3: "Settings are on when the walk counts nothing (no settings file, .mcp.json, skill, subagent, command or workflow in any case or spelling, no link or non-ASCII name under .claude, no linked instruction file, no file that is not regular), or when the owner acknowledged the digest"

**Location:** `devcontainer-config/cc-first-open.sh:14-17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers every `FO_NCONF` increment (`:253`, `:258`, `:266`, `:244` via fo_linked, `:283`) against the list, and the on/off decision in `fo_check`; does not establish what Claude Code itself loads.

The decision matches: `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi` (`:314`), and otherwise on only when `FO_BAD` is empty and the record's first field equals the digest (`:316-318`). The five increments map onto the list. They are non-regular files (`:252-253`), exact settings and `.mcp.json` (`:257-258`), the generic `.claude` arm (`:265-266`: skills, agents, commands and workflows, links and non-ASCII names under `.claude`, case variants), linked instruction files (`:243-244`), and the fall-through (`:283`, `*) FO_NCONF=$((FO_NCONF + 1)); ...`). E2 agrees: `.claude/hooks/check.sh` and `.claude/Rules/r.md` count nothing (`state=on nconf=0`), and every listed class counts 1.

Two edges go past the list's wording, both failing closed:
- The walk's `-iname '.mcp.j*on'` (`:233`) also takes names that are no spelling of `.mcp.json`. E2's `.mcp.jxxon` counts and is refused as "another case or spelling".
- A `.claude` that is itself a link is counted, though it is not a link "under .claude". E2 `claude-filelink` gives `nconf=1`.

A precise version would say "...or any name the walk's `.mcp.j*on` takes, no `.claude` link or link or non-ASCII name under it...".

**Evidence:** `devcontainer-config/cc-first-open.sh:232-235`, `:243-244`, `:252-283`, `:314-318`; `$W/probe-arms-out.txt`

---

## Claim 4: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two external functions the tool calls; does not establish that no other external command is required (jq, find, sha256sum, timeout and stat are binaries, not functions).

`fo_vis` pipes to `scan_vis` (`:47`), and `fo_record_path` calls `projects_dir` (`:306`). They are defined at `devcontainer-config/cc-exit-scan.sh:1069` (`scan_vis() {`) and `devcontainer-config/cc-isolated.sh:85` (`projects_dir() {`). No other undefined function is called (paraphrased; no quote available because the check is the absence of other non-`fo_` function calls in a 397-line file).

**Evidence:** `devcontainer-config/cc-first-open.sh:44-48`, `:306`, `devcontainer-config/cc-exit-scan.sh:1069`, `devcontainer-config/cc-isolated.sh:85`

---

## Claim 5: "FO_MAX_READ ... # size of any checkout file the check reads"

**Location:** `devcontainer-config/cc-first-open.sh:25`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every file-content read in fo_scan, fo_jq, fo_rec, fo_frontmatter_runs, the three greps and fo_screen; does not establish that a size test and the read that follows see the same file (a TOCTOU swap is out of scope).

Every walked path that is a file is size-tested before any arm reads it: `elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then FO_ERR=...; break; fi` (`:254-255`). Named scripts and linked instruction files go through `fo_rec`, which tests `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ]` before `sha256sum` (`:191-192`). fo_screen's `jq .` (`:337`) reads only settings files that passed both tests. The install-file loop only tests existence (`[ -e "$FO_WS/$p" ]`, `:290`). Test 15 exercises the walk path.

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `:248-292`, `:335-339`; `test/cc-first-open.bats:254-259`

---

## Claim 6: "FO_TIMEOUT ... seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"; ":292 fo_due || true # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:26-27`, `:292`
**Type:** Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two walks' `timeout`, the shared deadline `FO_END` checked at `:250` (per file), in fo_jq's record loop (per record) and at `:287` (per named script), and the final check; does not establish that a single slow read (one grep, awk or sha256sum) is interrupted. Each read is only checked after it ends.

Both walks run under `timeout "$FO_TIMEOUT"` (`:229`, `:238`). After them, `FO_END=$((SECONDS + FO_TIMEOUT))` (`:247`), and `! fo_due || break` stands before each file (`:250`), each jq record (`fo_jq`, `! fo_due || break; case "$k" in`) and each named script (`:287`). The final `fo_due || true  # an overrun in the last file, record or script is reported too` (`:292`) sets FO_ERR, which `fo_check` reads (`[ -z "$FO_ERR" ] || return 0`, `:313`). fo_screen (`:322-340`) has no deadline check. E1: tests 12 and 13 pass. In one full-suite run under `LC_ALL=C`, case 12 failed (a 1 s FO_TIMEOUT that also bounds the walk is load-sensitive); 9 of 9 reruns passed.

**Evidence:** `devcontainer-config/cc-first-open.sh:221`, `:229-247`, `:250`, `:287`, `:292`, `:313`; `test/cc-first-open.bats:215-239`; `$W/bats-default.txt`, `$W/bats-c.txt`, `$W/bats-c-t12.txt`

---

## Claim 7: "fo_prog ... A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none). Everything else is in FO_BAD."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers fo_prog's two acceptance branches and fo_target's resolution (inside FO_WSR, regular file); does not establish what the interpreter does with later arguments (`node x.js` may load other files: the stated residual).

```bash
# devcontainer-config/cc-first-open.sh:78-79
if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :
elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :
```
(excerpt ends :79; enclosing fo_prog continues to :86 — read). E4: `node inspect tools/x.js` is refused, while `node tools/x.js`, bare `tools/x.js` and `node "$CLAUDE_PROJECT_DIR"/inspect` are accepted. fo_target refuses an absolute path outside `/workspace/`, `@`, `-` and empty words, and anything not a regular file inside the checkout (`:61-70`). E4 shows a missing file and a directory refused.

**Evidence:** `devcontainer-config/cc-first-open.sh:59-86`; `$W/probe-cmd-out.txt`

---

## Claim 8: Reason text "(not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)"

**Location:** `devcontainer-config/cc-first-open.sh:81`, `:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each spelling in E4 that receives this reason; does not establish the text's accuracy for spellings not probed.

Every E4 command given this reason is neither form. Examples: `/usr/local/bin/tool`, `npx ./tools/x.js`, `bash -x ./run.py` (the interpreter's first argument is `-x`), `"$CLAUDE_PROJECT_DIR"/missing.sh` (no file), `"$CLAUDE_PROJECT_DIR"/tools` (a directory), `python3 "$CLAUDE_PROJECT_DIR"`, and `.mcp.json`'s `node inspect tools/x.js`.

**Evidence:** `devcontainer-config/cc-first-open.sh:81`, `:114`; `$W/probe-cmd-out.txt`

---

## Claim 9: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled"

**Location:** `devcontainer-config/cc-first-open.sh:89-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three substitutions at `:97` and the word filter at `:101-106`; does not establish Claude Code's own expansion of these spellings.

`c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"` (`:97`). E4 accepts `"$CLAUDE_PROJECT_DIR"/run.py`, `${CLAUDE_PROJECT_DIR}/run.py`, `$CLAUDE_PROJECT_DIR/run.py`, `"${CLAUDE_PROJECT_DIR}/run.py"` and `"$CLAUDE_PROJECT_DIR/run.py"`. It refuses `"${CLAUDE_PROJECT_DIR}"/run.py` with "shell syntax the check does not model", and `$CLAUDE_PROJECT_DIRX/run.py` becomes `@RX/...` and is refused.

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`; `$W/probe-cmd-out.txt`

---

## Claim 10: "Claude Code runs these in the session's current directory ... only a script anchored at the project root resolves to the file digested." and the anchoring condition at the `t=` line (a relative path, or an interpreter's script, gets the anchoring reason; the rest the allowlist reason)

**Location:** `devcontainer-config/cc-first-open.sh:109-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which reason each unanchored first word or interpreter script gets; does not establish Claude Code's cwd behaviour (documentation claim, not run), and the recorded residual stands: `node inspect tools/x.js` (unanchored) gets the anchoring advice although anchoring it would still be refused.

`t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"` (`:111`). Then the anchoring branch needs `"$t" == */*`, or `t` being the interpreter's argument with `out[2]` unanchored (`:113`). E4 results:
- Anchoring reason: `python3 run.py`, `./run.py`-style relative paths, `node ./tools/x.js`, `tools/x.js`, and `node inspect tools/x.js` (the residual).
- Allowlist reason: `node inspect "$CLAUDE_PROJECT_DIR"/tools/x.js` (A16's fix), `bash -x ./run.py`, `npx ./tools/x.js` and bare `node`.

**Evidence:** `devcontainer-config/cc-first-open.sh:109-115`; `test/cc-first-open.bats:162-183`; `$W/probe-cmd-out.txt`

---

## Claim 11a: "local ... LC_ALL=C # byte ranges and ${p,,} must not depend on the host's locale" (bash's own matching)

**Location:** `devcontainer-config/cc-first-open.sh:226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `[[ ]]` range `[!\ -~]` and `${p,,}` at `:267`, which bash evaluates in its own process under the local LC_ALL; does not establish anything about the subprocesses fo_scan runs (Claim 11b).

Bash applies an assignment to a locale variable to its own matching, local or not. E2 gives identical refusals under `LC_ALL=C` and `C.UTF-8` (for example `.claude/w/.Claude/ſettings.json` refused under both).

**Evidence:** `devcontainer-config/cc-first-open.sh:226`, `:267`; `$W/probe-arms-out.txt`

---

## Claim 11b: the same comment, for the walk's byte range (`find ... -ipath '*/.claude/*[! -~]*'`) and case folding (`-ipath`, `-iname`)

**Location:** `devcontainer-config/cc-first-open.sh:226` (the walk at `:229-235`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which locale the walk's `find` (and jq, grep, awk, cut) runs under when the host does not export LC_ALL; does not establish a concrete mis-walk under any locale available here (only C, C.utf8 and POSIX are installed, and `localedef` has no sources).

`local LC_ALL=C` makes a shell variable, not an exported one, unless LC_ALL was already exported. Under `env -u LC_ALL`, E3's child prints `LC_ALL not in child env`. In a real `fo_check`, the shimmed `find` and `jq` record `find LC_ALL=<unset> LANG=C.UTF-8` and `jq LC_ALL=<unset> LANG=C.UTF-8`. So the walk's byte range `[! -~]` (`:233`) and its `-ipath`/`-iname` folding (`:229-233`) follow the host's locale: the "byte ranges" part of the comment does not hold for the walk.

Under C and C.UTF-8, E9 walks the same `\xff`, `é` and `ſ` paths, so nothing differs on this machine. Static inference, not run: under a dotless-i locale (`tr_TR.UTF-8`), glibc's FNM_CASEFOLD lowercases `I` to `ı`. `-ipath '*/.claude/skills/*'` would then not walk `.claude/SKILLS/x` or `.claude/SETTINGS.json` (ASCII, so the non-ASCII clause does not take them either), and a lone one would count nothing ("on"). That is the security critic's pass-4 candidate (`docs/reviews/security-review-2026-12-09-first-open-host-tool-p4.md:26`, `:75-76`). Tech-debt D5 asked for `LC_ALL=C` on the walk's `find` itself (`docs/reviews/tech-debt-triage-review-2026-12-09-first-open-host-tool-p4.md:162`).

**Evidence:** `devcontainer-config/cc-first-open.sh:226-235`; `$W/p1/probe-export.sh`, `$W/probe-locale-out.txt`, `$W/probe-findrange-out.txt`

---

## Claim 12: The generic `.claude` arm refuses (lowercase gated segment its spelling lacks; non-ASCII in the segment right after any `.claude/` on the lowercase path; any `.mcp.j…on`) while exact names, links under `.claude/` and a worktree's own files under `.claude/` stay acknowledgeable

**Location:** `devcontainer-config/cc-first-open.sh:265-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers E2's 26 fixtures under `LC_ALL=C` and `C.UTF-8` (bash side); does not establish behaviour where the walk itself misses a path (Claim 11b), nor fix the recorded leftmost-match residual, which E2 still shows (`.claude/skills/a/.CLAUDE/Skills/x.md` and `.claude/skills/a/.claude/Skills/x.md` counted, not refused). A directory link under `.claude/` is refused by fo_rec as "not a regular file".

```bash
# devcontainer-config/cc-first-open.sh:267-268
if [[ "/${p,,}" == */.claude/*([!/])[!\ -~]* || "/${p,,}" == */.mcp.j*([!/])on ]] || { [[ "/${p,,}" =~ (/\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$) ]] &&
     [[ "/$p" != *"${BASH_REMATCH[1]}"* ]]; }; then FO_BAD+=("$p (another case or spelling ...)")
```
(excerpt ends :268; the enclosing case arm continues to :272 — read.)

E2 results:
- Refused: `.claude/Skills/...`, `.claude/COMMANDS/...`, `.claude/Settings.Local.json`, `.claude/ſettings.json`, `.claude/café/x.md`, `.claude/w/.mcp.jſon`, `.claude/w/.Claude/ſettings.json`, `.claude/worktrees/w/.claude/ſkills/x.md` and `.claude/worktrees/w/.claude/Agents/a.md`.
- Counted and acknowledgeable: the exact skill, a file link, the nested exact skill, `.claude/worktrees/w/docs/café.md`, `.claude/w/café/x.md` and a `.claude` file link.
- Fall-through refusals (`:283`): `.Claude/settings.json`, `.MCP.json` and `sub/.mcp.jſon`.

**Evidence:** `devcontainer-config/cc-first-open.sh:256-283`; `test/cc-first-open.bats:241-247`; `$W/probe-arms-out.txt`

---

## Claim 13: "one refusal text for every variant" (commit 1fd5b8e8 bullet "A16, C17"; rubric C17 "Fixed (pass-4 fix): one text"; research 12-09 pass-4 "API F1 and F3: one refusal text for every variant")

**Location:** `devcontainer-config/cc-first-open.sh:268`, `:283`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the two variant-refusal strings; does not establish anything about other refusal rows (C18, declined).

Two texts remain. The generic arm says `(another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)` (`:268`). The fall-through says `(another case or spelling of a configuration name: not modelled)` (`:283`). They share a prefix, which is what the tests grep for (`test/cc-first-open.bats:242-245`). E2 prints both (`.Claude/settings.json` gets the short form, `.claude/Skills/...` the long one). Precise version: "one shared prefix for every variant".

**Evidence:** `devcontainer-config/cc-first-open.sh:268`, `:283`; `$W/probe-arms-out.txt`

---

## Claim 14: A2 caps: at most FO_SHOW matches per file kept, each cut to 500 bytes

**Location:** `devcontainer-config/cc-first-open.sh:275-280`
**Type:** Configuration / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three loops (imports, `.gitattributes`, `.gitmodules`/`.lfsconfig`); does not bound grep's own scan of a file up to FO_MAX_READ (C14, declined).

`grep -oE ... | head -n "$FO_SHOW" | cut -c1-500` (`:276`), `grep -m "$FO_SHOW" -E ... | cut -c1-500` (`:278`), `grep -m "$FO_SHOW" -iE ... | cut -c1-500` (`:280`). The imports use `head`, since `-m` counts lines, not `-o` matches. E1 test 25: `FO_INSTR` holds 24 entries (2 files, 2 imports and 20 imports) and `FO_HIDE` holds 20 from a 201-match file, with one entry at most 520 bytes ("path: " plus 500).

**Evidence:** `devcontainer-config/cc-first-open.sh:273-280`; `test/cc-first-open.bats:400-402`; `$W/bats-default.txt`

---

## Claim 15: "fo_due: true, with FO_ERR set, once the check has failed or the reads are past FO_END."

**Location:** `devcontainer-config/cc-first-open.sh:220-221`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function body; does not establish the behaviour with FO_END unset (then `${FO_END:-$SECONDS}` makes it a pure FO_ERR test).

`fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-reading ...}"; [ -n "$FO_ERR" ]; }` (`:221`). Tests 12 and 13 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:221`; `$W/bats-default.txt`

---

## Claim 16: Present-tense caller comments: fo_launch "called by the launch action before the container starts", "FO_CLAUDE is read by cc-isolated.sh", fo_trust "the launcher calls this left of `||`, where errexit is off"

**Location:** `devcontainer-config/cc-first-open.sh:342`, `:345`, `:390`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the callers on this branch and at facc8648; does not establish the second unit's wiring as built.

No launcher calls them on this branch (Claim 1). The header's "NOT YET WIRED" (`:3`) tells the reader so, and rubric A5 records it as acknowledged, with §9 listing the re-check. At facc8648 all three hold: `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi`, `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` before `devcontainer up`, and `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"` (`git show facc8648:devcontainer-config/cc-isolated.sh`, lines 887, 927, 1018). Precise version: "will call" until the second unit lands.

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `:342-345`, `:390`; facc8648 `devcontainer-config/cc-isolated.sh:887`, `:927`, `:1018`

---

## Claim 17: "Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude)."

**Location:** `devcontainer-config/cc-first-open.sh:352`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the message against the `FO_NCONF = 0` condition; does not establish anything about the acknowledged-digest message at `:351`.

The line prints when `FO_NCONF` is 0, which also means no case variant, no non-ASCII name under `.claude`, no linked instruction file and no non-regular matched file. The header (`:14-17`) lists those, but the message does not, so it is a subset of the conditions. The test greps this exact string (`test/cc-first-open.bats:61`).

**Evidence:** `devcontainer-config/cc-first-open.sh:14-17`, `:349-353`; `$W/probe-arms-out.txt`

---

## Claim 18: "Each step checked: the launcher calls this left of `||`, where errexit is off." (the step-checking half)

**Location:** `devcontainer-config/cc-first-open.sh:390-394`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mkdir/mktemp/printf/mv chain and its failure message; the caller half is Claim 16.

`if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp ...)" && printf ... > "$tmp" && mv -f -- "$tmp" "$rec"; }; then ... echo "ERROR: could not write ..." >&2; return 1` (`:391-394`). E1 test 18 calls it as `fo_trust ... || trc=$?` with a read-only projects dir: rc 1, "ERROR: could not write", no record.

**Evidence:** `devcontainer-config/cc-first-open.sh:373-397`; `test/cc-first-open.bats:277-290`; `$W/bats-default.txt`

---

## Claim 19: Rubric C19 status "Fixed (pass-4 fix): §9 bullet; `fo_scan` runs with `LC_ALL=C`" for "the walk's byte ranges and `${p,,}` followed the host's locale (D5, and the security critic's Turkish-locale candidate)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md` (row C19)
**Type:** Behavioral / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers whether the fix reaches the subject D5 and the security candidate named; does not establish a concrete failure under a locale installed here.

D5's location is `cc-first-open.sh:229-235 (find … -ipath '*/.claude/*[! -~]*') and :267` (`tech-debt-triage-review-...-p4.md:152`), and its fix was to "prefix the walk's `timeout … find` with `LC_ALL=C`" (`:162`). The security candidate names `${p,,}`, "find's `-ipath` and bracket ranges" (`security-review-...-p4.md:26`). The fix reaches only bash's half (`:267`, Claim 11a). The walk's `find` runs under the host's locale (Claim 11b, E3). The §9 bullet half is true (`research-2026-12-04-...md:173`).

**Evidence:** `docs/reviews/tech-debt-triage-review-2026-12-09-first-open-host-tool-p4.md:149-162`, `docs/reviews/security-review-2026-12-09-first-open-host-tool-p4.md:26`, `:75-76`; `$W/probe-locale-out.txt`

---

## Claim 20: §9 "What the second unit wires (all at facc8648, `git diff 22e0d3bb facc8648 -- <path>`)": `cc-isolated.sh` (+19 / -8) items, install.sh PAYLOAD, the hook's `host_tools` and header list, the three test files, the guide; §3 item 2 "+19 / -8"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:166-171`, `:64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every listed item against the diff of each path; does not establish the guide section's content beyond its presence (95 lines in the stat).

`git diff --numstat 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh` prints `19 8`. Its hunks hold each named item: `echo "cc-first-open.sh"` in host_tool_files; both `verify_host_tools ... cc-first-open.sh` calls; `source` after cc-exit-scan.sh; the `--trust-config` usage, parsing and dispatch; `fo_launch` before `devcontainer up`; `claude "${FO_CLAUDE[@]}"`; "refusing to launch, probe, register or acknowledge"; `compgen -G "$pd/*.profile"`. install.sh changes only PAYLOAD; the hook changes `host_tools` and its header list. `test/cc-isolated-functions.bats` adds the stub, the pins, the `--list` cases and the no-configuration and narrowed-launch cases, and no `--trust-config` case.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:166-171`; git diff 22e0d3bb..facc8648 of the named paths (command run in the worktree)

---

## Claim 21: §9 "Inert on main ... Its tests source `cc-isolated.sh` for `scan_vis` and `projects_dir`, then the tool itself ... the cases are otherwise as at facc8648, except the device-link case's `bash -c`"; "brings over from facc8648 only ..."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:158-162`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 4d48214a (tool, tests and doc identical to facc8648) and 90b2e60d's test diff; does not re-verify the copied review records byte for byte.

`git diff --quiet facc8648 4d48214a` holds for the tool, the tests and this doc. facc8648→90b2e60d changes in the tests only the header comment, the `source` line in setup, and `source "$1/cc-first-open.sh"` in the device-link `bash -c`. The hook pin is real: `test/hooks/live-verify-gate.bats:396` `@test "the hook's host_tools regex names exactly host_tool_files, no more"`.

**Evidence:** `test/cc-first-open.bats:1-8`, `:24-28`, `:267`; `test/hooks/live-verify-gate.bats:396`

---

## Claim 22: "all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers facc8648's test file against this branch's devcontainer-config (main's cc-isolated.sh); does not reproduce the exact main commit (b716675e) used then.

E7: 24 `not ok`; `fo_launch: command not found` appears for the other 23; case 2 fails on `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]`.

**Evidence:** `$W/bats-facc-tests-on-main-tool.txt`

---

## Claim 23: Sizes and counts: "the tool (398 lines), its tests (388)" at facc8648; "791 ... at 90b2e60d (399, 392); 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"; "24 pass at 90b2e60d; 25 after ..."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:12`, `:25-26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `wc -l` of both files at each commit and the `@test` counts; does not re-derive pr-prep's code-line counter beyond these two files.

`git show <c>:<f> | wc -l` gives the following line counts for the tool and the tests: facc8648 398/388, 90b2e60d 399/392, d33c68a1 396/404, ce4da075, bee9faa8 and 1fd5b8e8 397/403. `@test` counts are 24 at facc8648 and 90b2e60d, and 25 at HEAD.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:25-26`; per-commit `git show | wc -l` (run in the worktree)

---

## Claim 24: "`scripts/confine-tests.sh --probe` exit 3 ... `scripts/hermeticity-lint --root .` (passes, 140 files)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this sandbox at 23:4xZ; does not establish confinement on another host.

E8: `confine rc=3`; `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`, rc=0.

**Evidence:** `$W/gates-out.txt`

---

## Claim 25: Pass records: pass 1 "One red, seven ambers, eleven greens"; pass 2 "Two reds, five ambers, five greens"; pass 4 "No red; four ambers"; "ten", "six" and "five" override-log rows; "the owner's checkout scans as before (34 counted, none refused)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:40`, `:50`, `:53`, `:57`, `:59`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers rubric row counts per pass, the 2026-12-09 override-log row count, and a read-only scan of /workspace now; does not establish /workspace's state at the time of each pass.

The rubric holds R1 and A1-A7 with C1-C11 for pass 1, R2-R3 with A8-A12 and C12-C16 for pass 2, and A13-A16 for pass 4. The override log has 21 rows for `feat/first-open-host-tool` (10 + 6 + 5). E5: `state=off nconf=34 nbad=0 err=` in 3 s. The pass-3 report's summary is `29 verified, 5 mostly accurate, 0 stale, 4 incorrect` ("Four Incorrect claims").

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md`; `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p3.md:9`; `$W/probe-owner-out.txt`

---

## Claim 26: "Tech-debt D5 and the security critic's Turkish-locale candidate: `fo_scan` runs with `LC_ALL=C`, so the byte ranges and `${p,,}` do not depend on the host's locale; the suite passes under `C` and `C.UTF-8`."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:62`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the mechanism for the walk's find (D5's subject); the suite-passes half holds (E1, with one load flake of case 12 under C); does not establish a failure under an installed locale.

As Claims 11b and 19: the local LC_ALL does not reach `find` (E3), so the walk's `[! -~]` and `-ipath` folding still follow the host locale. Only bash's `[!\ -~]` and `${p,,}` (`:267`) are pinned.

**Evidence:** `devcontainer-config/cc-first-open.sh:226-235`; `$W/probe-locale-out.txt`; `$W/bats-c.txt`, `$W/bats-cutf8.txt`

---

## Claim 27: Pass 4: ".Claude/ſettings.json or .mcp.jſon [below a deeper .claude/] was counted and digested but neither refused nor modelled ... two fixtures ... both were acknowledgeable at bee9faa8"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two fixtures on bee9faa8's tool and on HEAD's; does not cover other deeper-`.claude` spellings beyond E2's list.

On bee9faa8's tool, `w-mcp-long-s` and `w-Claude-long-s` give `nconf=1 bad=` (counted, acknowledgeable). On HEAD, both are refused (E2).

**Evidence:** `$W/probe-arms-bee9faa8-out.txt`, `$W/probe-arms-out.txt`

---

## Claim 28: Failure-pattern grep "matched FP-029, 072, 073, 075, 118, 119, 120, 132, 144, 157, 164, 170, 178, 202, 205"; "FP-210 (a configuration name matched in one case while its consumer may match in any)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:8`, `:66`; `docs/failure-patterns.md:352`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the grep's output on main and on HEAD and FP-210's text and ref; does not judge the classification.

The stated grep prints exactly those 15 IDs on both main and HEAD. FP-029 is a dead link to an unmerged branch's file, FP-132 a "fallback-inert-in-every-reachable-case". FP-210 at `docs/failure-patterns.md:352` names the case-sensitive config-name match, with `ref:docs/working/research-2026-12-09-first-open-host-tool.md` (exists).

**Evidence:** `docs/failure-patterns.md:171`, `:217`, `:274`, `:352`

---

## Claim 29: Commit 1fd5b8e8 Notes: "A local LC_ALL=C in fo_scan also applies to the jq and grep it runs"

**Location:** commit 1fd5b8e8 message body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a host whose environment does not export LC_ALL (the common case); when the caller has already exported LC_ALL, the local does reach children (E3's second case).

E3: with LC_ALL unset in the environment, the child sees no LC_ALL. In a real `fo_check`, the shimmed jq records `jq LC_ALL=<unset> LANG=C.UTF-8`, and find records the same. grep, awk and cut are children too. The commit's other claim, "C19: fo_scan runs with LC_ALL=C, so the byte ranges and ${p,,} do not follow the host's locale", is Incorrect for the walk for the same reason (Claim 26).

**Evidence:** `$W/p1/probe-export.sh`, `$W/probe-locale-out.txt`

---

## Claim 30: Commit 1fd5b8e8: "two fixtures pin it (both acknowledgeable at bee9faa8, refused now, under C and C.UTF-8)"; "25 cases pass under LC_ALL=C and C.UTF-8; the owner's checkout still scans as 34 counted, none refused"; "Size: 800 code lines"

**Location:** commit 1fd5b8e8 message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers E2, E1, E5 and file sizes now; one of my three full-suite runs had case 12 fail under C from load (a 1 s FO_TIMEOUT), and it passed 9 of 9 alone, so "25 pass" holds as a deterministic claim but the case is timing-sensitive.

E2, E5 and E1 support each part; 397 + 403 = 800.

**Evidence:** `$W/probe-arms-out.txt`, `$W/probe-arms-bee9faa8-out.txt`, `$W/probe-owner-out.txt`, `$W/bats-*.txt`

---

## Claim 31: Commit bee9faa8: "The new assertion fails against ce4da075's tool; 25 cases pass under both LC_ALL=C and C.UTF-8"

**Location:** commit bee9faa8 message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers bee9faa8's tests against ce4da075's tool; does not re-run bee9faa8's own suite in both locales (HEAD's was run).

E6: bee9faa8's tests on ce4da075's tool fail cases 9, 10 and 14. Case 14 fails at `:246`, `run ! grep -Eq '(agents/a|docs/caf.*)\.md \(another'`, the new assertion.

**Evidence:** `$W/cross-out.txt`, `$W/p10/bats-tests-bee9faa8-tool-ce4da075.txt`

---

## Claim 32: Commit ce4da075: "Case 14 fails against d5079cdb's tool; 25 cases pass."

**Location:** commit ce4da075 message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers ce4da075's tests against d5079cdb's tool (the merge before the fix); does not establish which assertion in 14 trips first.

E6: cases 1, 9, 10 and 14 fail.

**Evidence:** `$W/p10/bats-tests-ce4da075-tool-d5079cdb.txt`

---

## Claim 33: Commit ce4da075: "Links and worktrees under .claude stay acknowledgeable; a case pins that"

**Location:** commit ce4da075 message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers file links and a worktree's ASCII-named own files; does not cover directory links, which are refused, and that refusal predates the commit.

E2: a file link (`.claude/hooks/link.sh`) and a nested exact skill are acknowledgeable. A directory link (`.claude/skills/shared -> ../../tdir`) is refused with `(not a regular file)` from fo_rec's `[ -f "$r" ] || { FO_BAD+=("$1 (not a regular file)"); return 1; }` (`devcontainer-config/cc-first-open.sh:190`). Precise version: "links to files". It fails closed.

**Evidence:** `devcontainer-config/cc-first-open.sh:186-190`; `$W/probe-arms-out.txt`

---

## Claim 34: Commit d33c68a1: "Each fix has a case that fails against 90b2e60d's tool; 25 cases pass."

**Location:** commit d33c68a1 message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers d33c68a1's tests on 90b2e60d's tool; maps cases to fixes by test name, not by mutating each fix separately.

E6 fails cases 9 (A6), 10 (A1), 12 (C1), 14 (R1) and 25 (A2): one per fix.

**Evidence:** `$W/p10/bats-tests-d33c68a1-tool-90b2e60d.txt`, `$W/cross-out.txt`

---

## Claim 35: §8/§9 and 12-09 "Pre-mortem fallback": "no `docs/working/pre-mortem-*.md` for this branch; the one present belongs to another"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the directory listing at HEAD; does not judge whether §4 of the 12-04 doc is an adequate pre-mortem.

The only match is `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`, which belongs to another branch.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:30`

---

## Claims Requiring Attention

### Incorrect
- **Claim 11b** (`devcontainer-config/cc-first-open.sh:226`): `local LC_ALL=C` is not exported, so the walk's `find` (its `[! -~]` byte range and `-ipath`/`-iname` folding) and jq, grep and awk run under the host's locale. Fix: `LC_ALL=C timeout ... find` on both walks (`:229`, `:238`), as D5 proposed, or `local -x`; or narrow the comment to bash's own matching.
- **Claim 19** (rubric row C19): "Fixed" is wrong for D5's subject (the walk at `:229-235`) and for the security candidate's find half. Only `:267` is pinned.
- **Claim 26** (`docs/working/research-2026-12-09-first-open-host-tool.md:62`): the same mechanism claim for the walk.
- **Claim 29** (commit 1fd5b8e8 Notes): "also applies to the jq and grep it runs" is false when LC_ALL is not already exported. The commit is immutable, so the correction belongs in the doc and rubric.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`cc-first-open.sh:14-17`): the counted set also includes any `.mcp.j*on` name (for example `.mcp.jxxon`) and a `.claude` that is itself a link.
- **Claim 13** (`cc-first-open.sh:268`, `:283`; rubric C17; commit 1fd5b8e8): two refusal texts share a prefix, not one text.
- **Claim 16** (`cc-first-open.sh:342`, `:345`, `:390`): present-tense caller comments are true only at facc8648's wiring (acknowledged A5).
- **Claim 17** (`cc-first-open.sh:352`): the "on" message omits non-ASCII names, linked instruction files and non-regular files.
- **Claim 33** (commit ce4da075): links to files stay acknowledgeable; directory links under `.claude/` are refused.

### Unverifiable
- None. Claim 11b's tr_TR consequence is static inference inside an executed verdict; it would take a host with a `tr_TR.UTF-8` locale (and locale sources to build one here) to run.

## Hallucination-pattern candidate (not written: the brief forbids touching tracked files other than this report)
- **`local LC_ALL=C` claimed to apply to child processes** — a non-exported local does not reach the environment of commands fo_scan runs (find, jq, grep) unless the caller already exported LC_ALL. First seen 2026-12-09, this report. The orchestrator may append it to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved at the output path below, structured per the code-fact-check skill, with `Commit: 1fd5b8e8` as its first line.
- Answered: yes. All ten brief items were checked, nearly all by execution (bats in three locales, fixture probes, cross-commit test runs, a read-only scan of /workspace).
- Out of scope: copied review records under docs/reviews other than the 12-09 rubric's rows cited, and the second unit's wiring beyond facc8648's diff.
- Escalate: the LC_ALL fix does not reach the walk's `find` (Claims 11b, 19, 26 and 29). Rubric C19 is marked Fixed but D5's subject is untouched. Under a dotless-i host locale, `.claude/SKILLS/x` or `.claude/SETTINGS.json` would likely not be walked and settings would go on. That is inferred, not run, and needs that locale together with a case-insensitive filesystem. A 0-line fix exists (`LC_ALL=C` before `timeout ... find`, about 9 characters on each of two lines). Separately, test 12 (FO_TIMEOUT=1, which also bounds the walk) failed once in three full-suite runs under load.
- Decisions I made: split the LC_ALL comment into bash-side (Verified) and walk-side (Incorrect) claims. I rated the present-tense caller comments Mostly accurate rather than Incorrect, because the header discloses that the tool is not wired.
