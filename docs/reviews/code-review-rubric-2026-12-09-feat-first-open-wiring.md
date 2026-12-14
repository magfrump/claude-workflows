Commit: 63b878a1
Loop-pass short-circuit: used at 2dbe0ada
Fact-check runs: 1, 3, 1, 3
# Code Review Rubric

**Pass 3 (final confirming pass, no `--loop-pass`, full branch at 63b878a1; the loop's third and last pass):** fact-check k=3 (r1 saved as `code-fact-check-report-2026-12-09-first-open-wiring-pass3-r1.md`; r2 and r3 came back as agent messages and are summarized here): no behavioural Incorrect; every pass-2 fix verified by execution. All four critics ran. Status at 63b878a1: 🔴 — one red (P3-R1), fixed in the pass-3 fix commit after the loop's last pass, so no review pass has seen that commit; the fix is pinned by a test that fails on 63b878a1.

| # | Finding | Source | Severity | Legibility-target | Status |
|---|---|---|---|---|---|
| P3-R1 | With errexit off (pass 2's P2-A4 fix), a walk list that could not be opened left nothing counted, and fo_check turned settings on for a checkout holding configuration (executed: `.mcp.json` with an `npx` server, list removed during the depth walk) | security #1 | Medium (🔴) | for-author | Fixed (pass-3 fix): fo_scan and fo_jq open their temp file onto a descriptor first and set FO_ERR on failure; new test "called as the launcher calls it (errexit off), a walk list that vanishes keeps settings off" fails on 63b878a1, passes after |
| P3-A1 | Wording: fo_tree comment (non-ASCII refused only where a configuration name stands; "a configuration name" spelled another way); research doc sizes (install.sh 1514, tool 416, 1038th line from the parse check), pre-mortem 5, header line, nested `.claude` link; guide digest coverage; cc-host-tool-sources.bats header | fact-check r1, r2, r3 | Incorrect (doc) / Stale / Mostly accurate | for-author | Fixed (pass-3 fix) |
| P3-A2 | Guide's parse-time refusal list omits `--trust-config`; `--help` line 130 columns and "64 hex digits"; no test of a wrong-length hex digest | api #1-#3 | Minor | for-author | Fixed (pass-3 fix): guide sentence, rewrapped `--help` and parser comment, launcher test passes `abc123` |
| P3-C1 | The errexit-off contract of fo_launch was pinned by no test | arch #1 | Minor | for-author | Fixed (pass-3 fix): the vanished-list test calls fo_launch `\|\| true` |
| P3-C2 | Containment rested on an unchecked `FO_WSR` assignment | arch #2 | Informational | for-author | Fixed (pass-3 fix): fo_scan sets FO_ERR when the checkout path cannot be resolved |
| P3-C3 | Routing prose drifts in function comments too | arch #3 | Informational | for-orchestrator-synthesis | Supports residual P2-C1 |
| P3-C4 | `--list` shows registrations but not acknowledgements | api #4 | Informational | for-author | Won't-Fix this unit (later enhancement) |
| P3-C5 | Locale ranges in the parse regex under a non-C UTF-8 locale untested | security (untested candidate) | Informational | for-author | Bounded: fo_trust compares exactly to the digest before writing |

Stage 2.5 was not run on pass 3: with a red open, no Confirmed Good row is asserted, and the security critic's routed claims (the parse check's refusals, mktemp failures failing closed) stay pending. Performance: no findings. Size after the pass-3 fixes: 424 changed code lines (pr-prep step 1a's count), over the 400 cap by review fixes and under the ~800 re-check limit. The fix-commit drift check (`lite-review.py`) was not run: lite review is deferred in this repo.

## Pass 2 (at 04852f1b)

**Pass 2 (final confirming pass, no `--loop-pass`, full branch at 04852f1b):** fact-check k=3 (reports `code-fact-check-report-2026-12-09-first-open-wiring-final-r1.md`, `-r2.md`, `-r3.md`, merged most-severe-wins): no Incorrect, no Stale; every pass-1 fix (R1, A1, A2, C1, C4) verified by execution in all three. All four core and structural critics ran (security, performance, api-consistency, architecture); Stage 2.5 ran one fact-check on the security critic's four endorsement claims (all Verified, executed). Status at 04852f1b: 🟡 — no red; the amber rows P2-A1 to P2-A4 below were fixed in the pass-2 fix commit, so a further confirming pass reviews that commit.

| # | Finding | Source | Severity | Legibility-target | Status |
|---|---|---|---|---|---|
| P2-A1 | Guide, fo_tree and guard comments, research decision 1 / pre-mortem 3: wording on what counts (instruction names under a `.claude/`, any `.claude/` in a nested checkout, digest coverage, the acknowledge command printed only when acknowledgeable, "applied as is") | fact-check r1 6, 25, 36, 38, 39b, 42; r2 7, 24, 25, 33, 34; r3 6, 7, 19, 20, 28 | Mostly accurate (🟡) | for-author | Fixed (pass-2 fix) |
| P2-A2 | `guides/devcontainer-setup.md` says the launcher checks two host tools; its list omits `cc-first-open.sh` (and `cc-verify.sh`); troubleshooting row and hook-test comment also stale; launcher comment "Both it and the cc-gitdir.sh" | api #1, #5; arch #3; fact-check r3 14 | Minor | for-author | Fixed (pass-2 fix) |
| P2-A3 | `--help` and the parser comment describe the parse-time value check only for `--profile`; a wrong-length lower-hex digest passed the parse; two wordings ("a launch" / "the launch") | api #2, #3 | Minor / Informational | for-author | Fixed (pass-2 fix): parse arm tests `^[0-9a-f]{64}$` and prints the value with %q; one wording |
| P2-A4 | `fo_launch` ran under errexit (right of `\|\|`) while `fo_trust` did not, so an unguarded failure inside the tool ended a launch silently | arch #1 (probed) | Minor | for-author | Fixed (pass-2 fix): `if [ "$action" = "launch" ]; then fo_launch ... \|\| true; fi`; FO_CLAUDE stays narrowed (set at source time and first in fo_launch) |
| P2-C1 | Header pointer named only fo_scan, fo_tree, fo_jq; the guide still restates the routing | arch #2 | Minor | for-author | Partly fixed: pointer names fo_variant and fo_cmd; guide trimmed only where it drifted. Residual: replace the guide's exhaustive lists with a pointer (research doc, Residuals) |
| P2-C2 | `install.sh` comment says `projects/` holds egress registrations only | arch #4 | Informational | for-author | Fixed (pass-2 fix) |
| P2-C3 | Advisory files in a nested checkout still pay ~5 forks each (fo_own new, ~2.8 ms) for lines past FO_SHOW the screen never shows; 52 s at 4,800 files (main fails the same fixture) | perf #1 | Low | for-author | Deferred: residual in the research doc (cap reads at FO_SHOW per group); fails closed, strict improvement on main |
| P2-C4 | Launch prints nothing during the scan (5.8 s on a 457k-entry tree) | perf #2 | Informational | for-author | Won't-Fix this unit (cosmetic; residual) |
| P2-C5 | fo_tree's extglob arm ~O(L^2) on paths repeating `/.claude/` (455 ms at 10 KB), carried from main | perf #3 | Informational | for-orchestrator-synthesis | Won't-Fix: bounded, fails closed |
| P2-C6 | Guard tests `.claude/` in exact case, find's link predicates in any case (as on main) | arch #5 | Informational | for-orchestrator-synthesis | Residual: table-driven test |
| P2-C7 | cc-first-open.sh at 414+ lines meets the 2026-12-09 C10 revisit trigger (tool past 400) | arch #6 | Informational | for-orchestrator-synthesis | For the dev cycle (research doc) |
| P2-C8 | A revert leaves `projects/*.first-open` files that main's `--list` misreads | arch #7 | Informational | for-orchestrator-synthesis | Note: a revert's commit body says `rm ~/.config/claude-devcontainer/projects/*.first-open` |
| P2-C9 | API: "on" line's "a nested checkout's other files aside" | api #4 | Informational | for-author | Won't-Fix: accurate, pinned, explained in the guide |

Pass-2 Confirmed Good (Stage 2.5, executed): advisory greps never print an outside link target's contents (fo_own); fo_variant refuses a non-leftmost case variant and compares glob metacharacters literally; `--trust-config` refuses `#`, empty, non-hex and flag values with exit 2 before any action; the launcher's sourcing passes `source_lines_ok` and `verify_host_tools` refuses a manifest with no `cc-first-open.sh` entry. Security critic: no findings. Unverifiable (all replicates): what `--setting-sources user` drops inside Claude Code — the owner's host check.

## Pass 1 (at 2dbe0ada, `--loop-pass`)

**Scope:** feat/first-open-wiring, full branch `git diff refs/heads/main...HEAD` (pass 1, `--loop-pass`, at 2dbe0ada; no earlier rubric for this branch, so full scope). Delivery mode: self-read (the diff alone, about 14k tokens, saved once to a shared file every agent read; enclosing files read by each agent). | **Reviewed:** 2026-12-09 | **Status: 🔴 DOES NOT PASS** — 1 red item unresolved as reviewed (R1, fixed in the pass-1 fix commit, to be re-reviewed)

Pass 1: fact-check k=1 found a behavioural Incorrect (R1), so the pass short-circuited (the loop's one short-circuit). The security critic ran anyway, because the diff touches enforcement files (mechanic 7). The fact-check and security reports came back as agent messages and are summarized here, not saved verbatim.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The reordered case arms sent every instruction- or advisory-named path (`CLAUDE.md`, `AGENTS.md`, `.envrc`, `.gitattributes`, `.gitmodules`, `.lfsconfig`, `.devcontainer`, `.vscode/tasks.json`) under any `.claude/` outside a configuration tree to the listing arms, not only in a nested checkout. So `.claude/hooks/AGENTS.md`, `.claude/café/CLAUDE.md` and a link `.claude/hooks/.envrc -> /etc/hostname` left settings on with no screen, where main counted them (and refused the outside link) | Security / Fact-check | Incorrect (behavioural, High); Medium | fact-check claims 5, 7, 9, 16; security #1 | `devcontainer-config/cc-first-open.sh:285-297` | for-author | — | Fixed (pass-1 fix): the listed-name arm sends a path to fo_tree in a configuration tree of any case, or under any `.claude/` except its rules and `CLAUDE.md` and a nested checkout's other files; three new assertions (a plain `.envrc`, `café/CLAUDE.md`, an outside `.envrc` link under `.claude/hooks/`) fail on 2dbe0ada |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `--trust-config` took any next word as its digest: `cc-isolated --trust-config '#' --bless` ran a bless (executed), the class `--profile` already guards (`cc-isolated.sh:803-804`) | Security | Medium | security #2 | for-author | — | Fixed (pass-1 fix): a `#` value gets the pasted-comment error and a non-hex value a usage error, at parse time; the launcher case pins both and that the manifest is unchanged | — |
| A2 | The owner's host paste in the research doc fails in interactive zsh: inline `# notes` become arguments (`cc-isolated` exits 2) and `read -rp` means "read from coprocess" | Documentation | Incorrect (doc) | fact-check claim 21 | for-author | — | Fixed (pass-1 fix): notes moved to prose, `printf ...; read -r D` | — |
| A3 | Comments and docs on the routing: fo_tree's and the catch-all arm's comments, the "on" line's "no ... link under .claude", the guide's nested-checkout sentence, decision 1 and pre-mortem 3, the `--list` test named as testing the launch refusal, the guide's limits list missing the 1 MiB `FO_MAX_BYTES` | Documentation | Incorrect / Mostly accurate | fact-check claims 6, 7, 9, 16, 18, 24, 25, 29, 34 | for-author | — | Fixed (pass-1 fix) | — |
| A4 | Commit 2dbe0ada says the guide section and launcher tests were applied unchanged from facc8648; both were edited after | Documentation | Mostly accurate | fact-check claim 36 | for-author | — | 🟡 Accepted-immutable | The branch may only add commits; the research doc's plan records the edits. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `"${FO_CLAUDE[@]}"` with an empty array aborts under `set -u` on bash before 4.4 (`cc-isolated.sh:1018`) | security #3 | Informational | for-author | — | Fixed (pass-1 fix): `${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"}` |
| C2 | Check-to-use window: fo_own and fo_rec resolve, then grep/awk/jq reopen; a process left in a running container could swap in a FIFO and hang an advisory grep | security #4 | Informational | for-author | — | Won't-Fix: availability only; that process already holds the container uid (S1); the 2026-12-04 doc's residual covers the mid-container window |
| C3 | Host tools hashed, then reopened to source (`cc-isolated.sh:752-756`) | security #5 | Informational | for-author | — | Out of scope (S1: same-uid host writer) |
| C4 | The nested-checkout exclusion matched `worktrees` in any case (`-ipath`), wider than documented | security #6 | Informational | for-author | — | Fixed (pass-1 fix): `-path` for the exclusion, and the arm guard tests `/$p` in exact case |
| C5 | Test 12 (`FO_TIMEOUT=1`) failed once under load average about 9, then passed three reruns | author's test run | Low | for-orchestrator-synthesis | unit 1 rubric C24 | Known load-sensitive case |

---

## ↩️ Considered Overrides

Rows of `docs/reviews/override-log.md` dated 2026-12-07 and 2026-12-09 for `feat/first-open-check` and `feat/first-open-host-tool` match this diff by location; none was re-raised. C15 (advisory names in a worktree under `.claude/`, Won't-Fix) and A9/A15 (Deferred) are the items this unit resolves.

## ✅ Confirmed Good

None asserted on a loop pass (Stage 2.5 skipped; the security critic's endorsement claims stay pending execution verification).

## ⏭️ Skipped Core Critics

| Critic | Reason |
|---|---|
| performance-reviewer | loop-pass short-circuit (behavioral red confirmed) |
| api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) |
| architecture-review | loop-pass short-circuit (behavioral red confirmed) |

## 🧩 Composition check

| Cluster | Fragments | Disposition |
|---|---|---|
| `cc-first-open.sh:283-298` | fact-check 5, 7, 9, 16; security #1 | distinct defects: each states the same mechanism (the `;;&` guard lacked the nested-checkout test) and its fix in full; recorded as one row, R1 |
