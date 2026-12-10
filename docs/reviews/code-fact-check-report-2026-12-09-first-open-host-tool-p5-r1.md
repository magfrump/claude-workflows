Commit: 1fd5b8e8
Fact-check runs: 1 (replicate 1 of 3, final confirming pass)
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (feat/first-open-host-tool)
**Scope:** final confirming pass, full branch `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/failure-patterns.md, docs/working/research-2026-12-04-first-open-check-build.md §3 and §9, docs/working/research-2026-12-09-first-open-host-tool.md), the rows of docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md, and the branch's commit messages (`git log refs/heads/main..HEAD --no-merges`)
**Checked:** 2026-12-09
**Total claims checked:** 40
**Summary:** 32 verified, 7 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) was read first. None concerns this tool; the closest kind (a claimed tally that proved wrong) set the rule here: every count on the branch (24/25 cases, 23-of-24, 34 counted, 140 files, line counts, override rows) was re-derived by execution, `wc -l` or `git diff --numstat`.

Execution provenance. Every command ran under `timeout`. cwd is the worktree unless noted. Probes created their own `mktemp -d` dir under the working dir and `cd`'d into it or exited. They sourced `devcontainer-config/cc-isolated.sh` and then the tool, the bats setup's order, with `CLAUDE_DEVC_CONFIG_DIR` in the temp dir. `F3` = `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f3fc1`.

| Run | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `LC_ALL=C timeout 600 bats test/cc-first-open.bats`, then the same with `LC_ALL=C.UTF-8` | worktree | 0, 0 (25/25 ok each) | started 2026-12-09T23:36:57Z | `F3/bats-C.txt`, `F3/bats-CUTF8.txt` |
| E2 | `LC_ALL=C timeout 120 bash F3/probe1.bash "$PWD"` and the same with `LC_ALL=C.UTF-8` (43 fixtures; outputs identical but the locale line) | worktree (probe makes `F3/p1.*`) | 0, 0 | ~23:38Z | `F3/probe1-C.txt`, `F3/probe1-C.UTF-8.txt` |
| E3 | `timeout 60 bash F3/probe2.bash "$PWD"` (fo_cmd on 22 command strings) | worktree | 0 | ~23:39Z | `F3/probe2.txt` |
| E4 | `timeout 300 bash F3/probe3.bash "$PWD" /workspace` (read-only `fo_check` of the owner's checkout) | worktree | 0 | 2026-12-09T23:39:54Z | `F3/probe3.txt` |
| E5 | `LC_ALL=C.UTF-8 timeout 60 bash F3/probe4.bash "$PWD"` (instruction and advisory names under `.claude/`) | worktree | 0 | ~23:43Z | `F3/probe4.txt` |
| E6 | `LC_ALL=C.UTF-8 timeout 20 bash -c 'f(){ local p="ÉA" LC_ALL=C; echo "in: ${p,,} child=$(sh -c "echo \$LC_ALL")"; }; f; ...'` | `F3` | 0 | ~23:40Z | `F3/locale-probe.txt` |
| E7 | `timeout 120 scripts/hermeticity-lint --root .`; `timeout 60 scripts/confine-tests.sh --probe` | worktree | 0; 3 | 2026-12-09T23:41:04Z | `F3/hermeticity.txt`, `F3/confine.txt` |
| E8 | `git archive b716675e devcontainer-config \| tar -x`, facc8648's `test/cc-first-open.bats`, `timeout 300 bats test/cc-first-open.bats` | `F3/oldtests.*` | 1 (24 not ok; 23 of them with `fo_launch: command not found`) | ~23:44Z | `F3/facc-tests-on-main.txt` |
| E9 | `bash F3/combo.bash "$PWD" TOOLREV TESTREV OUT` for (90b2e60d, d33c68a1), (d5079cdb, ce4da075), (ce4da075, bee9faa8), and (bee9faa8, 1fd5b8e8) under `LC_ALL=C` and `C.UTF-8`. Each run uses TESTREV's tests and launcher with TOOLREV's tool. | `F3/combo.*` | 1 each | ~23:46-23:52Z (start stamped in each file) | `F3/combo-p1.txt`, `F3/combo-p2.txt`, `F3/combo-p3.txt`, `F3/combo-p4-C.txt`, `F3/combo-p4-U.txt` |
| E10 | `bash F3/probe5.bash "$PWD" F3/tool-bee9faa8.sh` under `C` and `C.UTF-8` (the two pass-4 fixtures against bee9faa8's tool) | worktree | 0 | ~23:53Z | `F3/probe5.txt` |
| E11 | `timeout 400 bash F3/mutant.bash "$PWD" OUT`: HEAD's tool without the fall-through arm's `FO_NCONF` increment, `bats -f 'another case'` | `F3/mut.*` | 1 (case fails) | ~23:56Z | `F3/mutant.txt` |

No process from these runs was left running; `ps` before writing showed only another replicate's (`f3fc3`) bats runs.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main and the branch's non-docs files: nothing but the tool and its tests names the tool or its functions, and main's launcher does not define them. Does not establish anything about the second unit's wiring.
**Legibility-target:** for-orchestrator-synthesis

`rg -l 'cc-first-open' . | rg -v '^\./docs/'` returns only `devcontainer-config/cc-first-open.sh` and `test/cc-first-open.bats`. A `rg 'first-open|fo_launch|FO_CLAUDE'` over `devcontainer-config/ hooks/ test/ scripts/` hits only `test/questions-doc.bats:30`, an unrelated Q-entry fixture. (Paraphrased — no quote available because the claim covers absence of code: there are no matches.) Main's PAYLOAD omits the tool:

```bash
# devcontainer-config/install.sh:121 (refs/heads/main)
PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)
```

`cc-isolated.sh` sources only `cc-exit-scan.sh` (`:749-750` `# shellcheck source=cc-exit-scan.sh` / `source "$CC_ISOLATED_DIR/cc-exit-scan.sh"`), and `host_tool_files()` (`:212-217`) lists four tools, not this one. E8 shows it from the other side: facc8648's tests against main's launcher fail 24 of 24, 23 with `fo_launch: command not found`.

**Evidence:** `devcontainer-config/cc-isolated.sh:212-217`, `devcontainer-config/cc-isolated.sh:749-750`, `devcontainer-config/install.sh:121`, `F3/facc-tests-on-main.txt`

---

## Claim 2: "The second unit (Q-435 [3]; research doc §9) makes it a host tool (decision log row 71): installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing."

**Location:** `devcontainer-config/cc-first-open.sh:4-5`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the planned wiring as it stands at facc8648 and decision log row 71's category. Does not establish that the second unit will be built that way.
**Legibility-target:** for-author

`git diff 22e0d3bb facc8648` adds `echo "cc-first-open.sh"` to `host_tool_files()`, and `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then ... source "$CC_ISOLATED_DIR/cc-first-open.sh"` (facc8648 `devcontainer-config/cc-isolated.sh:752-756`). It also adds `cc-first-open.sh` to `install.sh`'s PAYLOAD. `docs/decisions/log.md:94` is row 71: "Host-only tools are their own trust category ... The bless hashes them into `host-tools.sha256`".

**Evidence:** facc8648 `devcontainer-config/cc-isolated.sh:220`, `:752-756`; facc8648 `devcontainer-config/install.sh:121`; `docs/decisions/log.md:94`

---

## Claim 3: "Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5, research-2026-12-04-first-open-check-build.md."

**Location:** `devcontainer-config/cc-first-open.sh:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of both files at HEAD. Does not establish §5's content.
**Legibility-target:** for-author

Both paths exist (paraphrased — no quote available because the claim is about file existence: `ls docs/working/research-2026-12-03-foreign-repo-first-open-check.md docs/working/research-2026-12-04-first-open-check-build.md` listed both).

**Evidence:** `docs/working/research-2026-12-03-foreign-repo-first-open-check.md`, `docs/working/research-2026-12-04-first-open-check-build.md`

---

## Claim 4: "Settings are on when the walk counts nothing (no settings file, .mcp.json, skill, subagent, command or workflow in any case or spelling, no link or non-ASCII name under .claude, no linked instruction file, no file that is not regular)"

**Location:** `devcontainer-config/cc-first-open.sh:14-17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `FO_NCONF` increment in `fo_scan` and `fo_linked`, run on 55 fixtures under both locales. Does not establish what Claude Code loads from any of these files.
**Legibility-target:** for-author

The six increments are:
- `:252-253`, a non-regular file of any walked name.
- `:258`, an exact settings file or `.mcp.json`.
- `:266`, the generic `.claude` arm.
- `:283`, the fall-through arm (`*) FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (another case or spelling of a configuration name: not modelled)")`).
- `:216-217`, `fo_linked` (`[ -L "$FO_WS/$1" ] || return 0` / `FO_NCONF=$((FO_NCONF + 1))`).

Every category the list names counts. E2 confirms each one:
- `.MCP.json`, `sub/.Mcp.Json` and `.mcp.jſon` count at the fall-through arm.
- `.claude/Skills/...`, `.claude/ſkills/...` and `.claude/café/x` count at the generic arm.
- Links under `.claude`, root and `sub/` linked instruction files, and `.claude` itself as a link all count.

The enumeration is incomplete in two places, one in each direction:

1. **Counted but not listed.** The generic arm `*/.claude/skills/*|...|*/.claude|*/.claude/*)` (`:265`) sits before the instruction arm `*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md)` (`:273`). So every walked instruction or advisory name under a `.claude/`, other than `.claude/CLAUDE.md` and `.claude/rules/*`, counts as configuration. E5 shows NCONF=1 and settings off, acknowledgeable, for each of `.claude/CLAUDE.local.md`, `.claude/AGENTS.md`, `.claude/.gitattributes`, `.claude/w/CLAUDE.md`, `.claude/w/AGENTS.md`, `.claude/w/.envrc` and `.claude/w/.vscode/tasks.json`. Rubric C15 (Won't-Fix) records the worktree case. The files directly under `.claude/` (`CLAUDE.local.md`, `AGENTS.md`, `.gitattributes`) fall outside C15's wording, but the mechanism is the same.
2. **Listed but not counted.** "no ... non-ASCII name under .claude" overstates. The rules arm `*/.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p"` (`:264`) comes before the generic arm. So `.claude/rules/café.md` gives `NCONF=0 BAD=0 STATE=on` (E2), and so does `.claude/w/.claude/rules/café.md`.

The conclusion holds: settings are on exactly when nothing counts (`if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi`, `:314`). Only the gloss of what counts is imprecise. A precise version would add "or another walked name under .claude (an instruction or advisory file there except .claude/CLAUDE.md and its rules)" and qualify the non-ASCII item as "outside .claude/rules".

**Evidence:** `devcontainer-config/cc-first-open.sh:216-217`, `:252-253`, `:257-258`, `:264-268`, `:273`, `:283`, `:314`; `F3/probe1-C.txt`, `F3/probe1-C.UTF-8.txt`, `F3/probe4.txt`

---

## Claim 5: "instruction files (unless linked) and imports that may leave the checkout are listed, not gated."

**Location:** `devcontainer-config/cc-first-open.sh:19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers instruction names at the root, in subdirectories, at `.claude/CLAUDE.md`, under `.claude/rules/`, and elsewhere under a `.claude/`. Does not establish which of these Claude Code loads.
**Legibility-target:** for-author

The claim holds for instruction files outside `.claude/` and for `.claude/CLAUDE.md` and `.claude/rules/*`. E5's last fixture (`CLAUDE.md AGENTS.md sub/CLAUDE.local.md .claude/CLAUDE.md`) gives `NCONF=0 ... STATE=on` with all four in `FO_INSTR`. It does not hold for an instruction name elsewhere under a `.claude/` (Claim 4, part 1). `.claude/CLAUDE.local.md`, `.claude/AGENTS.md` and `.claude/w/CLAUDE.md` are gated: they count and settings stay off. They are also not listed: E5 shows `INSTR=` empty for each, because the generic arm at `:265-271` takes them and they never reach `FO_INSTR+=("$p")` at `:273`. They are digested and so covered by an acknowledgement, but the screen never shows them as instructions. Fails closed.

**Evidence:** `devcontainer-config/cc-first-open.sh:264-273`; `F3/probe4.txt`

---

## Claim 6: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tool's calls to functions it does not define. Does not establish what else `cc-isolated.sh` must have set (for example `CLAUDE_DEVC_CONFIG_DIR` via `config_dir`).
**Legibility-target:** for-author

`scan_vis` is defined at `devcontainer-config/cc-exit-scan.sh:1069` and `projects_dir()` at `devcontainer-config/cc-isolated.sh:85`. The tool calls them in `fo_vis` (`printf '%s\n' "$s" | scan_vis`, `:47`), `fo_screen` (`:337`), `fo_record_path` (`echo "$(projects_dir)/$1.first-open"`, `:306`) and `fo_trust` (`:391`). Every other command it runs is external (paraphrased — no quote available because this is an absence claim over the whole file: no other undefined shell function is called).

**Evidence:** `devcontainer-config/cc-first-open.sh:47`, `:306`, `:337`, `:391`; `devcontainer-config/cc-exit-scan.sh:1069`; `devcontainer-config/cc-isolated.sh:85`

---

## Claim 7: "FO_MAX_READ ... # size of any checkout file the check reads"

**Location:** `devcontainer-config/cc-first-open.sh:25`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every read of a checkout file: walked files before their arm runs, and named scripts and linked instruction files hashed in `fo_rec`. Does not establish an upper bound on time within one read (that is FO_TIMEOUT's, checked between reads).
**Legibility-target:** for-author

Each walked path is size-checked before any arm reads it: `elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then FO_ERR=...; break; fi` (`:254-255`). Every other read goes through `fo_rec`, which checks the resolved file first: `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR="$1 is larger than FO_MAX_READ ($FO_MAX_READ)"; return 1; }` (`:191`). That covers the named scripts at `:287` and `fo_linked` at `:217`. The reads are the `fo_jq` `wc`/`jq`, `fo_frontmatter_runs`, the three `grep`s and the `sha256sum`. `fo_screen`'s `jq .` reads only `FO_SETTINGS` files, which already passed the same check and FO_MAX_BYTES. The FO_INSTALL loop (`:289-291`) tests only existence (`[ -e ... ]`). E1 case 15 ("a matched file over FO_MAX_READ is never read whole") passes in both locales.

**Evidence:** `devcontainer-config/cc-first-open.sh:191`, `:217`, `:254-255`, `:287`, `:289-291`; `F3/bats-C.txt`, `F3/bats-CUTF8.txt`

---

## Claim 8: "FO_TIMEOUT ... # seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:26-27`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both walks' `timeout`, the single `FO_END` deadline, and the `fo_due` checks in the file loop, the record loop and the named-script loop. Does not establish that one long `grep` or `sha256sum` is interrupted (it is not; checks fall between reads, rubric C14).
**Legibility-target:** for-author

- Both walks run under the timeout: `timeout "$FO_TIMEOUT" find . -maxdepth ...` (`:229`) and `deep="$(cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -mindepth ...)"` (`:238`).
- Then one deadline is set: `FO_END=$((SECONDS + FO_TIMEOUT))` (`:247`).
- `fo_due` (`:221`) is checked per walked file (`! fo_due || break`, `:250`), per record inside `fo_jq` (`! fo_due || break; case "$k" in`, `:166`) and per named script (`for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done`, `:287`).
- `fo_screen` (`:322-340`) calls no `fo_due`.

E1 cases 12 and 13 pass in both locales. Case 13 shows the deadline holds inside one file's records and over named scripts.

**Evidence:** `devcontainer-config/cc-first-open.sh:166`, `:221`, `:229`, `:238`, `:247`, `:250`, `:287`, `:322-340`; `F3/bats-C.txt`, `F3/bats-CUTF8.txt`

---

## Claim 9: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none). Everything else is in FO_BAD."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_prog` and `fo_target` from signature to last line, for shell-string and `.mcp.json` argv commands. Does not establish what the named script itself imports (a stated residual).
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:77-86
  if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :
  elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :
  else
    FO_BAD+=("$label: $shown (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)")
    return 0
  fi
  FO_RUN+=("$label: $shown -> $FO_T")
  FO_NAMED+=("$FO_T")
```

`fo_target` (`:59-71`) returns 1 for `/*|@*|-*|''` except `@R/*` and `/workspace/*`, and for anything that does not resolve to a regular file inside `$FO_WSR`. In E3:
- `node inspect "$CLAUDE_PROJECT_DIR"/x.js` is refused.
- `python3 "$CLAUDE_PROJECT_DIR"/run.py` is acknowledged as `-> run.py`.
- `"$CLAUDE_PROJECT_DIR"/missing.py` and `"$CLAUDE_PROJECT_DIR"/sub` (a directory) are refused.

E1 case 10 refuses `.mcp.json` `node inspect tools/srv.js`.

**Evidence:** `devcontainer-config/cc-first-open.sh:59-86`; `F3/probe2.txt`; `test/cc-first-open.bats:195-196`

---

## Claim 10: "(not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)" — the allowlist reason, in fo_prog and fo_cmd

**Location:** `devcontainer-config/cc-first-open.sh:81`, `:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every input E3 sends to either branch, read against Claim 9's definition of "running one" (the interpreter's first argument). Does not establish that an owner reads "running one" that way: for `python3 -u "$CLAUDE_PROJECT_DIR"/run.py`, python3 does run an in-checkout file.
**Legibility-target:** for-author

In E3, the inputs that get this reason are:
- `/usr/local/bin/tool`-style absolute paths outside the checkout.
- `run.py` with no slash.
- `"$CLAUDE_PROJECT_DIR"/missing.py` and `"$CLAUDE_PROJECT_DIR"/sub`.
- `node inspect "$CLAUDE_PROJECT_DIR"/x.js` and `python3 -u "$CLAUDE_PROJECT_DIR"/run.py`, whose first argument is not a path.
- `python3 run.py "$CLAUDE_PROJECT_DIR"/x.js`.

None of these is an in-checkout file named with a slash, and none is an interpreter whose first argument is one, so the text is true of each.

**Evidence:** `devcontainer-config/cc-first-open.sh:81`, `:110-114`; `F3/probe2.txt`

---

## Claim 11: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled: other shell syntax (a variable, quoting inside a word, sh -c, a pipe, a newline) is unacknowledgeable. A literal @ is refused before @R stands in for the variable, ... and so is a first word holding ="

**Location:** `devcontainer-config/cc-first-open.sh:88-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three substitutions, the quote-strip regex and the character class, on 22 spellings. Does not establish how Claude Code's own shell splits a command (it is assumed to be POSIX-like).
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:96-100
  if [[ "$c" == *@* ]]; then FO_BAD+=("$2: $3 (an @ the check does not model)"); return 0; fi
  c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"
  if [[ "$c" == *[$'\n\r\t']* ]]; then FO_BAD+=("$2: $3 (spans lines)"); return 0; fi
  read -ra w <<< "$c"
  if [[ "${w[0]:-}" == *=* ]]; then FO_BAD+=("$2: $3 (a leading assignment)"); return 0; fi
(excerpt ends :100; enclosing fo_cmd() continues to :116 — read)
```

E3 acknowledges these spellings:
- `"$CLAUDE_PROJECT_DIR"/run.py`
- `${CLAUDE_PROJECT_DIR}/run.py`
- `$CLAUDE_PROJECT_DIR/run.py`
- `"${CLAUDE_PROJECT_DIR}/run.py"` and `"$CLAUDE_PROJECT_DIR/run.py"` (wholly quoted)

E3 refuses `"${CLAUDE_PROJECT_DIR}"/run.py` and `'$CLAUDE_PROJECT_DIR'/run.py` as "shell syntax the check does not model". `$CLAUDE_PROJECT_DIRx/run.py` becomes `@Rx/run.py` and is refused. `sh -c "./x.sh"` is refused (E1 case 8). The `@` and `=` refusals come before the substitution and the split (`:96`, `:100`), and E1 case 19 passes them.

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`; `F3/probe2.txt`; `test/cc-first-open.bats:148-156`, `:292-310`

---

## Claim 12: "Claude Code runs these in the session's current directory, which a cd moves: only a script anchored at the project root resolves to the file digested."

**Location:** `devcontainer-config/cc-first-open.sh:109-110`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing about Claude Code's runtime. The tool side, which reason each word gets, is Claims 10 and 30. Does not establish Claude Code's hook working directory.
**Legibility-target:** for-orchestrator-synthesis

The claim is about Claude Code's behaviour, not this code's (paraphrased — no quote available because the subject is an external program). Checking it needs a live Claude Code session whose hook runs after a `cd`, which this sandbox's bats suite does not exercise. The code refuses every unanchored path either way, so the claim cannot widen what is acknowledged.

**Evidence:** `devcontainer-config/cc-first-open.sh:109-114`; `docs/working/research-2026-12-04-first-open-check-build.md:115` (decision 3)

---

## Claim 13: "local ... LC_ALL=C  # byte ranges and ${p,,} must not depend on the host's locale"

**Location:** `devcontainer-config/cc-first-open.sh:226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `${p,,}` and the `[!\ -~]` ranges inside `fo_scan`, and the children it starts (find, grep, jq). Does not establish the locale of `fo_screen` or `fo_trust`, which run outside `fo_scan`.
**Legibility-target:** for-author

E6, run under an outer `C.UTF-8`, printed `in: Éa child=C` inside a function with `local ... LC_ALL=C`, and `out: éa` outside it. So the local setting takes effect for `${p,,}` and is exported to child processes. E2's 43 fixtures give identical results under `C` and `C.UTF-8`. Those fixtures include U+212A (`.claude/sKills/x`) and an invalid byte (`.claude/\xff/x`), both refused in both locales. E1 passes 25/25 in both.

**Evidence:** `devcontainer-config/cc-first-open.sh:226`; `F3/locale-probe.txt`; `F3/probe1-C.txt`, `F3/probe1-C.UTF-8.txt`

---

## Claim 14: The walk's case and spelling rules (`-ipath` for settings files, skills, agents, commands, workflows and links; `-iname '.mcp.j*on'`; `-ipath '*/.claude/*[! -~]*'`; `.git` pruned only outside `.claude/`)

**Location:** `devcontainer-config/cc-first-open.sh:229-235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which paths reach the case arms, for the fixtures in E2 and E5. Does not establish which Unicode foldings a given filesystem applies. Also does not establish that `.mcp.j*on` takes only spellings of `.mcp.json`: it also takes `.mcp.json.json`, refused with the "spelling" text (fails closed).
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:229-233 (excerpt ends :233; the find expression continues to :235 — read)
  ( cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -maxdepth "$FO_MAX_DEPTH" \( -name .git ! -ipath '*/.claude/*' \) -prune -o \
      \( -ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*' \
         -o -ipath '*/.claude/agents/*' -o -ipath '*/.claude/commands/*' -o -ipath '*/.claude/workflows/*' \
         -o -path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md' -o \( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \) \
         -o -iname '.mcp.j*on' -o -ipath '*/.claude/*[! -~]*' -o -name CLAUDE.md ...
```

What E2 shows:
- Walked and counted: `.CLAUDE/Settings.json`, `.claude/Settings.Local.json`, `.Claude/skills/...`, `.MCP.json`, `sub/.Mcp.Json`, `.mcp.jſon`, `.claude/ſkills/...`, a `.Claude` link, and an invalid-byte name under `.claude`.
- Pruned under `.git` outside `.claude`: `.git/x/.claude/settings.json` gives NCONF=0.
- Walked under `.git` inside `.claude`: `.claude/w/.git/.claude/settings.json` gives NCONF=1.
- Not walked: names like `.claude/hooks/x.sh` and `.claude/skillsX/y` (NCONF=0). These are not configuration names.
- Rules stay exact-case: `.claude/Rules/r.md` is not walked (rubric C13, Won't-Fix).

E5 shows that `.mcp.json.json` is walked and refused as "another case or spelling of a configuration name".

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`; `F3/probe1-C.txt`, `F3/probe1-C.UTF-8.txt`, `F3/probe4.txt`

---

## Claim 15: The generic `.claude` arm refuses a path whose lowercase form has a non-ASCII character in the segment right after any `.claude/`, any `.mcp.j…on`, or a gated segment its own spelling lacks; links, files inside a worktree under `.claude/`, and exact names stay acknowledgeable (header and test-comment claims at `test/cc-first-open.bats:246`)

**Location:** `devcontainer-config/cc-first-open.sh:265-271`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arm's three refusal conditions and its non-refusal cases under `C` and `C.UTF-8`. Does not close the recorded leftmost-match residual: an exact gated segment earlier in the path hides a variant later. Both `.claude/skills/a/.CLAUDE/Skills/x` and `.claude/Skills/a/.claude/skills/b/x` give BAD=0 (E2), counted and digested.
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:265-268 (excerpt ends :268; the arm continues to :271 — read)
      */.claude/skills/*|*/.claude/agents/*|*/.claude/commands/*|*/.claude/workflows/*|*/.claude|*/.claude/*)
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue
        if [[ "/${p,,}" == */.claude/*([!/])[!\ -~]* || "/${p,,}" == */.mcp.j*([!/])on ]] || { [[ "/${p,,}" =~ (/\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$) ]] &&
             [[ "/$p" != *"${BASH_REMATCH[1]}"* ]]; }; then FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
```

E2, identical in both locales:
- Refused: `.claude/Skills/s/SKILL.md`, `.claude/w/.Claude/Skills/x`, `.claude/w/.Claude/settings.json`, `.claude/w/.claude/ſkills/x`, `.claude/w/.mcp.jſon`, `.claude/w/.MCP.json`, `.claude/CLAUDÉ.md` and `.claude/café/x`.
- Counted but acknowledgeable: `.claude/w/.claude/skills/x`, `.claude/w/.mcp.json` (first arm), `.claude/w/docs/café.md`, `.claude/w/x\xff`, `.claude/hooks/l.sh` (a link) and `.claude/w/l` (a link).

E1 case 14 pins the same set in both locales.

**Evidence:** `devcontainer-config/cc-first-open.sh:265-271`; `F3/probe1-C.txt`, `F3/probe1-C.UTF-8.txt`; `test/cc-first-open.bats:242-246`

---

## Claim 16: A2 caps — at most FO_SHOW matches per file kept, each cut to 500 bytes (imports, `.gitattributes`, `.gitmodules`/`.lfsconfig`)

**Location:** `devcontainer-config/cc-first-open.sh:274-280`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three per-match loops. Does not establish a bound on grep's own scan time over one file (rubric C14).
**Legibility-target:** for-author

The three pipelines cap the matches before the loop sees them:
- Imports, `:276`: `grep -oE '...' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500`
- `.gitattributes`, `:278`: `grep -m "$FO_SHOW" -E '...' "$FO_WS/$p" 2>/dev/null | cut -c1-500`
- `.gitmodules` and `.lfsconfig`, `:280`: `grep -m "$FO_SHOW" -iE '^[[:space:]]*url[[:space:]]*=' ... | cut -c1-500`

Under `fo_scan`'s `LC_ALL=C`, `cut -c` cuts bytes. E1 case 25 passes in both locales. It asserts 24 instruction entries for 200 + 2 imports (`[ "${#FO_INSTR[@]}" -eq 24 ]`), 20 hide entries for 201 matching lines, and `[ "${#FO_HIDE[0]}" -le 520 ]` for a 900-byte line.

**Evidence:** `devcontainer-config/cc-first-open.sh:274-280`; `test/cc-first-open.bats:400-402`; `F3/bats-C.txt`, `F3/bats-CUTF8.txt`

---

## Claim 17: "fo_due || true  # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:292`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the path from the final `fo_due` to `fo_check`'s early return and `fo_launch`'s "check incomplete" line. Does not establish detection before the next whole second, given `$SECONDS` granularity.
**Legibility-target:** for-author

`fo_due` sets `FO_ERR` once `$SECONDS` passes `FO_END` (`:221`). `fo_check` then returns before deciding: `[ -z "$FO_ERR" ] || return 0` (`:313`). `fo_launch` prints `check incomplete:` (`:356`). E1 case 12's second half ("the only file: a final check sees the overrun") passes in both locales. E9 shows case 12 failing against 90b2e60d's tool, which had no final `fo_due`.

**Evidence:** `devcontainer-config/cc-first-open.sh:221`, `:292`, `:313`, `:355-357`; `test/cc-first-open.bats:207-208`; `F3/bats-C.txt`; `F3/combo-p1.txt`

---

## Claim 18: Present-tense caller comments: "FO_CLAUDE=(--setting-sources user) # narrowed until fo_launch widens it"; "fo_launch WS PID: called by the launch action before the container starts"; "FO_CLAUDE is read by cc-isolated.sh"

**Location:** `devcontainer-config/cc-first-open.sh:40`, `:342-345`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main at HEAD and the wiring at facc8648. Does not establish the second unit's wiring.
**Legibility-target:** for-orchestrator-synthesis

At facc8648 the launcher does each of these: `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` sits before `devcontainer up` (facc8648 `cc-isolated.sh:926-927`), and `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"` reads FO_CLAUDE (`:1018`). On main nothing calls `fo_launch` or reads `FO_CLAUDE` (Claim 1). The header's "NOT YET WIRED" (`:3`) qualifies all three, and §9 of the 12-04 doc lists re-checking them (rubric A5, acknowledged). This is not a new finding. `:40` "narrowed until fo_launch widens it" is true as written: E1 case 2 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `:40`, `:342-345`; facc8648 `devcontainer-config/cc-isolated.sh:926-927`, `:1018`; `docs/working/research-2026-12-04-first-open-check-build.md:173`

---

## Claim 19: "Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude)."

**Location:** `devcontainer-config/cc-first-open.sh:352`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line's truth when it is printed (FO_NCONF=0 and no digest). Does not establish that the list names everything that would have counted (see Claim 4).
**Legibility-target:** for-author

The line prints only when `FO_STATE=on` with an empty `FO_DIGEST` (`:350-352`). That happens only through `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi` (`:314`). Every item it names increments `FO_NCONF` (Claim 4), so each "no ..." is true whenever the line prints. E1 case 1 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:314`, `:349-353`; `test/cc-first-open.bats:59-64`

---

## Claim 20: "Each step checked: the launcher calls this left of `||`, where errexit is off."

**Location:** `devcontainer-config/cc-first-open.sh:390`
**Type:** Error-handling / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the write chain in `fo_trust` (`:388-397`) and facc8648's call site. Does not establish the second unit's call site.
**Legibility-target:** for-author

Every step is checked inside one condition:

```bash
# devcontainer-config/cc-first-open.sh:391-393
  if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp "$(projects_dir)/.first-open.XXXXXX")" \
         && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then
    [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write $(fo_vis "$rec"). Nothing recorded." >&2; return 1
```

E1 case 18 passes. It calls `fo_trust ... || trc=$?` with a read-only projects dir and asserts exit 1, "ERROR: could not write" and no record. "the launcher calls this left of `||`" is true at facc8648 (`if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi`, facc8648 `cc-isolated.sh:887`). On main no launcher calls it. The present tense is the part that carries the verdict, as in Claim 18 (rubric A5).

**Evidence:** `devcontainer-config/cc-first-open.sh:388-397`; facc8648 `devcontainer-config/cc-isolated.sh:887`; `test/cc-first-open.bats:277-290`; `F3/bats-C.txt`

---

## Claim 21: Rubric A6 status — "Fixed (pass-1 fix): only a relative path, or an interpreter's unanchored script, gets it"; with A16 "Fixed ... for the anchored shape; `node inspect x.js` unanchored still gets it"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:26`, `:38`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_cmd`'s reason selection (`:111-114`) on E3's inputs. Does not establish which reason serves an owner best.
**Legibility-target:** for-author

```bash
# devcontainer-config/cc-first-open.sh:111-113
  t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"
  if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then
    if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* && ( "$t" == */* || ( "$t" != "${out[0]}" && "${out[2]:-}" != @R/* && "${out[2]:-}" != /workspace/* ) ) ]]; then FO_BAD+=("$2: $3 (a relative path follows the session's current directory; anchor it at \"\$CLAUDE_PROJECT_DIR\")")
(excerpt ends :113; fo_cmd continues to :116 — read)
```

"only" holds: every input that gets the anchoring reason is a relative path or an interpreter's first argument (E3: `./run.py`, `"./run.py"`, `python3 run.py`, `bash "sub/y.sh"`, `node inspect x.js`). The A16 fix tests `out[2]` as a stand-in for "the script is anchored", so the claim that every interpreter's unanchored script gets the reason does not hold. `python3 run.py "$CLAUDE_PROJECT_DIR"/x.js` gets the allowlist reason (E3), although `run.py` is the unanchored script and anchoring it would make the command acknowledgeable. Precise version: "a relative path with a slash, or an interpreter's bare first argument unless its second argument is anchored". Fails closed either way.

**Evidence:** `devcontainer-config/cc-first-open.sh:111-114`; `F3/probe2.txt`

---

## Claim 22: Rubric R3 status — "the owner's checkout scans as before: 34 counted, none refused" (repeated in commits ce4da075, bee9faa8, 1fd5b8e8 and the 12-09 doc's pass 3)

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `/workspace` as of 2026-12-09T23:39:54Z (a time-varying input). Does not establish the count at the earlier commits' times.
**Legibility-target:** for-author

E4, HEAD's tool on `/workspace`, read-only with the record dir in a temp dir, printed `secs=3 NCONF=34 BAD=0 STATE=off ERR= REC=34`. That is 34 counted, none refused, and nothing could be recorded: `FO_STATE=off` and no record exists. (Paraphrased — no quote available because the subject is a run's output, quoted from `F3/probe3.txt`.) True as of 23:39:54Z.

**Evidence:** `F3/probe3.txt`; `devcontainer-config/cc-first-open.sh:309-320`

---

## Claim 23: Rubric A11 — "a lone `.MCP.json` case; the mutant now fails"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fall-through arm's increment at HEAD. Does not establish mutant coverage of the other increments.
**Legibility-target:** for-author

E11 removed `FO_NCONF=$((FO_NCONF + 1));` from `*) ... ;;` (`:283`), and the case "a configuration name in another case or spelling ..." failed. Its first line is `printf 'x\n' > "$WS/.MCP.json"; launch; narrowed; ...  # alone: counted` (`test/cc-first-open.bats:242`).

**Evidence:** `devcontainer-config/cc-first-open.sh:283`; `test/cc-first-open.bats:242`; `F3/mutant.txt`

---

## Claim 24: Rubric A14 status — "two fixtures, both acknowledgeable at bee9faa8" (also commit 1fd5b8e8: "both acknowledgeable at bee9faa8, refused now, under C and C.UTF-8")

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `.claude/w/.Claude/ſettings.json` and `.claude/w/.mcp.jſon` against bee9faa8's and HEAD's tool in both locales. Does not establish anything about other deep-variant spellings beyond E2.
**Legibility-target:** for-author

- bee9faa8's tool, E10: both fixtures give `NCONF=1 BAD=0 STATE=off` under `C` and `C.UTF-8`. They were counted, with nothing refused, so acknowledgeable.
- HEAD's tool: E1 case 14, line 245, greps both refusals (`'w/.Claude/.*ettings.json' 'w/.mcp.j.*on'`) and passes in both locales.
- The same case run against bee9faa8's tool (E9) fails at its first line (`:242`, the C17 text change), so E10 is the direct evidence.

**Evidence:** `F3/probe5.txt`; `test/cc-first-open.bats:243-245`; `F3/combo-p4-C.txt`, `F3/combo-p4-U.txt`

---

## Claim 25: Rubric C10 — "the fixes were fitted (tool 397 lines since the pass-2 fix, unit 800)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:56`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `wc -l` of the two code files at each commit. Does not reproduce pr-prep step 1a's counter itself.
**Legibility-target:** for-orchestrator-synthesis

`git show REV:file | wc -l` gives tool/tests of 397/403 at ce4da075, bee9faa8 and 1fd5b8e8, summing to 800. (Paraphrased — no quote available because these are line counts, not code.)

**Evidence:** `devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats` at ce4da075, bee9faa8, 1fd5b8e8

---

## Claim 26: Rubric C17 status — "Fixed (pass-4 fix): one text"; 12-09 doc pass 4 "one refusal text for every variant"; commit 1fd5b8e8 "one refusal text for every variant"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:62`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the strings the generic arm and the fall-through arm emit for variant names. Does not establish what an owner reading the screen infers.
**Legibility-target:** for-author

Two different strings remain:
- Generic arm, `:268`: `FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")`
- Fall-through arm, `:283`: `FO_BAD+=("$p (another case or spelling of a configuration name: not modelled)")`

E2 prints both on variant names: `.claude/w/.MCP.json` gets the first, `.MCP.json` the second. F1's defect is fixed: the hedged "another case of a configuration name?" is gone, and `.mcp.jſon` is now called a "spelling". The two texts share a prefix, which is what E1 case 14's greps match. Precise version: "one wording for the variant itself; the generic arm adds the non-ASCII clause".

**Evidence:** `devcontainer-config/cc-first-open.sh:268`, `:283`; `F3/probe1-C.UTF-8.txt`; `docs/working/research-2026-12-09-first-open-host-tool.md:64`; commit 1fd5b8e8

---

## Claim 27: "`devcontainer-config/cc-isolated.sh` (+19 / -8 against its merge base after the pass-3 fixes)" and §9 "(+19 / -8)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:65`, `:167`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `git diff --numstat 22e0d3bb facc8648`. Does not establish the count against today's main.
**Legibility-target:** for-author

`git diff --numstat 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh` prints `19	8`. (Paraphrased — no quote available because the evidence is a numstat line, quoted here.)

**Evidence:** facc8648 vs 22e0d3bb `devcontainer-config/cc-isolated.sh`

---

## Claim 28: §9 "Inert on main" — "Nothing sources or runs cc-first-open.sh ... Its tests source cc-isolated.sh for scan_vis and projects_dir, then the tool itself, the order the wiring will use; the cases are otherwise as at facc8648, except the device-link case's bash -c, which sources the tool too. This unit's own review-fix loop then changed the tool and added cases"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:159-161`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the setup order, the device-link `bash -c`, and the 24-to-25 case count. Does not establish case-by-case equality with facc8648 after the 90b2e60d commit, since the loop changed cases.
**Legibility-target:** for-author

Setup sources `cc-isolated.sh` and then the tool (`test/cc-first-open.bats:25-28`). The device-link case's body is `'source "$1/cc-isolated.sh" && source "$1/cc-first-open.sh" && fo_launch "$2" pid123'` (`:268`). The case count goes from 24 at facc8648 and 90b2e60d to 25 from d33c68a1 on (`grep -c '^@test'`). Branch base b716675e is "Merge branch 'chore/dev-cycle-2026-12-09-2122'", and `docs/human-author/answers-12-09-26.txt:14` reads `Q-435: [3]`. Claim 1 covers inertness.

**Evidence:** `test/cc-first-open.bats:25-28`, `:268`; `docs/human-author/answers-12-09-26.txt:14`; `F3/facc-tests-on-main.txt`

---

## Claim 29: §9 "What the second unit wires", item by item, and "The hook's host-tool pattern stays with the wiring" (`test/hooks/live-verify-gate.bats` "the hook's host_tools regex names exactly host_tool_files, no more")

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:163-174`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed path's facc8648 diff and the test name. Does not establish that the list is all the second unit should do.
**Legibility-target:** for-orchestrator-synthesis

`git diff 22e0d3bb facc8648` shows every listed edit:
- `cc-isolated.sh`:
  - the tool in `host_tool_files()` and in both `verify_host_tools` calls (`--list` and launch);
  - `source "$CC_ISOLATED_DIR/cc-first-open.sh"` after `cc-exit-scan.sh`;
  - `--trust-config DIGEST [WS]` in usage, `--trust-config) ... action="trust"` and the `fo_trust` dispatch;
  - `fo_launch` before the baseline and `devcontainer up`;
  - `claude "${FO_CLAUDE[@]}"`;
  - "refusing to launch, probe, register or acknowledge";
  - `compgen -G "$pd/*.profile"`.
- `install.sh`: the PAYLOAD line.
- `hooks/live-verify-gate.sh`: `host_tools` and its header list.
- Tests: `test/cc-isolated-functions.bats`, the `test/cc-verify.bats` self-check copy and the `test/install-host.bats` payload list.

`git show facc8648:test/cc-isolated-functions.bats | rg -c trust-config` is 0, so facc8648 adds no `--trust-config` case. The guide at facc8648 has `## Project settings: the first-open check` (`guides/cc-isolated-usage.md:223`). `test/hooks/live-verify-gate.bats:396` is `@test "the hook's host_tools regex names exactly host_tool_files, no more"`. (Paraphrased — no quote available because the evidence spans seven diffs; the key lines are quoted inline above.)

**Evidence:** `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh test/`; `test/hooks/live-verify-gate.bats:396`

---

## Claim 30: 12-09 doc failure-pattern grep "matched FP-029, 072, 073, 075, 118, 119, 120, 132, 144, 157, 164, 170, 178, 202, 205"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep as written, at HEAD and at 90b2e60d. Does not establish the relevance judgments.
**Legibility-target:** for-author

Running the quoted grep on HEAD's `docs/failure-patterns.md`, and on 90b2e60d's, prints the same 15 IDs. (Paraphrased — no quote available because the evidence is command output, matching the listed IDs exactly.)

**Evidence:** `docs/failure-patterns.md`

---

## Claim 31: "At facc8648 the old branch's own diff ... is the tool (398 lines), its tests (388) ... three other test files"; "all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`)"; "`test/hooks/live-verify-gate.bats:396` pins ..."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:12-14`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the failure split. "unset `FO_CLAUDE`" is read as "FO_CLAUDE not narrowed", which the failing assertion shows. Does not establish that main's `live-verify-gate.sh` is untouched since 22e0d3bb beyond `git log` (empty).
**Legibility-target:** for-author

- facc8648 has 398 and 388 lines. Its non-docs diff is the tool, `cc-isolated.sh`, `install.sh`, the guide, the hook and four test files: the tool's own plus three others.
- E8 gives 24 `not ok`. 23 distinct cases print `fo_launch: command not found`. Case 2 fails on `` `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]' failed ``.
- `git log 22e0d3bb..refs/heads/main -- hooks/live-verify-gate.sh` is empty.
- `docs/reviews/override-log.md` holds 13 `feat/first-open-check` rows.

**Evidence:** `F3/facc-tests-on-main.txt`; `docs/reviews/override-log.md`; `test/hooks/live-verify-gate.bats:396`

---

## Claim 32: Verification — "`scripts/confine-tests.sh --probe` exit 3 ..."; "hermeticity-lint ... (passes, 140 files)"; "24 pass at 90b2e60d; 25 after the pass-1 fixes and after the final-pass fixes"; "Size: 791 ... (399, 392); 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24-26`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's suite under both locales, the lint and the probe now, and `wc -l` at each commit. 24-at-90b2e60d is the case count, not re-run. Does not establish the neighbour suites' state (not run in this pass).
**Legibility-target:** for-author

- E7: confine probe exit 3, printing "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."; lint exit 0, printing "140 test file(s) checked, no unstubbed network spawns."
- E1: 25/25 in both locales.
- `wc -l`:
  - 90b2e60d: 399 + 392 = 791
  - d33c68a1: 396 + 404 = 800
  - 1fd5b8e8: 397 + 403 = 800

**Evidence:** `F3/confine.txt`, `F3/hermeticity.txt`, `F3/bats-C.txt`, `F3/bats-CUTF8.txt`

---

## Claim 33: Pre-mortem paragraph — "no `docs/working/pre-mortem-*.md` for this branch; the one present belongs to another"; Size paragraph — "named at 786 lines in the question (§8 of the 2026-12-04 doc)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:30`, `:34`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files present at HEAD and §8's number. Does not establish that §4 of the 12-04 doc is an adequate pre-mortem.
**Legibility-target:** for-author

The only `docs/working/pre-mortem-*` file is `pre-mortem-dev-cycle-owner-facing-fixes.md`, a dev-cycle pre-mortem. §8 reads "the host tool and its tests (786 lines)" (`research-2026-12-04-first-open-check-build.md:145`), which equals 398 + 388 at facc8648.

**Evidence:** `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`; `docs/working/research-2026-12-04-first-open-check-build.md:145`

---

## Claim 34: Pass 1 — "Each fix has a test that fails on 90b2e60d's tool (... the timing cases 12 and 13 are load-sensitive there)"; commit d33c68a1 "Each fix has a case that fails against 90b2e60d's tool; 25 cases pass."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers d33c68a1's tests against 90b2e60d's tool. Does not establish one-to-one mapping beyond the case names.
**Legibility-target:** for-author

E9 (`F3/combo-p1.txt`) fails one case per fix:

| Fix | Failing case |
|---|---|
| A6 | 9 |
| A1 | 10 |
| C1 | 12 |
| R1 | 14 |
| A2 | 25 |

**Evidence:** `F3/combo-p1.txt`

---

## Claim 35: Pass 4 — "`fo_scan` runs with `LC_ALL=C`, so the byte ranges and `${p,,}` do not depend on the host's locale; the suite passes under `C` and `C.UTF-8`"; commit 1fd5b8e8 Notes "A local LC_ALL=C in fo_scan also applies to the jq and grep it runs"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 13.
**Legibility-target:** for-author

E6's `child=C` shows that children of a function with `local LC_ALL=C` see `C`. E1 passes in both locales. See Claim 13.

**Evidence:** `F3/locale-probe.txt`, `F3/bats-C.txt`, `F3/bats-CUTF8.txt`

---

## Claim 36: "Failure-pattern entry: FP-210 (a configuration name matched in one case while its consumer may match in any)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:67`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry's presence and reference. Does not judge its classification.
**Legibility-target:** for-author

`docs/failure-patterns.md:352` reads `- **FP-210** 2026-12-09 symptom:config-file-name-matched-case-sensitively-... cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-12-09-first-open-host-tool.md`, and the ref resolves.

**Evidence:** `docs/failure-patterns.md:352`

---

## Claim 37: Test header — "not yet wired: tests source cc-isolated.sh (scan_vis, projects_dir), then the tool ... each of those is a PATH shim that records the call, and teardown fails the test if any shim ran"

**Location:** `test/cc-first-open.bats:3-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers setup and teardown. Does not establish that no tool outside the shimmed eight ran.
**Legibility-target:** for-author

```bash
# test/cc-first-open.bats:19-22
  for t in git npm python3 claude curl gh wget devcontainer; do
    printf '#!/usr/bin/env bash\necho "%s $*" >> "%s/called"\nexit 97\n' "$t" "$TEST_TMPDIR" > "$TEST_TMPDIR/bin/$t"
```

Teardown runs `[ -z "$called" ] || { echo "the check ran a project-side tool: $called"; return 1; }` (`:38`). All 25 cases pass (E1), so no shim ran.

**Evidence:** `test/cc-first-open.bats:13-39`; `F3/bats-C.txt`

---

## Claim 38: Commit 4d48214a — "files copied unchanged"

**Location:** commit 4d48214a
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tool, its tests and the 12-04 research doc. Does not cover the override-log append, which was described separately.
**Legibility-target:** for-author

`git diff --stat facc8648 4d48214a -- devcontainer-config/cc-first-open.sh test/cc-first-open.bats docs/working/research-2026-12-04-first-open-check-build.md` printed nothing. (Paraphrased — no quote available because the evidence is an empty diff.)

**Evidence:** commit 4d48214a

---

## Claim 39: Commit ce4da075 — "Case 14 fails against d5079cdb's tool; 25 cases pass."; commit bee9faa8 — "The new assertion fails against ce4da075's tool; 25 cases pass under both LC_ALL=C and C.UTF-8"

**Location:** commits ce4da075, bee9faa8
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each commit's tests against the named prior tool. bee9faa8's case 14 failure is consistent with its new assertion (the worktree-file non-refusal), though the TAP output does not name the failing line. Does not establish which assertion failed first.
**Legibility-target:** for-author

- `F3/combo-p2.txt` (ce4da075's tests, d5079cdb's tool) lists `not ok 14` among 1, 9, 10, 14. The other three come from the reason-text changes the same commit made.
- `F3/combo-p3.txt` (bee9faa8's tests, ce4da075's tool) lists `not ok 14` among 9 and 10.
- 25 cases pass at HEAD (E1).

**Evidence:** `F3/combo-p2.txt`, `F3/combo-p3.txt`

---

## Claim 40: Commit 1fd5b8e8 — "A13: the header's settings-on list is the enumerated list again"; "25 cases pass under LC_ALL=C and C.UTF-8; the owner's checkout still scans as 34 counted, none refused"

**Location:** commit 1fd5b8e8
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the header now enumerates, and the two tallies. The list's completeness is Claim 4 (Mostly accurate), and "one refusal text" is Claim 26.
**Legibility-target:** for-author

The header enumerates at `:14-17`. E1 passes 25/25 in both locales. E4 gives NCONF=34 BAD=0.

**Evidence:** `devcontainer-config/cc-first-open.sh:14-17`; `F3/bats-C.txt`, `F3/bats-CUTF8.txt`, `F3/probe3.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 4** (`devcontainer-config/cc-first-open.sh:14-17`): the settings-on list omits instruction and advisory names under a `.claude/` other than `.claude/CLAUDE.md` and rules. `.claude/CLAUDE.local.md`, `.claude/AGENTS.md`, `.claude/.gitattributes` and `.claude/w/CLAUDE.md` are all counted. It also overstates "non-ASCII name under .claude": `.claude/rules/café.md` leaves settings on. Both fail-closed or harmless; comment only.
- **Claim 5** (`devcontainer-config/cc-first-open.sh:19`): "instruction files (unless linked) ... are listed, not gated" is false for instruction names under a `.claude/` other than `CLAUDE.md` and rules. They are gated (counted) and not listed in `FO_INSTR`, because the generic arm comes first. Partly rubric C15 (worktree case, Won't-Fix); the direct `.claude/CLAUDE.local.md` and `.claude/AGENTS.md` are outside C15's wording.
- **Claim 18** (`devcontainer-config/cc-first-open.sh:342-345`): the present-tense callers are true only of facc8648's wiring. Rubric A5, acknowledged; not new.
- **Claim 20** (`devcontainer-config/cc-first-open.sh:390`): "the launcher calls this", same as Claim 18. "Each step checked" is verified.
- **Claim 21** (rubric `:26` A6, `:38` A16): "an interpreter's unanchored script gets it" misses `python3 run.py "$CLAUDE_PROJECT_DIR"/x.js`, which gets the allowlist reason because `out[2]` is anchored. "only" is still true.
- **Claim 26** (rubric `:62` C17; 12-09 doc `:64`; commit 1fd5b8e8): "one text" — two strings remain (`:268` adds the non-ASCII clause to `:283`'s). The substantive F1 defect is fixed.

### Unverifiable
- **Claim 12** (`devcontainer-config/cc-first-open.sh:109-110`): Claude Code's hook working directory needs a live Claude Code session. The code refuses unanchored paths either way.

No Incorrect verdict, so nothing was added to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved at the output path below, structured per the code-fact-check skill, with `Commit: 1fd5b8e8` as its first line.
- Answered: yes — all ten named claim groups checked, most by execution: bats in both locales, cross-revision runs for four fix commits, a fall-through mutant, 55 fixture probes and a read-only scan of the owner's checkout.
- Out of scope: the 12-04 research doc's §1-§8 history except the lines the brief names (§3 item 2, §8's 786). In particular, §2's "What the digest covers ... not `.claude/worktrees/` itself" now understates what is digested inside a worktree (A15/C15 family). Also out of scope: the docs/reviews copies from the earlier branch, and Claude Code's own loading behaviour (Claim 12).
- Escalate: Claims 4 and 5 together. The header's settings-on list and "instruction files ... listed, not gated" do not match the generic arm catching instruction and advisory names under `.claude/`. This includes files directly under `.claude/` (`CLAUDE.local.md`, `AGENTS.md`), which C15's worktree wording does not cover: they are counted and digested but never shown as instructions. It fails closed. It is a comment fix of 0 net lines, or a decision to extend C15's override to cover it.
- Decisions I made: read "no ... non-ASCII name under .claude" as a claim about what counts, the sentence's own frame. Gave the present-tense caller comments Mostly accurate, as rubric A5 did, because the header's "NOT YET WIRED" qualifies them. Treated rubric C17's "one text" as Mostly accurate rather than Incorrect, because the defect F1 named (the hedged, wrong-category text) is gone.
