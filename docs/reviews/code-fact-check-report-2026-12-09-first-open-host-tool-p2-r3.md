Commit: d5079cdb

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (branch feat/first-open-host-tool)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at d5079cdb (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/failure-patterns.md, docs/working/research-2026-12-04-first-open-check-build.md, docs/working/research-2026-12-09-first-open-host-tool.md), plus the commit messages of `git log refs/heads/main..HEAD --no-merges`
**Checked:** 2026-12-09
**Replication:** k=3, replicate 3 (final confirming pass)
**Total claims checked:** 30
**Summary:** 20 verified, 7 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable

Execution logs (all under `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/fc3/`, called `$FC3` below):

| Log | Command | cwd | Exit | Time (UTC) |
|---|---|---|---|---|
| `$FC3/bats-first-open.txt` | `timeout 300 bats test/cc-first-open.bats` | worktree | 0 (25/25 ok) | 2026-12-09T22:31:49Z |
| `$FC3/bats-head-tests-vs-90b2e60d-tool.txt` | same, HEAD's tests against `git show 90b2e60d:devcontainer-config/cc-first-open.sh` (rest of devcontainer-config from HEAD) | `$FC3/old90` | 1 (not ok 9, 10, 12, 14, 25) | 2026-12-09T22:34:15Z |
| `$FC3/bats-mutant-no-fallthrough-count.txt` | same, HEAD's tool with `FO_NCONF=$((FO_NCONF + 1)); ` removed from the fall-through arm (`:282`) | `$FC3/mut` | 0 (25/25 ok) | 2026-12-09T22:36:10Z |
| `$FC3/probe-mutant-mcponly.txt` | `timeout 30 bash run.txt $FC3/mut/devcontainer-config/cc-first-open.sh mcponly` | `$FC3/probe` | 0 | ~2026-12-09T22:36:15Z |
| `$FC3/probes.txt` | `timeout 400 bash $FC3/probe/all.txt` (cases of `$FC3/probe/run.txt`, OLD = 90b2e60d tool, NEW = HEAD tool) | `$FC3/probe` | 0 | 2026-12-09T22:35:42Z |
| `$FC3/probe-workspace-old-vs-new.txt` | `timeout 200 bash repo.txt <tool> /workspace` for OLD then NEW (read-only `fo_check` of the owner's main checkout, record dir in scratch) | `$FC3/probe` | 0, 0 | 2026-12-09T22:36:59Z |
| `$FC3/bats-4d48214a.txt` | `timeout 300 bats test/cc-first-open.bats` on `git archive 4d48214a devcontainer-config test/cc-first-open.bats` | `$FC3/t4d` | 1 (24 not ok) | 2026-12-09T22:37:36Z |
| `$FC3/hermeticity-lint.txt` | `timeout 120 scripts/hermeticity-lint --root .` | worktree | 0 | 2026-12-09T22:37:46Z |

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`): no claim below invents a symbol. Claim 23's miscount resembles the logged count patterns ("All 85 tests ... but the suites hold 97", first seen in that log), a count taken from memory instead of the source.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every tracked file outside docs/ and the tool's own tests at HEAD (cc-isolated.sh, install.sh's PAYLOAD, cc-verify.sh, hooks/, scripts/, other tests). It does not establish what an installed host copy outside the repo does.

`git grep -n 'first-open\|first_open\|fo_launch\|FO_CLAUDE' -- ':!docs' ':!test/cc-first-open.bats' ':!devcontainer-config/cc-first-open.sh'` returns one unrelated hit, `test/questions-doc.bats:30:### Q-001 · first-open-thing`. main's launcher sources only the scan: `devcontainer-config/cc-isolated.sh:749-750` `# shellcheck source=cc-exit-scan.sh` / `source "$CC_ISOLATED_DIR/cc-exit-scan.sh"`. The only thing that sources the tool is the test setup, `test/cc-first-open.bats:27-28` `source "$CONFIG_SRC/cc-first-open.sh"`.

**Evidence:** `devcontainer-config/cc-isolated.sh:742-750`; `test/cc-first-open.bats:21-28`

---

## Claim 2: "Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5, research-2026-12-04-first-open-check-build.md."

**Location:** `devcontainer-config/cc-first-open.sh:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that both files exist under docs/working/ and that the first has a §5. It does not establish that §5 still matches the code.

Both files exist. `docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67` reads `## 5. The check, as one unit`. Commit eb704fa3 replaced the fragment `-12-04-first-open-check-build.md` that d33c68a1 had left (d33c68a1's diff: `+# Design: docs/working/research-2026-12-03-foreign-repo-first-open-check.md §5, -12-04-first-open-check-build.md.`).

**Evidence:** `docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67`; `git show eb704fa3`

---

## Claim 3: "Settings are on when the checkout holds no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude (plain instruction files do not count)"

**Location:** `devcontainer-config/cc-first-open.sh:14-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers every `FO_NCONF` increment in `fo_scan` (`:253`, `:258`, `:266`, `:282`) and in `fo_linked` (`:217`), plus `fo_check`'s `FO_NCONF = 0 → on` (`:313`). It does not establish which of these files Claude Code itself loads.

Settings are on only when `FO_NCONF` is 0 (`:313` `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi`). The listed kinds do count (`:258`, `:266`). Three other things also count, and the header names none of them:
- **Any matched path that is not a regular file**, whatever its name: `:252-253` `if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then FO_NCONF=$((FO_NCONF + 1))`. Probe `fifo`: a FIFO named `.gitattributes` gives `NCONF=1 STATE=off` and `.gitattributes (not a regular file)`.
- **A plain instruction file under `.claude/` other than `.claude/CLAUDE.md` and `rules/`.** The `*/.claude/*` arm (`:265`) comes before the `*/AGENTS.md` arm (`:272`). Probe `otheragents`: `.claude/foo/AGENTS.md` with plain text gives `NCONF=1 STATE=off` and a digest. A nested worktree's `CLAUDE.md`, `AGENTS.md` or `.gitattributes` under `.claude/worktrees/` is counted the same way (probe `wtgitattr`, `NCONF=1`).
- **A linked instruction file anywhere, not only under `.claude`.** `fo_linked` (`:216-217`) counts it. Probe `rootlink`: a root `AGENTS.md` symlink gives `NCONF=1`. "Plain instruction files do not count" covers this by implication.

All three fail closed, so the mechanism and the conclusion stand. The precise version would add "or a non-regular file at any walked name, or any file the walk matches under .claude". The rubric's A4 asked for non-regular files to be named, and they still are not.

**Evidence:** `devcontainer-config/cc-first-open.sh:216-217`, `:250-282`, `:313`; `$FC3/probes.txt` (cases fifo, otheragents, wtgitattr, rootlink)

---

## Claim 4: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every function defined in cc-isolated.sh, cc-exit-scan.sh and cc-gitdir.sh that the tool names. It does not cover external binaries (jq, find, sha256sum, timeout, awk).

Grepping the tool for each function defined in those three files matches only `projects_dir` and `scan_vis`. `scan_vis` is at `devcontainer-config/cc-exit-scan.sh:1069` and `projects_dir` at `devcontainer-config/cc-isolated.sh:85` (`echo "$(config_dir)/projects"`). `fo_vis` calls the first (`:47` `printf '%s\n' "$s" | scan_vis`), and `fo_record_path`/`fo_trust` call the second (`:305`, `:390`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069-1071`; `devcontainer-config/cc-isolated.sh:85-87`

---

## Claim 5: "FO_MAX_READ ... # size of any checkout file the check reads"

**Location:** `devcontainer-config/cc-first-open.sh:25`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two read paths, the per-matched-file check before any arm reads it and `fo_rec` for every digested file (named scripts included). Settings files are bounded more tightly by FO_MAX_BYTES before jq reads them. It does not cover the advisory install list, which only tests existence (`:289` `[ -e "$FO_WS/$p" ]`), or TOCTOU growth between the stat and the read.

`:254-255` `elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then FO_ERR="$p is larger than FO_MAX_READ ($FO_MAX_READ)"; break; fi` runs before the case arms that grep, awk or jq a matched file. `fo_rec` checks the resolved target before hashing it: `:191` `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR=...; return 1; }`. Case 15 ("a matched file over FO_MAX_READ is never read whole") passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `:248-256`; `$FC3/bats-first-open.txt` (ok 15)

---

## Claim 6: "FO_TIMEOUT ... seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:26-27`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both `find` walks under `timeout`, the single deadline `FO_END` and its three check sites, and `fo_screen`'s unchecked jq print. It does not claim that one slow read is interrupted (a check runs between reads, not during one), and `-le` lets the deadline run to FO_TIMEOUT plus up to 1 s.

Both walks run under `timeout "$FO_TIMEOUT"` (`:229` and `:238`). `:247` sets `FO_END=$((SECONDS + FO_TIMEOUT))`. `fo_due` is checked per matched file (`:250` `! fo_due || break`), per jq record (`:166` `! fo_due || break; case "$k" in`) and per named script (`:286` `for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done`). `fo_screen` (`:321-339`) never calls `fo_due`. Cases 12 and 13 pass, and case 12 fails against 90b2e60d's tool.

**Evidence:** `devcontainer-config/cc-first-open.sh:221`, `:224-292`, `:321-339`; `$FC3/bats-first-open.txt` (ok 12, 13); `$FC3/bats-head-tests-vs-90b2e60d-tool.txt` (not ok 12)

---

## Claim 7: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none)."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `fo_prog` (`:76-86`) for its two accepting branches and the `node inspect` shape. It does not establish that refusing slash-less scripts is free: `node server.js` in .mcp.json, which 90b2e60d acknowledged with the correct root file, is now refused (see Claim 19).

`:78-79`:
```bash
  if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :
  elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :
```
Everything else is appended to FO_BAD (`:81`). Case 10's `node inspect tools/srv.js` line asserts `(not an in-checkout file` and fails on 90b2e60d's tool. Probe `mcpnoslash`: OLD `node server.js  -> server.js`, NEW `(not an in-checkout file, nor a reviewed interpreter running one)`. Probe `mcpslash` (`./server.js`) is acknowledged by both.

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`; `$FC3/probes.txt`; `$FC3/bats-head-tests-vs-90b2e60d-tool.txt` (not ok 10)

---

## Claim 8a: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare) ... are modelled"

**Location:** `devcontainer-config/cc-first-open.sh:89`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the three substitutions at `:97` for six spellings. It does not cover every quoting combination: the quoted-and-braced form followed by more of the word is refused.

`:97` `c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"`. Probe `cmds` acknowledges `"$CLAUDE_PROJECT_DIR"/h/a.sh`, `"$CLAUDE_PROJECT_DIR/h/a.sh"`, `"${CLAUDE_PROJECT_DIR}/h/a.sh"`, `$CLAUDE_PROJECT_DIR/h/a.sh` and `${CLAUDE_PROJECT_DIR}/h/a.sh`. It refuses `"${CLAUDE_PROJECT_DIR}"/h/a.sh` as `(shell syntax the check does not model)`, because the braced replacement leaves `"@R"/h/a.sh`, a word quoted only in part. The behaviour is the same at 90b2e60d and fails closed. The precise version: "quoted, braced, or both inside one wholly quoted word".

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`; `$FC3/probes.txt` (cmds)

---

## Claim 8b: "A literal @ is refused before @R stands in for the variable ... and so is a first word holding =, which the shell runs as an assignment."

**Location:** `devcontainer-config/cc-first-open.sh:91-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `fo_cmd`'s `@` and leading-assignment refusals. It does not cover .mcp.json argv, which has its own `$`/`@` refusal at `:175`.

`:96` `if [[ "$c" == *@* ]]; then FO_BAD+=(... (an @ the check does not model)); return 0; fi` runs before the substitution at `:97`. `:100` `if [[ "${w[0]:-}" == *=* ]]; then FO_BAD+=(... (a leading assignment)); return 0; fi`. Case 19 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:94-101`; `$FC3/bats-first-open.txt` (ok 19)

---

## Claim 9: Anchoring reason: "only a script anchored at the project root resolves to the file digested", and the `t=` condition: a relative path, or an interpreter's script, gets the anchoring reason, and the rest get the allowlist reason

**Location:** `devcontainer-config/cc-first-open.sh:109-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which reason is printed for the shapes in case 9 and probe `cmds`. It does not cover the degenerate `bash bash`, which gets the allowlist reason because `t` equals `out[0]` as a string. Claude Code's cwd behaviour is taken from the research doc, not run.

`:111` `t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"`. `:113` prints the anchoring reason only when `[[ -n "$t" && "$t" != [-/@]* && "$t" != *://* && ( "$t" == */* || "$t" != "${out[0]}" ) ]]`. Probe `cmds` on NEW: `python3 run.py` gets the anchoring reason, while `run.py`, `node` and `bash bash` get the allowlist reason. Case 9 covers `npx some-tool`, `echo hi`, `npx ./x.js`, `node -e 1` and `run.py` with the allowlist reason, and `python3 run.py`, `./run.py` and `bash scripts/../run.py` with the anchoring reason. It passes, and it fails on 90b2e60d.

**Evidence:** `devcontainer-config/cc-first-open.sh:107-116`; `$FC3/probes.txt`; `$FC3/bats-first-open.txt` (ok 9); `$FC3/bats-head-tests-vs-90b2e60d-tool.txt` (not ok 9)

---

## Claim 10: R1 walk: configuration names matched in any case (`-ipath`/`-iname`), and an ordinary exact-case checkout behaves as before

**Location:** `devcontainer-config/cc-first-open.sh:229-235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the walk expression and an exact-case comparison of OLD and NEW on the owner's main checkout (34 configuration files). It does not cover rules or CLAUDE.md under `.claude`, which are still matched case-sensitively (`-path`), or whether Claude Code loads any case variant (inferred, per d33c68a1's Notes).

The diff from 90b2e60d turns `-path`/`-name` into `-ipath`/`-iname` for settings, settings.local, skills, agents, commands, workflows, `.claude` links and `.mcp.json`, and for the `.git` prune guard (`:229` `\( -name .git ! -ipath '*/.claude/*' \) -prune`). Rules and `.claude/CLAUDE.md` keep `-path` (`:232`). A read-only `fo_check` of `/workspace` with each tool gives identical results: `NCONF=34 STATE=off DIGEST=45d3a6dd... NBAD=0 NREC=34 NINSTR=69 NHIDE=31 NGIT=30`. Probe `plain` (exact-case AGENTS.md, .gitattributes, rules) stays `on` in both.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`; `$FC3/probe-workspace-old-vs-new.txt`; `$FC3/probes.txt` (plain)

---

## Claim 11: "another case of a settings file name: not modelled"

**Location:** `devcontainer-config/cc-first-open.sh:267`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers when this text is printed: a case variant of `settings(.local).json` whose path reaches the `*/.claude/*` arm, meaning its `.claude` part is spelled exactly. It does not cover `.Claude/settings.json`, which falls through to `:282` (Claim 12).

The exact names are taken first, by the arm at `:257`. Inside the `.claude/` arm, `:267` `if [[ "/${p,,}" =~ /\.claude/settings(\.local)?\.json$ ]]; then FO_BAD+=("$p (another case of a settings file name: not modelled)")`. Case 14 asserts `.claude/Settings.json (another case of a settings file name`.

**Evidence:** `devcontainer-config/cc-first-open.sh:257-271`; `test/cc-first-open.bats:249-251`

---

## Claim 12: "matched by the walk, not modelled: another case of a configuration name?" (and the fall-through arm counts as configuration)

**Location:** `devcontainer-config/cc-first-open.sh:282`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which paths reach the arm: only case variants of names outside `*/.claude/*` (`.MCP.json`, `.Claude/...`, `.CLAUDE/...`). Every exact-case walk pattern has its own arm. It does not cover test pinning of the `FO_NCONF` increment (Claim 27).

`:282` `*) FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (matched by the walk, not modelled: another case of a configuration name?)") ;;`. Probes `mcponly` and `claudevardir` give NEW `NCONF=1 STATE=off` with this line, against OLD `STATE=on`. Every exact-case pattern in `:230-234` has an arm at `:257-281`, so no ordinary name reaches the fall-through (paraphrased — no quote available because this is a pattern-by-arm comparison across 13 lines).

**Evidence:** `devcontainer-config/cc-first-open.sh:229-282`; `$FC3/probes.txt` (mcponly, claudevardir)

---

## Claim 13: A2: "at most FO_SHOW matches per file are kept, each cut to 500 bytes"

**Location:** `devcontainer-config/cc-first-open.sh:274-279`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what is kept for imports, .gitattributes and .gitmodules/.lfsconfig. It does not claim that grep reads less: `grep -o | head` and `grep -m` still read up to the FO_MAX_READ-bounded file.

`:275` `grep -oE '...' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500`; `:277` `grep -m "$FO_SHOW" -E '...' ... | cut -c1-500`; `:279` `grep -m "$FO_SHOW" -iE '^[[:space:]]*url[[:space:]]*=' ... | cut -c1-500`. GNU `cut -c` counts bytes. Case 25 asserts `${#FO_INSTR[@]} -eq 24` (2 files + 2 + 20 imports), `${#FO_HIDE[@]} -eq 20` and `${#FO_HIDE[0]} -le 520`. It passes, and it fails on 90b2e60d.

**Evidence:** `devcontainer-config/cc-first-open.sh:272-279`; `test/cc-first-open.bats:401-403`; `$FC3/bats-head-tests-vs-90b2e60d-tool.txt` (not ok 25)

---

## Claim 14: "fo_due || true  # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:291`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the final call sets FO_ERR when `SECONDS > FO_END` after the last loop, and that `fo_check` then keeps settings off (`:312` `[ -z "$FO_ERR" ] || return 0`). It does not cover overruns in `fo_screen`.

`fo_due` (`:221`) sets FO_ERR once past FO_END. Case 12's second half ("the only file: a final check sees the overrun") passes at HEAD and fails on 90b2e60d's tool, which ended `fo_scan` with `return 0`.

**Evidence:** `devcontainer-config/cc-first-open.sh:221`, `:286-292`, `:309-319`; `$FC3/bats-head-tests-vs-90b2e60d-tool.txt` (not ok 12)

---

## Claim 15: Present-tense caller comments: `fo_launch` "called by the launch action before the container starts"; "FO_CLAUDE is read by cc-isolated.sh"; `fo_trust` "the launcher calls this left of `||`"

**Location:** `devcontainer-config/cc-first-open.sh:341`, `:344`, `:389`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the comments against main's launcher and facc8648's wiring. It does not establish what the second unit will build.

On main nothing calls these (Claim 1). At facc8648 every one of them holds: `cc-isolated.sh:927` `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"`, `:1018` `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}" || rc=$?` and `:887` `fo_trust "$ws" "$pid" "$fo_digest" || trc=$?`. The header's "NOT YET WIRED" (`:3`) qualifies them. This was acknowledged as rubric A5, and §9's last bullet lists re-checking them, so this is not a new finding.

**Evidence:** `git show facc8648:devcontainer-config/cc-isolated.sh` lines 887, 927, 1018; `docs/working/research-2026-12-04-first-open-check-build.md:173`

---

## Claim 16: "Each step checked: ... where errexit is off."

**Location:** `devcontainer-config/cc-first-open.sh:389`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four write steps of `fo_trust` and the call shape left of `||`. It does not cover the earlier `fo_check` call inside `fo_trust`, whose own failures report through FO_ERR.

`:390-392`:
```bash
  if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp "$(projects_dir)/.first-open.XXXXXX")" \
         && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then
    [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write $(fo_vis "$rec"). Nothing recorded." >&2; return 1
```
(excerpt ends :392; enclosing fo_trust continues to :396 — read). Case 18 calls `fo_trust ... || trc=$?` on a read-only projects dir. It gets 1, `ERROR: could not write` and no record, and it passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:372-396`; `$FC3/bats-first-open.txt` (ok 18)

---

## Claim 17: FP-210 "config-file-name-matched-case-sensitively-so-a-variant-such-as-.MCP.json-read-as-no-configuration-and-settings-went-on ... cause:guard-misses-subject fix:fail-closed"

**Location:** `docs/failure-patterns.md:352`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the symptom on 90b2e60d's tool and that the categories exist in the file's taxonomy. It does not establish "a case-insensitive filesystem loads it" (inferred, not run, per d33c68a1's Notes).

Probe `mcponly` OLD: `Project settings: on (no settings file, .mcp.json, skill, subagent, command or workflow).` `guard-misses-subject` and `fail-closed` are taxonomy rows (`docs/failure-patterns.md:61`, `:88`). The ref, `docs/working/research-2026-12-09-first-open-host-tool.md`, exists.

**Evidence:** `docs/failure-patterns.md:61`, `:88`, `:352`; `$FC3/probes.txt` (mcponly OLD)

---

## Claim 18: "Brief: `docs/working/briefs/2026-12-04-first-open-check-build.md` (read at c6a35023)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:3`
**Type:** Reference / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the path resolves at HEAD. It does not establish that the brief's content changed.

The path does not exist at HEAD. `git ls-tree -r main --name-only` lists `docs/working/briefs/closed/2026-12-04-first-open-check-build.md`, moved by main's 499292ae4 ("Q-435 [3] closes the first-open brief"). It existed at facc8648. The fix is `briefs/closed/`.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:3`; `git log --all -- docs/working/briefs/2026-12-04-first-open-check-build.md`

---

## Claim 19: "Relative paths stay acknowledgeable for `.mcp.json` stdio servers, which start once from the project root."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers .mcp.json command and argv through `fo_prog` after this unit's A1 fix. It does not cover hooks, which stay anchored-only.

Since A1 (`cc-first-open.sh:79` `[[ "${2:-}" == */* ]]`), a relative script stays acknowledgeable only when it holds a slash. Probe `mcpnoslash`: `{command:"node", args:["server.js"]}` was acknowledged by 90b2e60d with the right root file (`-> server.js`) and is now refused. `./server.js` is still acknowledged (`mcpslash`). The precise version: "relative paths with a slash". The change fails closed, but it refuses a shape the old code resolved correctly, and that cost is not stated anywhere on the branch.

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`; `$FC3/probes.txt` (mcpnoslash, mcpslash)

---

## Claim 20: §9 "What the second unit wires", item by item, including "`devcontainer-config/cc-isolated.sh` (+19 / -8)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-174`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each bullet against `git diff 22e0d3bb facc8648` (22e0d3bb is `git merge-base main facc8648`). It does not establish that the diff still applies cleanly to main.

`git diff --numstat 22e0d3bb facc8648` gives `19 8 cc-isolated.sh`, `1 1 install.sh`, `3 3 hooks/live-verify-gate.sh`, `45 7 test/cc-isolated-functions.bats`, `1 1 test/cc-verify.bats`, `1 1 test/install-host.bats` and `90 5 guides/cc-isolated-usage.md`. The cc-isolated.sh diff holds every listed item: `echo "cc-first-open.sh"` in `host_tool_files`, both `verify_host_tools` calls, `source "$CC_ISOLATED_DIR/cc-first-open.sh"` after the scan, `--trust-config` usage, parse and dispatch, `fo_launch` before up, `"${FO_CLAUDE[@]}"` on the exec, `refusing to launch, probe, register or acknowledge` and `compgen -G "$pd/*.profile"`. `git log 22e0d3bb..main -- hooks/live-verify-gate.sh` is empty. `test/hooks/live-verify-gate.bats:396` is the pin test named in the 12-09 doc.

**Evidence:** `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh`; `test/hooks/live-verify-gate.bats:396`

---

## Claim 21: "the cases are otherwise as at facc8648, except the device-link case's `bash -c`, which sources the tool too"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:161`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 4d48214a→90b2e60d test diff, which is header comment, setup and the bash -c line. Later cases are listed in the 12-09 doc.

`git diff 4d48214a 90b2e60d -- test/cc-first-open.bats` changes only the header comment, adds `source "$CONFIG_SRC/cc-first-open.sh"` in setup, and changes the line `timeout 20 bash -c 'source "$1/cc-isolated.sh" && source "$1/cc-first-open.sh" && fo_launch ...'`. `git diff --stat facc8648 4d48214a` on the tool, the tests and this doc is empty.

**Evidence:** `git diff 4d48214a 90b2e60d -- test/cc-first-open.bats`

---

## Claim 22: "all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`)"; "the old branch's 13 rows"; tool 398, tests 388 at facc8648

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:12-14`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 4d48214a's tests run against main's launcher, as copied in that commit. It does not cover a run with the timing cases under load.

`$FC3/bats-4d48214a.txt` shows 24 `not ok` and 23 `fo_launch: command not found` lines. `not ok 2` failed on `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]`. `wc -l` at facc8648 gives 398 and 388. 4d48214a adds 13 `|` rows to `docs/reviews/override-log.md`.

**Evidence:** `$FC3/bats-4d48214a.txt`; `git diff 4d48214a^ 4d48214a -- docs/reviews/override-log.md`

---

## Claim 23: "One red, six ambers, eleven greens"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:40`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the row count in the pass-1 rubric. It does not touch the findings' content.

`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md` has one R row (R1), **seven** A rows (A1-A7, `:21-27`) and eleven C rows (C1-C11). The doc's own bullets name all seven ambers (A1, A2, A6, "A3, A4, A7", A5). It should say "seven ambers".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:11-45`

---

## Claim 24: "Suites: `test/cc-first-open.bats` (24 pass at 90b2e60d; 25 after the pass-1 fixes)"; "Size: 791 ... (399, 392); 800 after the pass-1 fixes (396 and 404)"; hermeticity-lint "passes, 140 files"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24-26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts at HEAD and 90b2e60d via `wc -l`/numstat and the lint run. It does not cover the neighbour suites, which this pass did not run.

`git diff --numstat main...90b2e60d` gives 399 and 392 (791 in all). At HEAD it gives 396 and 404 (800). bats at HEAD: 25 ok. Lint: `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `$FC3/bats-first-open.txt`; `$FC3/hermeticity-lint.txt`

---

## Claim 25: Pre-mortem fallback and Size paragraphs: "the plan-time pre-mortem of bypass families exists: §4"; "named at 786 lines in the question (§8)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:28-34`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the cited sections exist and say this. It does not judge whether skipping a rerun is right.

`research-2026-12-04...md:72` `## 4. Pre-mortem: bypass families (CLAUDE.md rule for enforcement-file plans)`; `:145` "the host tool and its tests (786 lines) as a lower unit". No `docs/working/pre-mortem-*first-open*` file exists; `ls docs/working | grep pre-mortem` shows only `pre-mortem-dev-cycle-owner-facing-fixes.md`.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:72`, `:145`

---

## Claim 26: R1 as described: "The walk now matches those names in any case; a variant counts as configuration and cannot be acknowledged" (also d33c68a1: "a variant (.MCP.json, Settings.json, a .Claude directory) counts as configuration and cannot be acknowledged")

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:42`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers variants of a subdirectory name below an exactly spelled `.claude/` (Skills, Agents, Commands, Workflows). The three variants d33c68a1 names do behave as claimed (Claims 11, 12). It does not establish that Claude Code loads any variant.

These variants are counted and digested, but they **can be acknowledged**. They reach the `*/.claude/*` arm (`:265-271`), where only a settings-name variant (`:267`), front matter or a `` !` `` line adds a BAD entry. Probe `skillvar` (`.claude/Skills/s/SKILL.md`, plain front matter) gives `NCONF=1 STATE=off NBAD=0` and prints `cc-isolated --trust-config <digest>`. Probe `wfvar` (`.claude/Workflows/x.js`) gives the same, **and the screen lists nothing**. The workflow test `:268` `elif [[ "/$p" == */.claude/workflows/* ]]` is case-sensitive, so the file is never shown under "Runs as a command", and the owner acknowledges a digest whose screen names no workflow. The research doc's general "a variant ... cannot be acknowledged" is false for these. d33c68a1's narrower list is accurate. This is related to declined C8 (the screen does not name every digested file), but C8 concerned skills without a shell line, not a workflow script left unlisted because of case.

**Evidence:** `devcontainer-config/cc-first-open.sh:265-271`; `$FC3/probes.txt` (skillvar, wfvar)

---

## Claim 27: "Each fix has a test that fails on 90b2e60d's tool" (also d33c68a1: "Each fix has a case that fails against 90b2e60d's tool; 25 cases pass")

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each fix ID (R1, A1, A2, A6, C1) against 90b2e60d's tool, and one mutation of R1's fall-through count. It does not cover other sub-parts by mutation.

True per fix ID. HEAD's tests against 90b2e60d's tool fail 14 (R1), 10 (A1), 25 (A2), 9 (A6) and 12 (C1), and 25 pass at HEAD. But R1's load-bearing piece, "the walk's fall-through arm counts too" (`:282` `FO_NCONF=$((FO_NCONF + 1))`), is pinned by no test. With that increment removed, all 25 cases still pass (`$FC3/bats-mutant-no-fallthrough-count.txt`). The same mutant turns a checkout holding only `.MCP.json` or `.CLAUDE/agents/a.md` back to `Project settings: on` (`$FC3/probe-mutant-mcponly.txt`, `NCONF=0 STATE=on NBAD=1`). Case 14 passes on the mutant because its `.claude/Settings.json` already counts in the `.claude/` arm. The precise version would say each fix ID has a failing case, but the fall-through count, the part that closes R1 for a `.MCP.json`-only checkout, has none.

**Evidence:** `test/cc-first-open.bats:247-252`; `$FC3/bats-head-tests-vs-90b2e60d-tool.txt`; `$FC3/bats-mutant-no-fallthrough-count.txt`; `$FC3/probe-mutant-mcponly.txt`

---

## Claim 28: Header of the tests: "not yet wired: tests source cc-isolated.sh (scan_vis, projects_dir), then the tool ... each of those is a PATH shim that records the call, and teardown fails the test if any shim ran"

**Location:** `test/cc-first-open.bats:3-7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers setup and teardown. It does not cover binaries that are not shimmed (jq, find).

`:19-23` writes shims for `git npm python3 claude curl gh wget devcontainer` that append to `called` and `exit 97`. `:36` `[ -z "$called" ] || { echo "the check ran a project-side tool: $called"; return 1; }`. `:25-28` sources cc-isolated.sh, then the tool.

**Evidence:** `test/cc-first-open.bats:13-37`

---

## Claim 29: Commit 90b2e60d: "the 24 cases are otherwise unchanged and pass"; "The tool's header says it is not yet wired (399 lines)"

**Location:** commit 90b2e60d message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commit's test diff and line count. Commit messages are history and are not editable.

399 is right (`git show 90b2e60d:devcontainer-config/cc-first-open.sh | wc -l`). "Otherwise unchanged" leaves out the device-link case's `bash -c` line, which also changed (Claim 21). The research doc was corrected for this (rubric A7), and the commit message stays as written.

**Evidence:** `git diff 4d48214a 90b2e60d -- test/cc-first-open.bats`

---

## Claim 30: Commits 4d48214a ("files copied unchanged"; 13 override rows "appended after main's newer rows"), d33c68a1 and eb704fa3 ("Size: 800 code lines against main"), eb704fa3 ("The pass-1 fix shortened the second research doc's name to a fragment that is not a path")

**Location:** commit messages 4d48214a, d33c68a1, eb704fa3
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file diffs and line counts at each commit. It does not re-derive pr-prep's code-line counting rule beyond tool + tests.

`git diff --stat facc8648 4d48214a` on the copied files is empty. The override-log diff adds 13 rows. `wc -l` is 396 + 404 = 800 at both d33c68a1 and eb704fa3, since eb704fa3 changes one comment line. d33c68a1 shows `-12-04-first-open-check-build.md` in the Design line.

**Evidence:** `git show eb704fa3`; `git show d33c68a1 -- devcontainer-config/cc-first-open.sh`

---

## Claims Requiring Attention

### Incorrect
- **Claim 23** (`docs/working/research-2026-12-09-first-open-host-tool.md:40`): says "six ambers", but the pass-1 rubric has seven (A1-A7). Change it to "seven ambers".
- **Claim 26** (`docs/working/research-2026-12-09-first-open-host-tool.md:42`): says "a variant ... cannot be acknowledged", but `.claude/Skills/...` and `.claude/Workflows/...` (variants below an exactly spelled `.claude/`) are counted, digested and acknowledgeable, and a `Workflows` variant is never listed on the screen. Either narrow the claim to d33c68a1's three examples or make these variants unacknowledgeable too.

### Stale
- **Claim 18** (`docs/working/research-2026-12-04-first-open-check-build.md:3`): the brief moved to `docs/working/briefs/closed/` on main (499292ae4).

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-first-open.sh:14-16`): the header omits that a non-regular file at any walked name (a FIFO `.gitattributes`, say) and a plain instruction file elsewhere under `.claude/` (`.claude/worktrees/*/CLAUDE.md`) also keep settings off.
- **Claim 8a** (`devcontainer-config/cc-first-open.sh:89`): `"${CLAUDE_PROJECT_DIR}"/x` (quoted and braced, then a suffix) is refused as shell syntax. This fails closed.
- **Claim 15** (`devcontainer-config/cc-first-open.sh:341`, `:344`, `:389`): the present-tense caller comments are true only of facc8648's wiring. This was acknowledged as A5 and is on §9's list.
- **Claim 19** (`docs/working/research-2026-12-04-first-open-check-build.md:115`): relative .mcp.json scripts stay acknowledgeable only with a slash. `node server.js` is now refused, though 90b2e60d acknowledged it correctly.
- **Claim 27** (`docs/working/research-2026-12-09-first-open-host-tool.md:47`, d33c68a1): R1's fall-through `FO_NCONF` increment has no failing test. A mutant without it passes 25/25 and turns a `.MCP.json`-only checkout back on.
- **Claim 29** (commit 90b2e60d): "otherwise unchanged" leaves out the device-link `bash -c` line.

### Unverifiable
- none

## Escalations

1. **Test gap on R1's closing step (Claim 27).** Removing `FO_NCONF=$((FO_NCONF + 1));` from the fall-through arm (`cc-first-open.sh:282`) leaves all 25 cases green, while a checkout holding only `.MCP.json` (or only `.CLAUDE/...`) returns to `Project settings: on`. That is the exact R1 failure. Case 14 cannot see it because its `.claude/Settings.json` counts in another arm. One assertion would pin it, for example a checkout holding only `.MCP.json` that asserts `narrowed`, at a cost of about 1-2 test lines against the ~800 limit.
2. **Case variants below an exactly spelled `.claude/` (Claim 26).** `.claude/Workflows/x.js` (and Skills, Agents, Commands) are acknowledgeable, and a Workflows variant is not shown as a workflow on the screen. If Claude Code on a case-insensitive filesystem loads it (R1's own inferred premise), the owner acknowledges a workflow script the screen never named. A fix that matches `${p,,}` in the `:268` workflow test, or refuses any variant below `.claude/`, would be about 1 line in the tool.
3. Count, path and narrowing corrections for the author: Claims 18, 19 and 23. Claim 19's behaviour change (`node server.js` refused) is new evidence beyond A1's record, and its cost is not stated anywhere.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved at the output path below, structured per the code-fact-check skill, with `Commit: d5079cdb` as its first line.
- Answered: yes. All ten named areas were checked in 30 claims, executed where they run: bats at HEAD, HEAD's tests against 90b2e60d's tool and against 4d48214a, a fall-through-count mutant, OLD/NEW probes, a read-only scan of /workspace with both tools, and the lint.
- Out of scope: the copied docs/reviews records (context only); §1-§8 of the 2026-12-04 doc beyond what §9 and the 12-09 doc cite; the neighbour suites (cc-isolated-functions and the others), which this unit does not change; anything Claude Code itself does with case variants.
- Escalate: Escalations 1 and 2 above (a test gap on R1's closing step, and acknowledgeable case variants below `.claude/`). The Incorrect count and Stale path are for-author.
- Decisions I made: probe fixtures avoided writing settings files, hook files and CLAUDE.md, because the session's write guard blocks those names, so the `fo_cmd` cases call the function directly and the linked-instruction case uses AGENTS.md; I rated Claim 26 Incorrect, not Mostly accurate, because a reader would believe every case variant is refused; the hallucination log was not updated because no claim invents a symbol and the brief bars tracked-file edits beyond this report.
