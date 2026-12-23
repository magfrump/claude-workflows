Commit: 00e30e4f

# Security review, pass 1

Condensed by the orchestrator from the subagent's returned report. Line numbers are the research doc's at 00e30e4f. No HALT pattern matched.

**Verdict:** the draft opens no path past the allowlist in anything read or run, and descriptor exhaustion fails closed. The doc understated what exhaustion does.

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Collection was an accidental reaper; the draft puts no bound in its place. Run: 508 closed clients held, then no service (today's code: 41 descriptors, still serving). At the limit the log grows up to 1.3 MB/s. A path that dies after the end of file is acknowledged is held for good. | Medium | lines 123-125, 270 | High on the mechanism, low on likelihood |
| 2 | At exhaustion a `FAIL` line blames the name or the ipset (`[Errno 24] Too many open files (name unresolvable, or address not admitted by the ipset)`), so the digest would misfile it. The `CLOSE_WAIT` watch has no reader. | Low | lines 125, 270, 273 | High, medium |
| 3 | "A reset on either side ends both" fails while the other side is stalled; today's code does the same. | Low | lines 112, 271 | High |
| 4 | `natural.py` leaves its temp directory. | Informational | line 433 | High |

Recommended: keepalive with explicit values, or a cap on relays, or an accepted residual.

**Endorsement claims** (routed to fact-check): no edit between reading the hello and the ALLOW line except registering the task; suite and draft tests pass on the draft; at exhaustion no upstream connection was opened for an allowed or a denied name. Also read: no names or addresses from the real log in the doc.

**Out of scope:** behaviour behind the live firewall; a hostile same-uid loop.
