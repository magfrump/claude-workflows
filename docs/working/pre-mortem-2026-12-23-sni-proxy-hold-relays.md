# Pre-mortem: the proxy holds its relays

Written before the change was reviewed. Each story assumes it shipped and failed. The proxy is an enforcement file (it decides which outside names the sandbox reaches), so the bypass families come first. The threat model is S1 in `docs/constraints.md`: honest slips and outside parties' text are in scope, a deliberately hostile loop is not.

## Ways a refused name could get through

| Family | Covered? |
|---|---|
| The name check is skipped, reordered or reads something else | Yes. The diff does not touch `parse_sni`, `Allowlist`, the lookup or the connect; the refusal tests pass unchanged |
| A held relay is reused for another name | Yes. A relay is one accepted socket and one upstream socket; nothing takes a relay out of `RELAYS` to use it |
| Exhaustion makes the check fail open | Yes. A connection that cannot be accepted, resolved or connected is never spliced |
| A relay outlives an allowlist change | Unchanged. A new allowlist comes with a restart, which ends every relay |
| More data leaves on an admitted connection | Unchanged. The bytes were always the client's own; probes carry none |

No family is uncovered.

## Ways allowed names could be cut off

1. **"All outside access stopped for two minutes."** A burst left about 500 fully closed clients with open servers, faster than the check lets them go. Root cause: today a full collection frees them at once, and now each waits for the client's kernel to forget it. Guard: it recovers by itself (measured), and the guide says what the log line means.
2. **"All outside access stopped and stayed stopped."** Hundreds of live clients half-closed and waited on servers that never answer. Root cause: no time limit, on purpose. No guard but the log line. Next step: a higher descriptor limit.
3. **"The late answer was still lost."** The firewall's connection tracker forgot the quiet connection despite the probes. Root cause: loopback tests cannot see the tracker. Guard: the host step.
4. **"An upload was cut short."** The check ended a relay whose client had closed after sending. Root cause would be looking before the upload was handed on. Guard: it starts only after `pump()` has passed the end of file on, and closing still sends what the socket holds.
5. **"Idle connections died in a network outage."** Probes gave up after about 15 minutes where a silent connection used to survive. Accepted: a longer outage usually ends the client's own wait too.
