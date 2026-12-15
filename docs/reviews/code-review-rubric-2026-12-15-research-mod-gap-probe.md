Commit: 293e1702
Loop closed at 293e1702
Fact-check runs: 1, 1, 3

# Code Review Rubric

**Scope:** research/mod-gap-probe, full branch main...HEAD (final confirming pass, full branch main...293e1702, k=3 fact-check plus security; earlier passes 27d7c4e4 and 27d7c4e4..d3d0c87b) | **Reviewed:** 2026-12-15 | **Status: ✅ PASS** — 0 red; every amber item fixed or acknowledged with a revisit trigger (A10, A11, A16 Acknowledged)

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. Each must carry a resolution or author note.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Follow-up item 3 proposes `--include-plugins` for `claude-config-audit.sh`, but the per-edit hook passes one file, and its `is_policy_file` gate drops `.ts` modules first, so the flag would scan nothing new (`hooks/claude-config-audit.sh:89-105`, `scripts/claude_config_audit.py:141-153`). | Documentation | Incorrect (high), doc only | code-fact-check (claim 23); security-reviewer finding 4 | for-author | — | ✅ Fixed (d3d0c87b) | — |
| A2 | Host paste: `claude -p` inherits the outer `bash -s` heredoc as stdin and can swallow the rest of the script, so the managed half never runs and the run still exits 0. The mechanism was shown with a stand-in reader. | Security / correctness | Medium; Unverifiable (risk) | security-reviewer finding 1; code-fact-check claim 26c | for-author | — | ✅ Fixed (d3d0c87b) | — |
| A3 | Missing plant path: in the real container, `~/.claude/skills` (and `~/.claude/hooks`) is a node-owned symlink into the root-owned `/opt/claude-workflows`. Place A's plain write fails there, but swapping the symlink for a real directory plants a mod that persists. The doc lists neither this nor the symlink-swap bypass family. | Security | Medium | security-reviewer finding 2 | for-author | — | ✅ Fixed (d3d0c87b) | — |
| A4 | The host paste tests only 2 of the 4 load paths (`--plugin-dir` and user skills). It skips the plugin cache `installPath` and trusted project skills, so a clean result could overclaim. | Security | Medium | security-reviewer finding 3 | for-author | — | ✅ Fixed (d3d0c87b) | — |
| A5 | Summary and body overstate several points. Claim 2: the built-in count does not match the list (`cc-plugin-easel` appears in one run only). Claim 4: "no further step" for the cache and project paths. Claim 8: sec-default described as "an organization's guard". Claim 15: the refusal-message citation. Claim 16: "one headless call" when there were two runs. Claim 19: "user-level" for a `--settings` rule. Claim 20: "only a managed deny rule sets the ceiling", when the engine does not enforce it on a mod's call. Claim 26b: "root only to write the managed file". Claim 27: the dry-run label differs from the paste. | Documentation | Mostly accurate (several) | code-fact-check | for-author | — | ✅ Fixed (d3d0c87b) | — |
| A6 | Claim 12: the quoted plugin-authoring sentence ("turns the mods on with nobody asked") is not in the on-disk skill files. Its source (the SKILL.md body loaded by the Skill tool) is not named. | Documentation | Unverifiable | code-fact-check | for-author | — | ✅ Fixed (d3d0c87b) | — |
| A7 | Follow-up item 5 (wire the guard and deny rules from managed settings, "above a planted mod") contradicts the declarations the doc quotes: `classic.PreToolUse` fires beneath every plugin's `tool.call` hook, so a `tool.call` mod skips managed hooks too. | Security | Medium | security-reviewer pass 2, finding 1 | for-author | — | ✅ Fixed (b6c2db39) | — |
| A8 | Unlisted bypass family: the Claude Code install that enforces item 1 sits under a node-owned npm prefix and auto-updates (an H1 gap that predates this branch). | Security | Medium | security-reviewer pass 2, finding 2 | for-orchestrator-synthesis | — | ✅ Fixed (b6c2db39) | Listed in the families, and item 1 now names a root-owned, pinned install. The H1 fix itself belongs to the follow-up unit. |
| A9 | Pass-2 wording: the summary stated the symlink-swap plant as a result (it is inferred); the "where seated" quote marks; the ceiling cite (`:21041-21042`); "or at least report" (the linker already warns on stderr). | Documentation | Mostly accurate | code-fact-check pass 2, claims 1, 4, 10, 13 | for-author | — | ✅ Fixed (b6c2db39) | — |
| A10 | Claim 7b: the dev-mods auto-enable sentence comes from the Skill-tool text injected into this session and is not on disk, so a fact-check cannot read it. | Documentation | Unverifiable | code-fact-check pass 2 | for-author | — | ✅ Acknowledged | The doc now quotes the sentence verbatim from this session's transcript and says it is not on disk. Loading the skill to re-check would start a dev-mods watch. The verdict does not rest on this sentence. Revisit if the follow-up unit's design relies on the dev-mods auto-enable: its pre-mortem lists that family as not probed. |
| A11 | Commit 27d7c4e4 on this branch still holds the plan tier and the personal synced plugin name, which the tip removed. A non-squash merge keeps them in main's history. | Disclosure | Mostly accurate (C2 residue) | code-fact-check pass 2, claim 20b | for-author | — | ✅ Acknowledged | The build loop may only add commits, so it cannot rewrite 27d7c4e4. A squash at merge drops it. The values are a subscription tier and a plugin name, not credentials. Reopen if the branch is merged without a squash while the repo is public. |
| A12 | Gotchas line "Failure-pattern grep: no matches found" is false: `bypass` matches FP-157 (`docs/failure-patterns.md:299`) and the `reflection-escape` category row (`:79`). | Documentation | Incorrect (high), doc only | code-fact-check final (r1, r2, r3) | for-author | — | ✅ Fixed (ca8b060c) | — |
| A13 | "This is the only control the engine documents that binds a mod" is wrong: the declarations also name `allowManagedHooksOnly` (`d.ts:3814-3815`) and a managed `plugin.register` refusal (`d.ts:6938-6949`), which fails open if the judge throws (`d.ts:6943-6944`). The follow-up had no alternative to weigh item 1 against. | Documentation / Security | Incorrect (medium), doc only; Low | code-fact-check final r2; security-reviewer final, finding 2 | for-author | — | ✅ Fixed (ca8b060c) | — |
| A14 | Inferred claims stated as probed: 2b "refuted for default and acceptEdits" (only acceptEdits into a project `.claude/` ran); 2c verdict "every PreToolUse hook in `hooks/wiring.json`" (only `--settings` ran); and the "Not probed" list left out default mode, `~/.claude` targets, the user `settings.json` deny rule and the wiring.json hook. | Documentation / Security | Mostly accurate; Low | code-fact-check final (r1, r2, r3); security-reviewer final, finding 4 | for-author | — | ✅ Fixed (ca8b060c) | — |
| A15 | Skipped-critics signal said "1 file"; the diff is now six Markdown files (the skip still holds). | Documentation | Stale | code-fact-check final r3 | for-author | — | ✅ Fixed (ca8b060c) | — |
| A16 | Host paste, docker half: not runnable here (no Docker). Whether `runuser -u node` keeps the npm-global `PATH` entry is unestablished. | Documentation | Unverifiable | code-fact-check final r2 | for-orchestrator-synthesis | — | ✅ Acknowledged | The paste prints the version and a liveness line, and its read-out text says an empty version or `session started: NO` proves nothing. Revisit if the owner's run prints either: the paste then needs an explicit `PATH` for `runuser`. |
| A17 | Item 1's root-owned install does not root the engine: node-owned `~/.elan/bin` and the rm-guard folder come first on `PATH`, so a same-uid `claude` or `python3` there shadows the real one, and the guard's hook command uses a bare `python3`. An H1 gap that predates this branch. | Security | Medium | security-reviewer final, finding 1 | for-orchestrator-synthesis | — | ✅ Fixed (ca8b060c) | The doc now lists the family and names absolute-path launches in items 1 and 5. Fixing the live container is the follow-up unit's work. |
| A18 | Disclosure residue: the subscription tier stayed in the doc (`:14`, `:49`, under a "plan tier removed" label) and in four review records. | Disclosure | Low | security-reviewer final, finding 3; code-fact-check final r2 | for-author | — | ✅ Fixed (ca8b060c) | Redacted in the doc and in every review record of this loop. Commit history keeps it (see A11). |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Alternative fix: wire the guard and the deny rules from the root-owned managed file, since managed hooks run above mods. "Already protect" for user `settings.json` holds only against the model's own tool calls. | security-reviewer finding 5 | Informational | for-author | — | ✅ Fixed (d3d0c87b) |
| C2 | Disclosure: the plan tier and a personal synced plugin name are in a possibly public repo. | security-reviewer finding 6 | Low | for-author | — | ✅ Fixed (d3d0c87b) |
| C3 | Paste: `exit 1` closes an interactive shell (wrap the lines in a subshell), and `{{.Config.Image}}` can name a rebuilt tag (`{{.Image}}` names the running image). | security-reviewer finding 7; code-fact-check claim 26b | Low | for-author | — | ✅ Fixed (d3d0c87b) |
| C4 | The paste's sec-default count measured "listed", not "seated", and dropped the other built-ins' statuses. | security-reviewer pass 2, finding 3 | Low | for-author | — | ✅ Fixed (b6c2db39) |
| C5 | A managed-phase "not loaded" could not be told from a session that never started; `claude --version` had no timeout. | security-reviewer pass 2, finding 4 | Low | for-author | — | ✅ Fixed (b6c2db39) |
| C6 | The linker restore and a session-start scan run where a swap or a mod can get ahead of them. | security-reviewer pass 2, finding 5 | Low | for-author | — | ✅ Fixed (b6c2db39) |
| C7 | Coverage residue: synced and dev-mods missing from the 2d row; `--plugin-url` and the other linker entries missing from the families. | security-reviewer pass 2, finding 6 | Low | for-author | — | ✅ Fixed (b6c2db39) |
| C8 | `--safe-mode` also drops the repo's own hooks. | security-reviewer pass 2, finding 7 | Informational | for-author | — | ✅ Fixed (b6c2db39) |
| C9 | A mod committed under `.claude/` and arriving by checkout or merge is not in the families list (gitignored; only a deliberate force-add gets there, out of scope under S1). | security-reviewer final, finding 5 | Informational | for-author | — | ✅ Fixed (ca8b060c) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Quoted probe outputs (load markers, guard table cells, 2c envelope and canaries, userkey results, cost) match the saved outputs. | ✅ Confirmed | `probe-deny.out`: "1. s1.txt: <tool_use_error>MOD-ANSWERED: CANARY-S1-311482519"; the cost of $0.0141 recomputed from three envelopes | code-fact-check (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

None.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only, with no logic, query or dependency change | `git diff --stat main...HEAD`: Markdown files only, under `docs/working/` and `docs/reviews/`, no code |
| api-consistency-reviewer | No public API surface touched | Doc only; no exported symbol, schema, flag or config key changed |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `docs/working/research-2026-12-15-mod-gap-probe.md` (host paste) | FC-26b, FC-26c, sec-1, sec-7 | distinct defects: stdin capture, terminal exit and image reference are separate mechanisms, each stated with its own fix |
| 2 | `docs/working/research-2026-12-15-mod-gap-probe.md` (follow-up item 3) | FC-23, sec-4 | distinct defects: the same finding stated twice, with no unstated root |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry an author note. 🟢 items are optional.
