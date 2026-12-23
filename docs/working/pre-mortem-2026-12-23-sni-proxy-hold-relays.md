# Pre-mortem: the proxy holds its relays

Written before the change was reviewed; stories 1, 2, 4, 6 and 7 were changed or added after the review passes. Each story assumes it shipped and failed. The proxy is an enforcement file (it decides which outside names the sandbox reaches), so the bypass families come first. The threat model is S1 in `docs/constraints.md`: honest slips and outside parties' text are in scope, a deliberately hostile loop is not.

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

1. **"All outside access stopped for more than two minutes."** A burst left about 4,000 fully closed clients with open servers, faster than the check lets them go. Root cause: today a full collection frees them at once, and now each waits for the client's kernel to forget it. Guard: the proxy raises its descriptor limit from 1,024 to 8,192, it recovers by itself (measured), and the guide says what the log line means.
2. **"All outside access stopped and stayed stopped, and the log filled the disk."** Thousands of live clients half-closed and waited on servers that never answer. Root cause: no time limit, on purpose. While full, the log can grow by megabytes a second. Guard: the raised limit, and the log line. Next step: a still higher limit.
3. **"The late answer was still lost."** The firewall's connection tracker forgot the quiet connection despite the probes. Root cause: loopback tests cannot see the tracker. Guard: the host step.
4. **"An upload was cut short."** The check ended a relay whose client had closed after sending. It starts only after `pump()` has read the whole upload and handed it on, and closing still sends what the proxy holds. What is left: a server whose kernel has not yet received everything by then, and that speaks before reading on, loses the part not received. A client that closes with part of the answer unread causes the same loss at once, by its reset. Accepted: without a proxy both lose bytes the same way, no later.
5. **"Idle connections died in a network outage."** Probes gave up after about 15 minutes where a silent connection used to survive. Accepted: a longer outage usually ends the client's own wait too.
6. **"An answer lost its end."** The server closed without reading everything the client had sent, and a client that was still sending could lose more of the answer than on today's proxy: up to about 64 KB of a 200 KB answer, often several hundred KB of larger ones. The owner accepted this when only the 64 KB was known (Q-507), so the merge question must give the larger figures. Without a proxy the same shape loses as much of an answer up to about 1 MB, but often less of a larger one.
7. **"A program left and its connection stayed."** The server had stopped reading in the middle of the upload, so the check never started. Or what was left (at most 64 KB) fitted the proxy's own buffer: then the check did start, and freed only the client's descriptor. No worse than today [observed]. Guard: the raised limit.
