Commit: 37006643

# Code Fact-Check Report (replicate r2, final confirming pass)

**Repository:** claude-workflows (branch fix/lite-review-list-envelope)
**Scope:** 1be1ed7c..37006643
**Checked:** 2026-12-15
**Total claims checked:** 26
**Summary:** 22 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Saved by the orchestrator as a summary of the replicate's returned report (agents return reports, they do not write files); per-claim verdicts are carried in the merged report, code-fact-check-report-2026-12-15-lite-review-list-envelope.md. Execution logs were in the replicate's scratch dir. No real claude was run.

Mostly accurate: research doc :21 stub refuses any argv but run_claude()'s (it accepts any non-empty system prompt); commit 8d8a2b70 'keeps what the call printed'; commit 37006643 'recorded ... with a revisit trigger' (only the init-metadata note has one).
Unverifiable: research doc :28, the CLI-history recall (already labelled unverified).
Incorrect / Stale: none.
