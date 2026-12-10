Commit: 2dbe0ada
Loop-pass short-circuit: used at 2dbe0ada
Fact-check runs: 1
# Code Review Rubric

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
