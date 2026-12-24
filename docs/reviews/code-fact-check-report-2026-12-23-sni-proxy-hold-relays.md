# Code Fact-Check Report

**Repository:** claude-workflows (branch fix/sni-proxy-hold-relays)
**Commit:** 34007df3
**Replication:** k=3
**Scope:** `git diff e347e3d3..HEAD`, the branch's own files, plus the messages of its commits: what changed since the full-branch pass
**Checked:** 2026-12-23
**Total claims checked:** 22
**Summary:** 13 verified, 6 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

Merged from three runs, most severe verdict wins. Their reports came back as messages and are condensed here, not filed; the `r1`, `r2` and `r3` files beside this one are the full-branch pass's (e347e3d3), and so is this file's version at dd0a47c7. Line numbers are those at 34007df3. All runs were on loopback with copies of the proxy, Python 3.11.

---

## Claim 1: FP-217, FP-218 and `hold-a-reference`; the research doc and rubric agree

**Location:** `docs/failure-patterns.md:360`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** covers unique numbers, vocabulary, the ref and agreement; does not establish that no other waiting branch took the numbers
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: the branch's older reports keep FP-214 and FP-215, right at their commits

No number occurs twice, both tokens exist, and `ref:415d50f6` is the fix commit. (paraphrased — no quote available because this condenses run results)

**Evidence:** `docs/failure-patterns.md`

---

## Claim 2: Story 1: "stopped for more than two minutes ... it recovers by itself (measured)"

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:19` story 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** covers unaided recovery; a full outage of over two minutes was not measured, only a single hold of 144 s
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Service came back without help in both floods run in this pass. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `serve()`

---

## Claim 3: Story 4: the check "starts only after `pump()` has passed the end of file on ... loses the part not received"

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:22` story 4
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** covers when the check starts and two routes to the loss; does not establish that there is no third
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "The same happens at once, without the check, when the client closes with part of the answer unread"

The end of file may still be queued in the proxy when the check starts (r1: 31,632 bytes were). r2 found a second route, see claim 10. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `pump()`, `upload()`

---

## Claim 4: Story 6: "a slow client lost up to about 64 KB more of the answer than on today's proxy"

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:24` story 6; rubric row A13
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** covers answers of 200 KB to 5 MB on loopback; does not establish a true maximum or how often the shape occurs
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Verified · r3=Incorrect
**Replicate annotations:** r2: verified for 150,000 and 200,000 byte answers only · r3: "results vary from run to run, and in the 5 MB row the branch was often ahead"

Medians of 16 runs (r1), branch against main: 3 MB answers 336,896 against 813,056, and 717,824 against about 1,432,000; 5 MB about 1,150,000 against 2,015,232. Eight runs each (r3), 1 MB answers with a send every 100 ms: 128,000 to 641,536 against 128,000 to 1,000,000. The branch closes at the server's reset, main at the client's next send, so the gap is what the client can read in between [inferred]. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `handle()`

---

## Claim 5: Story 6: "without a proxy the same shape loses as much"

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:24` story 6
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** covers 200 KB to 5 MB on loopback, 8 runs per shape; does not establish the size at which it stops holding
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "The extra loss there comes from having a proxy at all, not from this change"

True up to 1 MB (128,000 every time). With no proxy 957,440 of 3 MB and 2.5 to 2.9 MB of 5 MB arrived. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `handle()`

---

## Claim 6: Story 7: "freed only the client's descriptor. No worse than today"

**Location:** `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md:25` story 7
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** covers one run per proxy and shape with shortened timers; does not cover a server that sends before reading on
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Main freed the same descriptor only after a collection. The server later read every byte on both. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `upload()`, `handle()`

---

## Claim 7: "about 85 seconds after the last one closed"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:15` Short answer
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** covers bursts of 4,500 clients opened over 14 to 32 s; does not cover slower bursts
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r3: 71 to 81 s in its run

57 to 62 s in r2's slower burst, so the delay depends on how fast the burst came. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `upload()`

---

## Claim 8: "The check fired 98 to 144 seconds after the close ... but after 33 seconds when it had already sent something, or had only just made room"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44` How the check works
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** covers the shipped timers on loopback; does not establish exact bounds
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: the third case counts from the server's last read, not from the close

90 s was measured with a silent server. The short case needs bytes sent after the client closed (r1, r2). (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `upload()`, `KEEPALIVE`

---

## Claim 9: "the last 64 KB at most may still wait in the proxy's own buffer ... An upload that fits the server's receive buffer loses nothing"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44` How the check works
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** covers the order, the buffer and the flush; other machines' buffers will differ
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Buffered bytes arrived after the check had closed the relay. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `pump()`

---

## Claim 10: Upload bytes: "in one case", and "Today's proxy keeps those bytes unless a collection drops the relay"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:44` How the check works, and the worse-than-today list
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** covers one further shape and repeated sends; does not establish that no other shape exists
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3: found no clear difference in a nearby shape (client closes with reply bytes unread during an upload)

r2: a client that closes with answer bytes unread resets at once, and a server that then speaks before reading on got 126,976 of 1,000,000 bytes (main all, no proxy 128,000; 3 of 3 each). r3: main loses them too when the server sends three times before reading. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `handle()`

---

## Claim 11: Memory: 14 KB, 58 MB, 0.87 MB, 3.6 GB

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:63` Measured
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** covers the arithmetic and the match with the performance review; per-relay memory was not measured again
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

14.2 KB × 4,092 = 58.1 MB; 0.87 MB × 4,092 = 3.56 GB. (paraphrased — no quote available because this condenses run results)

**Evidence:** `docs/reviews/performance-review-2026-12-23-sni-proxy-hold-relays.md`

---

## Claim 12: Worse than today: held for good, burst, outage, memory

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:67` Measured
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** covers these four bullets; the 15-minute outage is arithmetic only (30 + 29 × 30 = 900 s)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The half-close test fails on main after a collection and passes here. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `RELAYS`, `KEEPALIVE`

---

## Claim 13: Worse than today: "The end of an answer", one 200 KB example

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:70` Measured
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** covers whether the example stands for the size of the loss; see claim 4
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "slow client" is too narrow · r2+r3: when the server had read the client's bytes, both proxies delivered the same

The figures are real, and main gave 193,536 in 3 of r3's 8 runs and 128,000 in the rest; the loss grows with the answer. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `handle()`

---

## Claim 14: Worse than today, as a complete list

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:65` Measured
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** covers the list against the branch's own reports; does not establish that no unreported case exists
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Verified
**Replicate annotations:** r1: the lookup queue (C14) is a smaller one its review calls speculative

A refused `setrlimit` stops the proxy from starting, loudly; main makes no such call. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `serve()`

---

## Claim 15: "An upstream reset usually reaches the client as an end of file ... may see a reset"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:100` Gotchas
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** covers waiting and sending clients; does not establish how TLS or HTTP libraries report it
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none (the security review then found the next sentence, on TLS and HTTP lengths, too strong)

Waiting clients read an end of file here and got silence on main. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `handle()`

---

## Claim 16: The two new mutant rows; "it passes on today's proxy"; "Its first version could not fail"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:114` Tests
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** covers 5 re-runs per mutant and 3 to 5 on main; the author's 35 runs cannot be checked
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All three runs got the same failing tests as the table. (paraphrased — no quote available because this condenses run results)

**Evidence:** `test/test_cc_sni_proxy.py` class `Relay`

---

## Claim 17: The appendix's two edits for the last row

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:143` Appendix
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** covers the 4,500-client row; the 600-client row was not run again
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

4,092 relays opened, as the table says. (paraphrased — no quote available because this condenses run results)

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md` Appendix

---

## Claim 18: "The full path and the `-I` matter, because this runs as root"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:204` For the dev cycle, 1
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** covers the Dockerfile and this container's ownership; the `docker exec` block was not run (no Docker here)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The last `PATH` line puts `/home/node/.elan/bin`, owned by `node`, first. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/Dockerfile`

---

## Claim 19: "counts most such `FAIL` lines as a dead pinned address ... does not show the words"

**Location:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:253` For the dev cycle, 3
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** covers `FAIL` lines; "most" depends on which names fail
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: the digest does show the first five traceback lines as unknown lines, so a full proxy is not silent there

On a full proxy's log all 20 `FAIL` lines counted as pinned. (paraphrased — no quote available because this condenses run results)

**Evidence:** `scripts/lib/runtime-log.sh`

---

## Claim 20: The guide's "Held connections" paragraph

**Location:** `guides/cc-isolated-usage.md:1189` Held connections
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** covers the time, the exception, the limits and agreement with the other documents; the restart was not run
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: the exception is slightly broad, on the safe side

The longest hold on record is 144 s; 4,092 relays filled 8,192 descriptors. (paraphrased — no quote available because this condenses run results)

**Evidence:** `devcontainer-config/cc-sni-proxy.py` `DESCRIPTORS`, `GONE_CHECK`

---

## Claim 21: The test helper's docstring and comment, commit ed6d9827's figures, and the messages of 3f2178a7, 871135cc and 34007df3

**Location:** `test/test_cc_sni_proxy.py:247` `relay()`; the commits
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** covers Python 3.11 and tasks finished before the scenario ends
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

With the options outside the `try` the helper fails in 5 of 5 runs; without its collection in 0 of 3. (paraphrased — no quote available because this condenses run results)

**Evidence:** `test/test_cc_sni_proxy.py` `relay()`

---

## Claim 22: Commit 56c625b6: "worse than today in two cases, not one", "a reset is passed on as an end of file"

**Location:** commit 56c625b6; corrected in `docs/working/research-2026-12-23-sni-proxy-hold-relays.md:65` Measured
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** covers these two lines of the message, which no commit can edit
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: 3f2178a7 already corrects both in the documents

The documents list more cases, and a client still sending can see a reset. (paraphrased — no quote available because this condenses run results)

**Evidence:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md` Measured

---

## Claims Requiring Attention

### Incorrect
- **Claim 4** (`docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md` story 6; rubric row A13): Story 6: "a slow client lost up to about 64 KB more of the answer than on today's proxy"
- **Claim 5** (`docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md` story 6): Story 6: "without a proxy the same shape loses as much"
- **Claim 22** (commit 56c625b6; corrected in `docs/working/research-2026-12-23-sni-proxy-hold-relays.md` Measured): Commit 56c625b6: "worse than today in two cases, not one", "a reset is passed on as an end of file"

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md` story 4): Story 4: the check "starts only after `pump()` has passed the end of file on ... loses the part not received"
- **Claim 7** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md` Short answer): "about 85 seconds after the last one closed"
- **Claim 8** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md` How the check works): "The check fired 98 to 144 seconds after the close ... but after 33 seconds when it had already sent something, or had only just made room"
- **Claim 10** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md` How the check works, and the worse-than-today list): Upload bytes: "in one case", and "Today's proxy keeps those bytes unless a collection drops the relay"
- **Claim 13** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md` Measured): Worse than today: "The end of an answer", one 200 KB example
- **Claim 14** (`docs/working/research-2026-12-23-sni-proxy-hold-relays.md` Measured): Worse than today, as a complete list

### Unverifiable
- None.

## Escalations

- To the orchestrator (all three runs): correct the size of the loss the owner accepted (claims 4, 5 and 13, rubric row A13) and give it to the owner before the merge decision. Done in a38e9f77 and in the ready marker.

## Verdict stability

22 clusters; all reporting runs agreed on 16, a rate of 73%. Disagreements:

- Claim 3: r1=Mostly accurate, r2=Mostly accurate, r3=Verified
- Claim 4: r1=Incorrect, r2=Verified, r3=Incorrect
- Claim 5: r1=Incorrect, r2=Verified, r3=Mostly accurate
- Claim 7: r1=Verified, r2=Mostly accurate, r3=Verified
- Claim 13: r1=Mostly accurate, r2=Verified, r3=Mostly accurate
- Claim 14: r1=Mostly accurate, r2=—, r3=Verified
