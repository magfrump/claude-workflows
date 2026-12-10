Commit: bee9faa8
Fact-check runs: 1 (replicate 3 of k=3, final confirming pass)
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (feat/first-open-host-tool)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (cc-first-open.sh, test/cc-first-open.bats, docs/failure-patterns.md, the two research docs), plus the branch's commit messages (`git log refs/heads/main..HEAD --no-merges`) and the rows and statuses of docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md
**Checked:** 2026-12-09
**Total claims checked:** 26
**Summary:** 18 verified, 3 mostly accurate, 1 stale, 4 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The nearest logged class is "a specific measured value quoted from an artifact set" (test tallies, line counts). Every count on this branch was recomputed (Claims 18, 19, 21, 22, 25) and none matches that pattern.

Execution provenance. All commands ran with cwd `/workspace/.worktrees/wt-2026-12-09-first-open-host-tool`, under `timeout`, on 2026-12-09 between 23:11 and 23:19 UTC. Captured output is in `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f2fc3/` (written `F2FC3/` below). Each probe script makes its own temp dir under F2FC3 and aborts if that fails. It sources `devcontainer-config/cc-isolated.sh` and then the tool, the order test setup uses.

| ID | Command | Exit | Started (UTC) | Output |
|---|---|---|---|---|
| E1 | `timeout 300 bats test/cc-first-open.bats` | 0 (1..25, all ok) | 23:11:52 | `F2FC3/bats-first-open.txt` |
| E2 | `LC_ALL=C` and `LC_ALL=C.UTF-8 timeout 300 bats test/cc-first-open.bats` | 0, 0 (1..25 each) | 23:18:05 | `F2FC3/bats-C.txt`, `F2FC3/bats-C.UTF-8.txt` |
| E3 | `LC_ALL={C,C.UTF-8} timeout 120 bash F2FC3/probe-case.sh "$PWD/devcontainer-config"` (22 fixture checkouts through `fo_check`) | 0, 0 | 23:13:33 | `F2FC3/probe-case-C.txt`, `F2FC3/probe-case-C.UTF-8.txt` |
| E4 | `timeout 60 bash F2FC3/probe-cmd.sh "$PWD/devcontainer-config"` (`fo_cmd` and `fo_prog` called directly) | 0 | 23:15:38 | `F2FC3/probe-cmd.txt` |
| E5 | `timeout 200 bash F2FC3/probe-owner.sh "$PWD/devcontainer-config" /workspace` (read-only `fo_check` of the owner's checkout, record dir in F2FC3) | 0 | 23:14:55 | `F2FC3/probe-owner.txt` |
| E6 | `timeout 320 bash F2FC3/probe-old.sh "$PWD"` (4d48214a's tests and tool, `cc-isolated.sh` as on main) | 0 (bats inside: 24 not ok) | 23:14:55 | `F2FC3/probe-old.txt` |
| E7 | `timeout 330 bash F2FC3/probe-regress.sh "$PWD" TESTS TOOL [fallthrough]` for (bee9faa8, ce4da075), (ce4da075, d5079cdb), (d33c68a1, 90b2e60d), and (bee9faa8, bee9faa8 with the fall-through `FO_NCONF` increment removed) | 0 (each bats run reports status 1) | 23:16:27 | `F2FC3/probe-regress.txt` |
| E8 | `timeout 120 scripts/hermeticity-lint --root .`; `timeout 60 scripts/confine-tests.sh --probe` | 0; 3 | 23:18:05 | `F2FC3/hermeticity.txt`, `F2FC3/confine.txt` |

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every tracked non-doc file on main and on this branch (launcher, install.sh PAYLOAD, cc-verify.sh, hooks, tests); does not cover the tool's own test file, which sources it by design, or copies that tests make without sourcing them (`test/cc-host-tool-sources.bats` copies `cc-*.sh`, then reads only the entry points' source lines).
**Legibility-target:** for-orchestrator-synthesis

`git grep -n 'first-open\|first_open\|fo_launch\|fo_trust\|FO_CLAUDE' refs/heads/main -- . ':!docs' ':!archive'` finds only `test/questions-doc.bats:30` (a Q-entry fixture slug). On HEAD, the only non-doc references are the tool itself and `test/cc-first-open.bats:28` `source "$CONFIG_SRC/cc-first-open.sh"`. `devcontainer-config/install.sh:121` is `PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)`, which has no `cc-first-open.sh`. `devcontainer-config/cc-isolated.sh:749-750` sources only `cc-exit-scan.sh`.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/cc-isolated.sh:749-750`, `test/cc-host-tool-sources.bats:29`, `test/cc-first-open.bats:28`

---

## Claim 2a: "Settings are on when the walk counts nothing (in any spelling: .mcp.json, or a file under .claude but its rules and CLAUDE.md; …)". Also stated as fixed: research doc "the header lists what the walk counts again", commit bee9faa8 "the header lists what the walk counts again", rubric A10 "the header list … completed in the pass-3 fix"

**Location:** `devcontainer-config/cc-first-open.sh:14-16`; `docs/working/research-2026-12-09-first-open-host-tool.md:57`; `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:32` (A10 status); commit bee9faa8 body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the walk at `:229-235` (find expression) and the case arms at `:256-284` count for a plain regular file under an exact `.claude/`; does not establish that any of the uncounted files loads anything in Claude Code (a lone hook script, a `.bak` or a worktree README runs nothing unless a settings file names it).
**Legibility-target:** for-author

The walk does not take "a file under .claude" in general. Under `.claude/` it takes only these predicates:

```sh
# devcontainer-config/cc-first-open.sh:230-233 (excerpt of the find in fo_scan; the expression continues to :235 — read)
\( -ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*' \
   -o -ipath '*/.claude/agents/*' -o -ipath '*/.claude/commands/*' -o -ipath '*/.claude/workflows/*' \
   -o -path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md' -o \( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \) \
   -o -iname '.mcp.j*on' -o -ipath '*/.claude/*[! -~]*' -o -name CLAUDE.md ...
```

That is: the settings names, the four gated directories, links, and non-ASCII paths. E3 counts nothing (`NCONF=0 STATE=on`) under both locales for `.claude/hooks/x.sh`, `.claude/output-styles/s.md`, `.claude/settings.json.bak`, a FIFO at `.claude/hooks/f`, and `.claude/worktrees/w/README.md`. Each of those is a file under `.claude` that is neither a rule nor `CLAUDE.md`. The pass-2 header listed the counted set correctly: "a settings file, .mcp.json, skill, subagent, command, workflow, link under .claude, another spelling of one, or a file that is not regular", as shown in the bee9faa8 diff of `:14-16`. The pass-3 rewrite widened that list past what the code counts. The launch message at `:352`, "no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude", matches the code. The behaviour is fail-safe for the uncounted files, since none of them is configuration. But a reader of the header would expect, for example, a lone `.claude/hooks/x.sh` or an output style to turn settings off, and it does not. The three "fixed" statements (research doc, commit, rubric A10) assert a corrected list that is not correct.

**Evidence:** `devcontainer-config/cc-first-open.sh:14-16`, `:229-235`, `:256-284`, `:352`; `F2FC3/probe-case-C.txt`, `F2FC3/probe-case-C.UTF-8.txt` (rows hooks-script-only, output-style, settings-bak, fifo-under-hooks, worktree-readme)

---

## Claim 2b: "… a linked instruction file; a file that is not regular", and "in any spelling", against every `FO_NCONF` increment

**Location:** `devcontainer-config/cc-first-open.sh:15-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five `FO_NCONF` increments (`:217`, `:253`, `:258`, `:266`, `:283`) and the spelling variants probed; does not establish that "a file that is not regular" reaches beyond walked names (a FIFO under `.claude/hooks/` is not walked: Claim 2a).
**Legibility-target:** for-orchestrator-synthesis

Each increment maps to a header item:
- `:217` `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true` in `fo_linked` is a linked instruction file. E3 claude-md-linked-root gives NCONF=1.
- `:253` is a walked path that exists and is neither a file nor a directory ("not a regular file"). Bats case 17 covers a link to `/dev/zero`.
- `:258` covers exact `.claude/settings*.json` and `.mcp.json`.
- `:266` is the generic `.claude` arm.
- `:283` is the fall-through arm. It is reached by spellings the exact `case` patterns miss. E3 shows `.Claude/settings.json`, a `.CLAUDE` link, `.MCP.json` and `.mcp.jfooon`, each with NCONF=1 and the reason "matched by the walk, not modelled".

E7's mutant without the `:283` increment fails case 14, so a test pins that arm.

**Evidence:** `devcontainer-config/cc-first-open.sh:217`, `:253`, `:258`, `:266`, `:283`; `F2FC3/probe-case-C.txt`; `F2FC3/probe-regress.txt` (fall-through mutant block)

---

## Claim 3: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined." and the design-doc paths in the header

**Location:** `devcontainer-config/cc-first-open.sh:20`, `:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the two functions are defined and that both cited docs exist; does not establish that no other launcher symbol is needed (static grep only; the tests source the whole launcher).
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/cc-exit-scan.sh:1069` `scan_vis() {`; `devcontainer-config/cc-isolated.sh:85` `projects_dir() {`. `docs/working/research-2026-12-03-foreign-repo-first-open-check.md` exists on main (`git cat-file -e refs/heads/main:…`), and `docs/working/research-2026-12-04-first-open-check-build.md` exists on this branch. Decision log row 71 exists (`docs/decisions/log.md:94`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069`, `devcontainer-config/cc-isolated.sh:85`, `docs/decisions/log.md:94`

---

## Claim 4: "FO_MAX_READ … # size of any checkout file the check reads"

**Location:** `devcontainer-config/cc-first-open.sh:25`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reads in `fo_scan`'s loop (frontmatter awk, the three greps, fo_jq), `fo_rec`'s hash (matched files and named scripts) and `fo_screen`'s jq print of settings files that already passed; does not establish a bound on the target of a linked instruction file outside the checkout beyond its size (it is still grepped for imports).
**Legibility-target:** for-orchestrator-synthesis

Every matched path is size-checked before its arm reads it: `:254` `elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then FO_ERR=…; break; fi`. Named scripts are read only through `fo_rec`, which checks `:191` `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR=…; return 1; }` before `sha256sum`. Bats case 15 (E1) passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `:248-284`, `:287`; `test/cc-first-open.bats:249-254`; `F2FC3/bats-first-open.txt`

---

## Claim 5: "FO_TIMEOUT … seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:26-27`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both walks' `timeout "$FO_TIMEOUT"` and the `fo_due` checks per scanned file (`:250`), per jq record (`:166`) and per named script (`:287`); does not establish a bound on one long read between two checks ("checked", not "bounded"; rubric C14 records it).
**Legibility-target:** for-orchestrator-synthesis

Both walks run as `timeout "$FO_TIMEOUT" find …` (`:229`, `:238`). After them, `:247` sets `FO_END=$((SECONDS + FO_TIMEOUT))`. Then `:250` `! fo_due || break` runs per file, `:166` `! fo_due || break; case "$k" in` runs per record, and `:287` `for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done` runs per named script. `fo_screen` (`:322-340`) has no deadline check. Bats cases 12 and 13 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:166`, `:221`, `:229`, `:238`, `:247-292`, `:322-340`; `test/cc-first-open.bats:215-239`; `F2FC3/bats-first-open.txt`

---

## Claim 6: "fo_due || true  # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:292`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths where the last loop iteration overran: the last scanned file, the last record (the loop in fo_jq ends, and so does the scan loop), and the last named script; does not establish reporting of an overrun inside `fo_screen`.
**Legibility-target:** for-orchestrator-synthesis

`:221` `fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)}"; [ -n "$FO_ERR" ]; }` sets FO_ERR whenever it runs past the deadline. The final call runs after every loop, and `fo_check` (`:313`) returns before the digest when FO_ERR is set. Bats case 12's second half (one settings file, slow `fo_jq`) passes, and it fails against 90b2e60d's tool (E7).

**Evidence:** `devcontainer-config/cc-first-open.sh:221`, `:292`, `:312-313`; `test/cc-first-open.bats:221-223`; `F2FC3/probe-regress.txt`

---

## Claim 7: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none)."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_prog`'s two accepting branches (`:78-79`) for hook and MCP argv shapes; does not establish that the arguments after the script are harmless (not checked by `fo_prog`).
**Legibility-target:** for-orchestrator-synthesis

```sh
# devcontainer-config/cc-first-open.sh:78-79 (excerpt; fo_prog continues to :86 — read)
if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :
elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :
```

E4: `node tools/srv.js`, `./tools/srv.js` and `tools/srv.js` are digested (`-> tools/srv.js`). `node srv.js`, `node inspect tools/srv.js` and `python3 -m x` are refused.

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`, `F2FC3/probe-cmd.txt`

---

## Claim 8: reason text "not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one" (both allowlist sites)

**Location:** `devcontainer-config/cc-first-open.sh:81`, `:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every probed input that reaches the two sites: a missing anchored file, an anchored directory, a path outside the checkout, a bare word, an option, `$CLAUDE_PROJECT_DIRX/…`, `bash bash`, and `node inspect tools/srv.js` in .mcp.json; does not cover inputs that reach the anchoring reason instead (Claim 10).
**Legibility-target:** for-orchestrator-synthesis

E4 shows that in each refused case, either the named word is not a path with a slash or the path resolves to no in-checkout regular file. Examples: `"$CLAUDE_PROJECT_DIR"/missing.sh` and `"$CLAUDE_PROJECT_DIR"/d` are refused through `fo_target`'s `:69` `[ -f "$r" ] || return 1`. That is the case pass 3 found false for the older wording. Bats case 9 checks the allowlist reason for seven commands (E1 pass).

**Evidence:** `devcontainer-config/cc-first-open.sh:59-71`, `:81`, `:114`; `test/cc-first-open.bats:171-176`; `F2FC3/probe-cmd.txt`

---

## Claim 9: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled: other shell syntax (a variable, quoting inside a word, sh -c, a pipe, a newline) is unacknowledgeable."

**Location:** `devcontainer-config/cc-first-open.sh:89-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three substitutions at `:97` and the word filter at `:101-106` for the eleven spellings probed; does not establish what Claude Code's shell does with a refused spelling (irrelevant to acknowledgement).
**Legibility-target:** for-orchestrator-synthesis

`:97` `c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"`. E4 results:
- Digested: `"$CLAUDE_PROJECT_DIR"/x.sh`, `${CLAUDE_PROJECT_DIR}/x.sh`, `$CLAUDE_PROJECT_DIR/x.sh`, `"${CLAUDE_PROJECT_DIR}/x.sh"` and `"$CLAUDE_PROJECT_DIR/x.sh"`.
- Refused as shell syntax: `"${CLAUDE_PROJECT_DIR}"/x.sh` (the one quoted-and-braced shape the comment names) and `'$CLAUDE_PROJECT_DIR'/x.sh`.
- Refused by the allowlist: `$CLAUDE_PROJECT_DIRX/x.sh` and `${CLAUDE_PROJECT_DIR}x/x.sh`. They become `@RX/…` and `@Rx/…`, so they are never digested as the root.

Bats case 8 covers `$HOME`, `;` and `sh -c` (E1 pass).

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`; `test/cc-first-open.bats:146-160`; `F2FC3/probe-cmd.txt`

---

## Claim 10: "the anchoring reason only for a path with a slash or an interpreter's script" (and "The anchoring reason is printed only for relative words; the rest get the allowlist reason")

**Location:** `devcontainer-config/cc-first-open.sh:109-113`; `docs/working/research-2026-12-09-first-open-host-tool.md:45`; `docs/working/research-2026-12-04-first-open-check-build.md:135`; commit d33c68a1 body (A6)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which reason `fo_cmd` prints for unanchored commands; does not establish Claude Code's hook working directory (decision 3 of the 12-04 doc, not re-probed).
**Legibility-target:** for-author

```sh
# devcontainer-config/cc-first-open.sh:111-114 (excerpt; fo_cmd continues to :116 — read)
t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"
if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then
  if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* && ( "$t" == */* || "$t" != "${out[0]}" ) ]]; then FO_BAD+=(... anchor it ...)
  else FO_BAD+=(... allowlist reason ...); fi; return 0; fi
```

"An interpreter's script" here means whatever word follows the interpreter. The pass-2 replicate r2 noted this in its Scope field. A new consequence: E4 gives `node inspect "$CLAUDE_PROJECT_DIR"/x.sh` the reason "a relative path follows the session's current directory; anchor it at "$CLAUDE_PROJECT_DIR"", and that command is already anchored. Bare `node inspect` gets the same advice. An owner who follows it gets the same refusal with the same advice. The relative-path cases (`python3 run.py`, `./run.py`, `bash scripts/../run.py`) and the allowlist cases are as stated (bats case 9). More precise wording: "the anchoring reason for a relative path with a slash, or for any word after a reviewed interpreter, even an option's value such as `inspect`".

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`; `test/cc-first-open.bats:162-183`; `F2FC3/probe-cmd.txt` (rows `node inspect …`)

---

## Claim 11: the generic `.claude` arm refuses "another case or spelling of a configuration name, or a non-ASCII name where one stands", while exact names, links under `.claude/` and files inside a worktree under `.claude/` stay acknowledgeable (also: "Both reds held under LC_ALL=C and C.UTF-8")

**Location:** `devcontainer-config/cc-first-open.sh:267-268`; `docs/working/research-2026-12-09-first-open-host-tool.md:57`; commit bee9faa8 body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 22 E3 fixtures under both locales, including invalid UTF-8 (byte 0xE9); does not cover the recorded leftmost-match residual (E3 hidden-exact-then-variant `.claude/skills/a/.claude/Skills/x` is counted, not refused, as recorded), and "a worktree's own files" holds only for a worktree whose name is ASCII (E3: `.claude/wörk/docs/a.md` is refused, which is consistent with "the segment right after a .claude/").
**Legibility-target:** for-orchestrator-synthesis

```sh
# devcontainer-config/cc-first-open.sh:267-268 (excerpt of the generic arm; it continues to :272 — read)
if [[ "/$p" == */.claude/*([!/])[!\ -~]* ]] || { [[ "/${p,,}" =~ (/\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$) ]] &&
     [[ "/$p" != *"${BASH_REMATCH[1]}"* ]]; }; then FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
```

E3 gives identical results under C and C.UTF-8:
- Refused: `.claude/ſkills/s/SKILL.md`, `.claude/Skills/s/SKILL.md`, `.claude/\351kills/s/SKILL.md` and `.claude/wörk/docs/a.md`.
- Counted and not refused: `.claude/skills/s/SKILL.md`, a link `.claude/hooks/l.sh`, `.claude/w/.claude/agents/a.md`, `.claude/w/docs/café.md` and `.claude/hooks/é.sh`.

`*([!/])` works without `shopt -s extglob`, because bash enables extended patterns inside `[[ == ]]`, and the probe shows it. Bats passes 25/25 under both locales (E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:265-272`; `test/cc-first-open.bats:241-246`; `F2FC3/probe-case-C.txt`, `F2FC3/probe-case-C.UTF-8.txt`, `F2FC3/bats-C.txt`, `F2FC3/bats-C.UTF-8.txt`

---

## Claim 12: A2 caps, "at most FO_SHOW matches per file are kept, each cut to 500 bytes"

**Location:** `devcontainer-config/cc-first-open.sh:276`, `:278`, `:280`; `docs/working/research-2026-12-09-first-open-host-tool.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number of entries kept and their byte length; does not establish a bound on grep's work over the whole file (the imports grep has no `-m`, and C14 records this).
**Legibility-target:** for-orchestrator-synthesis

`:276` `grep -oE '…' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500`; `:278` `grep -m "$FO_SHOW" -E '…' … | cut -c1-500`; `:280` `grep -m "$FO_SHOW" -iE '^[[:space:]]*url[[:space:]]*=' … | cut -c1-500`. GNU `cut -c` counts bytes. Bats case 25 asserts `${#FO_INSTR[@]} -eq 24` and `${#FO_HIDE[@]} -eq 20` for 200 matches, and `${#FO_HIDE[0]} -le 520` for a 900-byte line (E1 pass).

**Evidence:** `devcontainer-config/cc-first-open.sh:273-280`; `test/cc-first-open.bats:384-403`; `F2FC3/bats-first-open.txt`

---

## Claim 13a: "Each step checked: … errexit is off" (fo_trust's write sequence)

**Location:** `devcontainer-config/cc-first-open.sh:390-393`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mkdir, mktemp, printf and mv chain inside `if ! { … }` and the cleanup message; does not cover the caller (Claim 13b).
**Legibility-target:** for-orchestrator-synthesis

`:391-392` `if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp …)" && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then … return 1`. Bats case 18 calls `fo_trust … || trc=$?` on a read-only projects dir and gets status 1, "ERROR: could not write", and no record (E1 pass).

**Evidence:** `devcontainer-config/cc-first-open.sh:372-397`; `test/cc-first-open.bats:277-290`

---

## Claim 13b: present-tense caller comments: "the launcher calls this left of `||`", "fo_launch WS PID: called by the launch action before the container starts", "FO_CLAUDE is read by cc-isolated.sh"

**Location:** `devcontainer-config/cc-first-open.sh:342`, `:345`, `:390`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main at HEAD's merge base and the planned wiring at facc8648; does not establish that the second unit wires it the same way.
**Legibility-target:** for-author

On main, nothing calls these functions or reads `FO_CLAUDE` (Claim 1). At facc8648, `cc-isolated.sh:887` reads `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi`, which is left of `||`. `:927` `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` runs before `devcontainer up`, and `:1018` `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"`. So each comment is true of the planned wiring, and the file header (`:3`) says it is not yet wired. Rubric A5 acknowledges this, and §9's last bullet lists the re-check. It is not re-raised.

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `:342-345`, `:390`; `git show facc8648:devcontainer-config/cc-isolated.sh` lines 887, 927, 1018

---

## Claim 14: "What the second unit wires (all at facc8648, `git diff 22e0d3bb facc8648 -- <path>`)", including "`devcontainer-config/cc-isolated.sh` (+19 / -8)", "facc8648 adds no `--trust-config` case", and §3's "+19 / -8" and hook "one line changed, and its header comment"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:65`, `:67`, `:165-173`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against the facc8648 diff; does not establish that the list is complete for a branch the second unit has not yet written.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat 22e0d3bb facc8648` gives the following:
- `cc-isolated.sh` 19/8.
- `install.sh` 1/1, which is the PAYLOAD line.
- `hooks/live-verify-gate.sh` 3/3: the `host_tools` regex plus two header-comment lines.
- `cc-isolated-functions.bats` 45/7.
- `cc-verify.bats` 1/1, which is the self-check `cp` line.
- `install-host.bats` 1/1.
- `guides/cc-isolated-usage.md` 90/5.

The cc-isolated.sh hunks match the bullet item by item:
- `host_tool_files` echo.
- Both `verify_host_tools` calls (`--list` at new line 531, launch at 752).
- `source` after `cc-exit-scan.sh`.
- Usage, parsing and dispatch of `--trust-config`.
- `fo_launch` before `devcontainer up`.
- `"${FO_CLAUDE[@]}"`.
- "refusing to launch, probe, register or acknowledge".
- `compgen -G "$pd/*.profile"`.

The test diff contains no `trust-config` string (`grep -c` gives 0). Its two new `@test`s are the `--list` case and the narrowed-launch case.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:165-173`; `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh test/`

---

## Claim 15: "972 changed code lines against main (`cc-first-open.sh` 398, `test/cc-first-open.bats` 388, `guides/cc-isolated-usage.md` 95, the rest 91)" and "the host tool and its tests (786 lines)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:143`, `:145`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic against facc8648's numstat; does not re-run that branch's count against the main of that date.
**Legibility-target:** for-orchestrator-synthesis

Numstat from Claim 14: 398 + 388 + 95 = 881. The rest is 27 + 2 + 6 + 52 + 2 + 2 = 91, so the total is 972. 398 + 388 = 786.

**Evidence:** `git diff --numstat 22e0d3bb facc8648` (Claim 14)

---

## Claim 16: "On main it does not, so all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`)."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 4d48214a's test and tool with this checkout's `cc-isolated.sh`, which matches main on that file; does not establish the run at the time.
**Legibility-target:** for-orchestrator-synthesis

E6 gives 24 `not ok`: 23 with `fo_launch: command not found`, and one with `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]` failed (case 2). `git diff facc8648 4d48214a -- devcontainer-config/cc-first-open.sh test/cc-first-open.bats` is empty, which confirms 4d48214a's "files copied unchanged".

**Evidence:** `F2FC3/probe-old.txt`

---

## Claim 17: "Suites: `test/cc-first-open.bats` (24 pass at 90b2e60d; 25 after the pass-1 fixes and after the final-pass fixes)" and "Size: 791 … at 90b2e60d (399, 392); 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"; commits' `Size: 800 code lines against main`

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:25-26`; commits d33c68a1, eb704fa3, ce4da075, bee9faa8
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file line counts, `@test` counts and pr-prep step 1a's numstat per commit, plus a run at HEAD; does not re-run bats at the intermediate commits other than through E7.
**Legibility-target:** for-orchestrator-synthesis

The per-commit tool lines / bats lines / `@test`s / step-1a count are:

| Commit | Tool lines | Bats lines | `@test`s | Step-1a count |
|---|---|---|---|---|
| 90b2e60d | 399 | 392 | 24 | 791 |
| d33c68a1 | 396 | 404 | 25 | 800 |
| eb704fa3 | 396 | 404 | 25 | 800 |
| ce4da075 | 397 | 403 | 25 | 800 |
| bee9faa8 | 397 | 403 | 25 | 800 |

The step-1a count is `git diff --numstat refs/heads/main...C -- . ':!docs' ':!test/skills/*/output/' ':!runs/'`. At HEAD, 25/25 pass (E1, E2). `scripts/hermeticity-lint --root .` passes over 140 files, and `scripts/confine-tests.sh --probe` exits 3 with "NO CONFINEMENT PRIMITIVE AVAILABLE", as `:24` says (E8).

**Evidence:** `F2FC3/bats-first-open.txt`, `F2FC3/hermeticity.txt`, `F2FC3/confine.txt`

---

## Claim 18: Pre-mortem fallback, "no `docs/working/pre-mortem-*.md` for this branch; the one present belongs to another", and the plan-time pre-mortem is §4 of the 12-04 doc

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:28-30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file listing and §4's existence; does not judge whether skipping the rerun was right.
**Legibility-target:** for-orchestrator-synthesis

The only `docs/working/pre-mortem-*` file is `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`. The 12-04 doc's §4 is titled "Pre-mortem: bypass families (CLAUDE.md rule for enforcement-file plans)" (paraphrased — no quote available because the claim is about file presence, checked by directory listing).

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:72`

---

## Claim 19: "the owner's checkout scans as before (34 counted, none refused)" (pass-2 and pass-3 records, commits ce4da075 and bee9faa8, rubric R3)

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:53`, `:57`; `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a read-only `fo_check` of `/workspace` at 23:14 UTC with the HEAD tool; /workspace's content is time-varying (true as of that run).
**Legibility-target:** for-orchestrator-synthesis

E5 gives `seconds=6 NCONF=34 STATE=off ERR= BAD=0 REC=34`. So 34 are counted, none is refused, and the check completed. The state is off only because no record was written to the scratch record dir.

**Evidence:** `F2FC3/probe-owner.txt`

---

## Claim 20: Pass counts, "One red, seven ambers, eleven greens" (pass 1), "Two reds, five ambers, five greens" (pass 2), "Four Incorrect claims" (pass 3), "ten" and "six" override-log rows

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:40`, `:50`, `:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric rows and the pass-3 report's summary line; does not re-verdict the earlier passes' findings.
**Legibility-target:** for-orchestrator-synthesis

Rubric rows: R1, A1-A7 and C1-C11 (1/7/11) for pass 1; R2, R3, A8-A12 and C12-C16 (2/5/5) for pass 2. The pass-3 report's header says `**Summary:** 29 verified, 5 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable`. `docs/reviews/override-log.md` holds 16 rows dated 2026-12-09 for `feat/first-open-host-tool` (10 + 6) and 13 for `feat/first-open-check`, matching "the old branch's 13 rows" at `:12`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:11-55`, `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p3.md:8`, `docs/reviews/override-log.md`

---

## Claim 21: "Failure-pattern grep … matched FP-029, 072, 073, 075, 118, 119, 120, 132, 144, 157, 164, 170, 178, 202, 205" and the FP-210 entry

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:8`, `:59`; `docs/failure-patterns.md:352`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's output at b716675e and at HEAD and the FP-210 line's vocabulary; does not judge whether R2/R3 deserved their own entries.
**Legibility-target:** for-orchestrator-synthesis

The stated `rg` pipeline returns exactly those 15 IDs at both b716675e and HEAD. FP-210's `cause:guard-misses-subject` and `fix:fail-closed` are tags already in use (25 and 35 other entries), and its ref is the 12-09 research doc.

**Evidence:** `docs/failure-patterns.md:171`, `:352`

---

## Claim 22: R2 status, "Fixed (pass-2 fix): … the generic arm refuses a non-ASCII path"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:15`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the R2 row's status text against HEAD's generic arm; does not dispute that R2 itself is fixed.
**Legibility-target:** for-author

Since bee9faa8, the generic arm refuses a non-ASCII name only in the segment right after a `.claude/` (`:267` `*/.claude/*([!/])[!\ -~]*`). E3 shows `.claude/hooks/é.sh` and `.claude/w/docs/café.md` counted and not refused. The narrowing is recorded under R3's status, not R2's. A reader of R2 alone gets the pass-2 behaviour.

**Evidence:** `devcontainer-config/cc-first-open.sh:267`; `F2FC3/probe-case-C.txt`

---

## Claim 23: A11 status, "a lone `.MCP.json` case; the mutant now fails"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:33`; commit ce4da075 body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one mutant (the `:283` increment removed); does not cover other mutants.
**Legibility-target:** for-orchestrator-synthesis

E7's fall-through mutant leaves `:283` as `*) FO_BAD+=("$p (matched by the walk, …")`. Bats then reports `not ok 14` and nothing else.

**Evidence:** `F2FC3/probe-regress.txt`

---

## Claim 24: commit test-failure claims: bee9faa8 "The new assertion fails against ce4da075's tool"; ce4da075 "Case 14 fails against d5079cdb's tool"; d33c68a1 "Each fix has a case that fails against 90b2e60d's tool"; all "25 cases pass"

**Location:** commits bee9faa8, ce4da075, d33c68a1 (bodies)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each commit's own test file run against its predecessor's tool; does not attribute every failing case to a single fix (cases 9 and 10 also fail on reason-text changes).
**Legibility-target:** for-orchestrator-synthesis

E7 results:
- bee9faa8's tests against ce4da075's tool: cases 9, 10 and 14 fail. Case 14 fails at `test/cc-first-open.bats:246`, the new `run ! grep -Eq '(agents/a|docs/caf.*)\.md \(another'` assertion.
- ce4da075's tests against d5079cdb's tool: cases 1, 9, 10 and 14 fail.
- d33c68a1's tests against 90b2e60d's tool: cases 9 (A6), 10 (A1), 12 and 13 (C1), 14 (R1) and 25 (A2) fail.

Each of the three commits' fixes has at least one failing case. At HEAD, 25 pass (E1).

**Evidence:** `F2FC3/probe-regress.txt`, `F2FC3/bats-first-open.txt`

---

## Claim 25: commit 90b2e60d, "the 24 cases are otherwise unchanged and pass. The tool's header says it is not yet wired (399 lines)."

**Location:** commit 90b2e60d body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's description of its test diff and line count; already recorded as rubric A12 (accepted, immutable), so it is not re-raised.
**Legibility-target:** for-author

The tool is 399 lines at 90b2e60d (Claim 17). The device-link case's `bash -c` also gained `source "$1/cc-first-open.sh"` (`test/cc-first-open.bats:268`), so the claim "otherwise unchanged" omits one edit. The research doc's §9 states it correctly.

**Evidence:** `test/cc-first-open.bats:268`; `docs/working/research-2026-12-04-first-open-check-build.md:161`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2a** (`devcontainer-config/cc-first-open.sh:14-16`; the same false statement repeated at `docs/working/research-2026-12-09-first-open-host-tool.md:57`, rubric A10 status at `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:32`, and commit bee9faa8): "a file under .claude but its rules and CLAUDE.md" is broader than the walk. A lone `.claude/hooks/x.sh`, an output style, `settings.json.bak` or a worktree README counts nothing, and settings stay on. The pass-2 enumeration (settings file, .mcp.json, skill, subagent, command, workflow, link under .claude, another spelling, non-regular file), plus linked instruction files and non-ASCII names under .claude, was the accurate list. Counted as 4 Incorrect in the summary (header, research doc, rubric A10, commit), all one defect.

### Stale
- **Claim 22** (`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:15`): R2's status still says the generic arm refuses any non-ASCII path. Since bee9faa8 it refuses only the segment right after a `.claude/`.

### Mostly Accurate
- **Claim 10** (`devcontainer-config/cc-first-open.sh:111-113`; research 12-09 `:45`; 12-04 `:135`): the "interpreter's script" that gets "anchor it" is any word after the interpreter. So `node inspect "$CLAUDE_PROJECT_DIR"/x.sh`, which is already anchored, is told to anchor it.
- **Claim 13b** (`devcontainer-config/cc-first-open.sh:342`, `:345`, `:390`): present-tense caller comments are true only of facc8648's wiring. Acknowledged as rubric A5.
- **Claim 25** (commit 90b2e60d): "otherwise unchanged" omits the device-link `bash -c` edit. Accepted-immutable as rubric A12.

### Unverifiable
- None.

## Escalations

- `devcontainer-config/cc-first-open.sh:14-16` (Claim 2a), to the orchestrator. This is a doc-only fix. Restoring an enumeration costs no lines, because it replaces the same text. The tool is at 397/~400.
- `devcontainer-config/cc-first-open.sh:113` (Claim 10), to api-consistency-reviewer, if the orchestrator wants a reason-text judgement. For `node inspect` and other option-value shapes, the anchoring advice cannot be followed. A fix that grows the line count must say by how much.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved at the output path below, structured per the code-fact-check skill, with `Commit: bee9faa8` as its first line.
- Answered: yes. All ten brief items were checked. Items 1-8 were checked against code, bats and probes under both locales. Items 9-10 were checked against git diffs, line and test counts, and re-runs against predecessor tools.
- Out of scope: Claude Code's own behaviour (what `--setting-sources user` drops, whether a filesystem folds U+017F, hook cwd), which is taken from the 12-04 probe and not re-run. The pre-branch history in §1-§8 of the 12-04 doc was not re-run, apart from the §8 arithmetic and the §3 counts.
- Escalate: Claim 2a's header list (orchestrator); Claim 10's anchoring advice for `node inspect` shapes (api-consistency-reviewer).
- Decisions I made: I counted Claim 2a's four statements as four Incorrect verdicts in the summary (one defect) but kept them in one claim block. The rubric R2 row I verdicted Stale rather than Incorrect, since R3's row records the narrowing.
