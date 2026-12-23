# Plan: hold each relay in the sandbox's network proxy

- **Goal**: The proxy keeps a connection whose client still waits for its answer, tells a waiting client when the server resets, and does not trade that for a leak that ends all outside access.
- **Project state**: this branch changes the proxy, its tests and its guide text · follows the research merged at 920f8ecb · not blocked (cite: docs/working/research-2026-12-22-sni-proxy-destroyed-task.md)
- **Task status**: complete (implemented)

Research: [research-2026-12-23-sni-proxy-hold-relays.md](research-2026-12-23-sni-proxy-hold-relays.md)

**Approach.** Option 3 of the research doc: the earlier draft plus a check that ends a relay whose client the kernel says is gone.

**Steps and order**: 1 → 2 → 3.

1. Tests in `test/test_cc_sni_proxy.py`, class `Relay` (~130 lines): the four drafted ones, the fully-closed one, and one for a socket already closed when the relay starts.
2. `devcontainer-config/cc-sni-proxy.py` (~50 changed lines), with a `Live-verified: no` trailer.
3. Guide text in `guides/cc-isolated-usage.md` (~15 lines).
4. Added after the first review pass: the proxy raises its own descriptor limit to 8,192 (option 6 of the research doc), with a test.

**Test specification.** The research doc's "Tests" section lists each case and what it fails on. Diagnostics: the held-relay count, the bytes read, and any error that reached the event loop's handler. The `test-strategy` skill was not run: the brief names the cases.

**Failure modes considered.** `/pre-mortem`: triggered (enforcement file), at [pre-mortem-2026-12-23-sni-proxy-hold-relays.md](pre-mortem-2026-12-23-sni-proxy-hold-relays.md). `/architecture-review`: not triggered (one module). No checkpoint doc: same session.

**Risks.** The connection tracker's part is not testable in the sandbox; the host step covers half of it.

**Estimated context cost**: research ~60k, implementation ~20k, review ~60k. **Actual context cost (post-implementation)**: not measured per phase.

## Rollback

`git revert` this branch's merge commit, then release and rebuild the image as for any change to the proxy: running containers keep the copy they were built with. Nothing else needs undoing, because the change stores no data and touches no firewall rule or allowlist.
