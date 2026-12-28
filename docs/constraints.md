This doc holds the design-level constraints that steer the choices a build loop makes on its own: hard lines prune candidates, soft lines rank the survivors. Coding rules (argv and heredocs, headless `claude`, live verification, test stubs, probes) are in `CLAUDE.md`, and most of them are enforced by code.

H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit (the root-owned image payload or the host); what an agent session writes, including git config, hooks and attributes in a checkout it can write, is input to those checks, not a source of their logic. Known interim exception (Q-149 [2]): the health check runs the change's own `scripts/` and `test/`, and a self-merged `install.sh` reaches the host at the next release.
success: `rg -n -- '"command": ' hooks/wiring.json | rg -v -F -- '{{CLAUDE_DIR}}/hooks/'` prints nothing, and a new gate or reviewer path is added to GATE_CODE in `scripts/lib/dev-cycle-read.sh`.

H2: A gate or boundary fails closed and loudly: a missing dependency, unparseable or unmodelled input, absent verdict or degraded primitive refuses and names what went unenforced; nothing ships present-but-inert, and degradation only ever narrows access. A cost-saving pre-step instead falls through to the full step, and a refusal at launch names a way forward that keeps the sandbox.
success: each new failure path has a bats case asserting a refusal (or a fall-through to the full step) and a message naming the gap; `rg -n -- '^[^#]*command -v [^|]*\|\| *exit 0' hooks scripts` prints only the three existing lines in `hooks/live-verify-gate.sh` and `hooks/claude-config-audit.sh`.

H3: Every behavioural change is verifiable inside the sandbox with hermetic tests (no network, no live `claude`, no Docker, no host); a host check can add to that, never replace it, and never needs a branch image or devcontainer install or blocks normal use of the harness.
success: `bats` passes in the sandbox with new cases for the change, and `scripts/hermeticity-lint --root .` passes (both author to run).

H4: An LLM judgment is a detector, never an enforcement primitive: a blocking gate keys on something re-checkable from the artifact (an exit code, a verbatim quote with file:line), and a new judgment-based check ships advisory until a recorded falsifier passes.
success: `rg -n -e '^[^#]*claude -p' -e '^[^#]*claude_headless_flags' -- scripts/build-loop.sh scripts/dev-cycle.sh scripts/lib/dev-cycle-read.sh hooks/` prints nothing; a new judgment check is capped at amber.

S1: Security measures are proportionate: weigh a restriction's friction (egress profile work, denied tools, extra host steps) against the risk it removes given what is already permitted, and do not add a restriction whose bypass is already allowed; a relaxation that states its residual risk is a valid design. Gates defend against honest slips by a same-uid loop, not a deliberately hostile one, and no restriction may stop all self-merges.

S2: Cost scales by passes, tasks and rounds: add no new mandatory agent dispatch per pass and no more than about 30 lines to always-loaded context (no `@` imports in instruction files) unless the design states the measured delta and why it pays.

S3: Reuse the existing reviewed mechanism (launcher, installer, gate, helper) before adding a second; one trust regime and one code path per job, and one source of truth per rule or grammar, never restated. Where reuse and the S8 line pull apart, reuse ranks higher: changing a reviewed mechanism, even when that touches the image build or needs a live check, beats a new second copy that is smaller or easier to revert.

S4: Put mechanical steps in tested scripts rather than prose; prose that must guide behaviour arrives at the moment it is needed.

S5: Establish the motive before comparing options; the status quo and deciding against a feature are valid outcomes, and value in real use outside this repo outranks loop-internal metrics.

S6: A new script, skill or workflow needs a call site something actually runs (reachable, not frequently used) and a claimed benefit with an observable that could come out negative; a step that cannot run is re-implemented or removed, never left listed as optional.

S7: Measure before budgeting a saving; a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check.

S8: Keep units small and dependency-free: under the ~400-line cap (log row 62), no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`), python3 stdlib and bash, no new image package without a decision that names it, and a change one `git revert` undoes.

S10: Spend the user's attention where it steers the most: approving and prioritizing which work gets built. Beyond that, at most one host paste per verification, no new recurring host chore or trust decision, nothing left behind to clean up, no merge or loop that waits on the user's manual action when a fail-closed alternative exists, and no safety that depends on the user remembering a flag.

S11: Portable where it costs little: AGENTS.md-readable instructions over Claude-Code-only hooks, pure-text mechanisms over kernel or platform primitives.