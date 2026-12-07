Commit: 30aa4603

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal (branch chore/retire-self-improvement)
**Scope:** full branch, `git diff d077d614...HEAD` (HEAD 30aa4603): the edited lines of every modified/added file, the research doc `docs/working/research-2026-12-06-retire-self-improvement-removal.md`, and the commit messages `git log d077d614..HEAD`. Final confirming pass, replicate r1 of k=3.
**Checked:** 2026-12-06
**Total claims checked:** 41
**Summary:** 35 verified, 5 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`) read; no claim below matches a logged pattern (no fabricated symbol, flag or API was found: every flag named in `CLAUDE.md:10` appears in a live argv in this repo).

Execution provenance. All commands ran with cwd `/workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal`, between 2026-12-06T20:56Z and 21:06Z. Captured output is under the scratch dir `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-retire-self-improvement-removal/review2/fc-final-r1/` (written there, not under `docs/reviews/execution-logs/`, because the pass preamble forbids writing any tracked file other than this report); below it is called `$L`.

| Run | Command | Exit | Output |
|---|---|---|---|
| E1 (20:56:31Z) | `shellcheck --norc -x -i SC1091 devcontainer-config/cc-push.sh` / same with `-P SCRIPTDIR` | 1 / 0 | `$L/sc-ccpush-norc.txt`, `$L/sc-ccpush-scriptdir.txt` |
| E2 (~20:56Z) | `xargs -a $L/probes.txt shellcheck --norc -x -i SC1091 -f gcc` over the 138 tracked `docs/reviews/*.sh`, then with `-P SCRIPTDIR` | 123 / 123 (other findings; SC1091 counted separately) | `$L/sc-probes-norc.txt` (12 SC1091), `$L/sc-probes-scriptdir.txt` (1 SC1091) |
| E3 (~20:57Z) | same `--norc -x` run over every tracked `.sh`/`.bash` outside `archive/`, `external/`, `docs/reviews/` | 123 | `$L/sc-tree-norc.txt` (30 SC1091 notes in 18 files) |
| E4 (20:57:15Z) | `scripts/hermeticity-lint --root . --closure test/generate-reports.bats`, then with `--adapters $L/adapters-noskills` (a copy of the adapter dir with `test/skills` removed from `search_dirs`); also closures of `test/lite-review-fix-drift-prompt.bats`, `test/generate-reports-web-grant.bats`, `test/skills/ai-personas-critique-eval.bats` (both adapter dirs) | 0 each | `$L/closure-genrep.txt`, `$L/closure-genrep-noskills.txt`, `$L/closure-lrfd.txt`, `$L/closure-webgrant.txt`, `$L/closure-eval.txt`, `$L/closure-eval-noskills.txt` |
| E5 (20:57:28Z) | `scripts/hermeticity-lint --root .` and `--json`; `bats -f anchor test/hermeticity-lint.bats` | 0 / 0 | `$L/lint-tree.txt`, `$L/lint-tree.json`, `$L/bats-anchors.txt` |
| E6 (~21:00Z) | `--closure` over every tracked `.bats`, with each adapter dir | 0 each | `$L/closure-all.txt`, `$L/closure-all-noskills.txt` |
| E7 (20:59:18Z) | `bats test/guides-paste-check.bats test/skills/code-review-factcheck-replication.bats test/scripts/skill-paths.bats test/scripts/utility-smoke.bats` | 0 (55 ok) | `$L/bats-misc.txt` |
| E8 (20:59:43Z to 21:05:51Z) | `timeout 590 scripts/health-check.sh` | 0 | `$L/health-check.txt` |
| E9 | `python3 -c "print(10627-146+266+17)"` and a numstat sum of the deleted files | 0 | inline (10764; 10764; si-libs 2725, the 20 tests 4408) |

---

## Claim 1: "Suppressed because some sourced paths are relative to the script's own dir, while shellcheck resolves them from where it runs (devcontainer-config/cc-push.sh sourcing cc-gitdir.sh, committed probes under docs/reviews/), and one probe sources a path built at run time."

**Location:** `.shellcheckrc:7-10`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named causes of SC1091 notes under `shellcheck -x` run from the repo root; does not establish that the parenthesised examples are exhaustive (they are not: 18 files outside docs/reviews/ hit the same cwd-resolution cause, e.g. `hooks/log-usage.sh`, `scripts/board.sh`), which the word "some" allows.
**Legibility-target:** for-author

`devcontainer-config/cc-push.sh:213-214` carries a script-relative hint: `# shellcheck source=cc-gitdir.sh` / `source "$CC_PUSH_DIR/cc-gitdir.sh"`. From the repo root, E1 reports `SC1091 (info): Not following: cc-gitdir.sh: openBinaryFile: does not exist`; with `-P SCRIPTDIR` it exits 0. Over the docs/reviews probes (E2), 12 SC1091 notes appear, 11 of them for `../../../test/skills/eval-helpers.bash` or `malformed-transcripts.bash` (hints such as `docs/reviews/execution-logs/acr-299727c-probes.sh:12` `# shellcheck source=../../../test/skills/eval-helpers.bash`, which resolve from the script's dir); under `-P SCRIPTDIR` only one remains, `docs/reviews/execution-logs/q058-648124c/esc.sh:18:48: note: Not following: ./fns.sh`, whose source is `. "$W/fns.sh"` (`esc.sh:18`) with `$W/fns.sh` written at run time (`esc.sh:14` `} > "$W/fns.sh"`). That is the "one probe sources a path built at run time".

**Evidence:** `.shellcheckrc:6-14`, `devcontainer-config/cc-push.sh:213-214`, `docs/reviews/execution-logs/q058-648124c/esc.sh:14-18`, `$L/sc-ccpush-norc.txt`, `$L/sc-ccpush-scriptdir.txt`, `$L/sc-probes-norc.txt`, `$L/sc-probes-scriptdir.txt`, `$L/sc-tree-norc.txt`

---

## Claim 2: "A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`)" — these are the live headless callers

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked executable code outside `archive/`, `runs/`, `docs/`; does not establish that no future or untracked caller exists, and does not cover interactive `claude` launches (e.g. `profiles/interview/install.sh:101` writes `exec claude "\$@"`, a wrapper, not a `-p` call).
**Legibility-target:** for-author

The only argv-building `claude -p` sites found are `scripts/lite-review.py:170` (`"claude", "-p",`) and `test/skills/generate-reports.bash:227` (`local -a claude_args=(-p --system-prompt-file "$SKILL_FILE"`) consumed at `:286` (`| claude "${claude_args[@]}" \`). Other hits for `claude -p` in code are comments, lint adapter JSON, or bats fixtures that write fake call sites (paraphrased — no quote available because the claim covers the absence of further callers, established by `git grep` over `*.sh`, `*.py`, `*.bash` for `-p`/`--print` near `claude` and for `claude` in command position).

**Evidence:** `scripts/lite-review.py:165-185`, `test/skills/generate-reports.bash:227-290`, `profiles/interview/install.sh:101`

---

## Claim 3: "gets the least access it needs: `--tools ""` and an empty cwd when it needs no tools; a `--tools` list with no write tool (Bash counts as one unless `--disallowedTools` denies it), in a temp directory, when it only reads; `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable. `--allowedTools` grants count too, and a web tool is network egress."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each rung against the two named callers' argv; does not establish live CLI semantics of `--add-dir` ("treated as writable", no live `claude` here, H3), and the one gap is lite-review.py's missing `--strict-mcp-config` (see below), which this claim's "least access" reading does not meet.
**Legibility-target:** for-author

lite-review.py is the no-tools rung: `"--tools", "",` and `cwd=empty_cwd,  # empty non-repo dir` inside `with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:` (`scripts/lite-review.py:167-178`). generate-reports.bash is the read-only rung: the runner tools come from `RUNNER_ALLOWED_TOOLS=(Read Grep Glob WebSearch WebFetch Agent)` (`test/skills/runner-contract.bash:16`), it runs in `temp_dir=$(mktemp -d)` (`generate-reports.bash:244-245`), and Bash is allowed only with `DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)` (`generate-reports.bash:137`), matching "Bash counts as one unless `--disallowedTools` denies it". Web tools are granted with `claude_args+=(--allowedTools "$WEB_GRANT")` (`:235-237`). The residue: the same rule's next sentence says `--tools` does not remove account MCP connectors, and lite-review.py's argv (`:169-176`) has no `--strict-mcp-config`, so the first named caller keeps account connectors it does not need. The research doc (`:169-171`) and commit 30aa4603's Notes record this as a follow-up; the rule as written reads as if both named callers already comply.

**Evidence:** `scripts/lite-review.py:165-185`, `test/skills/generate-reports.bash:137`, `:226-245`, `test/skills/runner-contract.bash:16-22`

---

## Claim 4: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does; `--restricted --safe-mode` drop the user's settings and hooks."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the repo's recorded observation and the argv that acts on it; does not establish the live CLI's behaviour (no live `claude` in this container), and does not establish that `--safe-mode` alone or `--restricted` alone covers "settings and hooks" (the record splits them: `--restricted` ignores settings files and so hooks, `--safe-mode` drops hooks among others).
**Legibility-target:** for-author

`test/skills/generate-reports.bash:76-84`:

```
#   --restricted        file tools confined to that directory, whatever the
#                       user's permission settings allow; user and project
#                       settings files (and so the user's hooks) are ignored
#   --safe-mode         no memory files, user skills, plugins, hooks or custom
#                       agents
#   --strict-mcp-config no account MCP connectors (Claude Docs create/update/
#                       delete leaked into every run without it, even under
#                       --tools ""; not --bare, which breaks subscription auth,
#                       FP-097)
```

and the argv carries all three: `--strict-mcp-config --restricted --safe-mode)` (`:228`).

**Evidence:** `test/skills/generate-reports.bash:75-89`, `:227-228`

---

## Claim 5: "A call that asks for JSON output is judged by its envelope (`is_error`, plus `subtype` where it is read), never by its exit code alone (log rows 24, 37)."

**Location:** `CLAUDE.md:10`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both callers' JSON paths; does not establish anything about generate-reports' plain-text (non-transcript) mode, which asks for no JSON and fails on exit code only.
**Legibility-target:** for-author

lite-review.py reads both fields and ignores the exit code except in an error message: `if env.get("is_error") or env.get("subtype") != "success":` (`scripts/lite-review.py:216`); `proc.returncode` appears only in `sys.exit(f"lite-review: claude output was not JSON (exit {proc.returncode})` (`:184`). generate-reports.bash, under `FIXTURE_TRANSCRIPT=1` (`--output-format stream-json`, `:230-231`), reads `is_error` only — `elif .is_error == true then "error" else "ok" end` (`:307`) — and also fails on exit code, `[ "$rc" -eq 0 ] || failure="claude exited $rc"` (`:291`). So "subtype where it is read" and "never by exit code alone" both hold.

**Evidence:** `scripts/lite-review.py:165-218`, `test/skills/generate-reports.bash:229-315`

---

## Claim 6: Row 93's references: decisions 005, 008, 010, 012, 020; log rows 24 (its `claude_headless_flags()` clause) and 57; "the owner asked to retire the loop (Q-350, its "Plus:" item)"; Q-423 [2] (retire now, port the two later, size-cap waiver); "two of its twenty jobs with no other home"; "had not run since June 2026"; both cited docs

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every record, row, Q-ID and path the row names; the "~10,600-line deletion" is the figure the owner waived (actual 10,764, Claim 10); does not cover the "Row 24's lesson" attribution (Claim 7).
**Legibility-target:** for-orchestrator-synthesis

All five records exist (`005-validation-step-self-improvement.md`, `008-…`, `010-si-rewrite-three-phase.md`, `012-…`, `020-self-improvement-loop-dogfoods-repo-process.md`). Row 24 (`log.md:48`): "built by a single `claude_headless_flags()` helper". Row 57 (`log.md:80`): "**The self-improvement loop (`scripts/self-improvement.sh`) will be resumed, not retired.**". Q-350's answer line in `docs/working/questions-archive.md`: "Plus: retire scripts/self-improvement.sh (roadmap Next 3)". Q-423: `Q-423: [2]`, option [2] "Retire, then port the two gaps … As [1], plus two later briefs", and [1]'s cost "This answer grants the size waiver"; its body "found 17 of its 20 jobs already have a home … Two do not". June 2026: the 2026-12-03 research says "Neither has run since the loop went dormant (newest archived round report, timestamped 2026-06-23)" (`research-2026-12-03…:104`). Both cited working docs exist.

**Evidence:** `docs/decisions/log.md:48`, `:80`, `:116`; `docs/working/questions-archive.md` (Q-350, Q-423 entries); `docs/working/research-2026-12-03-retire-self-improvement-research.md:102-105`, `:311-318`

---

## Claim 7: "Row 24's lesson stays in force through the reworded `CLAUDE.md` rule: a headless `claude -p` never passes `--bare`, gets the least access it needs, and a missing flag fails silently."

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what rows 24 and 37 say; does not judge whether the reworded rule fully preserves row 24's specifics (e.g. its sub-agent `--add-dir` finding).
**Legibility-target:** for-author

Row 24 is about write/read permissions failing silently ("Headless sessions do not inherit interactive defaults, and the two divergences fail *silently*", `log.md:48`) and never mentions `--bare`; the `--bare` lesson is row 37's ("NOT `--bare`, which disables OAuth", `log.md:61`). Precise version: "Rows 24's and 37's lessons stay in force…", as `CLAUDE.md:10` itself cites "(log rows 24, 37)".

**Evidence:** `docs/decisions/log.md:48`, `:61`, `:116`, `CLAUDE.md:10`

---

## Claim 8: "`scripts/lib/si-morning-summary.sh` was removed on 2026-12-06 with the self-improvement loop, and left Relevant paths then: the METRIC rows below no longer have a reader." / "…feed METRIC rows that `scripts/lib/si-morning-summary.sh` aggregated for precondition gating until the self-improvement loop was retired on 2026-12-06."

**Location:** `docs/spikes/invocation-logger-hook-point.md:19-21`, `:57`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the deletion (in the diff's deleted list) and the Relevant-paths edit; "no longer have a reader" is checked only as "no tracked script outside archive/ reads METRIC rows" by grep, not by tracing every log consumer.
**Legibility-target:** for-author

The deleted-files stat lists `scripts/lib/si-morning-summary.sh | 1678`, and the Relevant paths line now reads `**Relevant paths:** hooks/log-usage.sh, hooks/log-usage-post.sh, hooks/lib/usage-common.sh, docs/decisions/012-…` (`:21`). A grep for a METRIC reader in live scripts finds none (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-21`, `:57`

---

## Claim 9: "(`scripts/self-improvement.sh` had this bug until a9fa0ba6 fixed it on 2026-07-30; the script was removed on 2026-12-06.)" and the "(removed 2026-12-06 with the loop)" / "(Formerly: …)" notes

**Location:** `docs/thoughts/code-review-evaluation-state.md:31-32`, `:183`, `:385`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commit a9fa0ba6's date and that it replaced the filename-glob rubric selector; does not re-verify the doc's older body text.
**Legibility-target:** for-author

`git show -s a9fa0ba6`: `a9fa0ba61 2026-07-30 16:47:05 -0700 feat(code-review): evidence-gate Confirmed Good, label clean runs, fix rubric selection`; its diff to `scripts/self-improvement.sh` adds "The old selector was `ls -1 .../code-review-rubric*.md | head -1`" and `select_run_rubric() {` ("Select by CONTENT").

**Evidence:** `docs/thoughts/code-review-evaluation-state.md:385`; `git show a9fa0ba6 -- scripts/self-improvement.sh`

---

## Claim 10: "`git diff --stat --diff-filter=D d077d614...HEAD`: 33 files, 10,764 deleted lines (the 2026-12-03 doc's sum of 10,627, less the kept checklist's 146, plus `docs/working/q125-verify-check.sh`'s 266 that it counted apart and `json-utils.sh`'s 17)."

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:25-27`
**Type:** Configuration (arithmetic)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the total and each term; does not cover edited-line counts.
**Legibility-target:** for-author

`git diff --shortstat --diff-filter=D d077d614...HEAD` → `33 files changed, 10764 deletions(-)`. The 2026-12-03 doc's terms `(2052 + 2725 + 4408 + 383 + 414 + 280 + 146 + 219)` (`research-2026-12-03…:204`) sum to 10627 (E9); the checklist is `| guides/subtraction-checklist.md | 146 |` (`:125`) and 146 lines at d077d614; `219 (+266 under docs/)` (`:126`); 10627 − 146 + 266 + 17 = 10764 (E9).

**Evidence:** `docs/working/research-2026-12-03-retire-self-improvement-research.md:116-126`, `:203-205`; E9

---

## Claim 11: "`scripts/lib/json-utils.sh` (17 lines): its only caller was `self-improvement.sh` (`git grep json-utils` on the branch finds no live caller)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:14-17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file's source sites and its one function's call sites at d077d614 and HEAD; does not cover archive/ or runs/.
**Legibility-target:** for-author

At d077d614 the only source line is `scripts/self-improvement.sh:286:source "$SCRIPT_DIR/lib/json-utils.sh"`, and its sole function `jq_update_inplace()` is called only in `scripts/self-improvement.sh` (lines 243, 249, 258, 269, 1869). At HEAD, `git grep json-utils` outside archive/runs/docs/reviews finds only history docs and row 93.

**Evidence:** `git grep -n json-utils d077d614`, `git grep -n jq_update_inplace d077d614`

---

## Claim 12: "**Rewords** `CLAUDE.md` line 10 with section 4's wording, verbatim."

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "verbatim" word against HEAD's `CLAUDE.md:10`; does not fault the same doc's later, accurate account (`:116-121`).
**Legibility-target:** for-author

True at 9c392ac1, no longer at HEAD: section 4's text (`research-2026-12-03…`, section 4) reads "a `--tools` list with no write tool, in a temp directory … A call that asks for JSON output is judged by its envelope (`is_error`, `subtype`), not its exit code", while HEAD's `CLAUDE.md:10` adds "(Bash counts as one unless `--disallowedTools` denies it)", "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does; `--restricted --safe-mode` drop the user's settings and hooks", and "plus `subtype` where it is read), never by its exit code alone". The doc's own line 116 says "Section 4's wording (Path A there), with three additions from review pass 1", contradicting line 20. Precise version: "with section 4's wording plus three additions from review pass 1 (below)".

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20`, `:116-121`; `docs/working/research-2026-12-03-retire-self-improvement-research.md` section 4; `CLAUDE.md:10`

---

## Claim 13: The sweep table: "Command, run on the branch after the edits … The rest, per file, with what happened" (per-file hit counts and outcomes)

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:31-66`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the re-run sweep (the 12 names plus the 23 deleted `.bats` basenames, with the doc's history exclusions); does not cover the second, wider concept sweep (`:73-75`).
**Legibility-target:** for-author

Re-running the sweep at HEAD lists exactly the table's files with the same counts (e.g. `docs/decisions/log.md:6`, `docs/roadmap.md:15`, `docs/working/questions-archive.md:123`, `scripts/hermeticity/adapters/bash.json:2`, three DD transcripts at 1 each), and no un-tabled file. Two rows give pre-edit counts for a sweep stated to run "after the edits": `global-instructions/CLAUDE.md (1)` and `guides/sandbox-tool-map.md (2)` now have 0 hits (their pointer was repointed to `test/generate-reports.bats`), so they no longer appear in the sweep's output. Precise version: mark those two counts as the pre-edit hits.

**Evidence:** sweep re-run (inline, E-sweep at ~21:00Z); `global-instructions/CLAUDE.md:329`, `guides/sandbox-tool-map.md:4`, `:45`

---

## Claim 14: "before any adapter change, reported only two spawn sites: `test/auto-approve-allowed-commands.bats spawns: curl` and `test/lite-review-fix-drift-prompt.bats spawns: claude`, both direct … After it, the closures report `test/skills/generate-reports.bash spawns: claude` for both `generate-reports.bats` and `generate-reports-web-grant.bats`"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:79-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the closure spawn lines over every tracked `.bats` with and without `test/skills` (the no-test/skills adapter stands in for "before the change"); does not re-run at the pre-change commit itself.
**Legibility-target:** for-orchestrator-synthesis

E6 without `test/skills`: `1 test/auto-approve-allowed-commands.bats  spawns: curl`, `1 test/lite-review-fix-drift-prompt.bats  spawns: claude`. With it: the same two plus `2 test/skills/generate-reports.bash  spawns: claude`; E4 shows the two closures are `generate-reports.bats` and `generate-reports-web-grant.bats`.

**Evidence:** `$L/closure-all.txt`, `$L/closure-all-noskills.txt`, `$L/closure-genrep.txt`, `$L/closure-webgrant.txt`

---

## Claim 15: "the whole-tree lint stays green (138 files, no unstubbed spawns…)" / "`scripts/hermeticity-lint --root .`: 138 test files, no unstubbed network spawns."

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:98-99`, `:145`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint's verdict and count at HEAD; does not establish the count at 9c392ac1 (no test file was added since, so it is the same).
**Legibility-target:** for-author

E5: `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`, exit 0; `--json` gives `'checked': {'bash': 138, 'python': 1}`. 138 is the bash count; the command as quoted reports 139. Precise version: "138 bash suites (139 test files)".

**Evidence:** `$L/lint-tree.txt`, `$L/lint-tree.json`

---

## Claim 16: The anchors section: "indirect positive … the suite's own line has no `spawns:`; verified to fail with `test/skills` removed from `search_dirs`; direct positive …; stub-recognized: the whole-tree `--lang bash` lint exits 0"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:101-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three anchors and the without-test/skills failure of the first; does not establish that the stub anchor would fail under a stub-rule regression (not mutated).
**Legibility-target:** for-orchestrator-synthesis

With `test/skills` the closure has `test/skills/generate-reports.bash  spawns: claude` and the suite's line `test/generate-reports.bats` has no `spawns:`; without it the closure is the single line `test/generate-reports.bats`, so the anchor's `grep -qE '^test/skills/generate-reports\.bash[[:space:]]+spawns:.*claude'` (`test/hermeticity-lint.bats:896`) fails. E5's bats run: `ok 1 anchor: the closure of generate-reports.bats reaches generate-reports.bash, a claude call site`, `ok 2 …`, `ok 3 …`.

**Evidence:** `$L/closure-genrep.txt`, `$L/closure-genrep-noskills.txt`, `$L/bats-anchors.txt`, `test/hermeticity-lint.bats:891-920`

---

## Claim 17: "a `shellcheck --norc -x -i SC1091` run over the tree still reports `Not following` notes (for example `devcontainer-config/cc-push.sh` sourcing `cc-gitdir.sh` by a hint the run cannot open, and probes under `docs/reviews/`)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:110-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named examples (E1-E3); does not cover hosts with another shellcheck version.
**Legibility-target:** for-author

E3: 30 SC1091 notes in 18 live files, including `devcontainer-config/cc-push.sh:214:8: note: Not following: cc-gitdir.sh`; E2: 12 in docs/reviews probes.

**Evidence:** `$L/sc-tree-norc.txt`, `$L/sc-probes-norc.txt`

---

## Claim 18: "the envelope clause names `subtype` only where a caller reads it and keeps the exit code as an extra signal (fact-check)"; "`--strict-mcp-config` does, as `test/skills/generate-reports.bash:81-83` records"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:116-123`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line citation and the description of the three additions; does not re-verify the CLI facts (Claim 4).
**Legibility-target:** for-author

`generate-reports.bash:81-83` are `#   --strict-mcp-config no account MCP connectors (Claude Docs create/update/` … `--tools ""; not --bare, which breaks subscription auth,`; the three additions match HEAD's `CLAUDE.md:10` (Claim 12).

**Evidence:** `test/skills/generate-reports.bash:81-84`, `CLAUDE.md:10`

---

## Claim 19: "`scripts/skill-usage-report.sh` lost its only scripted caller with `flag-removal-candidates.sh`"; "`classify_skill_path` in `scripts/lib/skill-paths.sh`, whose only caller was the deleted morning summary"; "`scripts/lite-review.py` … lacks `--strict-mcp-config`"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:158-171`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers scripts/, hooks/, skills/, workflows/ at d077d614 and HEAD; test suites calling these are not "scripted callers" and are excluded.
**Legibility-target:** for-orchestrator-synthesis

At d077d614 `skill-usage-report` was invoked only by `scripts/flag-removal-candidates.sh:165` (`usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"`); `hooks/log-usage.sh` names it only in comments. `classify_skill_path` at d077d614: defined `scripts/lib/skill-paths.sh:86`, called only at `scripts/lib/si-morning-summary.sh:1123` (`classified=$(classify_skill_path "$path")`) besides `test/scripts/skill-paths.bats`; at HEAD only the definition and tests remain. lite-review.py's argv (`:169-176`) has no `--strict-mcp-config`.

**Evidence:** `git grep -n classify_skill_path d077d614`, `scripts/lite-review.py:169-176`

---

## Claim 20: "stub them in bats `setup()` via a PATH shim — see `test/generate-reports.bats` for the pattern."

**Location:** `global-instructions/CLAUDE.md:329`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the named suite's `setup()` builds a PATH shim; does not cover other suites.
**Legibility-target:** for-author

`test/generate-reports.bats:9-41`: `setup() {` … `mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"` … `cat > "$TEST_TMPDIR/bin/claude" <<EOF` … `chmod +x "$TEST_TMPDIR/bin/claude"` / `PATH="$TEST_TMPDIR/bin:$PATH"`.

**Evidence:** `test/generate-reports.bats:9-42`

---

## Claim 21: "subtraction-checklist.md — … It was written for the self-improvement loop, now retired; the dev cycle's deep audit will run a rewritten version."

**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the port is an owner-chosen roadmap item; does not establish it has been built.
**Legibility-target:** for-author

Q-423 [2]: "two roadmap Ideas: an outcome check in the cycle's claim spot-check, and a subtraction pass at the deep audit"; `docs/roadmap.md:132`: "**Subtraction pass at the deep audit** (owner, Q-423 [2], 2026-12-04)".

**Evidence:** `docs/roadmap.md:132`, Q-423 in `docs/working/questions-archive.md`

---

## Claim 22: "`docs/working/hypothesis-log.md` and `docs/working/hypothesis-backlog.md` — This repo's hypothesis records, kept as history since the loop that fed them was retired."

**Location:** `guides/cross-project-setup.md:45`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether each file is kept in the repo; does not judge the guidance not to copy them.
**Legibility-target:** for-author

`docs/working/hypothesis-backlog.md` is tracked, but `hypothesis-log.md` is gitignored (`.gitignore:30` `docs/working/hypothesis-log.md`) and not in the tree, so the repo keeps only one of the two; the log survives only in checkouts that already had it. Precise version: "the backlog is kept as history; the log (gitignored) only in old local checkouts".

**Evidence:** `.gitignore:30`, `git ls-files docs/working/hypothesis-*`

---

## Claim 23: "`scripts/` — Health checks (`health-check.sh`), which check this repo's own layout. (The self-improvement loop's scripts and its hypothesis tracking, listed here before, were retired on 2026-12-06.)" / "`guides/subtraction-checklist.md` — Written for this repo's retired self-improvement loop"

**Location:** `guides/cross-project-setup.md:44`, `:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the deletions and the checklist's origin; does not audit whether other `scripts/` entries are repo-specific.
**Legibility-target:** for-author

The deleted list includes `scripts/self-improvement.sh`, `scripts/flag-removal-candidates.sh`; the checklist's own text: "after each self-improvement round" (`guides/subtraction-checklist.md:8`).

**Evidence:** `guides/subtraction-checklist.md:8-10`

---

## Claim 24: "Cron / overnight runs (H5, unverified): overnight runs (cron; the self-improvement loop this caveat first named is retired) need reworking … decision 015 lists it as a Revisit trigger."

**Location:** `guides/devcontainer-setup.md:435-438`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the history (old heading "SI loop / cron") and decision 015's trigger; does not verify cron behaviour.
**Legibility-target:** for-author

The removed heading was `- **SI loop / cron (H5, unverified):**`; decision 015 still reads "If the SI loop cannot launch inside the container non-interactively (H5) → Revisit before relying on overnight isolation."

**Evidence:** `docs/decisions/015-cc-process-isolation-docker-devcontainer.md:108`

---

## Claim 25: "Pattern: `test/generate-reports.bats` (`mkdir "$TEST_TMPDIR/bin"`, write a stub script, prepend to `PATH`)" and the Relevant-paths repoint

**Location:** `guides/sandbox-tool-map.md:4`, `:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pattern's presence (the mkdir is `mkdir -p` with a second dir, immaterial); does not cover the drift check (it passed in E8).
**Legibility-target:** for-author

Same evidence as Claim 20: `mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"`, stub at `"$TEST_TMPDIR/bin/claude"`, `PATH="$TEST_TMPDIR/bin:$PATH"`.

**Evidence:** `test/generate-reports.bats:10-41`

---

## Claim 26: "The self-improvement loop this checklist names (its rounds, its Step 5, its hypothesis log) was retired on 2026-12-06 (owner answer Q-423 [2] in `docs/working/questions-archive.md`)."

**Location:** `guides/subtraction-checklist.md:3-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named items and the Q-ID's location; does not cover the "will run a rewritten version" plan (Claim 21).
**Legibility-target:** for-author

The checklist names "after each self-improvement round" (`:8`), "Step 5 of the self-improvement loop" (`:10`), and `### 1. Hypothesis log (docs/working/hypothesis-log.md)` (`:20`); Q-423 is in the archive with `Q-423: [2]`.

**Evidence:** `guides/subtraction-checklist.md:3-20`

---

## Claim 27: "Path-classification helpers shared with health-check and skill-usage-report."

**Location:** `hooks/log-usage.sh:17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live sourcers of `scripts/lib/skill-paths.sh`; does not cover tests.
**Legibility-target:** for-author

`scripts/health-check.sh:83` `source "$REPO_ROOT/scripts/lib/skill-paths.sh"` and `:114` `extract_skill_name "$1"`; `scripts/skill-usage-report.sh:19` `source "$SCRIPT_DIR/lib/skill-paths.sh"` and `:49` `name=$(extract_skill_name …)`; `hooks/log-usage.sh:64` `SKILL_NAME=$(extract_skill_name "$FILE_PATH")`.

**Evidence:** `hooks/log-usage.sh:17-19`, `:64-70`, `scripts/health-check.sh:83`, `scripts/skill-usage-report.sh:19`, `:49`

---

## Claim 28: "Path A (one approach dominates) and Path C (a build loop / overnight) render a static decision block and proceed without ever blocking."

**Location:** `patterns/requesting-user-input.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with `workflows/divergent-design.md`; does not cover build-loop.sh's own handling.
**Legibility-target:** for-author

`workflows/divergent-design.md:341`: "**Path C — tradeoff unclear, no human present (a build loop / any non-interactive overnight run).** Do **not** call `AskUserQuestion`".

**Evidence:** `workflows/divergent-design.md:319`, `:341`

---

## Claim 29: "#  10. (Retired with the self-improvement loop; later checks keep their numbers.)"

**Location:** `scripts/health-check.sh:60`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers section numbering and `main()`; does not cover external docs citing check numbers.
**Legibility-target:** for-author

Section headers run `# ── 9. Skill test-fixture coverage` (`:677`) then `# ── 11. Document freshness` (`:722`), 12, 13, 14; `main()` no longer calls `check_feature_integration`.

**Evidence:** `scripts/health-check.sh:56-66`, `:677`, `:722`, `:1043`, `main()`

---

## Claim 30: "Skip .claude/ as well as .git/: Claude Code parks its agents' nested git worktrees under .claude/worktrees/ (gitignored; the retired self-improvement loop also once used .claude/wt-*)."

**Location:** `scripts/health-check.sh:482-484`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the loop's history and the gitignore; Claude Code's own worktree location is taken from the repo's record (the loop's comment), not observed live.
**Legibility-target:** for-author

Commit 0a4e42d9 (2026-07-22) added to `scripts/self-improvement.sh`: `WORKTREE_BASE="${WORKTREE_BASE:-$REPO_DIR/.claude/wt}"` and "(Claude Code's own worktrees live in .claude/worktrees/)"; at d077d614 the script says "It used to be .claude/wt-<task>" (`:503`), moved by 1e277e0c (2026-11-20, "default worktrees under .worktrees/, not .claude/"). `.gitignore:39` is `.claude/`.

**Evidence:** `git show 0a4e42d9 -- scripts/self-improvement.sh`, `git show d077d614:scripts/self-improvement.sh` lines 502-504, `.gitignore:39`

---

## Claim 31: `_search_dirs_comment`: "test/skills is here so generate-reports.bats's GEN=… resolves to the runner: with the self-improvement loop retired, that is the tree's indirect claude call site, which test/hermeticity-lint.bats anchors. The dir also pulls test/skills/runner-contract.bash into every eval suite's closure (through eval-helpers.bash's variable-built source) … It is a fallback … resolution relative to the referring file still comes first."

**Location:** `scripts/hermeticity/adapters/bash.json:29-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers generate-reports.bats and one eval suite (ai-personas-critique-eval.bats) with and without the dir, and the whole-tree spawn set; "every eval suite" is inferred from 33 suites loading eval-helpers.bash, not run per suite; the "relative first" order is from the adapter comment at `:24`, not traced in the lint code.
**Legibility-target:** for-orchestrator-synthesis

E4: with the dir, `test/skills/ai-personas-critique-eval.bats`'s closure is `…eval-helpers.bash` + `test/skills/runner-contract.bash`; without it, runner-contract is absent. eval-helpers sources `source "$EVAL_HELPERS_DIR/runner-contract.bash"` (`test/skills/eval-helpers.bash:11`), a variable-built path. The generate-reports closure gains `test/skills/generate-reports.bash  spawns: claude` only with the dir, and it is the only indirect spawn in the tree (E6).

**Evidence:** `test/skills/eval-helpers.bash:5-11`, `$L/closure-eval.txt`, `$L/closure-eval-noskills.txt`, `$L/closure-all.txt`

---

## Claim 32: "The PATH-shim pattern (first from round-log-functions.bats, retired with the self-improvement loop; generate-reports.bats uses it now)"

**Location:** `scripts/hermeticity/adapters/bash.json:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the deletion and the present use; does not check which suite first used the pattern historically.
**Legibility-target:** for-author

`test/round-log-functions.bats | 242` is in the deleted list; generate-reports.bats uses the shape (Claim 20), and E5 shows its stub recognized.

**Evidence:** `test/generate-reports.bats:10-41`, `$L/lint-tree.txt`

---

## Claim 33: "The adapter's `search_dirs` list is only the fallback for a path built from a variable … `test/skills` joined it when the self-improvement loop was retired, so `generate-reports.bats`'s `GEN=".../test/skills/generate-reports.bash"` still reaches the runner it executes."

**Location:** `scripts/hermeticity/adapters/README.md:67-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 31.
**Legibility-target:** for-author

E4 with/without the dir (Claim 16).

**Evidence:** `$L/closure-genrep.txt`, `$L/closure-genrep-noskills.txt`

---

## Claim 34: "Success is judged from the JSON envelope (is_error, subtype), not the exit code"

**Location:** `scripts/lite-review.py:38-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `main()`'s success test; does not cover the non-JSON branch, which exits on decode failure.
**Legibility-target:** for-author

`if env.get("is_error") or env.get("subtype") != "success":` (`:216`); the exit code is never tested.

**Evidence:** `scripts/lite-review.py:165-218`

---

## Claim 35: "…aborted the whole report with no output — which a caller (then flag-removal-candidates.sh, since retired) read as "no removal candidates"."

**Location:** `scripts/skill-usage-report.sh:103-105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that flag-removal-candidates.sh ran this report and is deleted; the historical "read as no candidates" outcome is not re-run.
**Legibility-target:** for-author

`git show d077d614:scripts/flag-removal-candidates.sh`: `usage_script="${REPO_ROOT}/scripts/skill-usage-report.sh"` (`:165`); the file is in the deleted list.

**Evidence:** `git show d077d614:scripts/flag-removal-candidates.sh` lines 14, 165-192

---

## Claim 36: "only the **merged** report's header is a contract requiring the bolded form exactly (step 3 of "Merging replicate verdicts" below)." and "a reader matches a report to the reviewed commit and tells a genuine k=3 from a degraded run by exactly these field names (the self-improvement loop's Gate 1h parsed them until that loop was retired)"

**Location:** `skills/code-review/SKILL.md:510`, `:619-622`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cross-reference target and the contract test (E7); does not establish a live script parser of the fields (none remains, which the text no longer claims).
**Legibility-target:** for-author

`#### Merging replicate verdicts (most-severe-wins)` (`:547`); its step 3 (`:589`) holds "The header MUST carry … a bolded `**Commit:** <reviewed HEAD short SHA>`" (`:616-617`). Gate 1h's parse lived in `scripts/self-improvement.sh` (the deleted bats case grepped `CR_REPLICATION=$(sed`). E7 passed `test/skills/code-review-factcheck-replication.bats`.

**Evidence:** `skills/code-review/SKILL.md:500-511`, `:547`, `:589-622`, `$L/bats-misc.txt`

---

## Claim 37: Comment edits in tests: hermeticity-lint.bats anchor-section comment ("Its scripts were the tree's only INDIRECT call sites … The first anchor fails without that dir"), skill-paths.bats header ("helpers used by hooks/log-usage.sh, scripts/health-check.sh and scripts/skill-usage-report.sh"), code-review-factcheck-replication.bats ("The gate half of this case … went with the loop's retirement (Q-423 [2])")

**Location:** `test/hermeticity-lint.bats:884-890`, `test/scripts/skill-paths.bats:3-5`, `test/skills/code-review-factcheck-replication.bats:109-113`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the indirect-site claim at HEAD (E6) and the sourcers (Claim 27); "only INDIRECT call sites" before the retirement is taken from the d077d614 closures named in the deleted anchors, not re-run at d077d614.
**Legibility-target:** for-author

E6 with `test/skills` removed shows no indirect spawn; E4 shows the first anchor's line absent without the dir. Sourcers as in Claim 27. E7 passed all three suites' affected cases.

**Evidence:** `$L/closure-all-noskills.txt`, `$L/closure-genrep-noskills.txt`, `$L/bats-misc.txt`

---

## Claim 38: Paste-check fixture: removing `guides/pr-prep-quick-ref.md` yields "FAIL test/guides-paste-check.py lists a block no guide has: guides/pr-prep-quick-ref.md (## What this does"

**Location:** `test/guides-paste-check.bats:24`, `:194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite passing at HEAD; does not cover other fixtures.
**Legibility-target:** for-author

`test/guides-paste-check.py:79`: `('pr-prep-quick-ref.md', '## What this does'): 'a template',`; E7 ran the suite green.

**Evidence:** `test/guides-paste-check.py:79`, `$L/bats-misc.txt`

---

## Claim 39: "What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run); the multi-round context only adds the step-5 `## Hypothesis: this round's claim` section on top."

**Location:** `workflows/divergent-design.md:346`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with :319, :341, :344, :419, :445 and build-loop.sh's brief text; does not cover how a build loop files the question (its marker body, not questions.md directly).
**Legibility-target:** for-author

`:319` "so a non-interactive run — a build loop, or any `/away` batch — cannot hang"; `:341` "**Path C — tradeoff unclear, no human present (a build loop / any non-interactive overnight run).**"; `:344` "When the multi-round trigger applies, also emit the `## Hypothesis: this round's claim` section"; `:445` "Round claim *(optional — only when DD is invoked within a multi-round generation/picker context…)*". `scripts/build-loop.sh:2374`: "No clear winner: proceed on divergent design's Path C tentative pick".

**Evidence:** `workflows/divergent-design.md:319`, `:341-346`, `:445`; `scripts/build-loop.sh:2374`

---

## Claim 40: "no script reads the section (the self-improvement loop's morning summary, retired with that loop, did not either)"; "(the heading decision 012 pillar 1b requires; the retired self-improvement loop's script required it too)"; "(`docs/working/feature-ideas-round-1.md`) was a gitignored per-round output of the retired self-improvement loop"

**Location:** `workflows/divergent-design.md:344`, `:445`, `:611`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers d077d614's script and morning-summary text and `.gitignore`; does not cover archive/.
**Legibility-target:** for-author

`git show d077d614:scripts/self-improvement.sh` (~:778-783): "ROUND-LEVEL CLAIM — required final section (decision 012 pillar 1b): … append a section titled exactly: ## Hypothesis: this round's claim"; `si-morning-summary.sh` at d077d614 has no "round's claim" match. `.gitignore:28` `docs/working/feature-ideas-round-*.md`; the script wrote `docs/working/feature-ideas-round-$ROUND.md`.

**Evidence:** `git show d077d614:scripts/self-improvement.sh` lines 42, 751-783; `.gitignore:28`

---

## Claim 41: Commit messages d077d614..HEAD — 9c392ac1 ("the 20 loop-only test files", "Drop health check 10 and its bats case, the Gate 1h greps, the gate half of the replication contract case, and the deleted guide from the paste check", "Health check passes on the branch (fast and slow bats), and hermeticity-lint is clean", "confine-tests.sh cannot run in this container"); 30aa4603 ("Fix the seven amber rows of pass 1", lite-review follow-up); 053c9a62, a3740e8f

**Location:** `git log d077d614..HEAD`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Health check and lint re-run at HEAD 30aa4603, not at 9c392ac1 (later commits only touch docs/comments/one JSON comment and one search dir); confine-tests not re-run (decision 017 finding 1, per the commit).
**Legibility-target:** for-orchestrator-synthesis

The 20-file count matches the 2026-12-03 table (numstat sum 4408 over 20 files, E9). The diff drops `check_feature_integration`, five Gate 1h `@test`s in `test/cc-isolated-functions.bats`, the gate half of the replication case, and the paste-check entry. E8: `✓ Fast BATS suites passed`, `✓ Slow BATS suites passed`, `All checks passed.`, exit 0; E5 lint clean. The pass-1 rubric lists amber rows A1-A7 (`docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md:6` "7 amber item(s) fixed after pass 1").

**Evidence:** `$L/health-check.txt`, `$L/lint-tree.txt`, `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md:6`, `:27-33`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 12** (`docs/working/research-2026-12-06-retire-self-improvement-removal.md:20`): "section 4's wording, verbatim" no longer true after pass 1 added three clauses; the doc's own :116 says so. Say "section 4's wording plus three additions (below)".

### Mostly Accurate
- **Claim 3** (`CLAUDE.md:10`): the least-access ladder is met by generate-reports.bash, but the named caller `scripts/lite-review.py` lacks `--strict-mcp-config`, so it keeps account MCP connectors the same sentence says only that flag removes (known follow-up; the rule reads as if both callers comply).
- **Claim 7** (`docs/decisions/log.md:116`): "never passes `--bare`" is row 37's lesson, not row 24's; say "rows 24's and 37's lessons".
- **Claim 13** (`docs/working/research-2026-12-06-retire-self-improvement-removal.md:59-60`): sweep "after the edits" lists `global-instructions/CLAUDE.md (1)` and `guides/sandbox-tool-map.md (2)`, which are pre-edit counts (0 hits now).
- **Claim 15** (`docs/working/research-2026-12-06-retire-self-improvement-removal.md:98`, `:145`): lint reports 139 test files (138 bash + 1 python), not 138.
- **Claim 22** (`guides/cross-project-setup.md:45`): `hypothesis-log.md` is gitignored and absent from the repo; only the backlog is "kept as history".

### Unverifiable
(none; Claim 3's `--add-dir` "treated as writable" residue and Claim 4's live CLI semantics need a host `claude` run, which H3 rules out here — noted in their Scope fields)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-final-r1.md, structured per the code-fact-check skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: lite-review.py's missing `--strict-mcp-config` as a code change (pre-existing, recorded follow-up); `docs/roadmap.md:49` still cites "Q-350 R4 [1]" (roadmap left out of scope by the unit).
- Escalate: nothing
