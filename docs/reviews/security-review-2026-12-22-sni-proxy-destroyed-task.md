Commit: 16882788

# Security review, pass 3 (final)

Condensed by the orchestrator from the subagent's returned report. Passes 1 and 2 are in the rubric (A2, A5, A6, A13, C1, C2, C6, C9).

**Verdict:** no findings within the code paths read. The draft leaves the decision about what may connect as it is; its cost is availability, which the doc states.

Looked at, and nothing filed:

- Admission and log shapes: today's code and the draft side by side, same result on seven inputs.
- Fail-open paths: an `OSError` after `ALLOW` closes both sockets, and no path reaches an upstream without the name check.
- Descriptor exhaustion and log flooding: reproduced in kind; both fail closed and are in the doc.
- Tracker entries kept alive: they belong to connections already admitted, and a firewall re-run ends the old proxy's relays.
- A reset passed on as an end of file: TLS's own close signal is what detects a cut answer, and the proxy gave no such signal before.

**Endorsement claims** (routed to fact-check): the same admit or refuse result on seven inputs; no leaked descriptors after 300 resets; `Too many open files` in the `FAIL` line at the limit.

**Out of scope:** hostile branch authors; tracker behaviour, which needs root.
