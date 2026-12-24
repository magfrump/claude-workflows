Commit: 16882788

# Performance review, pass 3 (final)

Condensed by the orchestrator from the subagent's returned report. Line numbers are the research doc's at 16882788. Passes 1 and 2 are in the rubric (A2, A5, A6, A14, C3 to C5, C7, C8).

**Verdict:** the draft trades a silent loss for a bounded, documented risk of running out of descriptors, far off at the recorded traffic. Neither finding shows the patch or the tests to be wrong.

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | The follow-up for piled-up relays needs a guessed time limit, but keepalive already gives an exact sign. The kernel marked the proxy's client socket closed 66.6 s after a full close, while a waiting half-closed client stayed in state 8 and got its answer after 100 s. | Medium | lines 113, 126, 131 | High on the signal, medium on priority |
| 2 | Keepalive also ends ordinary idle connections after an outage of about 15 minutes, where today they could resume. | Low | lines 129, 315-319 | High on the mechanism, medium on frequency |

Tests under load: 192 runs, 48 at a time, no failure, slowest 1.62 s.

**Endorsement claims** (routed to fact-check): expiry reaches the proxy as an error, and 30-second probes keep the tracker's entries. Both need root or a dropped path; the doc tags both as inferred.
