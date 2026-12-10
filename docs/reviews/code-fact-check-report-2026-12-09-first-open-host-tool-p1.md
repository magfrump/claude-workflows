Commit: 90b2e60d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (claude-workflows)
**Scope:** branch feat/first-open-host-tool vs main, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/working/research-2026-12-04-first-open-check-build.md, docs/working/research-2026-12-09-first-open-host-tool.md) plus the commit messages of 4d48214a and 90b2e60d
**Checked:** 2026-12-09
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 28
**Summary:** 18 verified, 9 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`): no claim below matches a logged pattern. The nearest family (a stated count that does not match the tree) is Claim 15, a stale diff count, not a fabrication.

Execution logs (all under `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/fc/`, written `FC/` below):

| Id | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 400 bats test/cc-first-open.bats` | worktree | 0 (24/24 ok) | 2026-12-09T21:56:50Z | `FC/head-cc-first-open.txt` |
| E2 | `timeout 400 bats test/hooks/live-verify-gate.bats` | worktree | 0 (45 ok) | 2026-12-09T21:56:50Z | `FC/head-live-verify-gate.txt` |
| E3 | `timeout 300 bats test/cc-first-open.bats` with facc8648's test file, `devcontainer-config` a link to the worktree's | `FC/old` | 1 (0/24 ok) | 2026-12-09T21:56:37Z | `FC/old-tests.txt` |
| E4 | `timeout 120 bash FC/probe.txt <worktree>/devcontainer-config FC` (fixtures P1-P7 in a fresh temp dir) | `FC` | 0 | 2026-12-09T21:59:47Z | `FC/probe-out.txt` (script: `FC/probe.txt`) |
| E5 | cc-verify.sh's `source_lines_ok` extracted and run on `cc-first-open.sh` | `FC` | 0 | 2026-12-09T22:00:25Z | `FC/source-lines-ok.txt` |
| E6 | `timeout 120 scripts/hermeticity-lint --root .`; `timeout 60 scripts/confine-tests.sh --probe` | worktree | 0; 3 | 2026-12-09T22:00:36Z | `FC/hermeticity.txt`, `FC/confine-probe.txt` |
| E7 | `timeout 580 bats --jobs 4 test/cc-host-tool-sources.bats test/cc-verify.bats test/install-host.bats`; T93 rerun serially | worktree | 1 (128 ok, T93 failed under --jobs 4); rerun 0 | 22:01:18Z; 22:03:38Z | `FC/neighbours.txt`, `FC/t93.txt` |
| E8 | failure-pattern grep of the 12-09 research doc; `git diff --numstat 22e0d3bb <c> -- devcontainer-config/cc-isolated.sh` per commit | worktree | 0 | 2026-12-09T22:04:29Z | `FC/fp-grep.txt`, `FC/numstat.txt` |

E7's one failure (install-host.bats T93) is in a file this branch does not change and passes when run alone; it is load flakiness, not branch evidence.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every reference to `cc-first-open` in the worktree outside docs (launcher, install.sh PAYLOAD, cc-verify.sh, hooks, tests); does not establish anything about the second unit's wiring beyond what facc8648 holds (Claim 2).
**Legibility-target:** for-orchestrator-synthesis

`rg -n 'cc-first-open' -g '!docs/**' .` returns only the tool itself and `test/cc-first-open.bats` (paraphrased — no quote available because the claim covers absence of code: no matching grep results in `cc-isolated.sh`, `install.sh`, `cc-verify.sh`, `hooks/` or any other test). The launcher sources only the exit scan:

```bash
# devcontainer-config/cc-isolated.sh:748-750
if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh)"; then
  # shellcheck source=cc-exit-scan.sh
  source "$CC_ISOLATED_DIR/cc-exit-scan.sh"
```

and `PAYLOAD` does not name it: `devcontainer-config/install.sh:121` `PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)`. The hook's list does not either: `hooks/live-verify-gate.sh:124` `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'`.

**Evidence:** `devcontainer-config/cc-isolated.sh:748-750`, `devcontainer-config/install.sh:121`, `hooks/live-verify-gate.sh:124`, `devcontainer-config/cc-isolated.sh:212-217`

---

## Claim 2: "The second unit ... makes it a host tool (decision log row 71): installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing."

**Location:** `devcontainer-config/cc-first-open.sh:4-5`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what facc8648 (the second unit's source) does to `cc-isolated.sh` and `install.sh`; does not establish that the second unit will land as at facc8648.
**Legibility-target:** for-orchestrator-synthesis

At facc8648, `install.sh`'s PAYLOAD gains the name (`+PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh egress claude-home)`, `git diff 22e0d3bb facc8648 -- devcontainer-config/install.sh`), `host_tool_files()` gains `echo "cc-first-open.sh"` (which `compute_host_tools_manifest`, `devcontainer-config/cc-isolated.sh:222-229`, hashes), and the source is behind the check:

```bash
# git show facc8648:devcontainer-config/cc-isolated.sh, lines 752-756
if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then
  # shellcheck source=cc-exit-scan.sh
  source "$CC_ISOLATED_DIR/cc-exit-scan.sh"
  # shellcheck source=cc-first-open.sh
  source "$CC_ISOLATED_DIR/cc-first-open.sh"
```

**Evidence:** `devcontainer-config/cc-isolated.sh:222-229`, facc8648 `devcontainer-config/cc-isolated.sh:220`, `:752-756`, facc8648 `devcontainer-config/install.sh:121`

---

## Claim 3: "Settings are on when the checkout holds no settings file, .mcp.json, skill, subagent, command or workflow (instruction files alone do not count)"

**Location:** `devcontainer-config/cc-first-open.sh:16-18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `FO_NCONF` increment in `fo_scan`/`fo_linked` and the `FO_NCONF = 0` branch of `fo_check`; does not establish anything about the acknowledged-digest path (Claim 13 area).
**Legibility-target:** for-author

The "on" branch is `devcontainer-config/cc-first-open.sh:316` `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi`. `FO_NCONF` is incremented for settings/.mcp.json (`:262`) and skills/agents/commands/workflows and any link under or as `.claude` (`:270`, the case at `:269` includes `*/.claude|*/.claude/*`, reached by the walk's `-type l` term at `:236`), and also in two cases the comment does not list:

```bash
# devcontainer-config/cc-first-open.sh:219-222
fo_linked() {
  [ -L "$FO_WS/$1" ] || return 0
  FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true
}
```

```bash
# devcontainer-config/cc-first-open.sh:256-257 (excerpt ends :257; enclosing fo_scan continues to :295 — read)
    if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then
      FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue
```

So an instruction file that is a symlink (even to a file inside the checkout) counts, as does any matched path that is a device/FIFO/socket (a FIFO `.gitattributes`, say). E4 P1: a checkout holding only `CLAUDE.md -> notes.md` gives `FO_STATE=off FO_NCONF=1`; P2: only a FIFO `.gitattributes` gives `FO_STATE=off FO_NCONF=1`. Both deviations fail closed. Precise version: "...no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude/ (plain instruction files alone do not count; a linked one, or any matched non-regular file, does)". `fo_linked`'s own comment (`:217-218`) states the link rule; the header omits it.

**Evidence:** `devcontainer-config/cc-first-open.sh:219-222`, `:233-239`, `:256-257`, `:262`, `:268-270`, `:316`; `FC/probe-out.txt` (P1, P2)

---

## Claim 4: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two external functions the tool calls; does not establish that it needs nothing else from the launcher's environment (it also relies on the shell options cc-isolated.sh sets, which the comment does not claim).
**Legibility-target:** for-orchestrator-synthesis

The tool calls `scan_vis` (`:50` `printf '%s\n' "$s" | scan_vis`, `:339`) and `projects_dir` (`:308` `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }`, `:393`). They are defined at `devcontainer-config/cc-exit-scan.sh:1069-1071` (`scan_vis() { LC_ALL=C tr -c '[:print:]\n' '?' }`) and `devcontainer-config/cc-isolated.sh:85-87` (`projects_dir() { echo "$(config_dir)/projects" }`). No other undefined function is called (paraphrased — no quote available because the claim covers absence: every other call in the file resolves to an `fo_` function defined in it). E1 passes with cc-isolated.sh then the tool sourced; E3 shows the tool's functions absent without it.

**Evidence:** `devcontainer-config/cc-first-open.sh:50`, `:308`, `:339`, `:393`; `devcontainer-config/cc-exit-scan.sh:1069-1071`; `devcontainer-config/cc-isolated.sh:85-87`; `FC/head-cc-first-open.txt`

---

## Claim 5: "FO_MAX_READ ... size of any other file the check reads" (A15)

**Location:** `devcontainer-config/cc-first-open.sh:27`
**Type:** Configuration / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every read of a checkout file in `fo_scan`, `fo_rec`, `fo_linked`, `fo_jq`, `fo_frontmatter_runs`, the instruction/.gitattributes/.gitmodules greps and `fo_screen`; does not establish a bound on the acknowledgement record read by `fo_check`, nor on a file that grows between the size check and the read.
**Legibility-target:** for-author

Every checkout path the walk lists is size-checked before its case branch runs:

```bash
# devcontainer-config/cc-first-open.sh:258-259
    elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then
      FO_ERR="$p is larger than FO_MAX_READ ($FO_MAX_READ)"; break; fi
```

so the greps at `:273`, `:278`, `:280`, `:282`, the awk in `fo_frontmatter_runs` (`:272`) and `fo_linked`→`fo_rec` all read capped files. Named scripts outside the walk go through `fo_rec`, which checks its own cap (`:195` `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR=...; return 1; }`). `fo_screen`'s `"$FO_JQ" . "$FO_WS/$f"` (`:339`) reads only files that passed `fo_jq`'s tighter `FO_MAX_BYTES` check (`:126`), because any `fo_jq` failure sets `FO_ERR` and `fo_launch` returns before `fo_screen` (`:357-361`). One read the check makes is not capped: the acknowledgement record,

```bash
# devcontainer-config/cc-first-open.sh:320
  if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi
```

which lives in the owner's config dir, not the checkout. Precise version: "size of any other checkout file the check reads".

**Evidence:** `devcontainer-config/cc-first-open.sh:126`, `:195`, `:258-259`, `:272-282`, `:320`, `:339`, `:357-362`

---

## Claim 6: "FO_TIMEOUT ... seconds for each walk, and for the reads after them (checked between files and records; FO_MAX_READ bounds any single read)" (A14)

**Location:** `devcontainer-config/cc-first-open.sh:28-29`
**Type:** Configuration / Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both `find` walks, the matched-file loop, the per-record loop in `fo_jq` and the named-script loop; does not establish a deadline on `fo_screen`'s re-read of each settings file or `fo_check`'s record read, which run after `fo_scan` returns.
**Legibility-target:** for-author

Both walks run under `timeout "$FO_TIMEOUT"` (`:233`, `:242`). After them the deadline is set and checked per file, per record and per named script:

```bash
# devcontainer-config/cc-first-open.sh:251-254 (excerpt ends :254; enclosing fo_scan continues to :295 — read)
  FO_END=$((SECONDS + FO_TIMEOUT))
  while IFS= read -r -d '' p; do
    p="${p#./}"
    ! fo_due || break
```

`:170` `! fo_due || break; case "$k" in` (each `fo_jq` record) and `:289` `for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done`. The fo_jq/fo_frontmatter_runs/grep reads inside one iteration are not interrupted; each is bounded in size (Claim 5), as the parenthetical says. Not covered: `fo_screen` (`:339`) runs `"$FO_JQ" . "$FO_WS/$f"` for every settings file after `fo_check` has returned, with no `fo_due`. E4 P6 (a jq wrapper that sleeps 3 s on `.`, `FO_TIMEOUT=1`) completed the screen in 4 s with `FO_ERR=[]` and printed the settings file in full. Each such read is capped by `FO_MAX_BYTES` (1 MiB), so the uncovered time is bounded by the file count, not unbounded. Precise version: "...and for the check's reads after them; the screen's print of each settings file is outside the deadline".

**Evidence:** `devcontainer-config/cc-first-open.sh:170`, `:224-225`, `:233`, `:242`, `:251-254`, `:289`, `:336-342`; `FC/probe-out.txt` (P6); `FC/head-cc-first-open.txt` (cases 12, 13)

---

## Claim 7: "Only "$CLAUDE_PROJECT_DIR" and plain words are modelled: any other shell syntax (a variable, quoting inside a word, sh -c, a pipe, a newline) cannot be resolved statically and is unacknowledgeable."

**Location:** `devcontainer-config/cc-first-open.sh:93-95`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the substitutions and character filter in `fo_cmd`; does not establish how Claude Code itself expands the unquoted and braced spellings.
**Legibility-target:** for-author

Three spellings of the variable are modelled, not only the quoted one, and a word wholly in double quotes is unwrapped:

```bash
# devcontainer-config/cc-first-open.sh:101
  c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"
```

```bash
# devcontainer-config/cc-first-open.sh:105-107 (excerpt ends :107; enclosing fo_cmd continues to :120 — read)
  for t in "${w[@]}"; do
    [[ "$t" =~ ^\"[^\"]*\"$ ]] && t="${t:1:${#t}-2}"
    if [[ "$t" =~ [^A-Za-z0-9@._/+:,%=-] ]]; then
```

E4 P4: hooks `$CLAUDE_PROJECT_DIR/.claude/hooks/a.sh` and `${CLAUDE_PROJECT_DIR}/.claude/hooks/a.sh` both print `-> .claude/hooks/a.sh` and are acknowledgeable. The rest of the sentence holds (any other `$`, `;`, `|`, `'` fails the filter at `:107`; newlines at `:102`). Precise version: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare) and plain or double-quoted words are modelled".

**Evidence:** `devcontainer-config/cc-first-open.sh:98-120`; `FC/probe-out.txt` (P4)

---

## Claim 8: "A literal @ is refused before @R stands in for the variable ... and so is a first word holding =, which the shell runs as an assignment."

**Location:** `devcontainer-config/cc-first-open.sh:95-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the `@` check and substitution and the first-word `=` check in `fo_cmd`; does not establish `.mcp.json` handling (separate check at `:179`).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:100-104 (excerpt ends :104; enclosing fo_cmd continues to :120 — read)
  if [[ "$c" == *@* ]]; then FO_BAD+=("$2: $3 (an @ the check does not model)"); return 0; fi
  c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; ...
  if [[ "$c" == *[$'\n\r\t']* ]]; then FO_BAD+=("$2: $3 (spans lines)"); return 0; fi
  read -ra w <<< "$c"
  if [[ "${w[0]:-}" == *=* ]]; then FO_BAD+=("$2: $3 (a leading assignment)"); return 0; fi
```

The `@` test runs on the original string before the substitution. E1 case 18 (`@R/x.sh`, `bash @R/x.sh`, `X=a/b ./run.sh` all "Cannot be acknowledged") passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:100-104`; `test/cc-first-open.bats:283-301`; `FC/head-cc-first-open.txt`

---

## Claim 9: "fo_due: true, with FO_ERR set, once the check has failed or the reads are past FO_END."

**Location:** `devcontainer-config/cc-first-open.sh:224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_due`'s return value and side effect, and its three call sites; does not establish second-level precision (bash `SECONDS` is an integer, so the deadline can run up to one second late).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:225
fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)}"; [ -n "$FO_ERR" ]; }
```

True exactly when `FO_ERR` is non-empty, and it sets `FO_ERR` when past `FO_END` (never while `FO_END` is empty, before the walk ends). E1 cases 12 and 13 (slow `fo_jq`, slow `fo_cmd` inside one file's records, slow `fo_rec` on a named script) pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:170`, `:225`, `:229`, `:251-254`, `:289`; `FC/head-cc-first-open.txt`

---

## Claim 10: The walk prunes `.git` only outside `.claude/` (A16; `\( -name .git ! -path '*/.claude/*' \) -prune`)

**Location:** `devcontainer-config/cc-first-open.sh:233`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `.git` directories at the top, in subdirectories and under `.claude/`; does not establish the cost of walking a large `.git` inside a `.claude/worktrees/` checkout.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:233 (excerpt of one find command spanning :233-239 — read)
  ( cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -maxdepth "$FO_MAX_DEPTH" \( -name .git ! -path '*/.claude/*' \) -prune -o \
```

E4 P5: `./.git/.claude/settings.json` (`{}`) is not reported, while `sub/.claude/.git/.claude/settings.json` is walked and its `futureKey` named. E1 case 15 (`.claude/skills/.git/SKILL.md` modelled) passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:233-239`; `FC/probe-out.txt` (P5); `FC/head-cc-first-open.txt`

---

## Claim 11: "A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block."

**Location:** `devcontainer-config/cc-first-open.sh:255`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers matched walk entries; does not establish behavior for a FO_NAMED script that is a device (fo_rec refuses it at `:194` `[ -f "$r" ]` before hashing, so it is not read either).
**Legibility-target:** for-orchestrator-synthesis

`:256-257` (quoted in Claim 3) skips any existing non-regular, non-directory entry before any read. E1 case 16 (`.mcp.json -> /dev/zero`, under `timeout 20`) and E4 P2 (FIFO `.gitattributes`) both finish with the entry named.

**Evidence:** `devcontainer-config/cc-first-open.sh:194`, `:255-257`; `FC/head-cc-first-open.txt`; `FC/probe-out.txt` (P2)

---

## Claim 12: "Never a jq `.` followed by a blank after `|`, `(`, `;`, `{` or a word such as if/then/else: cc-verify.sh's source_lines_ok reads it as a dot source."

**Location:** `devcontainer-config/cc-first-open.sh:128-129`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers source_lines_ok's dot-source regex and the tool as it stands; does not establish that cc-verify.sh scans this file on main (it scans files cc-isolated.sh sources, which this one is not yet).
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/cc-verify.sh:59` matches `(^|[\;\&\|\{\(\!\`]|then|do|else|if|elif|while|until|time)[[:space:]]*(builtin[[:space:]]+|command[[:space:]]+|\\)?(source|\.)[[:space:]]`, so a jq `| . ` would be flagged. E5 ran the extracted `source_lines_ok` on `cc-first-open.sh`: exit 0, `OK sourced:` (no flagged line).

**Evidence:** `devcontainer-config/cc-verify.sh:43-70`; `devcontainer-config/cc-first-open.sh:128-161`; `FC/source-lines-ok.txt`

---

## Claim 13: "fo_launch WS PID: called by the launch action before the container starts", "FO_CLAUDE is read by cc-isolated.sh", "Each step checked: the launcher calls this left of `||`"

**Location:** `devcontainer-config/cc-first-open.sh:344`, `:347`, `:392`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three present-tense caller statements against main and facc8648; does not establish anything about the write steps themselves (Claim 14).
**Legibility-target:** for-author

On main none of these callers exists (Claim 1: no `fo_launch`, `fo_trust` or `FO_CLAUDE` anywhere outside the tool and its test). At facc8648 all three hold: `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` (facc8648 `cc-isolated.sh:927`), `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}" || rc=$?` (`:1018`), `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi` (`:887`, left of `||`). The header's "NOT YET WIRED" (`:3`) qualifies them for a reader of the whole file. Precise version: future tense ("will call") or a pointer to the header.

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `:344-347`, `:392`; facc8648 `devcontainer-config/cc-isolated.sh:887`, `:927`, `:1018`

---

## Claim 14: fo_trust "Each step checked ... where errexit is off" and "Nothing recorded" on every refusal

**Location:** `devcontainer-config/cc-first-open.sh:392-395`, `:379`, `:382`, `:387`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every return path of `fo_trust`: no new or changed record file on any error; does not establish that an earlier record is removed (it is left as it was, which "nothing recorded" does not deny).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:393-396
  if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp "$(projects_dir)/.first-open.XXXXXX")" \
         && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then
    [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write $(fo_vis "$rec"). Nothing recorded." >&2; return 1
  fi
```

Every step is in one `&&` chain under `if !`, so no step depends on errexit; the record changes only by the final rename. The FO_ERR (`:379`), unacknowledgeable (`:382`) and mismatch (`:387`) paths return before any write. The malformed-digest path (`:377`) returns 2 before `fo_check`, without the words but also without a write. Bash ignores errexit in a function called left of `||` (paraphrased — no quote available because this is the shell's documented semantics, not repo code). E1 case 17 (read-only projects dir, called left of `||`): rc 1, "ERROR: could not write", no record.

**Evidence:** `devcontainer-config/cc-first-open.sh:375-399`; `test/cc-first-open.bats:268-281`; `FC/head-cc-first-open.txt`

---

## Claim 15: "`devcontainer-config/cc-isolated.sh` (+16 / -5)" (what the second unit wires, `git diff 22e0d3bb facc8648 -- <path>`); also §3 "(+16 / -5 against main after the review fixes)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:167`, `:65`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line counts of the named diff; does not affect the itemized list of what that diff contains (Claim 18).
**Legibility-target:** for-author

E8, `git diff --numstat 22e0d3bb <commit> -- devcontainer-config/cc-isolated.sh`: `cdc29a3d 16 5`, `d7a87e99 16 5`, `e1db5b7c 19 8`, `facc8648 19 8`. The count was right through the pass-2 fixes; the pass-3 fix commit e1db5b7c (the `--list` comment rewording and the third name in `--list`'s `verify_host_tools` call, rubric A12) added 3/3. §9 names facc8648 explicitly, where it is +19 / -8; §3's "after the review fixes" likewise now reads +19 / -8.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:65`, `:167`; `FC/numstat.txt`

---

## Claim 16: "`fo_due` checks the FO_TIMEOUT deadline per record inside one settings file and per named script, and stops once FO_ERR is set; FO_MAX_READ (64 MiB) bounds any single read."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:133`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fo_due placement (Verified, Claim 9) and the size cap (Claim 5); does not establish anything about fo_screen beyond Claim 6.
**Legibility-target:** for-author

The `fo_due` half holds (`:170`, `:289`, quoted in Claim 6; `67108864` = 64 MiB at `devcontainer-config/cc-first-open.sh:27`). "Any single read" overstates by one file: the acknowledgement record read at `devcontainer-config/cc-first-open.sh:320` (quoted in Claim 5) is not size-checked. Precise version: "bounds any single read of a checkout file".

**Evidence:** `devcontainer-config/cc-first-open.sh:27`, `:170`, `:289`, `:320`

---

## Claim 17: "The anchoring reason is printed only for relative words; the rest get the allowlist reason." (A17)

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:135`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which reason `fo_cmd` prints for an unanchored command; does not change whether any command is acknowledgeable (every path here is FO_BAD).
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:115-118 (excerpt ends :118; enclosing fo_cmd continues to :120 — read)
  t="${out[0]}"; [[ "$t" == */* ]] || t="${out[1]:-}"
  if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then
    if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* ]]; then FO_BAD+=("$2: $3 (a relative path follows the session's current directory; anchor it at \"\$CLAUDE_PROJECT_DIR\")")
    else FO_BAD+=("$2: $3 (not an in-checkout file, nor a reviewed interpreter running one)"); fi; return 0; fi
```

A17's cases (absolute paths, URLs, `node -e`) now get the allowlist reason (E1 case 9 passes). But "relative word" in the code is any second word not starting with `-`, `/`, `@` and not a URL, so a non-path argument gets the anchoring text too. E4 P3: `npx some-tool`, `uvx tool` and `echo hi` each print "(a relative path follows the session's current directory; anchor it at "$CLAUDE_PROJECT_DIR")", although anchoring would not make them acknowledgeable (`npx`/`uvx`/`echo` are not reviewed interpreters). The existing test only asserts "Cannot be acknowledged" for `npx some-tool` (`test/cc-first-open.bats:150-157`). Precise version: "printed when the first word with a slash, or else the second word, is not absolute, a flag or a URL".

**Evidence:** `devcontainer-config/cc-first-open.sh:113-120`; `test/cc-first-open.bats:150-187`; `FC/probe-out.txt` (P3)

---

## Claim 18: §9 "Inert on main" and "What the second unit wires" (all at facc8648, `git diff 22e0d3bb facc8648 -- <path>`), item by item

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:161`, `:165-173`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed item against the named diffs (except the +16/-5 count, Claim 15) and the inert statements against main; does not establish that the list is exhaustive beyond the files `git diff --stat 22e0d3bb facc8648` shows.
**Legibility-target:** for-orchestrator-synthesis

Inert: Claim 1; the bless hashes only `host_tool_files()` (`devcontainer-config/cc-isolated.sh:212-217`, four names). In `git diff 22e0d3bb facc8648`: `cc-isolated.sh` adds `echo "cc-first-open.sh"` to `host_tool_files()`, the third name in both `verify_host_tools` calls (`--list` `lerr=` and the source block), `source "$CC_ISOLATED_DIR/cc-first-open.sh"` after `cc-exit-scan.sh`, the `--trust-config DIGEST [WS]` usage lines, parse case and `fo_trust` dispatch, `fo_launch` before `devcontainer up`, `claude "${FO_CLAUDE[@]}"`, "refusing to launch, probe, register or acknowledge", and `compgen -G "$pd/*.profile"`; `install.sh` adds the PAYLOAD name; `hooks/live-verify-gate.sh` adds it to `host_tools` and the header list; `test/cc-isolated-functions.bats` adds the stub file in setup, the five-name pins, `--list` output and launch cases; `test/cc-verify.bats` the self-check copy; `test/install-host.bats` the payload list; `guides/cc-isolated-usage.md` +90/-5 with the section heading `## Project settings: the first-open check` (paraphrased — no quote available because the evidence is six separate diff hunks; the cc-isolated.sh, install.sh, hook and two-test hunks were read in full).

**Evidence:** `devcontainer-config/cc-isolated.sh:212-217`; `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh test/cc-isolated-functions.bats test/cc-verify.bats test/install-host.bats guides/cc-isolated-usage.md`

---

## Claim 19: "the 24 cases are otherwise as at facc8648" (also research-2026-12-09 "no other change to the cases" and commit 90b2e60d "the 24 cases are otherwise unchanged")

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:161`; `docs/working/research-2026-12-09-first-open-host-tool.md:19`; commit `90b2e60d` message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `git diff facc8648 HEAD -- test/cc-first-open.bats`; does not establish anything about the tool's own diff (header only, Claim 28).
**Legibility-target:** for-author

The diff is the header comment, the setup `source` (`test/cc-first-open.bats:29-30`), and one change inside a case body:

```bash
# test/cc-first-open.bats:260 (excerpt of the device-link case :255-266 — read)
  timeout 20 bash -c 'source "$1/cc-isolated.sh" && source "$1/cc-first-open.sh" && fo_launch "$2" pid123' _ "$CONFIG_SRC" "$WS" > "$OUT" 2>&1 \
```

(facc8648: `'source "$1/cc-isolated.sh" && fo_launch "$2" pid123'`). §9's own last bullet (`:172`) names this change, so the doc is internally consistent; the "otherwise" sentences omit it. Precise version: "the cases are otherwise as at facc8648, except the device-link case's `bash -c`, which sources the tool too".

**Evidence:** `test/cc-first-open.bats:1-8`, `:29-30`, `:260`; `docs/working/research-2026-12-04-first-open-check-build.md:172`; `git diff facc8648 HEAD -- test/cc-first-open.bats`

---

## Claim 20: "`test/hooks/live-verify-gate.bats` ("the hook's host_tools regex names exactly host_tool_files, no more") pins `hooks/live-verify-gate.sh`'s `host_tools` regex to `cc-isolated.sh`'s `host_tool_files()` ... Adding the name to the hook alone fails that pin" (also 12-09 doc ":396 pins ... in both directions")

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:163`; `docs/working/research-2026-12-09-first-open-host-tool.md:14`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pin test's comparison; does not establish the H1 statement about which hook copy gates commits (design context, not checked).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/hooks/live-verify-gate.bats:396-404
@test "the hook's host_tools regex names exactly host_tool_files, no more" {
  ...
  regex_names="$(grep -E "^host_tools='" "$HOOK" | grep -oE '[a-z-]+\\\.sh' | sed 's/\\\././' | LC_ALL=C sort)"
  list="$(bash -euo pipefail -c 'source "$1"; host_tool_files' _ \
            "$BATS_TEST_DIRNAME/../../devcontainer-config/cc-isolated.sh" | LC_ALL=C sort)"
  [ -n "$regex_names" ]
  [ "$regex_names" = "$list" ] || { echo "regex: $regex_names / host_tool_files: $list"; return 1; }
```

Set equality, so an extra name in the hook alone fails it; the per-entry test above it (`:380-393`) is the other direction. E2: the suite passes on this branch (45 ok).

**Evidence:** `test/hooks/live-verify-gate.bats:380-404`; `FC/head-live-verify-gate.txt`

---

## Claim 21: Failure-pattern grep "matched FP-029, 072, 073, 075, 118, 119, 120, 132, 144, 157, 164, 170, 178, 202, 205"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's result list on this tree; does not assess the doc's reading of FP-075 as an "inert mechanism" pattern (its slug is `headless-session-denied-write-every-persist-instruction-inert`).
**Legibility-target:** for-orchestrator-synthesis

E8 prints `FP-029 FP-072 FP-073 FP-075 FP-118 FP-119 FP-120 FP-132 FP-144 FP-157 FP-164 FP-170 FP-178 FP-202 FP-205`, the same fifteen. FP-029 is `symptom:dead-markdown-link-to-unmerged-branch-file` (`docs/failure-patterns.md:171`) and FP-132 `symptom:fallback-inert-in-every-reachable-case` (`:274`), as described.

**Evidence:** `docs/failure-patterns.md:171`, `:217`, `:274`; `FC/fp-grep.txt`

---

## Claim 22: "At facc8648 the old branch's own diff (against its merge base 22e0d3bb) is the tool (398 lines), its tests (388) ... Main has not touched `hooks/live-verify-gate.sh` since 22e0d3bb; ... the old branch's 13 rows were applied after them"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line counts, the hook's history on main and the override-log hunk; does not establish the content of the 13 rows.
**Legibility-target:** for-orchestrator-synthesis

`git merge-base facc8648 main` is `22e0d3bb`; `git show facc8648:<file> | wc -l` gives 398 and 388; `git log 22e0d3bb..main -- hooks/live-verify-gate.sh` is empty; `git diff -U0 main...HEAD -- docs/reviews/override-log.md` is one hunk `@@ -1094,0 +1095,13 @@` at the end of the 1107-line file, 13 lines naming `feat/first-open-check`, none removed (paraphrased — no quote available because the evidence is git command output, not file text).

**Evidence:** `docs/reviews/override-log.md:1095-1107`; `git diff --stat 22e0d3bb facc8648`

---

## Claim 23: "On main it does not, so all 24 cases failed with `fo_launch: command not found` until setup sourced the tool directly."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:13`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers facc8648's test file run against this branch's tool and main's launcher; does not establish the failure mode at any other commit.
**Legibility-target:** for-author

E3: all 24 fail; 23 with `fo_launch: command not found`, and case 2 ("FO_CLAUDE starts narrowed ...", which never calls `fo_launch`) with `` `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]' failed``. Precise version: "all 24 cases failed (23 with `fo_launch: command not found`, one on an unset FO_CLAUDE)".

**Evidence:** `test/cc-first-open.bats:64-66`; `FC/old-tests.txt`

---

## Claim 24: Verification: "`scripts/confine-tests.sh --probe` exit 3 ... `scripts/hermeticity-lint --root .` (passes, 140 files). Suites: `test/cc-first-open.bats` (24 pass) ... Size: 791 changed code lines against main (`cc-first-open.sh` 399, `test/cc-first-open.bats` 392)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24-26`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe exit code, the lint result, the tool's suite and the raw line counts of the two code files; does not establish that the size counter excludes comments (791 is every line of both new files) and does not re-verify each neighbour suite (E7 ran three of them; one load-flaky failure in an untouched file).
**Legibility-target:** for-orchestrator-synthesis

E6: confine-tests `--probe` exit 3 with "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."; lint exit 0, "hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns." E1: 24/24 ok. `wc -l`: 399 + 392 = 791 (paraphrased — no quote available because the evidence is command output captured in the listed files).

**Evidence:** `FC/confine-probe.txt`, `FC/hermeticity.txt`, `FC/head-cc-first-open.txt`, `FC/neighbours.txt`, `FC/t93.txt`

---

## Claim 25: "each test sources cc-isolated.sh for the two functions the tool needs (scan_vis, projects_dir), then the tool itself, which is the order the launcher will use once the second unit wires it"

**Location:** `test/cc-first-open.bats:3-6`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers setup's source order and facc8648's launcher order; does not establish that the test environment matches the installed launcher's (the test sources the repo copy, where verify_host_tools skips the manifest check for a checkout).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/cc-first-open.bats:26-30 (excerpt ends :30; enclosing setup() continues to :34 — read)
  # shellcheck source=../devcontainer-config/cc-isolated.sh
  source "$CONFIG_SRC/cc-isolated.sh"
  [ -z "$HOST_TOOLS_ERR" ] || { echo "host tools not loaded: $HOST_TOOLS_ERR"; return 1; }
  # shellcheck source=../devcontainer-config/cc-first-open.sh
  source "$CONFIG_SRC/cc-first-open.sh"
```

cc-isolated.sh defines `projects_dir` (`:85`) and sources `cc-exit-scan.sh` (`:750`, which defines `scan_vis`) before any `main` runs; sourcing does not run `main` (`[[ "${BASH_SOURCE[0]}" == "$0" ]]` guard at its last lines). At facc8648 the tool is sourced right after `cc-exit-scan.sh` (Claim 2 quote), the same relative order. The `HOST_TOOLS_ERR` assertion guarantees `scan_vis` was loaded. E1 passes.

**Evidence:** `test/cc-first-open.bats:15-34`; `devcontainer-config/cc-isolated.sh:85-87`, `:745-753`; facc8648 `devcontainer-config/cc-isolated.sh:752-756`; `FC/head-cc-first-open.txt`

---

## Claim 26: Commit 4d48214a: "devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, the old branch's research doc and the review records it cites ... as they stand at facc8648 ... The override-log rows are appended after main's newer rows; nothing else in that file changes" and "files copied unchanged"

**Location:** commit `4d48214a` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte equality of every file the commit adds with facc8648 and the override-log hunk; does not establish the 13 rows are the complete set for that branch beyond facc8648's own count (13).
**Legibility-target:** for-orchestrator-synthesis

`git diff --quiet facc8648 4d48214a -- <f>` succeeds for the tool, the test, the research doc and all sixteen review records (paraphrased — no quote available because the evidence is per-file exit status of git diff); override-log: Claim 22, and `git show facc8648:docs/reviews/override-log.md | grep -c feat/first-open-check` is 13.

**Evidence:** `git diff facc8648 4d48214a -- devcontainer-config/cc-first-open.sh test/cc-first-open.bats docs/working/research-2026-12-04-first-open-check-build.md docs/reviews/`; `docs/reviews/override-log.md:1095-1107`

---

## Claim 27: Commit 90b2e60d: "The tests source cc-isolated.sh for scan_vis and projects_dir, then the tool, since main's launcher does not source it; ... pass. The tool's header says it is not yet wired (399 lines). Research doc §9 says what stays inert on main and what the second unit wires, including the hook's host_tools pattern, which a bats test pins to cc-isolated.sh's host_tool_files()"

**Location:** commit `90b2e60d` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every atom of the message except "the 24 cases are otherwise unchanged", which is Claim 19; does not cover the `Host-tool-tested: no` trailer's adequacy (policy, not fact).
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat 4d48214a 90b2e60d` touches exactly the tool header (+5/-4, 399 lines), the test (setup and device case), §9 and the new 12-09 research doc; E1 passes; pin: Claim 20 (paraphrased — no quote available because the evidence is diff stat and test output).

**Evidence:** `devcontainer-config/cc-first-open.sh:1-7`; `test/cc-first-open.bats:3-6`, `:29-30`; `docs/working/research-2026-12-04-first-open-check-build.md:157-173`; `FC/head-cc-first-open.txt`

---

## Claim 28: fo_vis "Backslash, newline and CR are escaped first ... scan_vis (cc-exit-scan.sh) then turns every other non-printing byte into '?'"

**Location:** `devcontainer-config/cc-first-open.sh:44-46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_vis` and `scan_vis`; does not establish that every printed checkout string goes through `fo_vis` (fo_group does, `:304`; the screen's settings print goes through `scan_vis` directly, `:339`).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:47-51
fo_vis() {
  local s="$1"
  s="${s//\\/\\\\}"; s="${s//$'\n'/\\n}"; s="${s//$'\r'/\\r}"
  printf '%s\n' "$s" | scan_vis
}
```

`scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'` (`devcontainer-config/cc-exit-scan.sh:1069-1071`): every byte outside printable ASCII and newline becomes `?`, and no newline remains in `s` but the trailing one. E1 case 23 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:47-51`, `:297-306`; `devcontainer-config/cc-exit-scan.sh:1065-1071`; `FC/head-cc-first-open.txt`

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- **Claim 15** (`docs/working/research-2026-12-04-first-open-check-build.md:167`, also `:65`): `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh` is +19 / -8, not +16 / -5; the count predates the pass-3 fix commit e1db5b7c.

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-first-open.sh:16-18`): a linked instruction file, any link under `.claude/`, and any matched device/FIFO also turn settings off; "instruction files alone do not count" holds only for plain files.
- **Claim 5** (`devcontainer-config/cc-first-open.sh:27`): FO_MAX_READ caps every checkout read; the acknowledgement record read at `:320` is not capped. Say "checkout file".
- **Claim 6** (`devcontainer-config/cc-first-open.sh:28-29`): the deadline covers the walks and fo_scan's reads; fo_screen's `jq .` print of each settings file (`:339`) runs after it, unchecked (probe P6: 4 s with FO_TIMEOUT=1, no error).
- **Claim 7** (`devcontainer-config/cc-first-open.sh:93`): `${CLAUDE_PROJECT_DIR}` and bare `$CLAUDE_PROJECT_DIR`, and wholly double-quoted words, are modelled too.
- **Claim 13** (`devcontainer-config/cc-first-open.sh:344`, `:347`, `:392`): present-tense "called by the launch action", "read by cc-isolated.sh", "the launcher calls this" describe facc8648, not main.
- **Claim 16** (`docs/working/research-2026-12-04-first-open-check-build.md:133`): "FO_MAX_READ bounds any single read": any single checkout read (same gap as Claim 5).
- **Claim 17** (`docs/working/research-2026-12-04-first-open-check-build.md:135`): the anchoring reason is printed for non-path second words too (`npx some-tool`, `uvx tool`, `echo hi`), where anchoring would not help.
- **Claim 19** (`docs/working/research-2026-12-04-first-open-check-build.md:161`; 12-09 doc `:19`; commit 90b2e60d): the device-link case's `bash -c` (`test/cc-first-open.bats:260`) also changed.
- **Claim 23** (`docs/working/research-2026-12-09-first-open-host-tool.md:13`): 23 of 24 failed with `fo_launch: command not found`; case 2 failed on an unset FO_CLAUDE.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-09-first-open-host-tool/docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p1.md, structured per the code-fact-check skill, with `Commit: 90b2e60d` as its first line and `**Replication:** k=1 (loop pass, decision 031)` in the header.
- Answered: yes — all ten named claim areas checked, 28 claims, executed where the subject runs (bats, probe P1-P7, source_lines_ok, lint, numstat).
- Out of scope: the copied docs/reviews records (context only per the preamble); §1-§8 of the 2026-12-04 research doc except the counts §9 depends on (§3's +16/-5 noted under Claim 15); the old FP grep at its line 8, which ran on an older tree.
- Escalate: nothing blocking. For the author: Claim 15's count, and Claim 17's anchoring reason for non-path words (a behavior the A17 test does not pin). Also: install-host.bats T93 failed once under `bats --jobs 4` and passed alone (a file this branch does not touch).
- Decisions I made: Claim 13 rated Mostly accurate, not Stale/Incorrect, because the header's "NOT YET WIRED" qualifies the file's present-tense caller comments; Claim 6 read "the reads after them" as including fo_screen, since the screen is the tool's own read.
