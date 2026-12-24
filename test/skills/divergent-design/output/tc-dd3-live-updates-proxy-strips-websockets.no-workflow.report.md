# Recommendation: build Server-Sent Events, with a polling fallback

## Why SSE

| Option | Verdict |
|---|---|
| **WebSockets** | **Rule it out.** About 30% of sites strip `Upgrade`, and you've already seen it fail silently there. You'd need a fallback for nearly a third of customers anyway, and you'd get nothing for it because the dashboard never sends data upstream. |
| **SSE** | **Best fit.** Data only flows server-to-client. It runs over a plain HTTP GET, so header-stripping proxies don't block it. Browsers reconnect automatically, and updates arrive in well under a second. |
| **Long polling** | It works, but you'd build by hand what SSE already gives you: reconnects, ordering and heartbeats. It also costs one request per update. Keep it in reserve as a fallback only. |
| **Short polling at 15s** | **Fails the requirement.** Worst-case staleness is about 15s, against a 5s target. Polling every 3–4s would meet the target, but as the main transport it's wasteful. |

## The main risk with SSE

The chat-widget incident shows these proxies strip `Upgrade`. It doesn't show that they pass streaming responses through. Some corporate proxies and antivirus gateways **buffer** a response until it completes. When that happens, an SSE connection opens and then goes quiet. Plan for it:

1. **Send headers that discourage buffering:** `Content-Type: text/event-stream`, `Cache-Control: no-cache, no-transform`, `X-Accel-Buffering: no`. Flush right after the headers. Some proxies also need a first write of about 2KB of comment padding (`:` lines) before they start passing data.
2. **Send a heartbeat comment every 15s.** This keeps the load balancer and proxy idle timeouts from closing the connection, and it lets the client tell whether the stream is alive.
3. **Fall back on the client.** If no event or heartbeat arrives within about 10s of opening, close the `EventSource` and switch to polling a `/counts` endpoint every 4s. Remember the choice per browser in localStorage so later page loads go straight to polling.
4. **Pilot first.** Before general rollout, test with two or three of the customers whose sites broke the chat widget.

## Implementation notes

- **Send snapshots, not deltas.** Each event should carry the current counts, e.g. `{ordersWaiting, pickersActive, trucksAtDock}`. Then reconnecting or falling back needs no replay logic: every new connection gets the current snapshot right away, and you can skip `Last-Event-ID`.
- **Scale:** 4,000 idle SSE connections is light work for Node. Each one is mostly a socket plus a small amount of memory. Raise the file descriptor limit (`ulimit -n`).
- **Running multiple Node instances:** a change can happen on any instance, so it has to reach dashboards connected to all of them. Publish changes through Redis pub/sub (or whatever bus you already run), and have each instance push to its local connections. Coalesce bursts, for example at most one push per site every 500ms to 1s.
- **Load balancer:** turn off response buffering for the SSE route, and set its idle timeout above the heartbeat interval.
- **Browser connection limit:** over HTTP/1.1, browsers allow only 6 connections per origin, and each SSE stream holds one open. Users with many tabs open could exhaust that. Serve over HTTP/2, or share one stream across tabs with a `BroadcastChannel` or `SharedWorker`.
- **Fallback load:** even if all 30% of the 4,000 dashboards fall back to 4s polling, that's about 300 requests per second for a cheap, cacheable count query. That's manageable, and those clients still meet the 5s target.

In short: build SSE as the main transport, detect stalled streams on the client and fall back to 4s polling, and pilot it with the proxy-affected customers before rolling it out to everyone.
