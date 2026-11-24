## Tech Debt Triage: statements-renderer on the Quarrel 2.9 runtime

**Location:** `statements-renderer` service (the `render` function and its `q2.pdfkit` dependency, the `statement_v7` template, and the golden-file test suite)
**Nature:** Dependency / runtime EOL. The service is pinned to Quarrel 2.9 by `q2.pdfkit`, which was removed in Quarrel 3.
**Cost of Deferral:** `+0 per month until 2026-12-31, then +1 unpatched bundled TLS/XML vulnerability per Halloway advisory, plus a likely regulatory finding at the 2027-02 exam`
**Failure Cost:** `High × High`. A finding at the 2027-02 exam is near-certain if the service is still on Quarrel 2.x. The regulator already requires vendor-supported runtimes for member-data systems, and the board declined a risk acceptance in 2025. After EOL, unpatched TLS and XML libraries would also sit in the path that handles data for about 210k members.

### Carrying Cost: Low
Day to day, the debt is inert. There have been 11 commits in three years, no functional change since 2025-02, and no incidents. Statements ship on time and complaints are at their usual level. Byte-for-byte golden tests make the code safe to leave alone. The real cost is not friction. It is a fixed deadline, which the urgency and failure-cost sections cover.

### Fix Cost
- **Scope:** Localized. The service is self-contained, with one input queue and one output bucket. The work is a runtime bump, a swap from `q2.pdfkit` to `quire-pdf`, and a rebuild of the `statement_v7` template.
- **Effort:** Days. The estimate is 8–10 engineer-days. Template rebuilds tend to overrun, so plan for roughly 12.
- **Risk:** Medium. The golden-file tests stop being a safety net during the port. `quire-pdf` will not produce byte-identical output, so every golden file gets re-baselined, and a layout or content regression could be baselined in as "correct." Mitigations:
  - Compare extracted text and amounts against the old renderer, not just regenerated goldens.
  - Visually spot-check edge cases: page breaks at 42 lines, multi-page statements, and long names or addresses.
  - Shadow-run one full monthly cycle before cutover.
- **Incremental?** No for the cutover itself, which is one runtime swap. Yes for derisking, because the new renderer can run alongside the old one on the same queue input before switching the output.

### Urgency Triggers
- **Quarrel 2.x EOL on 2026-12-31**, about 12 weeks from 2026-10-05. After that there are no security patches for the bundled TLS and XML libraries.
- **Regulator IT exam in 2027-02.** The vendor-supported-runtime requirement applies directly. The fallback of a board risk acceptance was already refused once.
- **Statement cycle timing.** The cutover should land with at least one shadow cycle before EOL, and it should not land in the middle of a month-end run. The late-December holiday period cuts the usable runway further.
- **Team capacity.** The logging migration occupies the four-person team until early November, and any slip there eats directly into this window.

### Recommendation

**Recommendation:** Fix now

The carrying-cost axis alone would say "carry," but two hard external deadlines override it. Vendor EOL is 2026-12-31 and the regulatory exam is in 2027-02, and the board has already refused the exception path. The fix is bounded and self-contained, but the runway is short once you account for a shadow cycle and the holidays:

- **Assign one engineer now**, in parallel with the logging migration, rather than queueing this until early November.
- **Target:** code complete by late November, shadow-run against the early-December statement cycle, and cut over before 2026-12-31.
- **Contingency:** price Halloway extended support now. If the regulator accepts it as "vendor-supported," it is a backstop if the template rebuild overruns.

This is a non-trivial remediation (a multi-file change plus a runtime and library migration), so hand it to the research-plan-implement workflow with this triage as input to the research phase.

---

**Date note:** You framed today as 2026-10-05, but my environment reports **2026-11-20**. If that's the real date, roughly six weeks of runway are already gone. The logging migration should be wrapping up, so this needs to start immediately. Fitting a full shadow cycle before 2026-12-31 becomes tight, which makes pricing the extended-support contingency more important.
