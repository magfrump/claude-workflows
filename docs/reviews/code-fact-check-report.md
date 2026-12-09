# Code Fact-Check Report

**Commit:** 6310aa15
**Replication:** k=3, merged from code-fact-check-report-r1.md, -r2.md and -r3.md; the most severe verdict wins.
**Scope:** fix/q439-hermetic-git, `git diff main...HEAD`
**Checked:** 2026-12-08
**Summary:**
- 1 Incorrect: the "*.sample hooks" reason, in a comment and the commit message. It was fixed in 6311d1ca.
- 1 Mostly accurate: the top comment's "expect git to run them".
- Verified by execution: the hooksPath and templateDir mechanisms (each breaks a different 3 of the six tests); "all six fail on main"; "1..208, 0 not ok" with and without the hostile config; "an empty template dir broke 8"; and that unsetting GIT_TEMPLATE_DIR restores stock templates.
- Unverifiable here: the host's init.templateDir, and whether the host's git ships its built-in templates.
**Verdict stability:** all three replicates agree on every cluster.
