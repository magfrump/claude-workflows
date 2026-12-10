Commit: 5fd11eaa

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (branch feat/first-open-host-tool)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/working/research-2026-12-09-first-open-host-tool.md, plus commit 5fd11eaa's message); review pass 7, replicate 2
**Checked:** 2026-12-09
**Total claims checked:** 22
**Summary:** 19 verified, 1 mostly accurate, 2 stale, 0 incorrect, 0 unverifiable

Execution logs (outside the worktree, which this pass may not edit beyond this report) are in
`/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-first-open-host-tool/fc-p7r2.aMGK/`
(called `$X` below). The session's ambient locale is `LC_ALL=C.UTF-8 LANG=C.UTF-8` (`$X/env.txt`).
Every probe ran under `timeout` and exited before this report was written. `docs/reviews/hallucination-patterns.md`
was read: no logged pattern matches any claim here, and no claim is Incorrect, so nothing is appended.

The case-arm probe (`$X/arms.bash.txt`) copies `fo_scan`'s case patterns (`cc-first-open.sh:255-283`) verbatim and
runs them on path strings only. A probe that wrote real fixture trees with `.claude/`/`CLAUDE.md` names was refused
by the session's policy hook, so which paths the `find` walk *reaches* is checked statically against `:228-234`
and by the suite's existing fixtures (case 14, `test/cc-first-open.bats:242-248`).

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every file in the worktree outside `docs/` and `runs/` (no reference except the tool and its test) and install.sh's `PAYLOAD`; does not establish anything about the second unit's wiring, or about copies outside this worktree.

`grep -rln -e cc-first-open` over the worktree (excluding `.git`, `docs`, `runs`), and again over `runs scripts hooks devcontainer-config install.sh`, finds only `devcontainer-config/cc-first-open.sh` and `test/cc-first-open.bats` (paraphrased — no quote available because the claim covers absence of code: no matching grep results elsewhere). install.sh's payload list does not name it:

```bash
# devcontainer-config/install.sh:121
PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)
```

`grep -n 'first-open\|first_open'` over `devcontainer-config/cc-isolated.sh` and `hooks/*.sh` returns nothing (paraphrased — no quote available because the claim covers absence of code). The only sourcing is the test's `setup()`: `source "$CONFIG_SRC/cc-first-open.sh"` (`test/cc-first-open.bats:26`).

**Evidence:** `devcontainer-config/install.sh:121`, `test/cc-first-open.bats:22-26`

---

## Claim 2: "Settings are on when the check completes and fo_scan counts nothing ... or when the owner acknowledged the digest of exactly what it holds now"

**Location:** `devcontainer-config/cc-first-open.sh:12-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `fo_check`'s two "on" branches and that every incomplete check (missing jq, any `FO_ERR`) stays off; does not establish what "exactly what it holds" covers (the digest is `FO_REC`: counted files and named scripts, not unlinked instruction files), nor the launcher's use of `FO_CLAUDE` (unwired).

```bash
# devcontainer-config/cc-first-open.sh:308-319 (whole unit)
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

`fo_reset` starts at `FO_STATE=off` (`:50`); "on" is set only after `FO_ERR` is empty, either with `FO_NCONF = 0` or on a digest match with no `FO_BAD`. The "and the check completes" qualifier added in 5fd11eaa (A19) matches the `FO_ERR` return at `:312`, which precedes the `FO_NCONF` test. `fo_launch` (`:345-353`) widens `FO_CLAUDE` only when `FO_STATE = on`.

**Evidence:** `devcontainer-config/cc-first-open.sh:49-52`, `:308-319`, `:345-353`

---

## Claim 3a: "(its walk and case arms are the list: settings files, .mcp.json, skills, subagents, commands and workflows in any case or spelling, links under .claude, linked instruction files ... all count)"

**Location:** `devcontainer-config/cc-first-open.sh:13-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each named kind (walked by `:228-233`, then counted by an arm); does not establish that the list is complete (it does not claim to be: non-ASCII-named files under `.claude/`, `.claude/AGENTS.md`, `.claude/CLAUDE.local.md` and any instruction file under `.claude/` but its rules and CLAUDE.md are also counted, as Claim 5's clause implies), nor that "any spelling" covers every Unicode fold a filesystem might apply beyond non-ASCII names under `.claude/` and `.mcp.j*on`.

Walk (`:229-233`): `-ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*' -o -ipath '*/.claude/agents/*' -o -ipath '*/.claude/commands/*' -o -ipath '*/.claude/workflows/*'`, `\( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \)`, `-iname '.mcp.j*on' -o -ipath '*/.claude/*[! -~]*'`, and `-name CLAUDE.md -o -name CLAUDE.local.md -o -name AGENTS.md`. The arms (`:256-282`) send exact settings/.mcp.json to arm 1 (counted, `:257`), anything under a lowercase `.claude/` but rules/CLAUDE.md to arm 3 (`FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p"`, `:265`), and a case variant of the `.claude` directory or `.mcp.json` to the fall-through, which counts too (`:282`). The string probe (`$X/arms-out.txt`) confirms: `.claude/Settings.json -> 3 counted`, `.Claude/settings.json -> 9 fallthrough counted`, `.MCP.json -> 9 fallthrough counted`, `.CLAUDE -> 9 fallthrough counted`, `.Claude/skills/s/SKILL.md -> 9 fallthrough counted`. Linked instruction files: arms 2 and 4 call `fo_linked`, which counts a link:

```bash
# devcontainer-config/cc-first-open.sh:214-217 (whole unit)
fo_linked() {
  [ -L "$FO_WS/$1" ] || return 0
  FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true
}
```

Suite case 14 (`test/cc-first-open.bats:242-248`) drives `.MCP.json`, `.Claude/skills`, `.claude/ſkills`, `.mcp.jſon`, `.claude/Workflows` and nested variants through the real walk and passes (Claim 16's runs).

**Evidence:** `devcontainer-config/cc-first-open.sh:228-234`, `:255-283`, `:214-217`, `test/cc-first-open.bats:242-248`, `$X/arms.bash.txt`, `$X/arms-out.txt`

---

## Claim 3b: "... and non-regular files all count"

**Location:** `devcontainer-config/cc-first-open.sh:15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers devices, FIFOs and sockets at any walked name, and links under `.claude/` or at instruction names; does not establish the claim for a link (dangling, or to a regular file) at an advisory name, which is not counted.

The pre-case test counts anything that exists and is neither a regular file nor a directory (following links):

```bash
# devcontainer-config/cc-first-open.sh:250-252 (excerpt ends :252; enclosing loop body continues to :283 — read)
    # A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block.
    if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then
      FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue
```

A dangling link fails `[ -e ]`, and a link to a regular file passes `[ -f ]`, so both fall to the case. At `.gitattributes`, `.gitmodules`, `.lfsconfig`, `.vscode/tasks.json` or `.envrc` the arms (`:276-281`) only list, never increment `FO_NCONF` (paraphrased — no quote available because the behavior spans five arms whose bodies hold no `FO_NCONF`). Precise version: "devices, FIFOs and sockets at any walked name count; a link counts under `.claude/` or at an instruction-file name". This residue is the one rubric C22 recorded at pass 6 ("a dangling link at an advisory name is not counted"); those names do not configure Claude Code, so settings state is unaffected. Not split further: no other part of the sentence diverges.

**Evidence:** `devcontainer-config/cc-first-open.sh:247-283`, `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:72`

---

## Claim 4: "Anything in those files the check cannot model, or cannot read, keeps them off and is named (H2)."

**Location:** `devcontainer-config/cc-first-open.sh:16`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the unreadable-hash path in `fo_rec`, jq failures in `fo_jq`, and unmodelled records going to `FO_BAD`; does not re-verify the completeness of the jq models (earlier passes' subject).

`fo_rec` turns an unreadable file into `FO_ERR`: `h="$(sha256sum < "$r" 2>/dev/null | cut -d' ' -f1)" || h=""` then `[ -n "$h" ] || { FO_ERR="$1 cannot be read"; return 0; }` (`:191-192`); `fo_jq` returns 1 with `FO_ERR="jq could not read $f"` on a failing jq (`:160-163`); unmodelled records go to `FO_BAD` (`:177`, and the BAD arms of the jq programs). `fo_check` returns off on either (`:312`, `:315`); `fo_launch` names `FO_ERR` (`:355`) and prints `FO_BAD` through `fo_screen` (`:326`).

**Evidence:** `devcontainer-config/cc-first-open.sh:119-181`, `:185-196`, `:308-319`, `:345-368`

---

## Claim 5: "Instruction files (unless linked, or under .claude other than its rules and CLAUDE.md) are listed, not gated"

**Location:** `devcontainer-config/cc-first-open.sh:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers instruction names under a lowercase `.claude/` (`.claude/CLAUDE.md` and `.claude/rules/*` listed, not counted; `.claude/AGENTS.md`, `.claude/CLAUDE.local.md`, `.claude/w/CLAUDE.md` and `.claude/skills/x/CLAUDE.md` counted) and outside it (listed); does not establish behaviour for a case variant of the directory: `.Claude/CLAUDE.md`, `.Claude/AGENTS.md` and `.Claude/CLAUDE.local.md` reach arm 4 and are listed, not counted — consistent with a literal-case reading of ".claude", and fail-open only for `.Claude/AGENTS.md` and `.Claude/CLAUDE.local.md` on a case-folding filesystem, where Claude Code would read `.claude/...` (whether it loads AGENTS.md or CLAUDE.local.md from `.claude/` was not checked).

```bash
# devcontainer-config/cc-first-open.sh:263-264 (excerpt; enclosing case continues to :283 — read)
      */.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p" ;;
      */.claude/skills/*|*/.claude/agents/*|*/.claude/commands/*|*/.claude/workflows/*|*/.claude|*/.claude/*)
```

```bash
# devcontainer-config/cc-first-open.sh:272 (excerpt; arm continues to :275 — read)
      */CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"
```

Probe output (`$X/arms-out.txt`): `.claude/AGENTS.md -> 3 counted`, `.claude/CLAUDE.local.md -> 3 counted`, `.claude/CLAUDE.md -> 2 instr listed; counted only if link`, `.claude/skills/x/CLAUDE.md -> 3 counted`, `.claude/w/CLAUDE.md -> 3 counted`, `CLAUDE.md -> 4 instr listed`, `.Claude/CLAUDE.md -> 4`, `.Claude/AGENTS.md -> 4`. Arm 2's `*/.claude/CLAUDE.md` needs `CLAUDE.md` directly under `.claude/` (case patterns match `/` with `*` but the literal suffix must end the string), so `.claude/skills/x/CLAUDE.md` does not reach it. All these names are walked (`-name CLAUDE.md -o -name CLAUDE.local.md -o -name AGENTS.md`, `-path '*/.claude/rules/*'`, `:231-232`). This is the A19 rewording; it now matches the arms.

**Evidence:** `devcontainer-config/cc-first-open.sh:228-234`, `:263-275`, `:214-217`, `$X/arms-out.txt`

---

## Claim 6: "as are @ imports that may leave the checkout, searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude."

**Location:** `devcontainer-config/cc-first-open.sh:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which files the import grep reads (arm 4 only) and that imports are listed in `FO_INSTR`, never gated; does not establish that the grep pattern catches every import form that could leave the checkout (it takes `@~`, `@/` and `@…../` forms, at most `FO_SHOW` per file), and "outside .claude" is literal-case (`.Claude/CLAUDE.md` is searched).

```bash
# devcontainer-config/cc-first-open.sh:272-275 (whole arm)
      */CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"
        # @ imports that may resolve outside the checkout: named, never read.
        while IFS= read -r d; do FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)"); done \
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500 || true) ;;
```

No other arm greps for `@`: arm 2 (`.claude/CLAUDE.md`, rules) and arm 3 (other instruction names under `.claude/`) do not (`:263-271`). Imports go only to `FO_INSTR`, which never touches `FO_NCONF`/`FO_BAD`. This is the A20 narrowing; it matches the code.

**Evidence:** `devcontainer-config/cc-first-open.sh:263-275`, `test/cc-first-open.bats:391`, `:399-402`

---

## Claim 7: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled"

**Location:** `devcontainer-config/cc-first-open.sh:88-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three substitutions and the per-word check in `fo_cmd`; does not establish behaviour for `$CLAUDE_PROJECT_DIR` spelled any other way (it stays a `$`, refused by the character class).

```bash
# devcontainer-config/cc-first-open.sh:96 and :100-104 (excerpt; fo_cmd continues to :115 — read)
  c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"
  for t in "${w[@]}"; do
    [[ "$t" =~ ^\"[^\"]*\"$ ]] && t="${t:1:${#t}-2}"
    if [[ "$t" =~ [^A-Za-z0-9@._/+:,%=-] ]]; then
      FO_BAD+=("$2: $3 (shell syntax the check does not model)"); return 0
```

`"${CLAUDE_PROJECT_DIR}"/x` becomes `"@R"/x`, which is not wholly quoted, keeps its `"` and is refused; `"${CLAUDE_PROJECT_DIR}/x"` becomes `"@R/x"`, is stripped to `@R/x` and modelled.

**Evidence:** `devcontainer-config/cc-first-open.sh:93-115`

---

## Claim 8: "fo_rec PATH: a digest record — path, resolved path, executable bit and content hash"

**Location:** `devcontainer-config/cc-first-open.sh:183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four fields of the record `fo_rec` appends; does not establish anything about records not written (link leaving the checkout, non-regular, oversize, unreadable return before `FO_REC+=`).

```bash
# devcontainer-config/cc-first-open.sh:193-195 (excerpt; fo_rec runs :185-196 — read)
  [ -x "$r" ] && x=x
  printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"
  FO_REC+=("$q")
```

Fields: the checkout-relative path, the resolved path relative to `FO_WSR`, `x` or `-`, and the sha256. The comment's "must resolve to a regular file inside the checkout" matches `:188-189`.

**Evidence:** `devcontainer-config/cc-first-open.sh:183-196`

---

## Claim 9: "local -x LC_ALL=C  # exported: find's folding and ranges, ${p,,}, grep, awk and jq ignore the host's locale"

**Location:** `devcontainer-config/cc-first-open.sh:225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both `find` children of `fo_scan` see `LC_ALL=C` with the caller's `LC_ALL` unset, and that the local does not leak back; does not separately execute the grep, awk and jq children (they inherit the same exported local, by bash semantics) nor `fo_jq`/`fo_screen` calls made outside `fo_scan` (`fo_screen`'s `jq .` runs after `fo_scan` returns, so under the caller's locale).

Instrumented copy of case 1 (an extra line writing the shim's log; `$X/ins/`), command `cd $X/ins && timeout 300 bats -f 'every find runs' test/cc-first-open.bats`, cwd `$X`, 2026-12-10T04:02Z, exit 0: `$X/ins-lc.txt` reads `lines=2`, `C`, `C`, `LC_ALL after=unset`. Same run with the pin mutated to `local LC_ALL=C`: exit 1, `$X/ins-lc.txt` reads `lines=2`, `unset`, `unset`.

**Evidence:** `devcontainer-config/cc-first-open.sh:223-234`, `$X/ins-run.txt`, `$X/ins-run-mut.txt`, `$X/ins-lc.txt` (last run: mutated)

---

## Claim 10: "tests source cc-isolated.sh (scan_vis, projects_dir), then the tool ... each of those is a PATH shim that records the call, and teardown fails the test if any shim ran"

**Location:** `test/cc-first-open.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers setup's shims for git, npm, python3, claude (plus curl, gh, wget, devcontainer) and teardown's check; does not establish that case 1's added `find` shim is covered by teardown (it logs to `lc`, not `called`, and runs the real find by design).

```bash
# test/cc-first-open.bats:17-21 and :32-37 (excerpts of setup :11-30 and teardown :32-37 — read)
  for t in git npm python3 claude curl gh wget devcontainer; do
    printf '#!/usr/bin/env bash\necho "%s $*" >> "%s/called"\nexit 97\n' "$t" "$TEST_TMPDIR" > "$TEST_TMPDIR/bin/$t"
...
teardown() {
  local called=""
  [ ! -f "$TEST_TMPDIR/called" ] || called="$(cat "$TEST_TMPDIR/called")"
  rm -rf "$TEST_TMPDIR"
  [ -z "$called" ] || { echo "the check ran a project-side tool: $called"; return 1; }
}
```

Sourcing order: `source "$CONFIG_SRC/cc-isolated.sh"` (`:23`) then `source "$CONFIG_SRC/cc-first-open.sh"` (`:26`).

**Evidence:** `test/cc-first-open.bats:1-37`

---

## Claim 11: Test name "a checkout with no project configuration keeps settings on; every find runs with LC_ALL=C exported"

**Location:** `test/cc-first-open.bats:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both `find` calls in `fo_scan` (the main walk `:228` and the depth walk `:237`, both via `timeout`, which resolves `find` through PATH to the shim) and the "settings on" outcome; does not establish other `find` uses (there are none in the tool outside `fo_scan`).

```bash
# test/cc-first-open.bats:59-60 (excerpt; case runs :57-65 — read)
  printf '#!/bin/sh\necho "${LC_ALL-unset}" >> "%s/lc"\nexec %s "$@"\n' "$TEST_TMPDIR" "$(command -v find)" > "$TEST_TMPDIR/bin/find"
  chmod +x "$TEST_TMPDIR/bin/find"; unset LC_ALL  # the caller exports no LC_ALL: a plain `local` pin would not reach find
```

The instrumented run (Claim 9) shows two lines in `lc`, so the shim intercepts both walks: `timeout` executes `find` by PATH lookup, and `$TEST_TMPDIR/bin` is first on PATH (`:21`). Unmutated: pass; plain `local`: fail at `:64` (`$X/mut-plainlocal.txt`, command `cd $X/mut && timeout 300 bats -f 'every find runs' test/cc-first-open.bats`, 2026-12-10T04:02:33Z, exit 1; with the caller's `LC_ALL=C.UTF-8` in the environment, still exit 1, `$X/mut-plainlocal-callerLCALL.txt`, because the case unsets it first).

**Evidence:** `test/cc-first-open.bats:57-65`, `devcontainer-config/cc-first-open.sh:228`, `:237`, `$X/mut-plainlocal.txt`, `$X/mut-plainlocal-callerLCALL.txt`, `$X/ts-mut.txt`, `$X/ins-lc.txt`

---

## Claim 12: "the caller exports no LC_ALL: a plain `local` pin would not reach find"

**Location:** `test/cc-first-open.bats:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mutant `local LC_ALL=C` with `LC_ALL` unset in the caller; does not establish behaviour when the caller exports `LC_ALL` (then a plain local inherits the export attribute; the case avoids that by unsetting it).

Mutant run: find saw `unset` in both walks (`$X/ins-lc.txt` after the mutated run: `lines=2`, `unset`, `unset`); exit 1.

**Evidence:** `test/cc-first-open.bats:60`, `$X/ins-run-mut.txt`, `$X/ins-lc.txt`

---

## Claim 13: "C in both walks; the caller's LC_ALL is unset again"

**Location:** `test/cc-first-open.bats:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the assertion checks: every logged value is `C` (by `sort -u` equal to `C`) and `LC_ALL` is unset after `launch`; does not by itself assert the count of walks (`sort -u` collapses lines; the instrumented run shows two).

```bash
# test/cc-first-open.bats:64 (last line of the case, which ends :65)
  [ "$(sort -u "$TEST_TMPDIR/lc")" = C ] && [ -z "${LC_ALL+x}" ]  # C in both walks; the caller's LC_ALL is unset again
```

`${LC_ALL+x}` is empty only when `LC_ALL` is unset, which is what "unset again" says. Instrumented run: `lines=2`, `C`, `C`, `LC_ALL after=unset`.

**Evidence:** `test/cc-first-open.bats:64`, `$X/ins-run.txt`, `$X/ins-lc.txt` (the file holds the later mutant run's values; the unmutated values are quoted in Claim 9 from this session's output)

---

## Claim 14: "an exact name under a nested .claude, or a worktree's own file, is not one"

**Location:** `test/cc-first-open.bats:247`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `.claude/w/.claude/agents/a.md` and `.claude/w/docs/café.md` not getting the "another case or spelling" refusal; does not establish that they are uncounted (both are counted by arm 3, and the comment does not say otherwise).

The generic arm's refusal requires a non-ASCII byte in the segment right after a `.claude/`, a `.mcp.j…on`, or a gated segment whose exact spelling is absent:

```bash
# devcontainer-config/cc-first-open.sh:266-267 (excerpt; arm runs :264-271 — read)
        if [[ "/${p,,}" == */.claude/*([!/])[!\ -~]* || "/${p,,}" == */.mcp.j*([!/])on ]] || { [[ "/${p,,}" =~ (/\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$) ]] &&
             [[ "/$p" != *"${BASH_REMATCH[1]}"* ]]; }; then FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
```

For `café.md` the segment after `.claude/` is `w` (ASCII); for `agents/a.md` the match `/.claude/agents/` is present in its own spelling. Case 14 passes in all four suite runs (Claim 18).

**Evidence:** `devcontainer-config/cc-first-open.sh:264-271`, `test/cc-first-open.bats:242-248`, `$X/suite-*.txt`

---

## Claim 15: Commit 5fd11eaa, bullets A19 and A20: "the instruction-file clause now excepts .claude/CLAUDE.md as well as .claude/rules (both are listed, not counted), and 'settings are on' now requires that the check completes"; "@ imports are searched only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude; the header now says so"

**Location:** `git show 5fd11eaa` (message), `devcontainer-config/cc-first-open.sh:12-18`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the header changed as described and that each description matches the arms (Claims 2, 5, 6); does not establish the case-variant residues named in Claims 5 and 6.

The diff of 5fd11eaa replaces `instruction files (unless linked, or under .claude outside its rules)` with `Instruction files (unless linked, or under .claude other than its rules and CLAUDE.md) are listed, not gated, as are\n# @ imports that may leave the checkout, searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude.`, and `Settings are on when fo_scan counts nothing` with `Settings are on when the check completes\n# and fo_scan counts nothing` (quoted from `git show 5fd11eaa -- devcontainer-config/cc-first-open.sh`). "Both are listed, not counted": arm 2 (`:263`) lists and counts only through `fo_linked`.

**Evidence:** `devcontainer-config/cc-first-open.sh:12-18`, `:263`, `:272-275`

---

## Claim 16: Commit 5fd11eaa, bullet C22: "the first case puts a find shim on PATH that records the LC_ALL it sees, with the caller's LC_ALL unset; it fails when the pin is a plain `local LC_ALL=C` (checked by mutating the tool) and passes with `local -x`. fo_rec's comment names the record's four fields."

**Location:** `git show 5fd11eaa` (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mutation result and the fo_rec comment; does not establish anything about C22's other items (FO_ENV_OK padding, dangling links at advisory names — see Claim 3b — and A17's ratio), which the bullet does not claim to fix.

Reproduced (Claims 9, 11): mutant `local LC_ALL=C` exit 1, `local -x` exit 0. fo_rec's comment: Claim 8.

**Evidence:** `test/cc-first-open.bats:57-65`, `devcontainer-config/cc-first-open.sh:183`, `$X/mut-plainlocal.txt`, `$X/ins-run.txt`, `$X/ts-mut.txt`

---

## Claim 17: Commit 5fd11eaa: "The header and the test file's header comment are rewrapped to keep the unit at 800 changed code lines (396 + 404)"

**Location:** `git show 5fd11eaa` (message)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at HEAD by the brief's pathspec; does not establish how the 800-line limit is defined in the review-fix loop.

Command `git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/'`, cwd the worktree, exit 0, output `396	0	devcontainer-config/cc-first-open.sh` and `404	0	test/cc-first-open.bats` (quoted from the command output in this session; not captured to a file because the two lines are reproduced here in full). 5fd11eaa's own stat is 21 insertions, 21 deletions over the two files, so the total is unchanged from 3b73e745's 397 + 403.

**Evidence:** `devcontainer-config/cc-first-open.sh:1-396`, `test/cc-first-open.bats:1-404`

---

## Claim 18: Commit 5fd11eaa: "Tests: bats test/cc-first-open.bats 25/25 under LC_ALL=C, LC_ALL=C.UTF-8 and LANG=C.UTF-8; neighbours (cc-isolated-functions, cc-host-tool-sources, hooks/live-verify-gate) pass; hermeticity lint passes."

**Location:** `git show 5fd11eaa` (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox at HEAD 5fd11eaa (GNU find, bash, bats here); does not establish results on the owner's host (bfs, macOS) or under `scripts/confine-tests.sh`, which the research doc records as unavailable here.

Commands, cwd `/workspace/.worktrees/wt-2026-12-09-first-open-host-tool`, started 2026-12-10T04:00:33Z:
- `timeout 300 bats test/cc-first-open.bats` (ambient `LC_ALL=C.UTF-8`): exit 0, 25 ok (`$X/suite-default.txt`)
- `LC_ALL=C.UTF-8 timeout 300 bats ...`: exit 0, 25 ok (`$X/suite-cutf8.txt`)
- `env -u LC_ALL LANG=C.UTF-8 timeout 300 bats ...`: exit 0, 25 ok (`$X/suite-lang.txt`)
- `LC_ALL=C timeout 300 bats ...`: exit 0, 25 ok (`$X/suite-c.txt`)
- 2026-12-10T04:04:00Z: `timeout 500 bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats test/hooks/live-verify-gate.bats`: exit 0, 262/262 ok (`$X/neigh.txt`); `timeout 120 scripts/hermeticity-lint --root .`: exit 0, "140 test file(s) checked, no unstubbed network spawns." (`$X/lint.txt`)

**Evidence:** `$X/ts-suite.txt`, `$X/suite-default.txt`, `$X/suite-cutf8.txt`, `$X/suite-lang.txt`, `$X/suite-c.txt`, `$X/ts-neigh.txt`, `$X/neigh.txt`, `$X/lint.txt`

---

## Claim 19: Commit 5fd11eaa Notes: "comment and test changes only; no behaviour change in the tool."

**Location:** `git show 5fd11eaa` (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tool's diff in 5fd11eaa; does not establish that the merge commit bbc7d28e below it changed no tool behaviour (it is a merge of main, which does not hold the tool).

`git show 5fd11eaa -- devcontainer-config/cc-first-open.sh` changes only lines beginning with `#` (the header `:8-18` and the fo_rec comment `:183`) (paraphrased — no quote available because the claim covers the absence of non-comment hunks; the full diff was read in this session).

**Evidence:** `devcontainer-config/cc-first-open.sh:8-18`, `:183`

---

## Claim 20: "Size: 791 changed code lines ... 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc's latest per-file figure against HEAD; does not dispute the historical figures for earlier commits.

At 5fd11eaa the split is 396 + 404 = 800 (Claim 17); the doc's last figure, "397 and 403", is 3b73e745's and was not updated by 5fd11eaa, which touched only the two code files (quoted: `2 files changed, 21 insertions(+), 21 deletions(-)` from `git show --stat 5fd11eaa`). The 800 total still holds.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`

---

## Claim 21: Cap decision: "No critic, fix or further pass runs until the owner answers."; "Remaining Must Address: A19, A20 ..."; "Recommended action: Ship-with-issues: merge at 3b73e745 with A19 and A20 open, and have the second unit ... with a test that pins the locale export (C22)."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:75-88`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc's record of the loop's state against the branch's commits; does not establish the owner's answer beyond what 5fd11eaa's message quotes (Q-449 [3]).

The owner answered (5fd11eaa: "The owner chose option [3] for the escalated review cap: fix the open header wording and add the missing test, then confirm on fact-check only."), and 5fd11eaa fixed A19, A20 and the C22 test on this branch rather than leaving them for the second unit. The doc ends at `:90` with no pass-7 or Q-449 entry; its last commit is a3b44384 (`git log refs/heads/main..HEAD -- docs/working/research-2026-12-09-first-open-host-tool.md`). The "NOT YET WIRED" header decision at `:20` still holds (Claim 1).

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:20`, `:75-90`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 20** (`docs/working/research-2026-12-09-first-open-host-tool.md:26`): the per-file split is 396 + 404 at 5fd11eaa, not 397 + 403 (total 800 unchanged).
- **Claim 21** (`docs/working/research-2026-12-09-first-open-host-tool.md:75-88`): the cap-decision section still says A19/A20 are open, nothing runs until the owner answers, and recommends merging at 3b73e745; Q-449 [3] was answered and 5fd11eaa fixed them. Add a pass-7 entry.

### Mostly Accurate
- **Claim 3b** (`devcontainer-config/cc-first-open.sh:15`): "non-regular files all count" holds for devices, FIFOs and sockets; a link (dangling or not) at `.gitattributes`, `.gitmodules`, `.lfsconfig`, `.vscode/tasks.json` or `.envrc` is not counted (rubric C22's known residue; settings state unaffected).
Note: Claims 5 and 6 are Verified on the literal-case reading of ".claude"; their Scope fields name the `.Claude/` variants (listed, not counted; `.Claude/CLAUDE.md` is import-searched) as the residue.

### Unverifiable
(none)

Tally: 22 claim sections (Claim 3 split into 3a and 3b): 19 Verified (1, 2, 3a, 4-19), 1 Mostly accurate (3b), 2 Stale (20, 21).

---

## Legibility targets

| Claim | Verdict | Legibility-target |
|---|---|---|
| 1, 2, 3a, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19 | Verified | for-orchestrator-synthesis |
| 3b | Mostly accurate | for-author |
| 20 | Stale | for-author |
| 21 | Stale | for-author |

## Goal-Alignment Note

The PR's goal is to land the unwired host tool and its tests with comments that say what the code does. On this pass every claim in the two code files that 5fd11eaa rewrote (header A19/A20, fo_rec's four fields, the locale-export test) matches the code, by reading and by execution: the new first case does intercept both `timeout`-run finds, fails on a plain `local` pin and passes on `local -x`, and the suite passes 25/25 under `C`, `C.UTF-8` and `LANG=C.UTF-8`. What remains is outside the code: the 12-09 research doc was not updated for Q-449 [3] and 5fd11eaa (two Stale claims), and the header's "non-regular files all count" keeps the known C22 residue (links at advisory names). None changes when settings turn on.
