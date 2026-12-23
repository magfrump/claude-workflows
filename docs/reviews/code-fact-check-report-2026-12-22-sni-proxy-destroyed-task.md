Commit: 16882788

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** git diff main...HEAD at 16882788, one new research doc and the commit messages; review pass 3, the final confirming pass
**Checked:** 2026-12-23
**Total claims checked:** 38
**Summary:** 29 verified, 4 mostly accurate, 0 stale, 2 incorrect, 3 unverifiable
**Commit:** 16882788
**Replication:** k=3

Merged by the orchestrator from three subagents' returned reports, most severe verdict first, and condensed: the nine claims that are not Verified are kept in substance, the Verified ones as one list. The three reports are not saved as files. Line numbers are the research doc's at 16882788. Passes 1 and 2 are in the rubric's rows A1 to A15; the pass 1 report is in this file's history at d3354100.

---

## Claim 1: "An earlier sign is many sockets on port 3443 in `CLOSE_WAIT` in `/proc/net/tcp`"

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:131`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers relays whose client has closed fully, under the draft, on loopback; does not dispute the sign for half-closed clients that are still running.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Incorrect · r3=Verified (compound)
**Replicate annotations:** r2: "the lasting sign is on the upstream side"

With 20 such relays held, all 20 client-side sockets had left the table between 66 and 78 seconds, because a keepalive probe draws a reset, while the relays stayed held. The proxy's 20 upstream sockets stayed in `FIN_WAIT2`.

**Evidence:** `/usr/lib/python3.11/asyncio/selector_events.py:1033`, the research doc `:213-218`

---

## Claim 2: the commit may carry `Host-tool-tested:` instead of `Live-verified:`

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:163`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a commit that changes only `cc-sni-proxy.py`; does not establish what the trailer's value should say.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=— · r3=Incorrect
**Replicate annotations:** r3: "the gate refuses the commit and names the right trailer", so low impact

Run on a scratch repo, the gate exits 2 with only `Host-tool-tested:` and 0 with `Live-verified:`.

**Evidence:** `hooks/live-verify-gate.sh:116`, `:195`

---

## Claim 3: a late answer discards upload bytes "the upstream had not yet read"

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:70`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which bytes are lost on loopback; does not establish the amount on a real path.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "The loss is not certain", two runs lost nothing

Bytes already delivered stay readable. The part not yet delivered is lost.

**Evidence:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:70`

---

## Claim 4: the log's growth rate "climbs with the number waiting"

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:127`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers growth at a full descriptor table; does not establish the rate with real programs.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: peak 2.5 MB/s with four runs in parallel · r3: "Order of magnitude only: it depends on load and retry speed"

It climbs with time while any client waits. One waiting client reached 2.8 MB per second after 50 seconds, and 50 reached 2.9 to 3.4.

**Evidence:** `/usr/lib/python3.11/asyncio/selector_events.py:154-198`

---

## Claim 5: with today's code, "once the clients end, collection frees them"

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:127`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's proxy at a 1,024-descriptor limit; does not establish timing under real traffic.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2+r3: new connection attempts must set the collection off

With no new attempts, nothing was freed in 36 seconds. With 50 clients retrying, all 508 were freed in 15.

**Evidence:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:127`

---

## Claim 6: with the socket options outside the `try`, "all 300 such connections" logged an error

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:311`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fault and that the draft's placement removes it; does not establish one fixed count.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** none

The count depends on when the reset lands: 0 to 300 of 300 across the checkers' probes. Inside the `try` it was 0 every time.

**Evidence:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:213-222`

---

## Claim 7: four looks at the socket table saw no half-closed connection

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:100`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only a past observation with no saved output, as the doc says.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

**Evidence:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:100`

---

## Claim 8: fixes 5 and 6 were built as scratch copies and probed

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:118`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that their code is not in the doc; both are pruned options.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Verified (fixes 2 and 3 only) · r3=Verified
**Replicate annotations:** r3: its own builds of 5 and 6 behave as the table says

**Evidence:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:108-118`

---

## Claim 9: the tracker forgets a quiet half-closed connection, so a later answer is lost on both legs, and 30-second probes prevent it

**Location:** `docs/working/research-2026-12-22-sni-proxy-destroyed-task.md:121`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the parts the doc tags as inferred; the setting and both firewall rules are verified. Does not establish the behaviour behind the real firewall.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1+r2+r3: the reasoning is sound, by two different mechanisms for the two legs, and needs root to run

**Evidence:** `devcontainer-config/init-firewall.sh:1083`, `:1194`, `:1309`

---

## Verified (29)

Run by the checkers on their own extraction from the doc: the drop condition; both sides open is safe; the lost answer (0 of 40 bytes against 40 of 40); the cut upload; the silence after an upstream reset; the state table in both modes; the unforced drop (652 to 657 connections in eight runs); `SIGTERM` and `SIGINT`; the two exceptions to need (b); 508 relays at the limit, two descriptors and about 13 KB each; the patch applying; the tests' results on all four variants, 21 of 21 on the draft, also beside 150 to 300 other half-closed connections; the slow client's share; the greps and the search inventory. Read: every quoted library line, H1 to H6, the cycle counts and rate arithmetic, the keepalive arithmetic, the log being emptied at start, the invariants, the commit messages.

## Escalations

- Whether the probes really keep the tracker's entries needs the live check the doc names. Raised by r3; addressee orchestrator. Actioned: it is in the doc's build notes and the hand-off.

## Verdict stability

38 clusters; 31 where all reporting replicates agreed; 7 where they did not (claims 1 to 6 and 8, verdicts above). Agreement 82%.
