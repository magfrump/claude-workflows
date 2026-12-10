Commit: ce4da075
Fact-check runs: 1
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (feat/first-open-host-tool)
**Scope:** review pass 3 (`--loop-pass`), the pass-2 fix commit only: `git diff d5079cdb..ce4da075 -- . ':!docs/reviews'` (cc-first-open.sh, test/cc-first-open.bats, the two research docs), plus commit ce4da075's message and the rubric rows it adds or changes (R2, R3, A8-A12, C12-C16)
**Checked:** 2026-12-09
**Total claims checked:** 38
**Summary:** 29 verified, 5 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

Execution provenance for every `executed` claim. All commands ran with cwd `/workspace/.worktrees/wt-2026-12-09-first-open-host-tool` unless noted, under `timeout`. The fixture scripts and captured outputs are in `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/p3fc/` (below, `P3FC/`). Each probe makes its own temp dir, sources `devcontainer-config/cc-isolated.sh` and then the tool, as `test/cc-first-open.bats` setup does, and calls `fo_check`:

| Run | Command | Exit | Time (UTC) | Output |
|---|---|---|---|---|
| E1 | `timeout 600 bats test/cc-first-open.bats` | 0 | 2026-12-09T22:58:24Z | `P3FC/logs/bats-head.txt` |
| E2 | the same suite against d5079cdb's tool (`git show d5079cdb:devcontainer-config/cc-first-open.sh` into a copy of devcontainer-config, cwd `P3FC/old`) | 1 | 2026-12-09T22:58:56Z | `P3FC/logs/bats-old-tool.txt` |
| E3 | `LC_ALL={C,C.UTF-8} timeout 300 bash P3FC/scan.sh devcontainer-config /workspace` (read-only `fo_check` of the owner's checkout), and the same with d5079cdb's tool | 0, 0, 0 | 2026-12-09T22:59:32Z | `P3FC/logs/ws-scan-C.txt`, `ws-scan-C.UTF-8.txt`, `ws-scan-old.txt` |
| E4 | `LC_ALL={C,C.UTF-8} timeout 300 bash P3FC/probe.sh devcontainer-config` (24 fixtures) | 0, 0 | 2026-12-09T23:00:14Z | `P3FC/logs/probe-C.txt`, `probe-C.UTF-8.txt` (they differ only in how `%q` prints non-ASCII bytes) |
| E5 | the suite with line 283's `FO_NCONF` increment deleted (cwd `P3FC/mut`) | 1 | 2026-12-09T23:01:34Z | `P3FC/logs/bats-mutant-fallthrough.txt` |
| E6 | `LC_ALL={C,C.UTF-8} timeout 300 bash P3FC/probe2.sh devcontainer-config` (5 fixtures) | 0, 0 | 2026-12-09T23:02:17Z | `P3FC/logs/probe2-C.txt`, `probe2-C.UTF-8.txt` (identical) |

No probe outlived its run. Every fixture behaved the same under LC_ALL=C and C.UTF-8, including file names holding invalid UTF-8 bytes (E4 fixtures 8, 9).

---

## Claim 1: "Settings are on when the walk counts nothing"

**Location:** `devcontainer-config/cc-first-open.sh:14-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the no-acknowledgement "on" path, which is `FO_NCONF` = 0 after a completed scan. Does not establish the enumeration that follows it (Claim 2).

`devcontainer-config/cc-first-open.sh:313-314`: `[ -z "$FO_ERR" ] || return 0` / `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi`. The only other way to "on" is the acknowledged-digest branch at `:318`, which the header names separately.

**Evidence:** `devcontainer-config/cc-first-open.sh:309-320`

---

## Claim 2: "(a settings file, .mcp.json, skill, subagent, command, workflow, link under .claude, another spelling of one, or a file that is not regular)"

**Location:** `devcontainer-config/cc-first-open.sh:15-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers every `FO_NCONF` increment (`:217`, `:253`, `:258`, `:266`, `:283`) against the list. Does not establish what Claude Code itself loads from the paths that are left out.

There are five increments. `:253` (`FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)")`), `:258` (exact settings and `.mcp.json`) and `:283` (the fall-through arm, "another case of a configuration name?") are covered. Two increments count paths that the list does not name:

- `:215-217` `fo_linked`: `[ -L "$FO_WS/$1" ] || return 0` / `FO_NCONF=$((FO_NCONF + 1))` counts a linked instruction file anywhere in the checkout, not only under `.claude`. E4 fixture 16 (root `CLAUDE.md` linking to `notes.md`) and fixture 17 (`sub/AGENTS.md` link) both give `STATE=off NCONF=1 NBAD=0`. The old header covered this with "(plain instruction files do not count)", and this commit dropped that parenthetical.
- `:265-266`, the generic arm `*/.claude/*`: `FO_NCONF=$((FO_NCONF + 1))` counts any walked path under `.claude` that is not the exact settings, rules or `CLAUDE.md`. That includes plain instruction or advisory files below `.claude` (E6: `.claude/foo/CLAUDE.md`, `.claude/worktrees/w/AGENTS.md` and `.claude/worktrees/w/.gitattributes` each give `NCONF=1`). It also includes any non-ASCII name under `.claude`, whether or not it spells a configuration name (E4 fixture 5: `.claude/notes-é.md` gives `NCONF=1 NBAD=1`).

Every omission fails closed. The precise list would add "a linked instruction file anywhere, any other file the walk takes under .claude (a non-ASCII name; an instruction or advisory file below .claude)". Pass 2's replicates r1 (claim 3, the linked instruction file) and r3 (claim 3, plain instruction files under `.claude/`) named this residue, and rubric A10 marks it fixed.

**Evidence:** `devcontainer-config/cc-first-open.sh:215-217`, `:252-253`, `:257-258`, `:265-266`, `:283`; `P3FC/logs/probe-C.txt` (fixtures 5, 16, 17); `P3FC/logs/probe2-C.txt` (fixtures 1, 2, 4)

---

## Claim 3a: fo_prog's reason "(not an in-checkout path with a slash, nor a reviewed interpreter running one)", for commands that are not an in-checkout path with a slash

**Location:** `devcontainer-config/cc-first-open.sh:81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the reason when the command has no slash (`node inspect tools/srv.js`, `uvx pkg`) or names a path outside the checkout. Does not cover an in-checkout path with a slash whose target is missing or is a directory (Claim 3b).

`:78-79`: `if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :` / `elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :`. E1 case 10 (`node inspect tools/srv.js ... (not an in-checkout path`) passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`; `test/cc-first-open.bats:196`; `P3FC/logs/bats-head.txt`

---

## Claim 3b: the same reason, for an in-checkout path with a slash whose file is missing or is a directory

**Location:** `devcontainer-config/cc-first-open.sh:81`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the `fo_target`-failure branch for anchored paths. Does not establish anything about the refusal itself, which is right: settings stay off.

`fo_target` returns 1 when the resolved path is not a regular file (`:69` `[ -f "$r" ] || return 1`), so an anchored path to a missing script or a directory reaches `:81`. The message then says it is "not an in-checkout path with a slash", but it is one. E4 fixture 22 (`"$CLAUDE_PROJECT_DIR"/tools`, a directory) and fixture 23 (`"$CLAUDE_PROJECT_DIR"/missing.sh`) print `... (not an in-checkout path with a slash, nor a reviewed interpreter running one)`. The pre-fix wording ("not an in-checkout file") was true for these inputs. An owner who reads the new text would look for a missing slash or anchor that is already there. A precise wording names both conditions, for example "not an in-checkout file named by a path with a slash".

**Evidence:** `devcontainer-config/cc-first-open.sh:59-71`, `:78-81`; `P3FC/logs/probe-C.txt` (fixtures 22, 23)

---

## Claim 4a: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare, not both quoted and braced) ... are modelled", for `"${CLAUDE_PROJECT_DIR}"/x.sh`

**Location:** `devcontainer-config/cc-first-open.sh:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the form where the quotes wrap only the braced variable. Does not cover a wholly quoted word (Claim 4b).

`:97` turns the braced form into `"@R"/x.sh`. That is not a wholly quoted word, so `:103` refuses it. E4 fixture 20 gives `(shell syntax the check does not model)`.

**Evidence:** `devcontainer-config/cc-first-open.sh:97-105`; `P3FC/logs/probe-C.txt` (fixture 20)

---

## Claim 4b: "not both quoted and braced", for a wholly double-quoted word `"${CLAUDE_PROJECT_DIR}/x.sh"`

**Location:** `devcontainer-config/cc-first-open.sh:89`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the wholly quoted, braced form. Does not establish any bypass: the digested file is the one named.

`:97` `c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"` gives `"@R/x.sh"`. Then `:102` `[[ "$t" =~ ^\"[^\"]*\"$ ]] && t="${t:1:${#t}-2}"` strips the quotes, so the hook is modelled. E4 fixture 19 gives `NBAD=0` with `RUN: hook PreToolUse (.claude/settings.json): "${CLAUDE_PROJECT_DIR}/x.sh" -> x.sh`. A form that is both quoted and braced is therefore modelled when the quotes wrap the whole word. The precise exclusion is "not quoted as `"${CLAUDE_PROJECT_DIR}"` with text after the closing quote". The same holds for `"$CLAUDE_PROJECT_DIR/x.sh"` (fixture 21), which the comment's "quoted" covers.

**Evidence:** `devcontainer-config/cc-first-open.sh:97-106`; `P3FC/logs/probe-C.txt` (fixtures 19, 21)

---

## Claim 5: fo_cmd's reason "(not an in-checkout path with a slash, nor a reviewed interpreter running one)"

**Location:** `devcontainer-config/cc-first-open.sh:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers every input that reaches `:114`: a word without a slash, an option, a URL, an absolute path outside `/workspace/`, or nothing. Does not cover anchored paths, which go on to `fo_prog` (Claim 3b).

`:112-114`: the branch runs only when `t` is neither `@R/*` nor `/workspace/*` and is not a relative path with a slash. Every such input is not an in-checkout path with a slash. E1 case 9 (`/usr/local/bin/tool`, `node -e 1`, `https://...`, `run.py`, `npx some-tool`, `echo hi`, `npx ./x.js`) passes, and E4 fixture 24 (`/usr/bin/env`) prints this reason.

**Evidence:** `devcontainer-config/cc-first-open.sh:109-115`; `test/cc-first-open.bats:171-176`; `P3FC/logs/bats-head.txt`; `P3FC/logs/probe-C.txt` (fixture 24)

---

## Claim 6: "the walk takes `.mcp.j*on` and any non-ASCII path under .claude"

**Location:** `devcontainer-config/cc-first-open.sh:233` (claimed in commit ce4da075, `docs/working/research-2026-12-09-first-open-host-tool.md:52`, rubric R2 at `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:14`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the walk under LC_ALL=C and C.UTF-8, including invalid UTF-8 bytes. Does not establish whether any filesystem folds U+017F, and it reads "non-ASCII" as "outside printable ASCII": control characters such as a tab are taken too.

`:233`: `-o -iname '.mcp.j*on' -o -ipath '*/.claude/*[! -~]*'`. In E4, `.mcp.jſon` (fixture 11), `.claude/ſkills/s/SKILL.md` (10), `.claude/\xff` (8) and `.claude/sk\xffills/s/SKILL.md` (9) are all walked and counted in both locales. A tab in a name (7) is walked too, because `[! -~]` excludes control characters. `.mcp.jsonon` (18) is also taken, by the glob, and refused by the fall-through arm.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`; `P3FC/logs/probe-C.txt`, `P3FC/logs/probe-C.UTF-8.txt` (fixtures 7-11, 18)

---

## Claim 7: "the generic arm refuses a path whose lowercase form holds a gated segment ... that its own spelling lacks ... One residual: `.claude/Skills/a/.claude/skills/b/x` passes, though it is still digested"

**Location:** `devcontainer-config/cc-first-open.sh:267-268` (claimed in commit ce4da075, `docs/working/research-2026-12-09-first-open-host-tool.md:53`, rubric R3 at `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:15`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the segment test on the paths the arm receives. Does not establish which paths Claude Code loads on a case-insensitive filesystem.

`:267-268`: `[[ "/${p,,}" =~ (/\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$) ]] && [[ "/$p" != *"${BASH_REMATCH[1]}"* ]]`. The regex keeps only the leftmost lowercase match, and the test asks whether that exact text appears anywhere in the original spelling. It does not ask whether each gated segment in the path is spelled exactly. So the residual is a class, not one path: any path where the leftmost match also occurs spelled exactly somewhere in it. E4 fixture 13 (the named residual) and fixture 14 (`.claude/skills/a/.CLAUDE/Skills/x`, a variant nested under an exact segment) both give `NCONF=1 NBAD=0`. Case variants with a single segment are refused: fixtures 12 (`.claude/w/.Claude/skills/x`) and 15 (`.claude/Settings.Local.json`), and E1 case 14. A precise version: "a path whose leftmost gated segment (in lowercase) does not appear verbatim; a path that holds a gated segment exactly as well as a variant passes".

**Evidence:** `devcontainer-config/cc-first-open.sh:265-272`; `P3FC/logs/probe-C.txt` (fixtures 12-15); `test/cc-first-open.bats:241-247`

---

## Claim 8a: refusal reason "(another case or spelling of a configuration name: not modelled)", for case and U+017F variants

**Location:** `devcontainer-config/cc-first-open.sh:268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers paths that are variants of a gated name. Does not cover non-ASCII paths that spell no configuration name (Claim 8b).

E1 case 14 checks the reason on `Settings.json`, `Workflows/w.js`, `ſkills/s/SKILL.md` and `w/.MCP.json` under `.claude/`, and passes. E4 fixtures 10, 12 and 15 print it.

**Evidence:** `devcontainer-config/cc-first-open.sh:267-268`; `test/cc-first-open.bats:244-245`; `P3FC/logs/bats-head.txt`

---

## Claim 8b: the same reason, for a non-ASCII path that spells no configuration name

**Location:** `devcontainer-config/cc-first-open.sh:268`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the reason the owner reads. Does not judge whether refusing such a path is the right design.

The first disjunct, `[[ "$p" == *[!\ -~]* ]]` (`:267`), refuses any path with a byte outside printable ASCII anywhere in it, and gives the same reason. E4 prints:
- `.claude/notes-é.md (another case or spelling of a configuration name: not modelled)` (fixture 5)
- `.claude/worktrees/w/docs/café.md (another case or spelling ...)` (fixture 3)
- `projé/.claude/hooks/l.sh (another case or spelling ...)` (fixture 6: an ASCII link below a non-ASCII parent directory)
- `.claude/a<TAB>b (...)` (fixture 7)

None of these spells a configuration name. The precise reason for this branch is "a non-ASCII name under .claude, which the check does not fold".

**Evidence:** `devcontainer-config/cc-first-open.sh:267-268`; `P3FC/logs/probe-C.txt` (fixtures 3, 5, 6, 7)

---

## Claim 9: "fo_screen WS: what the owner reads before acknowledging."

**Location:** `devcontainer-config/cc-first-open.sh:322`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the argument list. Does not cover the screen's content.

`:325` uses only `$1` (`echo "First-open check of $(fo_vis "$1")"`), and the body reads no `$2` (paraphrased — no quote available because this is a claim about the absence of `$2` across lines 323-340, which were read whole). The only caller, `:360`, passes `fo_screen "$1"`.

**Evidence:** `devcontainer-config/cc-first-open.sh:322-340`, `:360`

---

## Claim 10: "Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude)."

**Location:** `devcontainer-config/cc-first-open.sh:352`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the condition under which the line prints (`FO_NCONF` = 0, so every named kind is absent). Does not claim the list is exhaustive of what counts.

`:349-352`: the line prints when `FO_STATE` is on and `FO_DIGEST` is empty, and that happens only through `:314` (`FO_NCONF` = 0). Every kind it names increments `FO_NCONF` (Claim 2). E1 case 1 greps the exact line and passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:346-354`; `test/cc-first-open.bats:59-64`; `P3FC/logs/bats-head.txt`

---

## Claim 11: "links ... under `.claude/` stay acknowledgeable" (and the commit's "a case pins that")

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:15` (also commit ce4da075's R3 bullet; `docs/working/research-2026-12-09-first-open-host-tool.md:53`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers links that resolve inside the checkout to a regular file. Does not cover links that leave the checkout (refused by `fo_rec`, as before) or links to directories.

The segment test leaves an ASCII link alone. E1 case 4 (`ln -s check.sh "$WS/.claude/hooks/link.sh"`, then an acknowledgement) passes, and E4 fixture 1 gives `NBAD=0`. Qualifier: a link is refused when any part of its path is non-ASCII, even when the link's own name is ASCII. E4 fixture 6 (`projé/.claude/hooks/l.sh`) is refused with Claim 8b's reason. The precise version is "links with an ASCII path stay acknowledgeable".

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `:265-268`; `test/cc-first-open.bats:81-91`; `P3FC/logs/probe-C.txt` (fixtures 1, 6)

---

## Claim 12: "nested worktrees under `.claude/` stay acknowledgeable"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:15` (also commit ce4da075: "Links and worktrees under .claude stay acknowledgeable"; `docs/working/research-2026-12-09-first-open-host-tool.md:53`, scoped there to "the segment test does not")
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers worktree contents the walk takes. Does not establish how common such worktrees are in the owner's repos (the owner's own checkout passes: Claim 13). The research doc's narrower wording, that the segment test does not refuse them, is true.

A worktree whose files are all ASCII and exactly cased stays acknowledgeable (E4 fixture 2: exact skill, agent, settings and link under `.claude/worktrees/w/` give `NCONF=4 NBAD=0`). Two common contents make a nested worktree unacknowledgeable:
- **Any non-ASCII file name anywhere in the worktree.** This is new in this commit. The walk now takes `*/.claude/*[! -~]*` (`:233`), and the arm refuses it (`:267`). E4 fixture 3: `.claude/worktrees/w/docs/café.md` gives `NCONF=1 NBAD=1`. Before this commit, that file was not walked at all.
- **A `.devcontainer` directory.** This predates the commit. The walk keeps `-name .devcontainer` directories (`:234-235` `\( ! -type d -o -name .devcontainer \)`). Inside `.claude/`, the generic arm takes the directory before the `*/.devcontainer` arm, and `fo_rec` refuses it (`:190` `[ -f "$r" ] || { FO_BAD+=("$1 (not a regular file)"); return 1; }`). E6 fixture 3: `.claude/worktrees/w/.devcontainer (not a regular file)`.

Read unconditionally, the claim is false in both cases. The worktree half of the commit's sentence earns Incorrect rather than Mostly accurate because these are ordinary worktree contents, not edge spellings. The failure is closed: settings stay off.

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `:229-235`, `:265-268`, `:281`; `P3FC/logs/probe-C.txt` (fixtures 2, 3); `P3FC/logs/probe2-C.txt` (fixture 3)

---

## Claim 13: "the owner's checkout scans as before (34 counted, none refused)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:15` (also commit ce4da075; `docs/working/research-2026-12-09-first-open-host-tool.md:53`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers /workspace as of 2026-12-09T22:59Z with a read-only `fo_check`. Does not cover other repos of the owner, and the result changes as /workspace changes.

E3 gives `STATE=off NCONF=34 NBAD=0 NREC=34 ERR=` under LC_ALL=C and C.UTF-8 with ce4da075's tool, and the same with d5079cdb's tool ("as before"). /workspace has `.claude/worktrees/q125-cc-isolated-sandbox`, which the walk crosses.

**Evidence:** `P3FC/logs/ws-scan-C.txt`, `P3FC/logs/ws-scan-C.UTF-8.txt`, `P3FC/logs/ws-scan-old.txt`; `P3FC/scan.sh`

---

## Claim 14: A8 "Fixed (pass-2 fix): the reason names the slash rule (both allowlist reasons); decision 3 corrected"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:29`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers that both sites now name the slash rule, and the decision-3 text (Claim 22). Does not establish that the new wording is accurate for every input reaching `:81` (Claim 3b).

`:81` and `:114` both read `(not an in-checkout path with a slash, nor a reviewed interpreter running one)`. E1 cases 9 and 10 grep it and pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:81`, `:114`; `P3FC/logs/bats-head.txt`

---

## Claim 15: A9 "the owner's checkout has no such links"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers /workspace now. Does not cover the revisit trigger's future cases.

`/workspace/.claude/worktrees/*/node_modules` matches nothing, and E3 counts 34 records with none refused. The override-log row exists (`docs/reviews/override-log.md`, the 2026-12-09 A9 row added in ce4da075).

**Evidence:** `P3FC/logs/ws-scan-C.txt`; `docs/reviews/override-log.md` (rows added by ce4da075)

---

## Claim 16: A10 "Fixed (pass-2 fix)", covering "the header's settings-off list" and "`"${CLAUDE_PROJECT_DIR}"` quoted and braced together"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:31`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the seven sub-items. Does not re-verify pass 2's findings themselves.

Five sub-items are fixed: "seven ambers" (`research-2026-12-09…:40`), §9's `--trust-config` (`research-2026-12-04…:170`), the brief path (`:3`), the pre-mortem paragraph (`research-2026-12-09…:30`) and the "on" line (`:352`). Two are only partly fixed:
- The header list still omits linked instruction files and other files under `.claude` (Claim 2).
- The `fo_cmd` comment now excludes a form that is modelled (Claim 4b).

**Evidence:** `devcontainer-config/cc-first-open.sh:15-16`, `:89`; Claims 2, 4b, 21, 23, 26, 27

---

## Claim 17: A11 "a lone `.MCP.json` case; the mutant now fails" (and the commit's "kills the fall-through mutant")

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the mutant that deletes `FO_NCONF=$((FO_NCONF + 1));` from `:283`. Does not cover other mutants.

E5: with that increment deleted, only case 14 fails, at `test/cc-first-open.bats:242` (`printf 'x\n' > "$WS/.MCP.json"; launch; narrowed; ...`, from `narrowed`).

**Evidence:** `devcontainer-config/cc-first-open.sh:283`; `test/cc-first-open.bats:242`; `P3FC/logs/bats-mutant-fallthrough.txt`

---

## Claim 18: C13 "`.claude/Rules/r.md` is not listed"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a plain ASCII file. A link or a non-ASCII name there would be walked.

E6 fixture 5 gives `STATE=on NCONF=0`, with no INSTR line. `:232` walks rules with a case-sensitive `-path '*/.claude/rules/*'`.

**Evidence:** `devcontainer-config/cc-first-open.sh:232`; `P3FC/logs/probe2-C.txt` (fixture 5)

---

## Claim 19: C15 "Advisory names (`AGENTS.md`, `.gitattributes`, `.devcontainer`) inside a worktree under `.claude/` are counted as configuration by the earlier generic arm"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:55`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three named kinds. Does not cover whether the Won't-Fix reason ("fails closed") still weighs the same once the result is "unacknowledgeable" rather than "counted".

`AGENTS.md` and `.gitattributes` are counted and stay acknowledgeable (E6 fixtures 2 and 4: `NCONF=1 NBAD=0`). A `.devcontainer` directory is counted and also refused (E6 fixture 3: `BAD: .claude/worktrees/w/.devcontainer (not a regular file)`), because `fo_rec` (`:190`) rejects a directory. The precise row would say "counted; a `.devcontainer` directory also makes the checkout unacknowledgeable".

**Evidence:** `devcontainer-config/cc-first-open.sh:190`, `:234-235`, `:265-266`; `P3FC/logs/probe2-C.txt` (fixtures 2-4)

---

## Claim 20: "Six override-log rows; rubric rows R2, R3, A8-A12, C12-C16"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:14-55` (commit ce4da075 body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the rows exist. Does not re-adjudicate the declined findings.

`git diff d5079cdb ce4da075 -- docs/reviews/override-log.md` adds six `| 2026-12-09 | \`feat/first-open-host-tool\` |` rows, for A9, A12, C13, C14, C15 and C16. The rubric holds R2 (`:14`), R3 (`:15`), A8-A12 (`:29-33`) and C12-C16 (`:52-56`). The research doc's counts match: pass 1 has one red (R1), seven ambers (A1-A7) and eleven greens (C1-C11); pass 2 has two reds, five ambers and five greens.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:13-57`; `docs/reviews/override-log.md`

---

## Claim 21: "(read at c6a35023; since moved to `docs/working/briefs/closed/`)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the brief's current location. Does not cover its contents at c6a35023.

`docs/working/briefs/closed/2026-12-04-first-open-check-build.md` exists, and `docs/working/briefs/2026-12-04-first-open-check-build.md` does not (paraphrased — no quote available because this claim is about directory layout).

**Evidence:** `docs/working/briefs/closed/2026-12-04-first-open-check-build.md`

---

## Claim 22: Decision 3, "Relative paths that hold a slash (`tools/srv.js`, `./srv.js`) stay acknowledgeable for `.mcp.json` stdio servers ... a bare `node srv.js` is refused"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:115`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `.mcp.json` argv handling. Does not cover hooks, which need an anchor.

`fo_prog` (`:78-79`) accepts a first word or interpreter argument containing `/` that resolves in the checkout. E1 case 10 digests `node tools/srv.js` and refuses `node inspect tools/srv.js`. A bare `srv.js` fails `[[ "${2:-}" == */* ]]`. Rubric A1 (`:23`) is the cited pass-1 fix.

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`; `test/cc-first-open.bats:185-197`; `P3FC/logs/bats-head.txt`

---

## Claim 23: "the no-configuration and narrowed-launch cases; facc8648 adds no `--trust-config` case"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `git diff 22e0d3bb facc8648 -- test/cc-isolated-functions.bats`. Does not cover other test files.

The diff adds `@test "--list with only first-open acknowledgements ..."` and `@test "a launch on a checkout with an unacknowledged project hook starts claude narrowed"`, plus no-configuration assertions in an existing launch case (`grep -q '^devcontainer exec .* claude$'`). No added line mentions `trust`.

**Evidence:** `git diff 22e0d3bb facc8648 -- test/cc-isolated-functions.bats`

---

## Claim 24: "`test/cc-first-open.bats` (24 pass at 90b2e60d; 25 after the pass-1 fixes and after the final-pass fixes)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count at ce4da075. The 90b2e60d and pass-1 counts were not re-run.

E1: 25 cases, all `ok`, exit 0.

**Evidence:** `P3FC/logs/bats-head.txt`

---

## Claim 25: "800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers pr-prep step 1a's count against main at ce4da075, and the file sizes at d5079cdb. Does not cover counts against any other base.

Step 1a's command (`git diff --numstat main...HEAD -- ':(top)' ':(top,exclude)docs/' ...`) prints `397 0 devcontainer-config/cc-first-open.sh` and `403 0 test/cc-first-open.bats`, total 800. At d5079cdb, `wc -l` gives 396 and 404. The tool grew by 1 line in this commit (+11/-10), and the test file shrank by 1 (+12/-13).

**Evidence:** `workflows/pr-prep.md:86-91`; `git diff --numstat d5079cdb ce4da075`

---

## Claim 26: "no `docs/working/pre-mortem-*.md` for this branch; the one present belongs to another"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the files present now. Does not cover the step-1c rule's interpretation.

The only match is `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` (paraphrased — no quote available because this is a directory listing).

**Evidence:** `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`

---

## Claim 27: "One red, seven ambers, eleven greens" (pass 1); "Two reds, five ambers, five greens" (pass 2)

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:40`, `:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers row counts in the rubric. Does not cover whether each row was graded correctly.

Rubric: R1 / A1-A7 / C1-C11 for pass 1; R2-R3 / A8-A12 / C12-C16 for pass 2 (Claim 20).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:13-57`

---

## Claim 28: R2 paragraph, "Whether a given filesystem folds U+017F was not testable here; the fix fails closed either way"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the fail-closed property for the U+017F spellings tested. Does not establish filesystem folding behaviour.

E4 fixtures 10 and 11 (`.claude/ſkills/s/SKILL.md`, `.mcp.jſon`) give `STATE=off` with a refusal under both locales. The "on" outcome the finding described no longer occurs.

**Evidence:** `P3FC/logs/probe-C.txt`, `P3FC/logs/probe-C.UTF-8.txt` (fixtures 10, 11)

---

## Claim 29: "Failure-pattern entry: FP-210 ... Pass 2's R2 and R3 are the same pattern ... so no new entry"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that FP-210 exists and describes a configuration name matched in one case. The "same pattern" call is a judgement, read as plausible.

`docs/failure-patterns.md:352`: `- **FP-210** 2026-12-09 symptom:config-file-name-matched-case-sensitively-so-a-variant-such-as-.MCP.json-read-as-no-configuration...`.

**Evidence:** `docs/failure-patterns.md:352`

---

## Claim 30: "# a link under .claude stays acknowledgeable"

**Location:** `test/cc-first-open.bats:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the fixture's ASCII in-checkout link. Does not cover links under non-ASCII paths (Claim 11).

E1 case 4 records the acknowledgement and widens with the link present.

**Evidence:** `test/cc-first-open.bats:81-91`; `P3FC/logs/bats-head.txt`

---

## Claim 31: "# an exact name under a nested .claude is not a variant"

**Location:** `test/cc-first-open.bats:246`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `.claude/w/.claude/agents/a.md`. Does not cover the residual class of Claim 7.

E1 case 14 passes, and E4 fixture 2 gives `NBAD=0` for exact names in a nested `.claude`.

**Evidence:** `test/cc-first-open.bats:241-247`; `P3FC/logs/probe-C.txt` (fixture 2)

---

## Claim 32: "Case 14 fails against d5079cdb's tool; 25 cases pass."

**Location:** commit ce4da075 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers both halves. Does not imply that case 14 is the only case to fail on the old tool.

E2: case 14 fails at `:244` (`grep -q '.mcp.j.*on (matched by'`). Cases 1, 9 and 10 also fail there, on the changed message texts only. E1: 25/25 pass.

**Evidence:** `P3FC/logs/bats-old-tool.txt`, `P3FC/logs/bats-head.txt`

---

## Claim 33: "Size: 800 code lines against main"

**Location:** commit ce4da075 (message trailer)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Same as Claim 25.

See Claim 25: total 800.

**Evidence:** `workflows/pr-prep.md:86-91`

---

## Claim 34: "Two test lines were folded onto existing ones to stay at 800."

**Location:** commit ce4da075 (Notes)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two folds in the diff.

The diff at `test/cc-first-open.bats:186-196` folds `launch` / `narrowed` into `launch; narrowed`, and `launch` / `grep -q 'Cannot be acknowledged'` into one line.

**Evidence:** `test/cc-first-open.bats:189`, `:194`

---

## Claim 35: "Host-tool-tested: no — nothing sources or runs the tool yet"

**Location:** commit ce4da075 (trailer)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers non-doc files at ce4da075. Does not cover the second unit.

`rg -n 'cc-first-open' --glob '!docs/**' --glob '!test/cc-first-open.bats'` matches only the tool's own lines 1 and 315 (paraphrased — no quote available because this claim is about the absence of callers).

**Evidence:** `devcontainer-config/cc-first-open.sh:1`

---

## Claims Requiring Attention

### Incorrect
- **Claim 3b** (`devcontainer-config/cc-first-open.sh:81`): an anchored in-checkout path to a missing file or a directory is told it is "not an in-checkout path with a slash". It is one; the file is what is missing or not regular.
- **Claim 4b** (`devcontainer-config/cc-first-open.sh:89`): "not both quoted and braced" is false for a wholly quoted word: `"${CLAUDE_PROJECT_DIR}/x.sh"` is modelled and digested. Only `"${CLAUDE_PROJECT_DIR}"/…` is refused.
- **Claim 8b** (`devcontainer-config/cc-first-open.sh:267-268`): every non-ASCII path under `.claude` (`notes-é.md`, a worktree's `docs/café.md`, a link under `projé/.claude/`) is refused as "another case or spelling of a configuration name", which it is not.
- **Claim 12** (`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:15`, commit ce4da075's R3 bullet): nested worktrees under `.claude/` do not stay acknowledgeable when they hold any non-ASCII file name (new in this commit) or a `.devcontainer` directory (older).

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`devcontainer-config/cc-first-open.sh:15-16`): the list omits a linked instruction file anywhere (`:217`) and other files the generic arm counts under `.claude` (plain instruction or advisory files, non-ASCII names). This commit dropped the old "(plain instruction files do not count)".
- **Claim 7** (`devcontainer-config/cc-first-open.sh:267-268`; research `:53`): only the leftmost lowercase match is tested, so the residual is a class. `.claude/skills/a/.CLAUDE/Skills/x` passes too, not only the one path named.
- **Claim 11** (rubric `:15`, commit): links stay acknowledgeable only when their whole path is ASCII.
- **Claim 16** (rubric `:31`, A10): two of the seven sub-items are only partly fixed (Claims 2 and 4b).
- **Claim 19** (rubric `:55`, C15): a `.devcontainer` directory in a worktree under `.claude/` is refused, not just counted.

### Unverifiable
- None.

---

## Escalations

1. **The R2 fix's reach into nested worktrees (Claims 8b, 12).** The non-ASCII disjunct at `:267` and the walk clause at `:233` apply to every path under any `.claude/`, not only the first segment below it. A worktree under `.claude/` holding any non-ASCII file name, which is common in docs and i18n trees, is now walked and makes the checkout unacknowledgeable. Before this commit, that file was not walked at all. The intent block says links and nested worktrees "must stay acknowledgeable", and this is what four pass-2 critics warned against for R3's first shape. It fails closed, and the owner's own checkout passes (34 counted, none refused). Whether to narrow the clause (for example, to the segment right after `.claude/`, or to the gated names' letters) is a design call for the author or orchestrator, not a fact-check finding.
2. **Line budget.** Fixes to Claims 3b, 4b and 8b are text-only edits to existing lines. Claim 2's fix is a header edit. None needs to grow the 397-line tool.

---

## Goal-Alignment Note

The pass's goal was to fix R2 (Unicode-folded spellings left settings on) and R3 (case variants below an exact `.claude/` were acknowledgeable) without refusing links or nested worktrees. Both reds are closed in the direction that matters. Every R2 and R3 spelling probed now keeps settings off, under LC_ALL=C and C.UTF-8 and with invalid UTF-8 bytes. The fall-through mutant is killed, and the owner's checkout is unchanged (34 counted, none refused).

The documentation is where it drifts:
- The new reason texts (Claims 3b, 8b) and the `fo_cmd` comment (Claim 4b) state something false for inputs the code still reaches.
- The "links and worktrees stay acknowledgeable" promise (Claims 11, 12) holds only for ASCII paths without a `.devcontainer` directory.

None of these opens a path to settings being on unread. They mislead the owner reading a refusal, or a reviewer reading the model.
