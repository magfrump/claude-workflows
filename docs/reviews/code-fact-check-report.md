# Code Fact-Check Report

**Commit:** dc231859
**Replication:** k=3 (merged from code-fact-check-report-r1.md, -r2.md, -r3.md; most-severe-wins)
**Scope:** fix/q429-host-test-fixes, `git diff main...HEAD`
**Checked:** 2026-12-08
**Summary:** 0 incorrect, 0 stale. Verified, by execution: the `rm` tty prompt, the 59cc4946 object, all four sites, the gate figures, and that the else-branch still exercises the refusal. Mostly accurate: the "(2.46+)" version gloss and "an older git takes the extension" (true before 2.45 only). Unverifiable here: the migrate branch, git 2.55's refusal, and the host's "hours".
**Verdict stability:** all three replicates agree on every cluster.
