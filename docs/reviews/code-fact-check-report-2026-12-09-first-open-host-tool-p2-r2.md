Commit: d5079cdb

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (claude-workflows)
**Scope:** branch feat/first-open-host-tool vs main at d5079cdb, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/working/research-2026-12-04-first-open-check-build.md §9 and the parts it relies on, docs/working/research-2026-12-09-first-open-host-tool.md, docs/failure-patterns.md FP-210) plus the commit messages of `git log refs/heads/main..HEAD --no-merges`
**Checked:** 2026-12-09
**Replication:** replicate 2 of k=3 (final confirming pass)
**Total claims checked:** 22
**Summary:** 14 verified, 3 mostly accurate, 2 stale, 3 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, no entries under `## Patterns`): no claim below matches a logged pattern. None of the Incorrect verdicts is a fabricated symbol, API or option (two are miscounts or mislabelled test contents, one an over-general behavioural claim), so the log is not updated (and the brief forbids touching tracked files other than this report).

Execution logs (all under `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/fc2/`):
- `bats-cc-first-open.log`: `timeout 600 bats test/cc-first-open.bats`, cwd the worktree, 2026-12-09T22:31:54Z, exit 0, 25/25 ok.
- `bats-head-tests-vs-90b2e60d-tool.log`: HEAD's `test/cc-first-open.bats` and `devcontainer-config/` (archived from HEAD) with `cc-first-open.sh` replaced by 90b2e60d's, cwd `fc2/old`, `timeout 600 bats test/cc-first-open.bats`, exit 1: not ok 9, 10, 12, 14, 25; the rest ok.
- `bats-4d48214a.log`: tree at 4d48214a (archived), cwd `fc2/c4d`, `timeout 600 bats test/cc-first-open.bats`, exit 1: 24 not ok, 23 of them on `fo_launch: command not found`, case 2 on the `FO_CLAUDE` assertion.
- `probe1.out` (script `probe1.bash`, helper `probe-lib.bash`), cwd `fc2/p1`, `timeout 120 bash probe1.bash ...`, 2026-12-09T22:35:02Z, exit 0: case-variant, link, FIFO, `$CLAUDE_PROJECT_DIR`-spelling and interpreter-argument fixtures through `fo_launch`.
- `probe2.out` (script `probe2.bash`), cwd `fc2/p2`, 2026-12-09T22:37:04Z, exit 0: A2 caps on imports and `.gitmodules`, one slow last record, an ordinary exact-case checkout.
- `lint-and-confine.log`: `scripts/hermeticity-lint --root .` (exit 0, 140 files) and `scripts/confine-tests.sh --probe` (exit 3), cwd the worktree, 2026-12-09T22:36:31Z.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every reference to `cc-first-open`, `fo_launch`, `fo_trust` and `FO_CLAUDE` outside `docs/` in the worktree (launcher, install.sh, cc-verify.sh, hooks, tests other than the tool's own); does not establish what the second unit will wire (Claim 14).
**Legibility-target:** for-orchestrator-synthesis

`rg -n 'cc-first-open|fo_launch|fo_trust|FO_CLAUDE' --glob '!docs/**' .`, minus the tool and `test/cc-first-open.bats`, returns nothing (paraphrased — no quote available because the claim covers absence of code: zero grep hits). So `cc-isolated.sh` neither sources the tool nor lists it in `host_tool_files()`, and `install.sh`'s PAYLOAD does not name it. The only file that sources it is its own test, `test/cc-first-open.bats:27-28`: `# shellcheck source=../devcontainer-config/cc-first-open.sh` / `source "$CONFIG_SRC/cc-first-open.sh"`.

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `test/cc-first-open.bats:3-4`, `test/cc-first-open.bats:24-28`

---

## Claim 2: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined." / "Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5, research-2026-12-04-first-open-check-build.md." / "(decision log row 71)"

**Location:** `devcontainer-config/cc-first-open.sh:4-6`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the two helpers are defined, that the tool calls nothing else from outside, and that the cited docs, section and log row exist; does not establish that the design docs' content matches the tool.
**Legibility-target:** for-author

`devcontainer-config/cc-exit-scan.sh:1069-1071`: `scan_vis() {` / `LC_ALL=C tr -c '[:print:]\n' '?'`; `devcontainer-config/cc-isolated.sh:85-87`: `projects_dir() {` / `echo "$(config_dir)/projects"`. The tool calls `scan_vis` in `fo_vis` and `fo_screen`, and `projects_dir` in `fo_record_path` and `fo_trust`. Both docs exist under `docs/working/`; the 12-03 doc has `## 5. The check, as one unit` at line 67; `docs/decisions/log.md` row 71 is "Host-only tools are their own trust category". The header's description of the second unit, "installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing", matches facc8648's wiring (Claim 14).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069-1071`, `devcontainer-config/cc-isolated.sh:85-87`, `docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67`, `docs/decisions/log.md` row 71

---

## Claim 3: "Settings are on when the checkout holds no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude (plain instruction files do not count)"

**Location:** `devcontainer-config/cc-first-open.sh:14-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `FO_NCONF` increment (`fo_scan`'s non-regular branch, settings arm, `.claude` arm, fall-through arm, and `fo_linked`) against the header's list; does not establish the acknowledged-digest half of the sentence (covered by bats cases 4 and 6).
**Legibility-target:** for-author

The increments are: `devcontainer-config/cc-first-open.sh:252-253` `if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then` / `FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue` (any walked name); `:258` settings/.mcp.json; `:266` the skills/agents/commands/workflows/`.claude` arm; `:282` the fall-through `*) FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (matched by the walk, not modelled: another case of a configuration name?)")`; and `:216-217` `fo_linked` (`[ -L "$FO_WS/$1" ] || return 0` / `FO_NCONF=$((FO_NCONF + 1))`) for every instruction file, wherever it sits. The list therefore omits three things that also turn settings off, all on the fail-closed side: a non-regular file of any walked name (probe1: a FIFO `.envrc` gives `.envrc (not a regular file)`, `NCONF=1`, OFF), a linked instruction file outside `.claude` (probe1: root `CLAUDE.md` linked to an in-checkout file gives `NCONF=1`, OFF, acknowledgeable; covered by "plain instruction files do not count" only by implication), and a case variant reaching the fall-through arm (probe1: `.CLAUDE/settings.json`). The precise version: "...or link under .claude, linked instruction file, walked path that is not a regular file, or configuration name in another case".

**Evidence:** `devcontainer-config/cc-first-open.sh:213-218`, `devcontainer-config/cc-first-open.sh:248-284`, `devcontainer-config/cc-first-open.sh:313`, `fc2/probe1.out`

---

## Claim 4: "FO_MAX_READ ... # size of any checkout file the check reads"

**Location:** `devcontainer-config/cc-first-open.sh:25`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every read of checkout content: walked files (checked before the `case`), records and named scripts (`fo_rec`), and the screen's `jq .` of settings files already checked; does not establish behaviour under a file that grows between the `stat` and the read (TOCTOU).
**Legibility-target:** for-author

Walked files: `devcontainer-config/cc-first-open.sh:254-255` `elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then` / `FO_ERR="$p is larger than FO_MAX_READ ($FO_MAX_READ)"; break; fi`, before any arm reads the file (jq, front matter awk, grep). Records and named scripts: `:191` `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR=...; return 1; }` before `sha256sum`. `@` imports are named, never read (`:273-275`); FO_INSTALL is only tested with `-e` (`:289`). Bats case 15 ("a matched file over FO_MAX_READ is never read whole") passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `devcontainer-config/cc-first-open.sh:248-291`, `test/cc-first-open.bats:250-255`, `fc2/bats-cc-first-open.log`

---

## Claim 5: "seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)" and "fo_due || true  # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:26-27`, `devcontainer-config/cc-first-open.sh:291`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both walks' `timeout`, the `fo_due` call per walked file, per jq record and per named script, and the final call; does not establish that a single in-progress read (one grep or sha256sum on a large file) is interrupted — the deadline is checked between reads, as the comment says.
**Legibility-target:** for-author

Walks: `:229` `timeout "$FO_TIMEOUT" find . -maxdepth ...` and `:238` `timeout "$FO_TIMEOUT" find . -mindepth ...`. Reads: `:247` `FO_END=$((SECONDS + FO_TIMEOUT))`, then `:250` `! fo_due || break` per file, `:166` `! fo_due || break; case "$k" in` per record in `fo_jq`, `:286` `for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done`, and `:291` the final `fo_due || true`. `fo_screen` (`:322-338`) calls no `fo_due`. Executed: bats cases 12 and 13 pass (the last-file overrun and the slow named script), and probe2 ran a single slow record as the last one with no named scripts: `STATE=off ERR=reading the matched files took longer than FO_TIMEOUT (1s)`, which only the final call can produce.

**Evidence:** `devcontainer-config/cc-first-open.sh:221-292`, `devcontainer-config/cc-first-open.sh:165-180`, `test/cc-first-open.bats:217-241`, `fc2/probe2.out`, `fc2/bats-cc-first-open.log`

---

## Claim 6: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none)."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_prog`'s two accepting branches and both callers (`fo_cmd`, `fo_jq`'s ARGV arm); does not establish that the A1 change preserved every shape the old code acknowledged correctly (see Claim 13: a bare root script of an `.mcp.json` server is now refused).
**Legibility-target:** for-author

`devcontainer-config/cc-first-open.sh:78-79`: `if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :` / `elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :`, else FO_BAD (excerpt ends :79; enclosing `fo_prog` continues to :86 — read). Probe1: `.mcp.json` `node inspect x.js`-shape (bats case 10's `node inspect tools/srv.js`) and `node srv.js` both land in "Cannot be acknowledged ... (not an in-checkout file, nor a reviewed interpreter running one)"; `node ./srv.js` gives `-> srv.js`, acknowledgeable.

**Evidence:** `devcontainer-config/cc-first-open.sh:72-86`, `test/cc-first-open.bats:185-199`, `fc2/probe1.out`

---

## Claim 7: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare) and plain or wholly double-quoted words are modelled"

**Location:** `devcontainer-config/cc-first-open.sh:89-90`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three substitutions and the per-word check in `fo_cmd`; does not establish how Claude Code itself expands these spellings.
**Legibility-target:** for-author

`devcontainer-config/cc-first-open.sh:97`: `c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"`, then `:102` strips a wholly double-quoted word. Probe1: `"$CLAUDE_PROJECT_DIR"/x.sh`, `${CLAUDE_PROJECT_DIR}/x.sh`, `$CLAUDE_PROJECT_DIR/x.sh` and `"$CLAUDE_PROJECT_DIR/x.sh"` all resolve `-> x.sh`. The combined quoted-and-braced spelling `"${CLAUDE_PROJECT_DIR}"/x.sh` is not modelled: the braced replacement leaves `"@R"/x.sh`, a word with quoting inside it, and probe1 prints `(shell syntax the check does not model)`. Fail-closed; the precise version names the three spellings as "quoted ("$CLAUDE_PROJECT_DIR"), braced (${CLAUDE_PROJECT_DIR}) or bare, not quoted and braced together".

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`, `fc2/probe1.out`

---

## Claim 8: "Claude Code runs these in the session's current directory ... only a script anchored at the project root resolves to the file digested." with the `t=` condition (a relative path, or an interpreter's script, gets the anchoring reason; the rest the allowlist reason)

**Location:** `devcontainer-config/cc-first-open.sh:109-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which reason each unanchored command gets; does not establish Claude Code's hook working directory (taken from the 12-04 doc's decision 3, not re-probed), and the "interpreter's script" is whatever word follows the interpreter, so `node inspect x.js` gets the anchoring reason for `inspect`.
**Legibility-target:** for-author

`:111` `t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"` and `:113` `if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* && ( "$t" == */* || "$t" != "${out[0]}" ) ]]; then` the anchoring reason, else (`:114`) the allowlist reason. Bats case 9 passes (`python3 run.py`, `./run.py`, `bash scripts/../run.py` get the anchoring reason; `/usr/local/bin/tool`, `node -e 1`, a URL, `run.py`, `npx some-tool`, `echo hi`, `npx ./x.js` the allowlist one). Probe1: `node inspect x.js` and `bash x.sh` as hooks get "a relative path follows the session's current directory".

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`, `test/cc-first-open.bats:162-183`, `fc2/probe1.out`

---

## Claim 9: R1 fix, the walk half: "the walk matches configuration names in any case" (`-ipath`/`-iname`), and an ordinary exact-case checkout behaves as before

**Location:** `devcontainer-config/cc-first-open.sh:229-235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the settings, skills, agents, commands, workflows, `.claude` link and `.mcp.json` predicates; does not cover instruction names (`-path '*/.claude/rules/*'`, `-path '*/.claude/CLAUDE.md'`, `-name CLAUDE.md`, `AGENTS.md`), which stay case-sensitive by design, so `.claude/Rules/r.md` or `claude.md` is neither listed nor counted (probe1: settings on, NCONF=0).
**Legibility-target:** for-orchestrator-synthesis

`:230-233`: `-ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*'` ... `-o \( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \)` ... `-o -iname .mcp.json`; the prune is `\( -name .git ! -ipath '*/.claude/*' \)`. An exact-case checkout: probe2 (skill, `CLAUDE.md`, `docs/claude-notes.md`, `.mcp.json`) gives `NCONF=2 BAD=0`; the full suite passes 25/25.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `fc2/probe2.out`, `fc2/probe1.out`, `fc2/bats-cc-first-open.log`

---

## Claim 10: R1 fix, the outcome half: "a variant (.MCP.json, Settings.json, a .Claude directory) counts as configuration and cannot be acknowledged, and the walk's fall-through arm counts too" (d33c68a1); "a variant counts as configuration and cannot be acknowledged; the walk's fall-through arm counts too, so it can no longer leave settings on" (research doc)

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:42`; commit d33c68a1 message (R1 bullet)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every case variant a path can take under the walk: the three named examples (correct) and a variant in the sub-directory component under an exact-case `.claude/` (counted but acknowledgeable); does not establish whether Claude Code on a case-insensitive filesystem loads such a variant (R1's own premise, inferred in d33c68a1's Notes).
**Legibility-target:** for-orchestrator-synthesis

The three examples hold (probe1 and bats case 14: `.MCP.json` and `.Claude/...` reach the fall-through arm; `.claude/Settings.json` and `.claude/settings.JSON` hit `:267` `if [[ "/${p,,}" =~ /\.claude/settings(\.local)?\.json$ ]]; then FO_BAD+=("$p (another case of a settings file name: not modelled)")`). The general claim does not: a variant in the sub-directory name under an exact `.claude/` is matched by `-ipath`, then by the case-sensitive `*/.claude/*` glob of the `:265` arm, so it is counted and digested but goes to `FO_BAD` only on the settings regex or front matter. Probe1: `.claude/Workflows/w.js` gives `NCONF=1 BAD=0 RUN=0` and an `--trust-config` line, so it is acknowledgeable, and it is printed in no group, because the workflow listing is case-sensitive: `:268` `elif [[ "/$p" == */.claude/workflows/* ]]; then FO_RUN+=("workflow script, runs when workflows are on: $p")`. Same for `.claude/SKILLS/s/SKILL.md` (acknowledgeable, though its front matter and `!`\`` lines are still checked). Under R1's premise (a case-insensitive filesystem that loads the variant), the owner acknowledges a digest that holds a workflow script the screen never showed, the class of gap R1 closed for `.MCP.json`.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `devcontainer-config/cc-first-open.sh:265-271`, `test/cc-first-open.bats:243-248`, `fc2/probe1.out`

---

## Claim 11: Message texts "another case of a settings file name: not modelled" and "matched by the walk, not modelled: another case of a configuration name?" against when each is printed

**Location:** `devcontainer-config/cc-first-open.sh:267`, `devcontainer-config/cc-first-open.sh:282`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which paths reach each message; does not establish that every path reaching the fall-through arm is a case variant beyond those enumerable from the find expression (no exact-case walked name reaches it, by reading the arms).
**Legibility-target:** for-author

The first prints only for a path under an exact `.claude/` whose lower-cased name ends `/.claude/settings(.local)?.json` and that missed the case-sensitive first arm `:257` `*/.claude/settings.json|*/.claude/settings.local.json|*/.mcp.json)`, i.e. a case variant of the file name (probe1: `.claude/settings.JSON`). The second prints for walked paths no arm matches; every exact-case name in the find expression has its own arm, so what reaches it is a variant such as `.MCP.json` or `.CLAUDE/settings.json` (probe1, bats case 14). Neither printed for the exact-case checkout in probe2 (`BAD=0`).

**Evidence:** `devcontainer-config/cc-first-open.sh:256-284`, `test/cc-first-open.bats:243-248`, `fc2/probe1.out`, `fc2/probe2.out`

---

## Claim 12: A2 caps: "at most FO_SHOW matches per file are kept, each cut to 500 bytes"

**Location:** `devcontainer-config/cc-first-open.sh:275`, `devcontainer-config/cc-first-open.sh:277`, `devcontainer-config/cc-first-open.sh:279`; `docs/working/research-2026-12-09-first-open-host-tool.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three per-match loops (imports, `.gitattributes`, `.gitmodules`/`.lfsconfig`); does not establish that grep's own read of the file is bounded (it is, by FO_MAX_READ, Claim 4), and the 500 bytes are the match, before the group's prefix and suffix are added.
**Legibility-target:** for-author

`:275` `grep -oE ... | head -n "$FO_SHOW" | cut -c1-500`; `:277` and `:279` `grep -m "$FO_SHOW" ... | cut -c1-500`. Bats case 25 passes (24 FO_INSTR entries for 2 files + 2 + 20 imports; 20 FO_HIDE; one entry ≤ 520). Probe2: 30 imports of 702 bytes and 30 `url =` lines of ~930 bytes give 21 entries each (file + 20), longest 555 (10-byte prefix + 500 + 45-byte suffix) and 502 (2-byte indent + 500).

**Evidence:** `devcontainer-config/cc-first-open.sh:272-280`, `test/cc-first-open.bats:385-404`, `fc2/probe2.out`

---

## Claim 13: "Relative paths stay acknowledgeable for `.mcp.json` stdio servers, which start once from the project root."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:115`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an interpreter-run `.mcp.json` server script that is a bare root file name; does not establish whether any real checkout uses that shape.
**Legibility-target:** for-author

True when written and at 90b2e60d (`[ $# -ge 2 ] && fo_target "$root" "$2"`, `git diff 90b2e60d d33c68a1`). The A1 fix now requires a slash: `devcontainer-config/cc-first-open.sh:79` `[[ "${2:-}" == */* ]]`. Probe1: `{command: "node", args: ["srv.js"]}` with `srv.js` at the root is "Cannot be acknowledged", although the server starts from the project root and the old code resolved it to the file that runs; `./srv.js` and `tools/srv.js` stay acknowledgeable. So "relative paths" now means "relative paths with a slash". Fail-closed, and it is the shape the A1 fix chose; the doc sentence (and bats case 10's name, which still passes) should say so.

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`, `fc2/probe1.out`, `git diff 90b2e60d d33c68a1 -- devcontainer-config/cc-first-open.sh`

---

## Claim 14: §9 "What the second unit wires (all at facc8648, `git diff 22e0d3bb facc8648 -- <path>`)", item by item, including "cc-isolated.sh (+19 / -8)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-173`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cc-isolated.sh, install.sh, hook, cc-verify.bats, install-host.bats, guide and cc-first-open.bats items and the count; the `test/cc-isolated-functions.bats` item's "`--trust-config` cases" is split out as Claim 15.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh` prints `19	8`. The diff adds `echo "cc-first-open.sh"` to `host_tool_files()`, `cc-first-open.sh` to both `verify_host_tools` calls (`--list` and the top-level check), `source "$CC_ISOLATED_DIR/cc-first-open.sh"` after `cc-exit-scan.sh`, `--trust-config DIGEST [WS]` in usage, parsing (`action="trust"; fo_digest="$2"`) and dispatch (`fo_trust "$ws" "$pid" "$fo_digest" || trc=$?`), `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` before `devcontainer up`, `claude "${FO_CLAUDE[@]}"`, "refusing to launch, probe, register or acknowledge", and `compgen -G "$pd/*.profile"`. install.sh: PAYLOAD gains `cc-first-open.sh`; hook: `host_tools` regex and header list; cc-verify.bats: the self-check `cp`; install-host.bats: the payload list; guide: the "Project settings: the first-open check" section and the refusal row naming the three tools. "from main at b716675e": `git merge-base refs/heads/main 4d48214a` is b716675e.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:159-174`, `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh test/cc-verify.bats test/install-host.bats guides/cc-isolated-usage.md`

---

## Claim 15: "Tests: `test/cc-isolated-functions.bats` (stub file in setup, the host list pins, `--list` output, `--trust-config` cases)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:170`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what facc8648 adds to `test/cc-isolated-functions.bats`; does not establish whether the second unit should add `--trust-config` cases.
**Legibility-target:** for-orchestrator-synthesis

`git diff 22e0d3bb facc8648 -- test/cc-isolated-functions.bats | rg 'trust|fo_'` returns nothing (paraphrased — no quote available because the claim covers absence of code: zero grep hits), and `git grep -- '--trust-config' facc8648 -- test/` hits only `test/cc-first-open.bats`. The cases facc8648 adds there are a `--list` case (`@test "--list with only first-open acknowledgements in projects/ reports no projects, cleanly"`), a no-configuration assertion inside an existing launch case (`grep -q '^devcontainer exec .* claude$' "$DC_LOG"`) and `@test "a launch on a checkout with an unacknowledged project hook starts claude narrowed"`. So the launcher's `--trust-config` parsing and dispatch have no test at facc8648; a second unit that ports the list as written would believe they do. The precise version: "launch cases (no flag without configuration; narrowed with an unacknowledged hook)".

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:170`, `git diff 22e0d3bb facc8648 -- test/cc-isolated-functions.bats`

---

## Claim 16: §9 "Inert on main" paragraph: tests "source cc-isolated.sh for scan_vis and projects_dir, then the tool itself, the order the wiring will use; the cases are otherwise as at facc8648, except the device-link case's bash -c, which sources the tool too"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:161`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 4d48214a→90b2e60d's test diff and facc8648's source order; later case changes are attributed by the paragraph itself to the 12-09 doc.
**Legibility-target:** for-author

`git diff 4d48214a 90b2e60d -- test/cc-first-open.bats` changes only the header comment, adds `source "$CONFIG_SRC/cc-first-open.sh"` after the `cc-isolated.sh` source in setup, and adds `&& source "$1/cc-first-open.sh"` in the device-link case's `bash -c`. facc8648's `cc-isolated.sh` sources `cc-exit-scan.sh` then `cc-first-open.sh` after defining `projects_dir`, the same order.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:161`, `test/cc-first-open.bats:24-28`, `git diff 4d48214a 90b2e60d -- test/cc-first-open.bats`

---

## Claim 17: "all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tree at 4d48214a run in isolation; does not establish anything about other suites at that commit.
**Legibility-target:** for-author

`fc2/bats-4d48214a.log`: 24 `not ok`, 23 lines `fo_launch: command not found`, and `not ok 2 FO_CLAUDE starts narrowed once the tool is sourced, before any launch` failing on `` `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]' failed ``.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:13`, `fc2/bats-4d48214a.log`

---

## Claim 18: Verification and Size lines: "`scripts/confine-tests.sh --probe` exit 3"; "hermeticity-lint ... (passes, 140 files)"; "24 pass at 90b2e60d; 25 after the pass-1 fixes"; "791 changed code lines against main at 90b2e60d (`cc-first-open.sh` 399, `test/cc-first-open.bats` 392); 800 after the pass-1 fixes (396 and 404)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24-26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts as of HEAD d5079cdb and the named commits; the lint count is as of this run.
**Legibility-target:** for-author

pr-prep step 1a's command (`git diff --numstat refs/heads/main...<c> -- ':(top)' ':(top,exclude)docs/' ...`) prints 791 at 90b2e60d and 800 at d33c68a1 and HEAD; line counts are 399/392 at 90b2e60d and 396/404 at HEAD; `@test` counts 24 and 25; the suite passes 25/25 at HEAD. `lint-and-confine.log`: `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` exit 0; `confine-tests.sh --probe` exit 3. The 12-09 doc's "At facc8648 ... the tool (398 lines), its tests (388)" also holds (`git diff --numstat 22e0d3bb facc8648`: 398, 388).

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:11`, `docs/working/research-2026-12-09-first-open-host-tool.md:24-26`, `fc2/lint-and-confine.log`, `fc2/bats-cc-first-open.log`

---

## Claim 19: "Pass 1 ... One red, six ambers, eleven greens"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:40`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row counts of the pass-1 rubric; the per-row list that follows (R1, A1-A7, C1, ten override rows, FP-210) is verified in Claim 20.
**Legibility-target:** for-author

`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md` has one R row, seven A rows (`| A1 |` through `| A7 |` under `## 🟡 Must Address`) and eleven C rows under `## 🟢 Consider`. The doc's own bullet list names all seven ambers (A1, A2, A3, A4, A5, A6, A7). "six ambers" should be "seven ambers".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:17-45`, `docs/working/research-2026-12-09-first-open-host-tool.md:40-48`

---

## Claim 20: Pass-1 list, "Declined findings: ten override-log rows dated 2026-12-09", "the old branch's 13 rows", "Main has not touched hooks/live-verify-gate.sh since 22e0d3bb", "`test/hooks/live-verify-gate.bats:396` pins", and FP-210

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:11-14`, `docs/working/research-2026-12-09-first-open-host-tool.md:42-50`; `docs/failure-patterns.md:352`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named row, test, count and entry exists and says what is claimed; R1's outcome is verdicted separately (Claim 10).
**Legibility-target:** for-author

`docs/reviews/override-log.md` has 13 lines naming `feat/first-open-check` and 10 dated 2026-12-09 naming `feat/first-open-host-tool`; `git log 22e0d3bb..refs/heads/main -- hooks/live-verify-gate.sh` is empty; `test/hooks/live-verify-gate.bats:396` is `@test "the hook's host_tools regex names exactly host_tool_files, no more" {`. FP-210 reads `cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-12-09-first-open-host-tool.md`; both tokens are in the file's vocabulary tables (`| 17 | `guard-misses-subject` |`, `| 25 | `fail-closed` |`). The pass-1 bullets for A1, A2, C1, A6, A3-A5, A7 match the rubric rows.

**Evidence:** `docs/reviews/override-log.md`, `test/hooks/live-verify-gate.bats:396`, `docs/failure-patterns.md:61`, `docs/failure-patterns.md:88`, `docs/failure-patterns.md:352`

---

## Claim 21: "Each fix has a case that fails against 90b2e60d's tool; 25 cases pass." (d33c68a1) / "Each fix has a test that fails on 90b2e60d's tool ... the timing cases 12 and 13 are load-sensitive there" (research doc); "Size: 800 code lines against main" (d33c68a1, eb704fa3)

**Location:** commit d33c68a1 message; commit eb704fa3 message; `docs/working/research-2026-12-09-first-open-host-tool.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five behavioural fixes (R1, A1, A2, A6, C1) against HEAD's tests run on 90b2e60d's tool; the comment-only fixes (A3, A4, A7) have no test by nature; case 13's timing was not re-run under load.
**Legibility-target:** for-orchestrator-synthesis

`fc2/bats-head-tests-vs-90b2e60d-tool.log`: `not ok 9` (A6), `not ok 10` (A1), `not ok 12` (C1), `not ok 14` (R1), `not ok 25` (A2); all other cases ok. At HEAD, 25/25 pass. The size count is 800 at d33c68a1 and at eb704fa3/HEAD (Claim 18).

**Evidence:** `fc2/bats-head-tests-vs-90b2e60d-tool.log`, `fc2/bats-cc-first-open.log`

---

## Claim 22: Present-tense caller comments: "Each step checked: the launcher calls this left of `||`, where errexit is off." / "fo_launch WS PID: called by the launch action before the container starts" / "FO_CLAUDE is read by cc-isolated.sh"

**Location:** `devcontainer-config/cc-first-open.sh:389`, `devcontainer-config/cc-first-open.sh:341`, `devcontainer-config/cc-first-open.sh:344`
**Type:** Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the callers on this branch and at facc8648; does not re-raise rubric A5 (acknowledged, §9 lists re-checking these comments), and does not establish that the second unit will keep the facc8648 call shapes.
**Legibility-target:** for-orchestrator-synthesis

On this branch nothing calls `fo_trust` or `fo_launch` or reads `FO_CLAUDE` (Claim 1). At facc8648 all three held: `fo_trust "$ws" "$pid" "$fo_digest" || trc=$?` (left of `||`, under `set -euo pipefail`), `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` before `devcontainer up`, and `claude "${FO_CLAUDE[@]}"`. The step-by-step checks in `fo_trust` itself are real: `:390-391` `if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp ...)" && printf ... > "$tmp" && mv -f -- "$tmp" "$rec"; }; then` and bats case 18 passes. The header's "NOT YET WIRED" qualifies these comments; already acknowledged as A5, no new evidence.

**Evidence:** `devcontainer-config/cc-first-open.sh:341-345`, `devcontainer-config/cc-first-open.sh:370-396`, `git show facc8648:devcontainer-config/cc-isolated.sh` (lines 887, 927)

---

## Claims Requiring Attention

### Incorrect
- **Claim 10** (`docs/working/research-2026-12-09-first-open-host-tool.md:42`, commit d33c68a1): "a variant ... cannot be acknowledged" fails for a sub-directory variant under an exact `.claude/`: `.claude/Workflows/w.js` is counted and digested but acknowledgeable and printed in no group (`cc-first-open.sh:265-271`, the workflows glob is case-sensitive). Either narrow the claim to the three named shapes, or route such paths to FO_BAD (for example, a lower-cased compare against the `.claude/<subdir>/` names), which would grow the tool past ~396 lines.
- **Claim 15** (`docs/working/research-2026-12-04-first-open-check-build.md:170`): facc8648 adds no `--trust-config` cases to `test/cc-isolated-functions.bats`. It adds a `--list` case and two launch cases, so the launcher's `--trust-config` parsing and dispatch are untested.
- **Claim 19** (`docs/working/research-2026-12-09-first-open-host-tool.md:40`): "six ambers": the pass-1 rubric has seven (A1-A7).

### Stale
- **Claim 13** (`docs/working/research-2026-12-04-first-open-check-build.md:115`): after A1, an `.mcp.json` server's relative script must hold a slash; `node srv.js` (root file) is now refused, although the old code resolved it correctly.
- **Claim 22** (`devcontainer-config/cc-first-open.sh:341`, `:344`, `:389`): the caller comments describe facc8648's wiring, not this branch (A5, acknowledged).

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-first-open.sh:14-16`): the list of what turns settings off omits non-regular walked files of any name, linked instruction files outside `.claude`, and case variants (all fail-closed).
- **Claim 7** (`devcontainer-config/cc-first-open.sh:89`): "quoted, braced or bare": the quoted-and-braced spelling `"${CLAUDE_PROJECT_DIR}"` is refused as shell syntax (fail-closed).

### Unverifiable
- none

## Escalations

1. **R1's fix is incomplete for sub-directory case variants (Claim 10).** Under R1's own premise (a case-insensitive filesystem loads a variant), `.claude/Workflows/x.js` would run as a workflow while the owner's screen lists it nowhere, and the digest the owner acknowledges includes it. The same mechanism lets `.claude/Skills|Agents|Commands/...` variants be acknowledged, though their front matter and shell lines are still checked. A fix would grow the tool, which is at the ~400-line cap, and the unit, which is at the ~800 limit.
2. **No launcher-level `--trust-config` test exists at facc8648 (Claim 15).** The second unit's brief should not inherit §9's claim that one does.
3. Doc-only corrections: Claims 13, 19 (and 3, 7 if the author tightens comments).

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved at the output path below, structured per the code-fact-check skill, with `Commit: d5079cdb` as its first line.
- Answered: yes. All ten named claim areas were checked (22 claims), executed where the subject runs (bats at HEAD, HEAD's tests against 90b2e60d's tool, the 4d48214a tree, probes 1-2, lint, confine probe, size count).
- Out of scope: the copied docs/reviews records (context only); §1-§8 of the 2026-12-04 doc except the parts §9 and Claim 13 rely on; the "probed on Claude Code 2.1.336" header sentence (old-branch probe, not re-runnable here); override-log C3-C11/A5 not re-raised.
- Escalate: Claim 10 (an R1 gap for `.claude/Workflows/` case variants: digested, acknowledgeable, unlisted) and Claim 15 (no `--trust-config` launcher test at facc8648, against §9's list).
- Decisions I made: I rated Claim 22 Stale rather than Incorrect because the header's "NOT YET WIRED" qualifies it and A5 already acknowledged it. I rated Claim 13 Stale, not Incorrect, because the new refusal fails closed. I left the hallucination log unchanged because no Incorrect is a fabricated symbol and the brief bars edits to tracked files.
