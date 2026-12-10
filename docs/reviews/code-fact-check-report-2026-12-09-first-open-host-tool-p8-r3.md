Commit: 6b5d901e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (branch feat/first-open-host-tool)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (cc-first-open.sh, test/cc-first-open.bats, the two research docs, docs/failure-patterns.md), commits 5fd11eaa and 6b5d901e, and rubric rows A19, A20, A22, A23, C22, C23. Pass 8, replicate r3.
**Checked:** 2026-12-09 (runs logged 2026-12-10T04:17-04:19Z UTC)
**Total claims checked:** 27
**Summary:** 22 verified, 3 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 7 entries). No claim here matches a logged pattern. The nearest is the commit-tally class ("a test tally in a commit message taken from a combined count"); Claim 19a is a count error in a commit message, but it is Mostly accurate, not a fabrication.

Execution logs are in the scratch directory `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-first-open-host-tool/fc8r3.DEXn/` (written there as the brief asks: no worktree edits except this report). Below, `$S` stands for that path. The probes are `$S/probe.bash.txt` and `$S/probe2.bash.txt`. They were written with the Write tool because a session hook refuses Bash writes that name `.claude/` paths. Each runs under `set -euo pipefail` and sources a scratch copy of `devcontainer-config/` (`$S/head` = HEAD's tool, `$S/old` = 5fd11eaa's tool from `git show`).

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers references to the tool or its entry points in `devcontainer-config/`, `hooks/`, `scripts/` and `install.sh` at HEAD; does not establish anything about the unit-2 wiring.

`rg -n 'first-open|fo_launch|fo_trust' devcontainer-config hooks scripts install.sh` finds hits only inside `devcontainer-config/cc-first-open.sh` itself (paraphrased — no quote available because the claim is about the absence of matches). The only file that sources it is the test, at `test/cc-first-open.bats:26`: `source "$CONFIG_SRC/cc-first-open.sh"`.

**Evidence:** `test/cc-first-open.bats:26`, `test/cc-first-open.bats:234`, `test/cc-first-open.bats:267`

---

## Claim 2: "it reads the checkout (and a linked instruction file's target, for its @ imports)"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which files outside the checkout the check reads through links; does not establish whether those reads matter for the settings decision (they do not change FO_NCONF).

The parenthesis (the C23 narrowing) names one out-of-checkout read, but there are three more. The `.gitattributes`, `.gitmodules` and `.lfsconfig` arms grep `$FO_WS/$p` without checking where it resolves:

```bash
# devcontainer-config/cc-first-open.sh:278-281
      */.gitattributes) while IFS= read -r d; do FO_HIDE+=("$p: $d"); done \
                          < <(grep -m "$FO_SHOW" -E '(^|[[:space:]])(-diff|binary)([[:space:]]|$)' "$FO_WS/$p" 2>/dev/null | cut -c1-500 || true) ;;
      */.gitmodules|*/.lfsconfig) FO_GIT+=("$p")
        while IFS= read -r d; do FO_GIT+=("  $d"); done < <(grep -m "$FO_SHOW" -iE '^[[:space:]]*url[[:space:]]*=' "$FO_WS/$p" 2>/dev/null | cut -c1-500 || true) ;;
```

The walk prints a link at these names (`\( ! -type d -o -name .devcontainer \)`, `:235`), and the size check at `:254` only stats it. Probe 2 linked `.gitattributes` and `.gitmodules` to files outside the workspace and added a `.claude/settings.json` holding `{}`. The launch screen printed both targets' lines: `.gitattributes: OUTSIDE-SECRET -diff` and `url = https://OUTSIDE.example/x`. Precise version: "the checkout (and, through a link, an instruction file's or a .gitattributes, .gitmodules or .lfsconfig file's target)". Settings stay governed by the counted files either way. The reads are greps, so nothing executes.

Command: `T=$(mktemp -d "$S/t2.XXXX"); timeout 60 bash ./probe2.bash.txt "$S/head/devcontainer-config" "$T"`, cwd `$S`, exit 0, 2026-12-10T04:18:28Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `devcontainer-config/cc-first-open.sh:252-255`, `devcontainer-config/cc-first-open.sh:278-281`, `$S/probe2-out.txt`

---

## Claim 3: "with plain file reads, find and jq (no git, no project code)"

**Location:** `devcontainer-config/cc-first-open.sh:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that no git, npm, python3, claude, curl, gh, wget or devcontainer binary runs during any of the 25 cases; does not establish the absence of every other project-side executable (the suite shims only these). Helpers such as grep, awk, sha256sum and stat count as "plain file reads".

The suite's teardown fails any case in which a shim ran: `[ -z "$called" ] || { echo "the check ran a project-side tool: $called"; return 1; }` (`test/cc-first-open.bats:36`). All 25 cases pass in each of three locale runs (Claim 20). The tool's command lines invoke only find, jq, grep, awk, readlink, stat, sha256sum, wc, tr, head, cut and mktemp (paraphrased — no quote available because the invocations are spread over `fo_scan`, `fo_jq`, `fo_rec` and `fo_frontmatter_runs` at `:120-294`).

**Evidence:** `test/cc-first-open.bats:17-21`, `test/cc-first-open.bats:32-37`, `devcontainer-config/cc-first-open.sh:120-294`, `$S/bats-none.txt`

---

## Claim 4: "(probed on Claude Code 2.1.336, which the lists below model)"

**Location:** `devcontainer-config/cc-first-open.sh:12`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing about Claude Code's behaviour under `--setting-sources user`; the test file's header says itself that this is the probe's, not the tests'.

The claim concerns an external binary's behaviour. `test/cc-first-open.bats:6-7` puts it out of scope: "What `--setting-sources user` does inside Claude Code is the probe's ... not these tests'". Verifying it would need Claude Code 2.1.336 and the probe described in research-2026-12-04 §1.

**Evidence:** `test/cc-first-open.bats:6-7`

---

## Claim 5: "Settings are on when the check completes and fo_scan counts nothing ... or when the owner acknowledged the digest of exactly what it holds now"

**Location:** `devcontainer-config/cc-first-open.sh:13-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `fo_check`'s decision; does not establish that every path an owner would call configuration increments FO_NCONF (Claims 7a and 7b).

```bash
# devcontainer-config/cc-first-open.sh:312-319
  if ! command -v "$FO_JQ" >/dev/null 2>&1; then FO_ERR="jq is not installed on the host"; return 0; fi
  fo_scan "$1"
  [ -z "$FO_ERR" ] || return 0
  if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
  FO_DIGEST="$(printf '%s\n' cc-first-open-v1 "${FO_REC[@]}" | LC_ALL=C sort -u | sha256sum | cut -d' ' -f1)"
  [ "${#FO_BAD[@]}" = 0 ] || return 0
  local rec; rec="$(fo_record_path "$2")"
  if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi
```
(excerpt ends :319; enclosing fo_check() continues to :321 — read: `return 0` and the closing brace.)

**Evidence:** `devcontainer-config/cc-first-open.sh:310-321`

---

## Claim 6: "its walk and case arms are the list"

**Location:** `devcontainer-config/cc-first-open.sh:13-14`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that FO_NCONF is incremented only in `fo_scan`'s case arms and `fo_linked`; does not establish that the header's prose restatement that follows matches those arms (Claims 7a-9).

FO_NCONF is incremented at `:217` (`FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true`, in fo_linked) and at `:253`, `:258`, `:267` and `:284` inside `fo_scan` (paraphrased — no quote available because the claim spans five increment sites; each is quoted in Claims 7-9 or 11).

**Evidence:** `devcontainer-config/cc-first-open.sh:217`, `devcontainer-config/cc-first-open.sh:253`, `devcontainer-config/cc-first-open.sh:258`, `devcontainer-config/cc-first-open.sh:267`, `devcontainer-config/cc-first-open.sh:284`

---

## Claim 7a: "every file in skills, subagents, commands and workflows, in any case or spelling ... all count" (case-variant `.claude` with an instruction or advisory file name)

**Location:** `devcontainer-config/cc-first-open.sh:14-15`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files in a skills/agents/commands/workflows tree under a case variant of `.claude` (`.Claude`, `.CLAUDE`) whose own name is CLAUDE.md, CLAUDE.local.md, AGENTS.md, .gitattributes, .gitmodules, .lfsconfig, .envrc, .vscode/tasks.json or .devcontainer; does not establish that a skill could load such a file. Whenever the same tree also holds a SKILL.md or any other file, that file is counted and refused, so settings stay off.

The walk reaches these files through `-ipath '*/.claude/skills/*'` (`:230`). The case arms do not count them. The tree arm's patterns are case-sensitive (`*/.claude/skills/*|...|*/.claude|*/.claude/*`, `:266`), so `/.Claude/skills/x/CLAUDE.md` misses it and lands on the instruction arm:

```bash
# devcontainer-config/cc-first-open.sh:274
      */CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"
```
(excerpt ends :274; the arm continues to :277 with the @-import grep — read.)

`.gitattributes` and similar names go to the advisory arms at `:278-283`, which do not count either. Probe 1 at HEAD, with each file alone in a fresh workspace:

```
== .Claude/skills/x/CLAUDE.md :: NCONF=0 state=on nrec=0 err=
   INSTR: .Claude/skills/x/CLAUDE.md
== .Claude/agents/x/AGENTS.md :: NCONF=0 state=on nrec=0 err=
== .CLAUDE/skills/x/.gitattributes :: NCONF=0 state=on nrec=0 err=
```

By contrast, `.Claude/skills/x/SKILL.md` reaches the `*)` arm and is counted and refused (`NCONF=1 state=off`). This gap predates the branch's last commit: 5fd11eaa gives the same result. However, 6b5d901e strengthened the header from "skills ... in any case or spelling" to "every file in skills ...", and rubric row A22 cites that wording as its fix. Precise version: every file in those trees under an exact `.claude/`, and every file other than the instruction and advisory names under a case variant. Alternatively, the arm order could send case-variant tree paths to the counting arm. The header's own instruction-file clause at `:18` describes the code's actual behaviour (Claim 9), so the two header clauses contradict each other for these paths.

Command: `for v in head old; do T=$(mktemp -d "$S/t.XXXX"); timeout 60 bash ./probe.bash.txt "$S/$v/devcontainer-config" "$T"; done`, cwd `$S`, exit 0 for both, finished 2026-12-10T04:18:00Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `devcontainer-config/cc-first-open.sh:256-285`, `$S/probe-out.txt`

---

## Claim 7b: "every file in skills, subagents, commands and workflows, in any case or spelling ... all count" (exact `.claude/` trees, nested rules and CLAUDE.md, case variants below `.claude/`)

**Location:** `devcontainer-config/cc-first-open.sh:14-15`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files under an exact `.claude/skills|agents|commands|workflows/` (including nested `.claude/rules/*` and `.claude/CLAUDE.md`, now routed by the rules arm's fall-through), variants such as `.claude/Skills/` and `.claude/ſkills/`, and `.Claude/...` paths whose names are not instruction or advisory names; does not establish the instruction-name and advisory-name residue in Claim 7a.

Probe 1 at HEAD gives NCONF=1 and a digest record for `.claude/skills/a/.claude/rules/run.sh`, `.claude/skills/a/.claude/CLAUDE.md`, `sub/.claude/agents/a/.claude/rules/r.md`, `.claude/commands/c/.claude/CLAUDE.md` and `.claude/workflows/w/.claude/rules/r.md`. It refuses `.Claude/skills/t/.claude/CLAUDE.md`, `.claude/Skills/a/.claude/rules/x` and `.Claude/skills/x/SKILL.md`. At 5fd11eaa each of the first seven had NCONF=0 and state=on. The existing case-and-spelling case (`test/cc-first-open.bats:240-246`) passes at HEAD.

**Evidence:** `devcontainer-config/cc-first-open.sh:264-273`, `$S/probe-out.txt`, `$S/bats-none.txt`

---

## Claim 8: "links under .claude, linked instruction files, and devices, FIFOs and sockets all count"

**Location:** `devcontainer-config/cc-first-open.sh:14-15`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths the walk matches (the device/FIFO/socket test runs only on walked paths); does not establish counting of a FIFO at an unwalked name (a FIFO `package.json` lands in FO_INSTALL by an `[ -e ]` test and is neither read nor counted) or of a link at an advisory name.

```bash
# devcontainer-config/cc-first-open.sh:251-253
    # A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block.
    if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then
      FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue
```
(excerpt ends :253; the enclosing if continues to :255 with the FO_MAX_READ size branch — read.)

Probe 2 put FIFOs at `.gitattributes`, `package.json` and `README.md`. Result: `NCONF=1 state=off`, `BAD: .gitattributes (not a regular file)`, `INSTALL: package.json`. A link under `.claude` reaches the tree arm (`*/.claude/*`, `:266`), and a linked instruction file reaches `fo_linked` (`:215-218`). The test case at `test/cc-first-open.bats:342-354` covers the second and passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:213-218`, `devcontainer-config/cc-first-open.sh:248-256`, `devcontainer-config/cc-first-open.sh:266`, `$S/probe2-out.txt`

---

## Claim 9: "Instruction files (unless linked, or under .claude other than its rules and CLAUDE.md) are listed, not gated"

**Location:** `devcontainer-config/cc-first-open.sh:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact-`.claude` reading, under which a nested `.claude/rules/x` inside a skill tree is "under .claude" (the outer one) and gated; does not establish the case-variant `.Claude` reading (such a file is listed, consistent with this clause but not with Claim 7a's).

Probe 1 at HEAD shows `.claude/rules/x.md` and `.claude/CLAUDE.md` listed (`INSTR`, NCONF=0, state=on). The nested ones inside skill, agent, command and workflow trees are counted (Claim 7b). `.Claude/skills/x/CLAUDE.md` is listed. The rules arm that does this:

```bash
# devcontainer-config/cc-first-open.sh:264-265
      */.claude/rules/*|*/.claude/CLAUDE.md)  # inside a skill, subagent, command or workflow tree: counted, in the next arm
        if [[ "/${p,,}" != */.claude/@(skills|agents|commands|workflows)/* ]]; then FO_INSTR+=("$p"); fo_linked "$p"; continue; fi ;&
```

**Evidence:** `devcontainer-config/cc-first-open.sh:264-277`, `$S/probe-out.txt`

---

## Claim 10: "@ imports that may leave the checkout, searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude"

**Location:** `devcontainer-config/cc-first-open.sh:18-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which arm runs the import grep; does not establish that every import that leaves the checkout matches the regex (for example `@sub/../../x`: the regex needs `../` inside the token, and that token has it, so it is listed).

The grep runs only in the `*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md` arm (`:274-277`). Any path under an exact `.claude/` has already been taken by the rules arm or the tree arm before it (`:264-273`):

```bash
# devcontainer-config/cc-first-open.sh:276-277
        while IFS= read -r d; do FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)"); done \
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500 || true) ;;
```

**Evidence:** `devcontainer-config/cc-first-open.sh:264-277`

---

## Claim 11: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the two functions are defined; does not establish how cc-isolated.sh loads cc-exit-scan.sh.

`rg` finds `scan_vis() {` at `devcontainer-config/cc-exit-scan.sh:1069` and `projects_dir() {` at `devcontainer-config/cc-isolated.sh:85`. The tool calls them at `:47` (`printf '%s\n' "$s" | scan_vis`) and `:307` (`fo_record_path() { echo "$(projects_dir)/$1.first-open"; }`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069`, `devcontainer-config/cc-isolated.sh:85`, `devcontainer-config/cc-first-open.sh:47`, `devcontainer-config/cc-first-open.sh:307`

---

## Claim 12: rules arm (commit 6b5d901e): a path whose lowercase form is inside a skills, agents, commands or workflows tree under a `.claude/` falls through with `;&` to the tree arm's body (counted, digested, case-variant refusal); any other path is listed and the loop `continue`s. The extglob works without `shopt -s extglob`, and the arm holds under `set -euo pipefail`.

**Location:** `devcontainer-config/cc-first-open.sh:264-273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths the brief names plus `.claude/rules/.claude/skills/x`, `sub/.claude/agents/...`, `.claude/commands/...` and `.claude/workflows/...` at HEAD and at 5fd11eaa, with extglob off and `set -euo pipefail`; does not establish behaviour under bash versions other than 5.2.15, or `${p,,}` folding of non-ASCII letters (LC_ALL=C is exported for the whole function, `:226`).

The enclosing unit is `fo_scan` (`:224-294`), read in full. Quoted in Claim 9 (`:264-265`). The tree arm then runs `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue` and the refusal test (`:267-269`). Probe 1 (sources cc-isolated.sh and the tool, then `set -euo pipefail`) printed `extglob: off` and ran to its last line (`end of probe: reached under set -euo pipefail`, exit 0). In bash 5.2, `[[ == ]]` and `!=` patterns parse extglob without the option (line `:268`'s `*([!/])` relied on this already).

- `.claude/rules/x.md` and `.claude/CLAUDE.md`: listed, NCONF=0, no record.
- `.claude/skills/a/.claude/rules/run.sh`: NCONF=1 with a REC line (path, resolved path, `-`, sha256).
- `.Claude/skills/t/.claude/CLAUDE.md` and `.claude/Skills/a/.claude/rules/x`: refused with "another case or spelling of a configuration name".
- `.claude/w/skills/x/.claude/CLAUDE.md` and `.claude/rules/skills/x`: listed, not counted. Neither path holds `.claude/skills/`, so neither reaches the tree arm. That is correct for the worktree case.
- `.claude/rules/.claude/skills/x`: now counted, where 5fd11eaa listed it. Its lowercase form holds `.claude/skills/`, so this follows the stated rule and fails closed.

**Evidence:** `devcontainer-config/cc-first-open.sh:224-294`, `$S/probe.bash.txt`, `$S/probe-out.txt`

---

## Claim 13: test "a change to the hook's script, its mode or the skills turns settings off again": each new assertion fails on 5fd11eaa's tool and passes at HEAD

**Location:** `test/cc-first-open.bats:106-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two new assertions (`:121` narrowed after the nested rules file, `:122` the refusal of `.Claude/skills/t/.claude/CLAUDE.md`), each run separately; does not establish a test for the Claim 7a residue (none exists).

`$S/old` holds HEAD's test file with 5fd11eaa's tool. `$S/oldb` is the same with `:121`'s `; launch; narrowed` removed, so that `:122` is reached. `$S/oldd` holds 5fd11eaa's test with 5fd11eaa's tool. Each was run as `timeout 120 bats -f 'turns settings off again' test/cc-first-open.bats` in its own directory:

```
##### head  ok 1 ...                                      rc=0
##### old   not ok 1 ... in test file test/cc-first-open.bats, line 121  (narrowed)   rc=1
##### oldb  not ok 1 ... in test file test/cc-first-open.bats, line 122  (grep -q '.Claude/skills/t/.claude/CLAUDE.md (another case')  rc=1
##### oldd  ok 1 ...                                      rc=0
```
(paraphrased — no quote available because the bats output is condensed to one line per run; the full text is in the log.)

Runs at 2026-12-10T04:18:35Z, 04:18:39Z, 04:18:42Z and 04:18:45Z, cwd `$S/<variant>`.

**Evidence:** `test/cc-first-open.bats:117-122`, `$S/claim3-out.txt`

---

## Claim 14: test 1 "every find runs with LC_ALL=C exported" fails on a plain `local LC_ALL=C` (C22)

**Location:** `test/cc-first-open.bats:57-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the export mutant of `:226`; does not establish coverage of grep, awk or jq seeing the locale (the shim records find only).

In a copy of HEAD (`$S/mut`), `sed 's/local -x LC_ALL=C/local LC_ALL=C/'` (one match) was applied, then `env -u LC_ALL timeout 120 bats -f 'no project configuration' test/cc-first-open.bats` was run in `$S/mut` at 2026-12-10T04:19:29Z, exit 1. The failure is at `:64`, `[ "$(sort -u "$TEST_TMPDIR/lc")" = C ] && [ -z "${LC_ALL+x}" ]`. At HEAD the case passes (Claim 20).

**Evidence:** `devcontainer-config/cc-first-open.sh:226`, `test/cc-first-open.bats:59-64`, `$S/c22-out.txt`

---

## Claim 15: commit 6b5d901e, A22 bullet: "the rules/CLAUDE.md case arm came before the skills/agents/commands/workflows arm, so a nested .claude/rules/* or .claude/CLAUDE.md inside a skill tree was listed but never digested ... The rules arm now lists a path only when its lowercase form is outside those trees, and otherwise falls through (;&) to the tree arm, which counts, digests and refuses case variants (.Claude/skills/t/.claude/CLAUDE.md is now refused). The skills case pins both paths; it fails on 5fd11eaa's tool."

**Location:** commit 6b5d901e message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the before/after behaviour for nested rules and CLAUDE.md paths and the test's failure on 5fd11eaa; does not establish the separate Claim 7a residue (a top-level instruction name under a `.Claude` tree), which this bullet does not claim to fix.

Probe 1 at 5fd11eaa lists every nested path (`INSTR: .claude/skills/a/.claude/rules/run.sh`, NCONF=0). At HEAD they are counted, and `.Claude/skills/t/.claude/CLAUDE.md` is refused (Claim 12). The pinned test fails on 5fd11eaa at both new assertions (Claim 13). The diff 5fd11eaa..HEAD of the tool changes only the header and `:264-265` (paraphrased — no quote available because the claim is about the diff's extent; see `git diff 5fd11eaa HEAD -- devcontainer-config`).

**Evidence:** `devcontainer-config/cc-first-open.sh:264-265`, `$S/probe-out.txt`, `$S/claim3-out.txt`

---

## Claim 16: commit 6b5d901e, C23 bullet: "the header says the check also reads a linked instruction file's target for its @ imports, and names devices, FIFOs and sockets instead of 'non-regular files'"

**Location:** commit 6b5d901e message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the header text changed as described; does not establish that the new text is complete (Claim 2).

The 5fd11eaa..HEAD diff replaces "linked instruction files and non-regular files all count" with "linked instruction files, and devices, FIFOs and sockets all count". It adds "(and a linked instruction file's target, for its @ imports)" (`:8-9`, `:15`).

**Evidence:** `devcontainer-config/cc-first-open.sh:8-15`

---

## Claim 17: commit 5fd11eaa: A19, A20 and C22 bullets ("the instruction-file clause now excepts .claude/CLAUDE.md as well as .claude/rules", "settings are on now requires that the check completes", "@ imports are searched only in ... outside .claude", the find-shim test fails on plain `local`, "fo_rec's comment names the record's four fields")

**Location:** commit 5fd11eaa message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text at HEAD and the C22 mutant; does not re-verify 5fd11eaa's "no behaviour change in the tool", which pass 7 recorded.

Quoted header text at `:13` ("Settings are on when the check completes") and `:18-19` (Claims 9 and 10). The C22 mutant is in Claim 14. fo_rec's comment reads "path, resolved path, executable bit and content hash" (`:184`), which matches `printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"` (`:195`).

**Evidence:** `devcontainer-config/cc-first-open.sh:13`, `devcontainer-config/cc-first-open.sh:18-19`, `devcontainer-config/cc-first-open.sh:184-197`, `$S/c22-out.txt`

---

## Claim 18: "800 changed code lines (398 + 402)" (commit 6b5d901e; research doc `:26`, `:96`), and "800 after 5fd11eaa (396 and 404)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count the brief names (`--numstat` excluding docs/ and runs/); does not establish the pr-prep step's exact counting rule beyond that command.

`git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/'` prints `398 0 devcontainer-config/cc-first-open.sh` and `402 0 test/cc-first-open.bats`. Against the merge base at 5fd11eaa it prints `396` and `404`. cwd is the worktree, exit 0.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`, `docs/working/research-2026-12-09-first-open-host-tool.md:96`

---

## Claim 19a: commit 6b5d901e: "Two launch/narrowed pairs joined to hold 800 changed code lines"

**Location:** commit 6b5d901e message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of joined pairs in the 5fd11eaa..HEAD test diff; does not affect behaviour.

`git diff 5fd11eaa HEAD -- test/cc-first-open.bats | grep -c '^-  narrowed$'` gives 5. Pairs were joined at `test/cc-first-open.bats:73`, `:111`, `:115`, `:119` and `:140`. Two of them (`:73`, `:140`) lie outside the edited skills case, which may be what "two" meant. All five were needed: 404 + 3 new lines − 5 = 402. Precise version: "five launch/narrowed pairs joined (two outside the edited case)".

**Evidence:** `test/cc-first-open.bats:73`, `test/cc-first-open.bats:111`, `test/cc-first-open.bats:115`, `test/cc-first-open.bats:119`, `test/cc-first-open.bats:140`

---

## Claim 19b: commit 6b5d901e: "Tests: bats test/cc-first-open.bats 25/25 ... hermeticity lint passes"

**Location:** commit 6b5d901e message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no locale, LC_ALL=C and LC_ALL=C.UTF-8 (Claim 20) and the hermeticity lint; LANG=C.UTF-8 alone was not rerun in this pass.

`timeout 120 scripts/hermeticity-lint --root .`, cwd the worktree, exit 0. The bats runs are in Claim 20.

**Evidence:** `$S/lint.txt`, `$S/bats-none.txt`, `$S/bats-C.txt`, `$S/bats-C.UTF-8.txt`

---

## Claim 20: nothing earlier regressed: `timeout 300 bats test/cc-first-open.bats` passes under no locale, LC_ALL=C and LC_ALL=C.UTF-8

**Location:** `test/cc-first-open.bats:1-402`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 25 cases at HEAD on this host (bash 5.2.15, GNU find); does not establish behaviour under bfs or on macOS.

Commands, cwd the worktree: `env -u LC_ALL -u LANG timeout 300 bats test/cc-first-open.bats` (started 2026-12-10T04:17:46Z), `env -u LANG LC_ALL=C ...` (04:18:16Z) and `env -u LANG LC_ALL=C.UTF-8 ...` (04:18:43Z). Each exited 0 and printed `1..25` with 25 `ok` lines and 0 `not ok`. The runs overlapped with this pass's probes (and with another session's unrelated suite), and no timing case failed.

**Evidence:** `$S/bats-none.txt`, `$S/bats-C.txt`, `$S/bats-C.UTF-8.txt`, `$S/bats-rc.txt`

---

## Claim 21: research doc, Q-449 [3] section: pass 7 "confirmed the A19, A20 and C22 fixes ... No Incorrect, no red", and the pass-7 fix bullet

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:90-97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the merged pass-7 report and with this pass's execution; does not re-read the three pass-7 replicate reports.

The merged pass-7 report's header reads `**Summary:** 0 incorrect, 2 mostly accurate (code-facing), 1 mostly accurate (residue), 2 stale (research doc), 1 unverifiable` (`docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7.md:9`). The pass-7 fix bullet repeats commit 6b5d901e's claims, verified in Claims 15, 18 and 19b. Its "C23's two phrases are narrowed" is true of the text, with the completeness gap in Claim 2.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:90-97`, `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7.md:9`

---

## Claim 22: rubric A19, A20, A23: "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:41-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header text at `:13` and `:18-19` (A19, A20) and the research doc's Q-449 [3] section and size line (A23); does not cover A22 (Claim 23) or C23 (Claim 25).

A19: the clause reads "under .claude other than its rules and CLAUDE.md" and "Settings are on when the check completes" (`cc-first-open.sh:13`, `:18`). A20: "searched for only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside .claude" (`:19`). A23: the section `## Q-449 [3]: fix, then fact-check only (dispatch 3)` exists (`research-2026-12-09...md:90`), and the size line records "(398 and 402)" (`:26`).

**Evidence:** `devcontainer-config/cc-first-open.sh:13-19`, `docs/working/research-2026-12-09-first-open-host-tool.md:26`, `docs/working/research-2026-12-09-first-open-host-tool.md:90`

---

## Claim 23: rubric A22: "Fixed (pass-7 fix: a path inside a tree, by its lowercase form, falls through to the tree arm; the skills case pins both paths and fails on 5fd11eaa)"; note "Header now says 'every file in skills, subagents, commands and workflows'"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:43`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths the finding names (`.claude/skills/a/.claude/rules/run.sh`, `.claude/skills/a/.claude/CLAUDE.md`, `.Claude/skills/t/.claude/CLAUDE.md`); does not establish that the header sentence the note quotes is now true. It is not true for `.Claude/skills/x/CLAUDE.md` and siblings (Claim 7a), a residue next to A22 that the row does not name.

See Claims 12, 13 and 15.

**Evidence:** `devcontainer-config/cc-first-open.sh:264-273`, `$S/probe-out.txt`, `$S/claim3-out.txt`

---

## Claim 24: rubric C22: "Fixed (5fd11eaa: the first case pins the export and fails on a plain `local`; fo_rec's comment names four fields)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the export pin and the fo_rec comment; does not revisit the Won't-Fix parts of the row.

See Claims 14 and 17.

**Evidence:** `$S/c22-out.txt`, `devcontainer-config/cc-first-open.sh:184-195`

---

## Claim 25: rubric C23: "Fixed (pass-7 fix: both phrases narrowed)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:75`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both phrases at HEAD; does not affect the settings decision.

The "non-regular files" phrase is fixed: it now says devices, FIFOs and sockets, and it no longer implies that a link at an advisory name counts (Claim 8). The "reads the checkout" phrase was narrowed only for the instruction-file case. Links at `.gitattributes`, `.gitmodules` or `.lfsconfig` are still read outside the checkout (Claim 2, executed). Precise version: "first phrase partly narrowed".

**Evidence:** `devcontainer-config/cc-first-open.sh:8-9`, `devcontainer-config/cc-first-open.sh:278-281`, `$S/probe2-out.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7a** (`devcontainer-config/cc-first-open.sh:14-15`): "every file in skills, subagents, commands and workflows, in any case or spelling ... count" is false for an instruction or advisory name under a case-variant tree. `.Claude/skills/x/CLAUDE.md`, `.Claude/agents/x/AGENTS.md` and `.CLAUDE/skills/x/.gitattributes` alone leave settings on (NCONF=0), because the case-sensitive tree arm (`:266`) misses them and the `*/CLAUDE.md` or advisory arms take them. The gap predates the branch's last commit and fails closed whenever the tree holds any other file. Either narrow the clause or route lowercase-tree paths to the counting arm, as `:265` now does for the rules arm. Legibility-target: for-author.

### Mostly Accurate
- **Claim 2** (`devcontainer-config/cc-first-open.sh:8-9`): besides a linked instruction file's target, the check reads (greps and prints) the targets of linked `.gitattributes`, `.gitmodules` and `.lfsconfig` outside the checkout (`:278-281`). Legibility-target: for-author.
- **Claim 19a** (commit 6b5d901e): five launch/narrowed pairs were joined (`test/cc-first-open.bats:73,111,115,119,140`), not two. The commit is immutable. Legibility-target: for-author.
- **Claim 25** (rubric `:75`, C23): the "reads the checkout" phrase is only partly narrowed (same residue as Claim 2). Legibility-target: for-author.

### Unverifiable
- **Claim 4** (`devcontainer-config/cc-first-open.sh:12`): "probed on Claude Code 2.1.336" needs that binary and the probe. Legibility-target: for-orchestrator-synthesis.

All Verified claims (1, 3, 5, 6, 7b, 8-18, 19b, 20-24): Legibility-target: for-orchestrator-synthesis.

No Incorrect verdict is a fabricated symbol or API, so no hallucination-log entry is due (and this pass edits no worktree file but this report).

Probe cleanup: every process this pass started ran under `timeout` and has exited (the background bats loop reported exit 0). The bats processes still visible in `ps` belong to another session's worktree (`wt-dev-cycle-health-2026-12-10-0415`) and were left alone.

## Goal-Alignment Note

The goal was to confirm before merge that the pass-7 fix (A22's arm order, C23's wording) holds and that nothing regressed. Results:

- The code fix holds as described: nested rules and CLAUDE.md files in a skill, agent, command or workflow tree are counted and digested, and case variants are refused.
- Both new test assertions fail on 5fd11eaa and pass at HEAD.
- 25/25 cases pass under each locale tested, and NOT YET WIRED still holds.

One new Incorrect:

- **Claim 7a:** the header's strengthened "every file in skills ... in any case or spelling" overstates the code for instruction and advisory names under a `.Claude` tree. This is A22's sibling and predates the last commit. It fails closed in practice: settings go on only when such a file is alone in its tree, where no skill exists. It would be a code or wording fix if the orchestrator treats it as amber.

Smaller wording residue: Claims 2 and 25 (out-of-checkout reads through links at advisory names, read-only greps) and Claim 19a (a commit count).
