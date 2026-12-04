Commit: d7eaf13d
Fact-check runs: 1
# Code Review Rubric

**Scope:** docs/foreign-repo-first-open-check, 16566d88..d7eaf13d (pass 1, `--loop-pass`, full branch: no earlier rubric) | **Reviewed:** 2026-12-03 | **Status: 🔴 BLOCKED AT THE REVIEWED COMMIT** — one red, fixed in the commit after the pass; single-sample review; absence of findings is not an attestation

Delivery mode: self-read (one prose file). Fact-check k=1 (loop pass, decision 031). The fact-check and critic reports were returned in-session, not committed (this brief's Paths: none lands only its research doc and this rubric).

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The launch-time check covers only the tree checked out at launch; headless runs in worktrees, other branches and after in-session fetches load settings it never saw, so "fails closed" does not hold for the route §4 names as the gap | Security | High | security-reviewer F1 | research doc :88, :61, :117 | for-author | — | Fixed after pass 1 |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Parent-folder trust excludes nested git repositories; a foreign checkout gets its own dialog | Docs | Incorrect | fact-check C25 | for-author | — | Fixed after pass 1 | — |
| A2 | The trust dialog lists the allow rules and directories it grants; "lists nothing" is wrong | Docs | Incorrect | fact-check C26a | for-author | — | Fixed after pass 1 | — |
| A3 | This repo tracks listed files, so under the stated refusal rule its first launch refuses; "pays nothing" is wrong | Docs | Incorrect | fact-check C34 | for-author | — | Fixed after pass 1 | — |
| A4 | The command-bearing digest leaves out the scripts hooks and MCP commands run; lifecycle and test files are print-only; five listed files in no class | Security | Medium | security-reviewer F2; fact-check C37 | for-author | — | Fixed after pass 1 | — |
| A5 | `--setting-sources user` missing from the options; option D mis-costed (it would also stop the harness's own user-level hooks) | Security | Medium | security-reviewer F3; fact-check escalation | for-author | — | Fixed after pass 1 | — |
| A6 | The inventory extracts a closed key list; other helpers, non-command hooks, plugins, `.claude/workflows/*.js`, nested `.claude/`, subagent frontmatter run unshown | Security | Medium | security-reviewer F4; fact-check C6 | for-author | — | Fixed after pass 1 | — |
| A7 | The acknowledgement does not bind to the digest the owner read | Security | Medium | security-reviewer F5 | for-author | — | Fixed after pass 1 | — |
| A8 | `scan_vis` passes newlines, so a command string can forge inventory lines | Security | Medium | security-reviewer F6 | for-author | — | Fixed after pass 1 | — |
| A9 | "Closes the gap" overclaims; residuals (test and build code, other trees, instruction text, plugins) unlisted | Security | Medium | security-reviewer F7 | for-author | — | Fixed after pass 1 | — |
| A10 | Eleven wordings: subagent hooks not used before trust (C6); linker sentence (C7); marketplaces' own row (C9); fingerprint runs after `devcontainer up` (C17); egress includes registered profiles, quote is from `devcontainer.json` (C23); auditor skips non-text files under `.claude/` (C28); S10's recurring trust decision (C30); `jq` optional for `install.sh` (C32); both-trailers rule is the gate's (C35); architecture-review also diffs plainly (C36); class definitions (C37) | Docs | Mostly accurate | fact-check | for-author | — | Fixed after pass 1 | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Host walk unbounded; `@` imports must be resolved lexically, never read on the host | security-reviewer F8 | Informational | for-author | — | Fixed after pass 1 |
| C2 | Whether a trusted folder is re-asked after a pull changes its settings needs a live run | fact-check C26b (Unverifiable) | Low | for-author | — | Won't-Fix (§4 now says it is unverified; the B+E design does not depend on it) |
| C3 | Q-421 option [4]'s text begins "Nothing built", while the doc builds a host tool | fact-check escalation | Low | for-author | — | Fixed after pass 1 |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A default clone carries only sample hooks and a minimal `.git/config`; a tracked `*.md -diff` makes plain `git diff` print "Binary files … differ" while `--text --no-textconv --no-ext-diff` shows the change | ✅ Confirmed | executed probe, git 2.39.5, empty global config | fact-check C14, C18 (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

Security F1-F8 rest on read-static evidence and on the docs as fetched; none needs execution to stand as a doc finding.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only with no logic changes | `git diff --stat` shows one added `docs/working/*.md` file |
| api-consistency-reviewer | No public API surface touched | no exported symbol, schema, flag or config key changed |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc :61-65, :117 | FC C25, C26a, security F7 | distinct defects: the two Incorrects are doc facts; F7 is the overclaim, which states its own fix |
| 2 | research doc :82, :121-127 | FC C37, security F2 | distinct defects: C37 is class completeness, F2 the bypass through referenced scripts |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
