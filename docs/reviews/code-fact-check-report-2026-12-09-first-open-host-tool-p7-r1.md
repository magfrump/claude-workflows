Commit: 5fd11eaa

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-first-open-host-tool`, branch `feat/first-open-host-tool`)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'`: `devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, `docs/working/research-2026-12-09-first-open-host-tool.md` (and the §9 it points at in `docs/working/research-2026-12-04-first-open-check-build.md`), commit 5fd11eaa's message. Review-fix loop pass 7, replicate r1 (fact-check only, per Q-449 [3]).
**Checked:** 2026-12-09
**Total claims checked:** 26
**Summary:** 21 verified, 2 mostly accurate, 2 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The only nearby patterns are the test-count ones (a commit claiming N tests pass when the suite holds a different number, lines 28, 30, 33). Claim 22 matches that shape and was checked by execution: the claim holds.

Execution logs live in the review scratch directory `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-first-open-host-tool/fc-p7-r1.koF5ok/` (named `$LOGS` below). The brief allows no worktree edit but this report, so they are not under `docs/reviews/execution-logs/`. The probes are `probe.txt` (header-edge fixtures) and `probe-locale.txt` (locale shims). Every process ran in the foreground under `timeout` and exited before this report was written.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every non-review file in the worktree, the production scripts included (`cc-isolated.sh`, `install.sh`, hooks, scripts); does not cover `test/cc-first-open.bats`, which sources the tool by design (`:26`, `:269`), and does not cover what unit 2 will do.
**Legibility-target:** for-orchestrator-synthesis

`grep -rn --exclude-dir=.git -l cc-first-open .` outside `docs/reviews/` hits only the tool itself, `test/cc-first-open.bats` and docs (`docs/roadmap.md`, briefs, `docs/working/questions-archive.md`). Install's list has no entry for the tool:

```bash
# devcontainer-config/install.sh:121
PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)
```

Nothing in `cc-isolated.sh` names the tool (paraphrased — no quote available because the claim is about the absence of code: the grep returns no match).

**Evidence:** `devcontainer-config/install.sh:121`, `test/cc-first-open.bats:26`, `test/cc-first-open.bats:269`

---

## Claim 2: "The second unit (Q-435 [3]; research doc §9) makes it a host tool (decision log row 71): installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing."

**Location:** `devcontainer-config/cc-first-open.sh:4-5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence and content of §9 (in the 12-04 research doc named at `:6`) and log row 71; does not establish that unit 2 will be built as §9 describes.
**Legibility-target:** for-orchestrator-synthesis

Only `docs/working/research-2026-12-04-first-open-check-build.md` has a §9. It reads `## 9. Unit 1 of the split: the host tool alone` (`:157`) and lists the wiring: "`cc-first-open.sh` in `host_tool_files()`, in both `verify_host_tools` calls ... and sourced after `cc-exit-scan.sh`" and "`devcontainer-config/install.sh`: `cc-first-open.sh` in PAYLOAD". The 12-09 doc says the same at `:6`: "this unit's own section there is §9". `docs/decisions/log.md:94` is row 71: "**Host-only tools are their own trust category** ... The bless hashes them into `host-tools.sha256`".

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:157-175`, `docs/working/research-2026-12-09-first-open-host-tool.md:6`, `docs/decisions/log.md:94`

---

## Claim 3: "Before a launch, on the host, it reads the checkout with plain file reads, find and jq (no git, no project code)"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "no git, no project code" (the suite's shims never fire) and what is read; does not establish anything about the screen's own output path beyond the import lines below.
**Legibility-target:** for-author

The "no git, no project code" part holds: all 25 cases pass with teardown failing any case whose git/npm/python3/claude shim ran (Claim 15). The read set is a little wider than "the checkout". The instruction-file arm runs grep on the file even when `fo_linked` has just refused it as a link leaving the checkout:

```bash
# devcontainer-config/cc-first-open.sh:272-275
      */CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"
        # @ imports that may resolve outside the checkout: named, never read.
        while IFS= read -r d; do FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)"); done \
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500 || true) ;;
```

`fo_linked` (`:214-217`) calls `fo_rec "$1" || true`, so a refusal does not stop the grep. The probe linked `CLAUDE.md` to a file outside the checkout that held `@~/secret`. The result: `state=off nconf=1 bad=1 instr=[CLAUDE.md|  imports @~/secret ...]`. The outside file's import tokens were read and listed. Settings stay off in that case, and only up to FO_SHOW tokens of 500 bytes are shown. A precise version would say: "reads the checkout, and an instruction file's link target for its @ imports". The other readers (grep, awk, stat, sha256sum) fit "plain file reads".

Command: `timeout 120 bash ./probe.txt <worktree>/devcontainer-config "$PWD/pb"`, cwd `$LOGS`, exit 0, 2026-12-10T04:03:42Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:212-217`, `devcontainer-config/cc-first-open.sh:272-275`, `$LOGS/probe-out.txt` (row "CLAUDE.md -> outside"), `$LOGS/probe.txt`

---

## Claim 4: "Off: claude starts with `--setting-sources user`, which drops the project's settings files (...), .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and in every subagent it starts (probed on Claude Code 2.1.336, which the lists below model)."

**Location:** `devcontainer-config/cc-first-open.sh:9-12`
**Type:** Behavioral / Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the tool sets `FO_CLAUDE=(--setting-sources user)` when off; does not establish what Claude Code does with the flag.
**Legibility-target:** for-orchestrator-synthesis

The tool's part holds: `FO_CLAUDE=(--setting-sources user)` at `:346`, and only `FO_CLAUDE=()` at `:349` widens it, when `FO_STATE` is `on`. What the flag drops inside Claude Code is a property of an external binary (the 12-04 doc §1 records a probe). Checking it would need a live Claude Code 2.1.336 session, which is out of reach here. The test header defers it the same way (`test/cc-first-open.bats:6-7`).

**Evidence:** `devcontainer-config/cc-first-open.sh:345-353`, `docs/working/research-2026-12-04-first-open-check-build.md:10`

---

## Claim 5: "Settings are on when the check completes and fo_scan counts nothing (...), or when the owner acknowledged the digest of exactly what it holds now (cc-isolated --trust-config DIGEST [REPO])."

**Location:** `devcontainer-config/cc-first-open.sh:12-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `fo_check`'s three ways to `on` and the ordering of error, count, BAD and record; does not establish the launcher's `--trust-config` parsing, which is unit 2's.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:308-319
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

The check has to complete (FO_ERR empty) before either path to on. A record turns settings on only when FO_BAD is empty and the recorded digest equals the current one.

**Evidence:** `devcontainer-config/cc-first-open.sh:308-319`, `devcontainer-config/cc-first-open.sh:370-396`

---

## Claim 6a: "its walk and case arms are the list: settings files, .mcp.json, ... commands and workflows in any case or spelling, links under .claude, linked instruction files and non-regular files all count"

**Location:** `devcontainer-config/cc-first-open.sh:13-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the walk's predicates (`:228-234`) and the counting arms (`:251-252`, `:256-257`, `:263-265`, `:272`, `:282`) for the fixtures listed. It does not cover non-regular files under names the walk does not take: a FIFO at `.claude/hooks/f` is not walked and not counted. That fits "its walk ... is the list" but not a reading of "non-regular files" as all of them. It also does not establish what Claude Code itself loads.
**Legibility-target:** for-orchestrator-synthesis

The walk takes the names case-insensitively, plus any non-ASCII name under `.claude/` and links there:

```bash
# devcontainer-config/cc-first-open.sh:229-232
      \( -ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*' \
         -o -ipath '*/.claude/agents/*' -o -ipath '*/.claude/commands/*' -o -ipath '*/.claude/workflows/*' \
         -o -path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md' -o \( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \) \
         -o -iname '.mcp.j*on' -o -ipath '*/.claude/*[! -~]*' -o -name CLAUDE.md -o -name CLAUDE.local.md -o -name AGENTS.md -o -name .gitattributes \
```

(excerpt ends `:232`; the enclosing `find` continues to `:234`, and `fo_scan` to `:292` — read). Probe rows (`$LOGS/probe-out.txt`): `.claude/SETTINGS.json` gives `off nconf=1 bad=1`; `.CLAUDE/commands/c.md` gives `off nconf=1 bad=1`; a dangling link under `.claude` gives `off nconf=1 bad=1`; a FIFO at `.claude/hooks/f` gives `on nconf=0` (not walked). The suite's case-and-spelling case (`test/cc-first-open.bats:242-248`), the link case (`:358-368`) and the device-link case (`:265-276`) pass.

Command: `timeout 120 bash ./probe.txt <worktree>/devcontainer-config "$PWD/pb"`, cwd `$LOGS`, exit 0, 2026-12-10T04:03:42Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:228-234`, `devcontainer-config/cc-first-open.sh:251-283`, `$LOGS/probe-out.txt`, `$LOGS/bats-default.txt`

---

## Claim 6b: "skills, subagents, commands and workflows ... all count"

**Location:** `devcontainer-config/cc-first-open.sh:13-14`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arm order for files under `.claude/{skills,agents,commands,workflows}/`. It does not establish whether Claude Code loads a nested `.claude/` inside a skill directory, and it does not establish the security weight of the gap (a critic's call).
**Legibility-target:** for-author

Case patterns are bash globs, so `*` matches across `/`. The listed-not-counted instruction arm comes before the counting arm:

```bash
# devcontainer-config/cc-first-open.sh:263-265
      */.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p" ;;
      */.claude/skills/*|*/.claude/agents/*|*/.claude/commands/*|*/.claude/workflows/*|*/.claude|*/.claude/*)
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue
```

(excerpt ends `:265`; the counting arm continues to `:271` — read). So any walked file inside a skill, subagent, command or workflow tree whose path holds `/.claude/rules/` or ends in `/.claude/CLAUDE.md` is listed, not counted, and has no `fo_rec` record. Probe rows: `.claude/skills/a/.claude/rules/x.md` gives `state=on nconf=0 instr=[.claude/skills/a/.claude/rules/x.md]`, and `.claude/skills/a/.claude/CLAUDE.md` gives `state=on nconf=0`. Any other file under `.claude/skills/` counts and is digested, e.g. `.claude/skills/s/CLAUDE.md` gives `off nconf=1`. A practical effect: when `.claude/skills/a/SKILL.md` exists and is acknowledged, a file at `.claude/skills/a/.claude/rules/run.sh` is not in the digest, so editing it does not turn settings off. That holds even if SKILL.md runs it through a `` !` `` line. Mechanism and conclusion hold everywhere else. A precise version: "...all count, except a nested `.claude/rules/*` or `.claude/CLAUDE.md` inside them, which is listed as an instruction file". Or the arms could be reordered so the tree arms come first. The header's own instruction clause (Claim 8) describes the nested paths the way the code treats them, so the two clauses disagree about these paths.

Command: as Claim 6a (`$LOGS/probe-out.txt`).

**Evidence:** `devcontainer-config/cc-first-open.sh:263-271`, `$LOGS/probe-out.txt` (rows ".claude/skills/a/.claude/rules/x.md", ".claude/skills/a/.claude/CLAUDE.md", ".claude/skills/s/CLAUDE.md")

---

## Claim 7: "Anything in those files the check cannot model, or cannot read, keeps them off and is named (H2)."

**Location:** `devcontainer-config/cc-first-open.sh:16`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FO_BAD (unmodelled) and FO_ERR (unreadable or incomplete) paths through `fo_check` to `fo_launch`'s printout; does not re-derive each jq refusal shape, which the suite's cases pin.
**Legibility-target:** for-orchestrator-synthesis

An unmodelled entry goes to FO_BAD. `fo_check` then returns before the record test (`:315`), and `fo_screen` prints FO_BAD under "Cannot be acknowledged" (`:326`). An unreadable file sets FO_ERR, as in `[ -n "$h" ] || { FO_ERR="$1 cannot be read"; return 0; }` (`:192`) or `FO_ERR="jq could not read $f"` (`:162`). `fo_launch` then prints `Project settings: OFF for this session (check incomplete: $(fo_vis "$FO_ERR"))` (`:355`). The H2 cases at `test/cc-first-open.bats:200-224` and `:313-326` pass (`$LOGS/bats-default.txt`, oks 11, 12 and 20).

**Evidence:** `devcontainer-config/cc-first-open.sh:162`, `devcontainer-config/cc-first-open.sh:192`, `devcontainer-config/cc-first-open.sh:312-315`, `devcontainer-config/cc-first-open.sh:354-358`, `$LOGS/bats-default.txt`

---

## Claim 8: "Instruction files (unless linked, or under .claude other than its rules and CLAUDE.md) are listed, not gated"

**Location:** `devcontainer-config/cc-first-open.sh:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief's variants and nested `.claude/` directories, reading ".claude" as the exact lowercase segment (`.Claude/CLAUDE.md` counts as outside `.claude` and is listed). Does not establish that Claude Code ignores `.Claude/` on a case-insensitive filesystem. The clash with Claim 6b over nested paths under `skills/` is recorded there.
**Legibility-target:** for-orchestrator-synthesis

Probe rows, all from `$LOGS/probe-out.txt`:

| Fixture | Result |
|---|---|
| `.claude/CLAUDE.md` | `on nconf=0`, listed |
| `.claude/rules/x.md` | `on nconf=0`, listed |
| `.Claude/CLAUDE.md` | `on nconf=0`, listed |
| `.claude/AGENTS.md` | `off nconf=1` |
| `.claude/CLAUDE.local.md` | `off nconf=1` |
| `.claude/skills/s/CLAUDE.md` | `off nconf=1` |
| a `CLAUDE.md` linked outside | `off nconf=1 bad=1` |

The arm order at `:263-272` produces this: rules and `.claude/CLAUDE.md` first (`:263`, listed), any other path under an exact `.claude/` next (`:264`, counted), root-style names last (`:272`, listed). `.Claude/CLAUDE.md` misses the case-sensitive arms and reaches `:272`.

Command: as Claim 6a.

**Evidence:** `devcontainer-config/cc-first-open.sh:263-275`, `$LOGS/probe-out.txt`

---

## Claim 9: "@ imports that may leave the checkout, searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude."

**Location:** `devcontainer-config/cc-first-open.sh:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which files are searched. It does not cover in-checkout imports, which the pattern skips by design. It also does not cover a linked instruction file's target outside the checkout being searched (Claim 3).
**Legibility-target:** for-orchestrator-synthesis

Only arm `:272` runs the import grep (quoted in Claim 3). Probe rows: `.claude/CLAUDE.md` holding `@~/x.md` lists no import. `.Claude/CLAUDE.md` holding `@~/x.md` lists `imports @~/x.md`. `sub/AGENTS.md` holding `@/etc/x` lists `imports @/etc/x`. The suite's advisory case lists `@~/secret.md` and `@../up.md` from a root `CLAUDE.md` (`test/cc-first-open.bats:391`, `:399-400`).

**Evidence:** `devcontainer-config/cc-first-open.sh:272-275`, `$LOGS/probe-out.txt`, `test/cc-first-open.bats:391-400`

---

## Claim 10: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:19`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the two functions are defined and that the tool calls them; does not establish other undeclared dependencies.
**Legibility-target:** for-orchestrator-synthesis

`scan_vis() {` is at `devcontainer-config/cc-exit-scan.sh:1069` and `projects_dir() {` at `devcontainer-config/cc-isolated.sh:85`. The tool calls `scan_vis` at `:46` and `:336`, and `projects_dir` at `:305` and `:390`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069`, `devcontainer-config/cc-isolated.sh:85`, `devcontainer-config/cc-first-open.sh:46`, `devcontainer-config/cc-first-open.sh:305`

---

## Claim 11: "seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:25-26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the deadline checks in `fo_scan` and `fo_jq`; does not establish a bound on one file's read time between checks (it is checked between units, not inside them).
**Legibility-target:** for-orchestrator-synthesis

The walks: `timeout "$FO_TIMEOUT" find` (`:228`, `:237`). After them comes `FO_END=$((SECONDS + FO_TIMEOUT))` (`:246`). `fo_due` is checked per file (`! fo_due || break`, `:249`), per jq record (`:165`), per named script (`:286`) and once at the end (`:291`). `fo_screen` (`:322-339`) has no `fo_due`. The deadline cases pass (`$LOGS/bats-default.txt` oks 12, 13).

**Evidence:** `devcontainer-config/cc-first-open.sh:220`, `devcontainer-config/cc-first-open.sh:228-291`, `devcontainer-config/cc-first-open.sh:165`

---

## Claim 12: "fo_rec PATH: a digest record — path, resolved path, executable bit and content hash — for a checkout-relative path that must resolve to a regular file inside the checkout."

**Location:** `devcontainer-config/cc-first-open.sh:183-184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four record fields and the containment and regular-file conditions; does not establish digest stability across hosts (sort is under `LC_ALL=C` at `:314`).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:186-195
  local r x=- q h
  r="$(readlink -f -- "$FO_WS/$1")" || r=""
  case "$r" in "$FO_WSR"/*) ;; *) FO_BAD+=("$1 (a link or path leaving the checkout)"); return 1 ;; esac
  [ -f "$r" ] || { FO_BAD+=("$1 (not a regular file)"); return 1; }
  [ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR="$1 is larger than FO_MAX_READ ($FO_MAX_READ)"; return 1; }
  h="$(sha256sum < "$r" 2>/dev/null | cut -d' ' -f1)" || h=""
  [ -n "$h" ] || { FO_ERR="$1 cannot be read"; return 0; }
  [ -x "$r" ] && x=x
  printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"
  FO_REC+=("$q")
```

(excerpt ends `:195`; `fo_rec` closes at `:196` — read). The record is the path, the resolved path, the executable bit and the hash. It goes only into FO_REC, which feeds the digest at `:314`.

**Evidence:** `devcontainer-config/cc-first-open.sh:185-196`, `devcontainer-config/cc-first-open.sh:314`

---

## Claim 13: "local -x LC_ALL=C  # exported: find's folding and ranges, ${p,,}, grep, awk and jq ignore the host's locale"

**Location:** `devcontainer-config/cc-first-open.sh:225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the children of `fo_scan` (find twice, grep, awk, jq in `fo_jq`) and the restoration of the caller's LC_ALL. The `${p,,}` part rests on bash's documented handling of a locale variable assignment, not on a separate run. Does not cover `fo_screen`'s `jq .` and awk (`:336-337`), which run outside `fo_scan` and are not claimed.
**Legibility-target:** for-orchestrator-synthesis

The probe put grep, awk, jq and find shims on PATH that log the `LC_ALL` they see. It unset LC_ALL, exported `LANG=C.UTF-8` and ran `fo_check`. Log: `2 find C`, `2 grep C`, `1 awk C`, `2 jq C`. The caller's `LC_ALL` stayed unset afterwards.

Command: `timeout 120 bash ./probe-locale.txt <worktree>/devcontainer-config "$PWD/pl"`, cwd `$LOGS`, exit 0, 2026-12-10T04:07:17Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:223-292`, `$LOGS/probe-locale-out.txt`, `$LOGS/probe-locale.txt`

---

## Claim 14: "A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block."

**Location:** `devcontainer-config/cc-first-open.sh:250`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers walked paths; does not cover paths the walk does not take (see Claim 6a's FIFO residue).
**Legibility-target:** for-orchestrator-synthesis

`if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue` (`:251-252`) comes before every read in the loop. The device-link case passes under `timeout 20` (`$LOGS/bats-default.txt` ok 17).

**Evidence:** `devcontainer-config/cc-first-open.sh:251-252`, `test/cc-first-open.bats:265-276`, `$LOGS/bats-default.txt`

---

## Claim 15: "tests source cc-isolated.sh (scan_vis, projects_dir), then the tool ... each of those is a PATH shim that records the call, and teardown fails the test if any shim ran."

**Location:** `test/cc-first-open.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers git, npm, python3 and claude (the shims also cover curl, gh, wget and devcontainer); does not cover project-side tools outside that list.
**Legibility-target:** for-orchestrator-synthesis

`for t in git npm python3 claude curl gh wget devcontainer; do printf '#!/usr/bin/env bash\necho "%s $*" >> "%s/called"\nexit 97\n' ...` (`:17-18`). The order is `source "$CONFIG_SRC/cc-isolated.sh"` (`:23`), then `source "$CONFIG_SRC/cc-first-open.sh"` (`:26`). Teardown has `[ -z "$called" ] || { echo "the check ran a project-side tool: $called"; return 1; }` (`:36`).

**Evidence:** `test/cc-first-open.bats:11-37`

---

## Claim 16: Test name "... every find runs with LC_ALL=C exported", comment "a plain `local` pin would not reach find", and "C in both walks; the caller's LC_ALL is unset again"

**Location:** `test/cc-first-open.bats:57-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shim intercepting both finds (both run under `timeout`, which resolves `find` through PATH), the mutant's failure and the restoration check. The assertion `sort -u ... = C` does not itself count walks: it shows every find that ran saw C, and that both ran is a property of this fixture, observed by logging (two lines), not asserted.
**Legibility-target:** for-orchestrator-synthesis

The shim is `printf '#!/bin/sh\necho "${LC_ALL-unset}" >> "%s/lc"\nexec %s "$@"\n' ... > "$TEST_TMPDIR/bin/find"` (`:59`), with `unset LC_ALL` (`:60`). The last assertion, `[ -z "${LC_ALL+x}" ]` (`:64`), tests that LC_ALL is unset in the test shell after `launch`, which is what the comment says. Runs on a scratch copy of the tool and tests:

- Tool as committed (`local -x LC_ALL=C`): pass, and the `lc` file holds `C` and `C` (two walks).
- Mutant `local LC_ALL=C`: `not ok 1`, failing at line 64, and the `lc` file holds `unset` and `unset`.

Commands, cwd `$LOGS/mut`: `timeout 300 bats -f 'LC_ALL=C exported' test/cc-first-open.bats` (mutant, exit 1, 2026-12-10T04:03:07Z) and `timeout 300 bats -f 'LC_ALL=C exported' test/count.bats` (an instrumented copy that saves `lc`; exit 0 with `-x`, exit 1 with the mutant, about 04:03-04:04Z).

**Evidence:** `test/cc-first-open.bats:57-65`, `devcontainer-config/cc-first-open.sh:228`, `devcontainer-config/cc-first-open.sh:237`, `$LOGS/mut-plain-local.txt`, `$LOGS/count-run.txt`, `$LOGS/count-mut.txt`

---

## Claim 17: Test name "a configuration name in another case or spelling is walked and cannot be acknowledged", comments "alone: counted" and "an exact name under a nested .claude, or a worktree's own file, is not one"

**Location:** `test/cc-first-open.bats:242-247`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixtures in the case; does not cover the leftmost-match residual recorded in the 12-09 doc (`:53`).
**Legibility-target:** for-orchestrator-synthesis

The case passes in all four locale runs (ok 14). Its assertions match the comments. `.MCP.json` alone gives `narrowed` plus the refusal line (`:243`). `run ! grep -Eq '(agents/a|docs/caf.*)\.md \(another' "$OUT"` (`:247`) checks that the nested exact `agents/a.md` and the worktree's `docs/café.md` get no variant refusal.

**Evidence:** `test/cc-first-open.bats:242-248`, `$LOGS/bats-default.txt`

---

## Claim 18: Commit 5fd11eaa, bullet A19: "the instruction-file clause now excepts .claude/CLAUDE.md as well as .claude/rules (both are listed, not counted), and 'settings are on' now requires that the check completes."

**Location:** commit 5fd11eaa (`devcontainer-config/cc-first-open.sh:12-17`)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header text and the two files' state; does not reach the nested-path clash in Claim 6b, which the bullet does not address.
**Legibility-target:** for-orchestrator-synthesis

The diff adds "Settings are on when the check completes" and "under .claude other than its rules and CLAUDE.md". The probe shows both `.claude/CLAUDE.md` and `.claude/rules/x.md` as `on nconf=0`, listed.

**Evidence:** `git show 5fd11eaa -- devcontainer-config`, `$LOGS/probe-out.txt`

---

## Claim 19: Commit 5fd11eaa, bullet A20: "@ imports are searched only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude; the header now says so instead of claiming all."

**Location:** commit 5fd11eaa (`devcontainer-config/cc-first-open.sh:18`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 9.
**Legibility-target:** for-orchestrator-synthesis

See Claim 9. The old line read "and imports that may leave the checkout are listed, not gated", and the new one names the three files (`git show 5fd11eaa`).

**Evidence:** `git show 5fd11eaa -- devcontainer-config`, `devcontainer-config/cc-first-open.sh:272-275`

---

## Claim 20: Commit 5fd11eaa, bullet C22: "the first case puts a find shim on PATH that records the LC_ALL it sees, with the caller's LC_ALL unset; it fails when the pin is a plain `local LC_ALL=C` (checked by mutating the tool) and passes with `local -x`. fo_rec's comment names the record's four fields."

**Location:** commit 5fd11eaa (`test/cc-first-open.bats:57-65`, `devcontainer-config/cc-first-open.sh:183`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claims 12 and 16.
**Legibility-target:** for-orchestrator-synthesis

Reproduced: the mutant fails and the committed tool passes (Claim 16). The fo_rec comment names four fields that match `:194` (Claim 12).

**Evidence:** `$LOGS/mut-plain-local.txt`, `$LOGS/count-run.txt`, `devcontainer-config/cc-first-open.sh:183-195`

---

## Claim 21: Commit 5fd11eaa: "rewrapped to keep the unit at 800 changed code lines (396 + 404)"

**Location:** commit 5fd11eaa
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief's numstat count at HEAD; does not judge the limit itself.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/'` gives `396 0 devcontainer-config/cc-first-open.sh` and `404 0 test/cc-first-open.bats`, 800 in all. At 3b73e745 and bbc7d28e the counts were 397 and 403. Command run in the worktree at 2026-12-10T04:00Z, exit 0 (output reproduced in this claim; one line per file).

**Evidence:** `devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`

---

## Claim 22: Commit 5fd11eaa: "bats test/cc-first-open.bats 25/25 under LC_ALL=C, LC_ALL=C.UTF-8 and LANG=C.UTF-8; neighbours (cc-isolated-functions, cc-host-tool-sources, hooks/live-verify-gate) pass; hermeticity lint passes."

**Location:** commit 5fd11eaa
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox (GNU find, bash) at 5fd11eaa; does not cover the owner's host or `scripts/confine-tests.sh` (unavailable here per the 12-09 doc `:24`).
**Legibility-target:** for-orchestrator-synthesis

Matches the prior test-count pattern in the hallucination log (commit tallies that differ from the suite). Checked by execution, and the claim holds. Commands, cwd the worktree:

| Command | Started | Exit | Result |
|---|---|---|---|
| `timeout 300 bats test/cc-first-open.bats` | 04:00:58Z | 0 | 25 ok |
| `env LC_ALL=C timeout 300 bats test/cc-first-open.bats` | 04:01:27Z | 0 | 25 ok |
| `env LC_ALL=C.UTF-8 timeout 300 bats test/cc-first-open.bats` | 04:01:55Z | 0 | 25 ok |
| `env LANG=C.UTF-8 timeout 300 bats test/cc-first-open.bats` | 04:02:26Z | 0 | 25 ok |
| `timeout 580 bats test/cc-isolated-functions.bats test/cc-host-tool-sources.bats test/hooks/live-verify-gate.bats` | 04:04:31Z | 0 | 262 ok, 0 not ok |
| `timeout 120 scripts/hermeticity-lint --root .` | about 04:06Z | 0 | "140 test file(s) checked, no unstubbed network spawns" |

All times are 2026-12-10 UTC.

**Evidence:** `$LOGS/bats-default.txt`, `$LOGS/bats-LC_ALL=C.txt`, `$LOGS/bats-LC_ALL=C.UTF-8.txt`, `$LOGS/bats-LANG=C.UTF-8.txt`, `$LOGS/neighbours.txt`, `$LOGS/hermeticity.txt`

---

## Claim 23: Commit 5fd11eaa Notes: "comment and test changes only; no behaviour change in the tool."

**Location:** commit 5fd11eaa
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tool's diff in 5fd11eaa; does not cover the merge bbc7d28e before it, which is outside the claim.
**Legibility-target:** for-orchestrator-synthesis

Every changed line of `devcontainer-config/cc-first-open.sh` in `git show 5fd11eaa` begins with `#` (paraphrased — no quote available because the claim covers absence of code changes; the full hunk is the header block `:8-18` and the comment `:183`). `local -x LC_ALL=C` (`:225`) predates the commit. The rest of the commit is `test/cc-first-open.bats`.

**Evidence:** `git show 5fd11eaa -- devcontainer-config test`

---

## Claim 24: "Size: ... 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the per-file split; the 800 total is still right.
**Legibility-target:** for-author

The split was 397 and 403 at 3b73e745 (true when written). After 5fd11eaa it is 396 and 404 (Claim 21). The doc was not touched by 5fd11eaa (`git log` on the file ends at a3b44384), so its latest figure lags HEAD.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`, numstat in Claim 21

---

## Claim 25: Cap-decision section: "No critic, fix or further pass runs until the owner answers"; "Remaining Must Address: A19, A20 ..."; "Recommended action: Ship-with-issues: merge at 3b73e745 with A19 and A20 open"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:73-88`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc against commit 5fd11eaa and the Q-449 answer; does not judge the loop decision itself.
**Legibility-target:** for-author

The owner answered `Q-449: [3]` ("fix, then fact-check only"; `docs/working/questions-archive.md:14024`, `:14040`). 5fd11eaa then fixed A19, A20 and C22 (Claims 18-20). The doc still lists A19 and A20 as remaining and recommends merging at 3b73e745. It has no entry for the Q-449 [3] round or this pass 7. A line under "Review-fix loop" would bring it current.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:73-88`, `docs/working/questions-archive.md:14022-14045`

---

## Claim 26: "**Header:** says 'NOT YET WIRED' and points at §9"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header text; whether the claim is true is Claim 1.
**Legibility-target:** for-orchestrator-synthesis

`# NOT YET WIRED: nothing sources or runs it and install.sh does not ship it. The` and `# second unit (Q-435 [3]; research doc §9) ...` (`devcontainer-config/cc-first-open.sh:3-4`).

**Evidence:** `devcontainer-config/cc-first-open.sh:3-4`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 24** (`docs/working/research-2026-12-09-first-open-host-tool.md:26`): the latest per-file split is now 396 + 404 (it says 397 + 403); the total of 800 holds.
- **Claim 25** (`docs/working/research-2026-12-09-first-open-host-tool.md:73-88`): the doc does not record Q-449 [3] or 5fd11eaa. It still lists A19 and A20 as open and recommends merging at 3b73e745.

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-first-open.sh:8-9`): "reads the checkout". The import grep at `:275` also reads a linked instruction file's target outside the checkout and lists its `@` tokens. Settings stay off in that case.
- **Claim 6b** (`devcontainer-config/cc-first-open.sh:13-14`): "skills, subagents, commands and workflows ... all count". The exception is a nested `.claude/rules/*` or `.claude/CLAUDE.md` inside those trees: arm `:263` takes it first, so it is listed, not counted, not digested. Either tighten the wording or put the tree arms first.

### Unverifiable
- **Claim 4** (`devcontainer-config/cc-first-open.sh:9-12`): what `--setting-sources user` drops inside Claude Code 2.1.336. Checking it needs a live Claude Code session.

## Goal-Alignment Note

The goal is a terminal fact-check-only confirmation (Q-449 [3]) that 5fd11eaa's fixes for A19, A20 and C22 hold and that nothing new is wrong before merge. All three fixes hold by execution. The locale test fails on the plain-`local` mutant and passes as committed. The suite passes 25/25 under three locales. The header's A19 and A20 clauses match the case arms. Nothing is Incorrect and nothing is red-grade. Two items are new to this pass and should be weighed before merging:

1. **Claim 6b, a header and arm-order mismatch.** It has a small digest-coverage effect for files nested under a skill, subagent, command or workflow tree. It is the same kind of drift as A13, A18 and A19, now at the arm-order level.
2. **The research doc lags 5fd11eaa** (Claims 24 and 25). This is a docs-only fix.

Claim 3 is a minor wording point.
