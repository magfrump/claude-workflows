Commit: 00e30e4f

# Performance review, pass 1

Condensed by the orchestrator from the subagent's returned report. Line numbers are the research doc's at 00e30e4f.

**Verdict:** no Critical or High finding. Pick 3 over 4 holds on resource grounds.

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | A reset does not end both sides when the surviving peer has stopped reading: either no pump raises, or `close()` waits to flush. Held 3 s later in all four stalled-then-reset cases, as today. | Medium | lines 19, 112, 197-201 | High |
| 2 | Hold time understated; keepalive and a higher descriptor limit not considered. 508 held at the 1,024 limit. | Medium | lines 113, 123-124 | High, medium |
| 3 | The doc's own warning rates are its best argument and go unused: about 19,000 connections, 16 days, at the worst cited rate. | Low | lines 100, 123 | Medium |
| 4 | The trigger for fix 4 is the outage itself, omits the `FAIL` form, and its early half has no reader. Log growth 418 KB/s at the limit. | Low | lines 125, 270 | High, medium |
| 5 | Memory not stated: 12.9 KB per quiet relay, 968 KB per relay stalled both ways. | Informational | line 123 | High |
| 6 | Tests fast (0.25 s) and stable (50 of 50, 30 of them under load); one fixed sleep could be a bounded wait. | Informational | lines 251-252 | High |

**Endorsement claims** (routed to fact-check): descriptors released after a reset when the other side is quiet; the drafted tests fail on today's proxy and pass on the draft.
