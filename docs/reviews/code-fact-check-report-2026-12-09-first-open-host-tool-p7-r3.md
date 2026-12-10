Commit: 5fd11eaa

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-first-open-host-tool`, branch feat/first-open-host-tool)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'`: `devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, `docs/working/research-2026-12-09-first-open-host-tool.md` (the 12-04 doc and `docs/failure-patterns.md` only where the brief's claims reach them), and commit 5fd11eaa's message. Review-fix loop pass 7, replicate 3 (fact-check only, Q-449 [3]).
**Checked:** 2026-12-09 (runs 2026-12-10T04:00Z to 04:04Z UTC)
**Total claims checked:** 19
**Summary:** 17 verified, 1 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Execution logs (captured output, outside the worktree by the brief's rule): `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-first-open-host-tool/fc-p7r3.bME5QG/` (below: `$L`). Exit codes are in `$L/rc.txt`, start times in `$L/ts.txt`. No process started by this run is still running; every command ran in the foreground under `timeout`.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 33 lines) read first: no logged pattern matches any claim below.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every file in the worktree outside `docs/` (including `devcontainer-config/install.sh`, `profiles/interview/install.sh` and `devcontainer-config/cc-isolated.sh`); does not establish anything about main after unit 2, nor about docs that mention the tool by name.

`rg -n --hidden -g '!.git' -g '!docs/**' 'cc-first-open|first-open\.sh|fo_launch|fo_trust'` finds only the tool itself and `test/cc-first-open.bats`, whose only sourcing is the test's own: `source "$CONFIG_SRC/cc-first-open.sh"` (`test/cc-first-open.bats:26`) and the device-link case's `bash -c` (`test/cc-first-open.bats:269`). `rg -n 'first-open|first_open' devcontainer-config/install.sh profiles/interview/install.sh devcontainer-config/cc-isolated.sh` prints nothing (paraphrased — no quote available because the claim covers absence of code: no matching grep results).

**Evidence:** `test/cc-first-open.bats:26`, `test/cc-first-open.bats:269`, `devcontainer-config/install.sh`, `devcontainer-config/cc-isolated.sh`

---

## Claim 2: "it reads the checkout with plain file reads, find and jq (no git, no project code)"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that no git, npm, python3, claude, curl, gh, wget or devcontainer runs in any of the 25 cases (the suite's PATH shims fail teardown if one does) and that no checkout file is executed by the tool's code paths; does not establish behaviour for checkouts outside the fixtures, and "plain file reads" also spans grep, awk, sha256sum, stat, readlink, wc and tr, which the sentence does not name.

The suite's setup shims each of those tools to record a call and teardown fails on any: `for t in git npm python3 claude curl gh wget devcontainer; do printf '#!/usr/bin/env bash\necho "%s $*" >> "%s/called"\nexit 97\n' ...` (`test/cc-first-open.bats:17-20`) and `[ -z "$called" ] || { echo "the check ran a project-side tool: $called"; return 1; }` (`test/cc-first-open.bats:36`). All 25 cases pass (below). Statically, every checkout file is passed to a reader as an argument or redirect, never executed: `sha256sum < "$r"` (`cc-first-open.sh:191`), `awk '...' "$1"` (`:205-209`), `grep -q '!`' "$FO_WS/$p"` (`:270`), `"$FO_JQ" ... "$FO_WS/$f"` (`:160-161`).

Command: `timeout 300 bats test/cc-first-open.bats`; cwd: the worktree; exit 0; 2026-12-10T04:00:51Z.

**Evidence:** `test/cc-first-open.bats:17-20`, `test/cc-first-open.bats:32-37`, `devcontainer-config/cc-first-open.sh:160-161`, `devcontainer-config/cc-first-open.sh:191`, `devcontainer-config/cc-first-open.sh:205-209`, `devcontainer-config/cc-first-open.sh:270`, `$L/suite-default.txt`

---

## Claim 3: "Settings are on when the check completes and fo_scan counts nothing"

**Location:** `devcontainer-config/cc-first-open.sh:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `fo_check`'s ordering (error first, then count) and `fo_launch`'s widening on `FO_STATE=on`; does not establish which paths fo_scan counts (Claims 4a, 4b).

```bash
# devcontainer-config/cc-first-open.sh:308-319
fo_check() {
  fo_reset
  if ! command -v "$FO_JQ" >/dev/null 2>&1; then FO_ERR="jq is not installed on the host"; return 0; fi
  fo_scan "$1"
  [ -z "$FO_ERR" ] || return 0
  if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
  ...
}
```

`fo_reset` sets `FO_STATE=off` (`:50`); an incomplete check returns before the count test, and `fo_launch` empties `FO_CLAUDE` only on `[ "$FO_STATE" = on ]` (`:348-349`). The test at `test/cc-first-open.bats:57-65` drives the zero-count branch (passes).

**Evidence:** `devcontainer-config/cc-first-open.sh:49-52`, `devcontainer-config/cc-first-open.sh:308-319`, `devcontainer-config/cc-first-open.sh:345-368`

---

## Claim 4a: "(its walk and case arms are the list: settings files, .mcp.json, skills, subagents, commands and workflows in any case or spelling ... all count)"

**Location:** `devcontainer-config/cc-first-open.sh:13-15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the walk's predicates (`:228-234`) and the case arms' order (`:255-283`) for settings files, `.mcp.json`, and files under skills/agents/commands/workflows, in ASCII case variants and non-ASCII spellings below a `.claude`; does not establish what Claude Code itself loads from a nested `.claude` inside a skill directory.

The walk takes these names in any ASCII case (`-ipath '*/.claude/settings.json'`, `-ipath '*/.claude/skills/*'`, ... `-iname '.mcp.j*on'`, `-ipath '*/.claude/*[! -~]*'`, `cc-first-open.sh:229-232`), and every arm that receives them counts (`FO_NCONF=$((FO_NCONF + 1))` at `:257`, `:265`, `:282`). One exception: the rules/CLAUDE.md arm comes before the skills arm and matches on the path's end, so a file inside a skill (or subagent, command or workflow) directory whose path ends in a nested `.claude/CLAUDE.md` or runs through a nested `.claude/rules/` is listed, not counted:

```bash
# devcontainer-config/cc-first-open.sh:263-264
      */.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p" ;;
      */.claude/skills/*|*/.claude/agents/*|*/.claude/commands/*|*/.claude/workflows/*|*/.claude|*/.claude/*)
```

Running those arm patterns verbatim over path strings (`$L/arms.txt`, creates no files): `.claude/skills/s/.claude/CLAUDE.md -> 2 rules/CLAUDE.md: listed (counted only if linked)` and `.claude/skills/s/.claude/rules/x.md -> 2 rules/CLAUDE.md: listed`, while `.claude/skills/s/CLAUDE.md -> 3 under .claude: counted`. So such a file is outside the digest: an edit to it leaves an acknowledged checkout's settings on. The precise version: "skills, subagents, commands and workflows (except a nested .claude's rules and CLAUDE.md inside them, which are listed)". Narrow and fails toward listing, not toward silence: the file is still shown under "Loads as instructions". The settings and `.mcp.json` atoms are exact: `.claude/skills/s/.claude/settings.json` reaches the first arm and is counted (paraphrased — no quote available because this is the first arm's pattern `*/.claude/settings.json` applied to that path, quoted at `:256`).

Command: `timeout 20 bash arms.txt`; cwd `$L`; exit 0; 2026-12-10T04:03:16Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:228-234`, `devcontainer-config/cc-first-open.sh:255-283`, `$L/arms.txt`, `$L/arms-out.txt`

---

## Claim 4b: "links under .claude, linked instruction files and non-regular files all count"

**Location:** `devcontainer-config/cc-first-open.sh:14-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers links under any-case `.claude` (and a `.claude` link itself), links at any instruction name the walk takes, and any walked path that exists but is neither a regular file nor a directory; does not establish counting of a dangling link at an advisory name (rubric C22, already recorded), nor of non-regular files the walk never takes.

Links: `\( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \)` (`:231`); such a path reaches arm 3 (`*/.claude|*/.claude/*`, counted at `:265`) or, for `.Claude`, the fall-through (`:282`, counted). Linked instruction files: `[ -L "$FO_WS/$1" ] || return 0; FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true` (`:214-217`), called from both instruction arms (`:263`, `:272`). Non-regular: `if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue` (`:251-252`), before any arm. Tests that pass: `ln -s check.sh "$WS/.claude/hooks/link.sh"` changes the digest flow (`test/cc-first-open.bats:83`), a linked rule (`:344-356`), and a link to `/dev/zero` at `.mcp.json` and `AGENTS.md` (`:265-276`).

Command: `timeout 300 bats test/cc-first-open.bats`; cwd: the worktree; exit 0; 2026-12-10T04:00:51Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:214-217`, `devcontainer-config/cc-first-open.sh:231`, `devcontainer-config/cc-first-open.sh:247-283`, `test/cc-first-open.bats:265-276`, `test/cc-first-open.bats:344-356`, `$L/suite-default.txt`

---

## Claim 5: "or when the owner acknowledged the digest of exactly what it holds now ... Anything in those files the check cannot model, or cannot read, keeps them off and is named (H2)."

**Location:** `devcontainer-config/cc-first-open.sh:15-16`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `fo_check`'s acknowledgement test and its early returns on FO_ERR or FO_BAD, and `fo_launch`'s printing of each; does not establish that every unmodellable shape is detected (that is the allowlist's coverage, reviewed in earlier passes).

```bash
# devcontainer-config/cc-first-open.sh:314-318
  FO_DIGEST="$(printf '%s\n' cc-first-open-v1 "${FO_REC[@]}" | LC_ALL=C sort -u | sha256sum | cut -d' ' -f1)"
  [ "${#FO_BAD[@]}" = 0 ] || return 0
  local rec; rec="$(fo_record_path "$2")"
  if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi
  return 0
```
(excerpt ends :318; enclosing fo_check() continues to :319 — read)

`fo_launch` prints FO_ERR as "check incomplete: ..." (`:354-357`) and FO_BAD under "Cannot be acknowledged" via `fo_screen` (`:326`). An unreadable hashed file sets `FO_ERR="$1 cannot be read"` (`:192`).

**Evidence:** `devcontainer-config/cc-first-open.sh:185-196`, `devcontainer-config/cc-first-open.sh:308-319`, `devcontainer-config/cc-first-open.sh:321-339`, `devcontainer-config/cc-first-open.sh:345-368`

---

## Claim 6: "Instruction files (unless linked, or under .claude other than its rules and CLAUDE.md) are listed, not gated"

**Location:** `devcontainer-config/cc-first-open.sh:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers, with `.claude` read as the exact lowercase name, `.claude/CLAUDE.md` and `.claude/rules/*` (listed), `.claude/AGENTS.md`, `.claude/CLAUDE.local.md` and `.claude/skills/s/CLAUDE.md` (counted), and `.Claude/CLAUDE.md`, `.Claude/AGENTS.md`, `sub/CLAUDE.local.md` (listed); does not establish listing of `.Claude/rules/x.md` or `.claude/Rules/x.md`, which the walk never takes (rubric C13, Won't-Fix), and the nested-`.claude`-inside-a-skill residue is Claim 4a's.

From `$L/arms-out.txt` (patterns verbatim from `:255-283`):

```
.claude/CLAUDE.md                        -> 2 rules/CLAUDE.md: listed (counted only if linked), no import search
.Claude/CLAUDE.md                        -> 4 instruction: listed, import search
.claude/AGENTS.md                        -> 3 under .claude: counted
.claude/CLAUDE.local.md                  -> 3 under .claude: counted
.claude/skills/s/CLAUDE.md               -> 3 under .claude: counted
.claude/rules/x.md                       -> 2 rules/CLAUDE.md: listed (counted only if linked), no import search
```

The walk does take each of these: `-path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md'` and `-name CLAUDE.md -o -name CLAUDE.local.md -o -name AGENTS.md` (`:231-232`); the skills case via `-ipath '*/.claude/skills/*'` (`:229`). A `.Claude/rules/x.md` reaches no walk predicate (paraphrased — no quote available because the claim covers absence of a matching predicate: `-path` is case-sensitive and the `-ipath '*/.claude/*'` forms require `-type l` or a non-ASCII byte). This is the A19 wording; it now matches the arms.

Command: `timeout 20 bash arms.txt`; cwd `$L`; exit 0; 2026-12-10T04:03:16Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:228-234`, `devcontainer-config/cc-first-open.sh:263-275`, `$L/arms-out.txt`

---

## Claim 7: "as are @ imports that may leave the checkout, searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude"

**Location:** `devcontainer-config/cc-first-open.sh:17-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the import grep runs only in the fourth arm (`:272-275`), which no path under an exact-case `.claude/` reaches, and that its findings go to FO_INSTR (listed, never counted); does not establish which import shapes the regex treats as leaving the checkout, nor that Claude Code resolves them as the regex assumes.

```bash
# devcontainer-config/cc-first-open.sh:272-275
      */CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"
        # @ imports that may resolve outside the checkout: named, never read.
        while IFS= read -r d; do FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)"); done \
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500 || true) ;;
```

Every path containing `/.claude/` matches an earlier arm (`:256`, `:263`, or `:264`'s `*/.claude/*`), so this arm sees only paths outside an exact-case `.claude` (`$L/arms-out.txt`: `.Claude/CLAUDE.md` and `sub/CLAUDE.local.md` reach "4 ... import search"; `.claude/CLAUDE.md`, `.claude/rules/x.md`, `.claude/w/.claude/CLAUDE.md` do not). The advisory case passes with `@~/secret.md` and `@../up.md` (`test/cc-first-open.bats:391`, `:399-400`). This is the A20 wording.

**Evidence:** `devcontainer-config/cc-first-open.sh:255-275`, `test/cc-first-open.bats:385-404`, `$L/arms-out.txt`, `$L/suite-default.txt`

---

## Claim 8: "fo_rec PATH: a digest record — path, resolved path, executable bit and content hash"

**Location:** `devcontainer-config/cc-first-open.sh:183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four tab-separated fields fo_rec appends to FO_REC; does not establish the digest's own line format (it adds a `cc-first-open-v1` line and sorts, `:314`).

```bash
# devcontainer-config/cc-first-open.sh:193-195
  [ -x "$r" ] && x=x
  printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"
  FO_REC+=("$q")
```
(excerpt ends :195; enclosing fo_rec() continues to :196 — read; `r` is `readlink -f` of the path, `:187`, and `h` its sha256, `:191`)

**Evidence:** `devcontainer-config/cc-first-open.sh:185-196`

---

## Claim 9: "local -x LC_ALL=C  # exported: find's folding and ranges, ${p,,}, grep, awk and jq ignore the host's locale"

**Location:** `devcontainer-config/cc-first-open.sh:225`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both `find` children of fo_scan receive `LC_ALL=C` in their environment (executed) and that grep, awk and jq run as children of fo_scan (or of fo_jq, `fo_frontmatter_runs` and the `fo_linked`→`fo_rec` chain it calls) and so inherit the exported value (static); does not establish locale for `fo_screen`'s `jq`/`awk`, which run outside fo_scan (`:336-337`) and are display only.

Executed under Claim 10's test: the find shim recorded `C` twice (`$L/m-exported/test/lc.out`) and `unset` twice once the pin was mutated to plain `local` (`$L/m-plain/test/lc.out`). grep at `:270`, `:275`, `:277`, `:279`, awk at `:205`, and jq at `:122`, `:160`, `:168` are all reached from fo_scan's loop (`:247-284`) (paraphrased — no quote available because the claim spans call sites in four functions).

**Evidence:** `devcontainer-config/cc-first-open.sh:223-292`, `devcontainer-config/cc-first-open.sh:119-181`, `devcontainer-config/cc-first-open.sh:204-210`, `$L/mut-exported.txt`, `$L/mut-plain.txt`

---

## Claim 10: test "a checkout with no project configuration keeps settings on; every find runs with LC_ALL=C exported", with its comments "the caller exports no LC_ALL: a plain `local` pin would not reach find" and "C in both walks; the caller's LC_ALL is unset again"

**Location:** `test/cc-first-open.bats:57-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the PATH shim intercepts both finds (run through `timeout`, which looks `find` up on PATH), that the case fails with a plain `local LC_ALL=C` and passes with `local -x`, and that the last assertion checks LC_ALL is unset after the launch; does not establish that the assertion would catch a walk that never ran (it checks `sort -u` of the recorded values equals `C`, not that two lines were recorded) — in this fixture both walks did run and both recorded `C`.

```bash
# test/cc-first-open.bats:59-64
  printf '#!/bin/sh\necho "${LC_ALL-unset}" >> "%s/lc"\nexec %s "$@"\n' "$TEST_TMPDIR" "$(command -v find)" > "$TEST_TMPDIR/bin/find"
  chmod +x "$TEST_TMPDIR/bin/find"; unset LC_ALL  # the caller exports no LC_ALL: a plain `local` pin would not reach find
  launch
  widened
  grep -q 'on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude)' "$OUT"
  [ "$(sort -u "$TEST_TMPDIR/lc")" = C ] && [ -z "${LC_ALL+x}" ]  # C in both walks; the caller's LC_ALL is unset again
```
(excerpt ends :64; enclosing @test continues to :65 — read)

`$(command -v find)` resolves before the shim exists, so the shim execs the real find. fo_scan's two finds are `timeout "$FO_TIMEOUT" find . -maxdepth ...` (`:228`) and `timeout "$FO_TIMEOUT" find . -mindepth ...` (`:237`); no other `find` runs in the tool (`rg` of the file). Mutation, with a copy of the tool and test outside the worktree (the copied test also saves the shim's log):

- `local -x LC_ALL=C` (as shipped): `ok 1 ...`; lc file `C`, `C` (exit 0).
- `local LC_ALL=C`: `not ok 1 ...` at line 64; lc file `unset`, `unset` (exit 1).

Commands: `timeout 120 bats -f 'every find runs' test/cc-first-open.bats`; cwd `$L/m-exported` and `$L/m-plain`; exits 0 and 1; 2026-12-10T04:01Z (between the two `ts.txt` stamps).

**Evidence:** `test/cc-first-open.bats:57-65`, `devcontainer-config/cc-first-open.sh:228`, `devcontainer-config/cc-first-open.sh:237`, `$L/mut-exported.txt`, `$L/mut-plain.txt`, `$L/m-exported/test/lc.out`, `$L/m-plain/test/lc.out`

---

## Claim 11: commit 5fd11eaa, "A19: the instruction-file clause now excepts .claude/CLAUDE.md as well as .claude/rules (both are listed, not counted), and \"settings are on\" now requires that the check completes."

**Location:** commit 5fd11eaa message; `devcontainer-config/cc-first-open.sh:12`, `:17`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header text after 5fd11eaa and the arm behaviour it names; "listed, not counted" holds unless linked, which the clause itself states.

The 5fd11eaa diff replaces `instruction files (unless linked, or under .claude outside its rules)` with `Instruction files (unless linked, or under .claude other than its rules and CLAUDE.md)` and `Settings are on when fo_scan counts nothing` with `Settings are on when the check completes and fo_scan counts nothing` (`git show 5fd11eaa`). Behaviour per Claims 3 and 6.

**Evidence:** `devcontainer-config/cc-first-open.sh:12-18`, `devcontainer-config/cc-first-open.sh:263`

---

## Claim 12: commit 5fd11eaa, "A20: @ imports are searched only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude; the header now says so instead of claiming all."

**Location:** commit 5fd11eaa message; `devcontainer-config/cc-first-open.sh:17-18`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** As Claim 7.

The old header said `... and imports that may leave the checkout are listed, not gated` (removed line in `git show 5fd11eaa`); the new one adds `searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude` (`:18`). Behaviour per Claim 7.

**Evidence:** `devcontainer-config/cc-first-open.sh:17-18`, `devcontainer-config/cc-first-open.sh:272-275`

---

## Claim 13: commit 5fd11eaa, "C22: the first case puts a find shim on PATH that records the LC_ALL it sees, with the caller's LC_ALL unset; it fails when the pin is a plain `local LC_ALL=C` (checked by mutating the tool) and passes with `local -x`. fo_rec's comment names the record's four fields."

**Location:** commit 5fd11eaa message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mutation result reproduced here and the fo_rec comment; does not establish the residue named in Claim 10's Scope.

Reproduced in Claim 10 (plain `local`: `not ok 1`, exit 1; `local -x`: `ok 1`, exit 0). fo_rec's comment per Claim 8.

**Evidence:** `test/cc-first-open.bats:57-65`, `devcontainer-config/cc-first-open.sh:183`, `$L/mut-plain.txt`, `$L/mut-exported.txt`

---

## Claim 14: commit 5fd11eaa, "rewrapped to keep the unit at 800 changed code lines (396 + 404), the review-fix loop's limit."

**Location:** commit 5fd11eaa message
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count by the brief's command and the limit's source; does not establish whether "~800" is read as a hard ceiling (the workflow says the "~" marks a round number, not a tolerance band).

`git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/'` prints `396 0 devcontainer-config/cc-first-open.sh` and `404 0 test/cc-first-open.bats` (cwd: the worktree; exit 0; 2026-12-10T04:00Z). The limit: "The unit's limit is ~800 lines (twice the entry cap) until a waiver sets another." (`workflows/review-fix-loop.md:78`).

**Evidence:** `workflows/review-fix-loop.md:78` (numstat output quoted above; not captured to a file)

---

## Claim 15: commit 5fd11eaa, "Tests: bats test/cc-first-open.bats 25/25 under LC_ALL=C, LC_ALL=C.UTF-8 and LANG=C.UTF-8; neighbours (cc-isolated-functions, cc-host-tool-sources, hooks/live-verify-gate) pass; hermeticity lint passes."

**Location:** commit 5fd11eaa message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these runs on this sandbox at 5fd11eaa; does not establish load-sensitive cases (the FO_TIMEOUT ones) on a slower host, nor `scripts/confine-tests.sh`, which the research doc records as unavailable here.

Runs, cwd the worktree:
- `LC_ALL=C timeout 300 bats test/cc-first-open.bats` exit 0, 25 `ok`; same for `LC_ALL=C.UTF-8` and `LANG=C.UTF-8`, and with the default environment (all started 2026-12-10T04:00:51Z, in sequence).
- `timeout 500 bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats test/hooks/live-verify-gate.bats` exit 0, `1..262`, 262 `ok`, no `not ok` (2026-12-10T04:03:48Z).
- `timeout 120 scripts/hermeticity-lint --root .` exit 0: `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `$L/suite-lcall-c.txt`, `$L/suite-lcall-cutf8.txt`, `$L/suite-lang-cutf8.txt`, `$L/suite-default.txt`, `$L/neighbours.txt`, `$L/lint.txt`, `$L/rc.txt`

---

## Claim 16: commit 5fd11eaa, "Notes: comment and test changes only; no behaviour change in the tool."

**Location:** commit 5fd11eaa message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every changed line of `devcontainer-config/cc-first-open.sh` in 5fd11eaa; the test file's change is a test change by the message's own words.

`git show 5fd11eaa -- devcontainer-config` changes 13 header lines (`:8-18` now) and line `:183`, every removed and added line starting with `#` (paraphrased — no quote available because the diff is 25 lines of comment rewrap, quoted in substance under Claims 11, 12 and 8).

**Evidence:** `devcontainer-config/cc-first-open.sh:8-18`, `devcontainer-config/cc-first-open.sh:183`

---

## Claim 17: "Header: says \"NOT YET WIRED\" and points at §9, within the ~400-line cap for one file (constraint S8 in `docs/constraints.md`)."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:20`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header text and the file's length at 5fd11eaa; does not re-verify S8's wording.

`# NOT YET WIRED: nothing sources or runs it and install.sh does not ship it. The` / `# second unit (Q-435 [3]; research doc §9) ...` (`cc-first-open.sh:3-4`); the file is 396 lines (`wc -l`).

**Evidence:** `devcontainer-config/cc-first-open.sh:3-5`

---

## Claim 18: "Size: 791 changed code lines against main at 90b2e60d (`cc-first-open.sh` 399, `test/cc-first-open.bats` 392); 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at 90b2e60d, d33c68a1 and ce4da075..3b73e745 against each commit's merge base with main; does not cover 5fd11eaa, where the split is 396 and 404 again (total still 800), which the line does not mention.

Per-commit numstat of the two files against `git merge-base refs/heads/main <c>`: `90b2e60d: 399 392`, `d33c68a1: 396 404`, `ce4da075: 397 403` (same through 3b73e745), `5fd11eaa: 396 404` (cwd: the worktree; exit 0; 2026-12-10T04:04Z; output quoted here, not captured to a file).

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`

---

## Claim 19: "Remaining Must Address: A19, A20 (header comment wording, ...)"; "Recommended action: Ship-with-issues: merge at 3b73e745 with A19 and A20 open, and have the second unit ... state what counts once ... with a test that pins the locale export (C22)."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:84`, `:87-88`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc's record of the loop's state against the branch at 5fd11eaa; does not judge whether the escalation section should be kept as history.

The doc's last entries are pass 6 and the cap decision; 5fd11eaa (Q-449 [3]) fixed A19 and A20 in the header and added the C22 test in this unit (Claims 11-13), but 5fd11eaa touched only the two code files (`git show --stat 5fd11eaa`: `devcontainer-config/cc-first-open.sh | 25`, `test/cc-first-open.bats | 17`). So the doc still lists A19 and A20 as remaining, recommends merging at 3b73e745, and assigns the C22 test to the second unit. Now: A19 and A20 are fixed in the header at 5fd11eaa, and the locale-export test is `test/cc-first-open.bats:57-65`. No line records Q-449 [3] or pass 7.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:73-88`, `devcontainer-config/cc-first-open.sh:12-18`, `test/cc-first-open.bats:57-65`

---

## Legibility targets

| Claim | Verdict | Legibility-target |
|---|---|---|
| 1, 2, 3, 4b, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 | Verified | for-orchestrator-synthesis |
| 4a | Mostly accurate | for-author |
| 19 | Stale | for-author |

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 19** (`docs/working/research-2026-12-09-first-open-host-tool.md:84`, `:87-88`): the doc stops at pass 6 and the escalation. It still lists A19 and A20 as open, recommends merging at 3b73e745, and assigns the C22 test to unit 2. 5fd11eaa fixed all three, and the doc does not record Q-449 [3] or this pass.

### Mostly Accurate
- **Claim 4a** (`devcontainer-config/cc-first-open.sh:13-15`): "skills, subagents, commands and workflows ... all count" has a residue. A file inside one of those directories is listed but not counted or digested when its path ends in a nested `.claude/CLAUDE.md` or runs through a nested `.claude/rules/` (e.g. `.claude/skills/s/.claude/CLAUDE.md`), because the rules/CLAUDE.md arm (`:263`) comes before the skills arm (`:264`). It fails toward listing. To fix it, either qualify the clause or put the skills/agents/commands/workflows patterns ahead of the rules arm.

### Unverifiable
(none)

## Goal-Alignment Note

The goal is a final, fact-check-only confirmation (Q-449 [3]) that the branch's claims match its code before merge. All the claims the brief pointed at hold at 5fd11eaa:
- the rewritten header's settings-on condition, its instruction-file exception (A19) and its import scope (A20)
- fo_rec's four fields
- the new locale-export test, which fails on a plain `local` and passes on `local -x`, run here
- every factual line of 5fd11eaa's message, including 25/25 under three locales, the neighbours, the lint, 800 = 396 + 404 and "comment only"
- "NOT YET WIRED"

Two items remain, and neither changes what turns settings off in the reachable cases:
- a narrow residue in the header's "skills ... count" (a nested `.claude`'s rules or CLAUDE.md inside a skill directory is listed, not digested)
- the 12-09 research doc not yet recording 5fd11eaa / Q-449 [3]

The doc item is a record update the loop's own pr-prep step normally makes. The header residue is new this pass and was not among the earlier rubric rows (A13, A18-A20, C13 are its neighbours, not it).
