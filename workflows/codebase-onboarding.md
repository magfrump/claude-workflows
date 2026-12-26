---
value-justification: "Replaces unstructured code exploration when joining a new project with systematic coverage of architecture, conventions, and key flows."
---

# Codebase Onboarding Workflow

*This workflow follows the [orchestrated review pattern](../patterns/orchestrated-review.md), with subsystems as the units of parallel exploration.*

## When to use

Use this workflow to acquire familiarity with a codebase you didn't write (or no longer remember). Triggers:

- **Inherited codebase**: you just cloned a repo, joined a project, or took over code someone else built
- **Returned-cold project**: you're returning to a project you haven't touched in months
- **New-team-member orientation**: someone needs a structured walkthrough of an existing codebase
- **RPI research is stuck**: you can't scope research because you don't even know where to start looking

**Not a trigger:** from-scratch projects you started yourself — there is no prior architecture to map, so the workflow has nothing to do.

This is a **pre-task** workflow. It produces an orientation document that subsequent RPI sessions can reference. Unlike RPI's research phase (which investigates code relevant to a specific task), onboarding maps the terrain broadly so you know where to look when tasks arrive.

## When to pivot

- **→ RPI**: The natural next step. Once onboarding is complete, pivot to RPI for your first task. The onboarding doc's architecture map, key flows, and conventions replace the broad exploration part of RPI research — scope research to your specific task instead. When a first task is named, step 12's **RPI Research Seed** section makes this handoff concrete: it pre-scopes those artifacts down to the task-relevant files, invariants, and prior art, shaped to drop straight into the RPI research doc's *What exists / Invariants / Prior art* sections so research doesn't re-derive what onboarding already learned.
- **→ DD**: If the architecture map reveals structural conflicts with planned work, invoke DD to resolve the design question before starting RPI.

## Working documents

This workflow produces:
- `docs/working/onboarding-{project}.md` — the orientation document

This file is committed to the repo and treated as a living reference. Unlike RPI working docs (which are disposable per-task artifacts), the onboarding doc has ongoing value and should be updated as understanding deepens. If it grows stale, re-run the workflow (or use a lightweight refresh for incremental changes — see "When to re-run").

## Process

### 1. Entry points — find how the system starts

Before reading deep into any module, identify the system's entry points. These anchor everything else.

- **For applications**: `main()`, server startup, request handlers, CLI entry points
- **For libraries**: Public API surface, exported modules, package entry points
- **For infrastructure**: Deployment configs, CI/CD pipelines, Dockerfiles, Makefiles

Read the project's README, CLAUDE.md, AGENTS.md, or equivalent. Note what they explain and — more importantly — what they skip.

Produce a bullet list of entry points with file paths. This is your map's starting nodes.

**Done when...**
- [ ] README/CLAUDE.md/AGENTS.md (or equivalent) has been read and gaps noted
- [ ] A bullet list of entry points exists with file paths for each
- [ ] Entry points cover all system types present (application, library, infrastructure)

### 2. Map the architecture — identify subsystems

**Why this onboarding (capture before mapping).** Before tracing subsystems, write a one-paragraph intent block naming what the onboarding is *for*: is there a specific upcoming task (e.g., "I need to add a new payment provider", "I'm investigating a slow report-generation path"), a returning-after-absence refresh, or a generic orientation with no task driving it? Name any subsystems the upcoming work is likely to touch and any areas the user has already said are out of scope. A subsystem mapped against a stated purpose surfaces the load-bearing details for that purpose; the same subsystem mapped in isolation produces a generic inventory. If no specific task drives this onboarding, say so explicitly ("general orientation, no specific task") so the mapping defaults to broad coverage rather than guessing at priorities. Hold the resulting text as `<onboarding-intent>` and reuse it verbatim in each sub-agent brief below under a `## What this onboarding is for` heading, so per-subsystem notes scope their key abstractions and surprise-flagging to the stated purpose.

From the entry points, trace outward to identify the major subsystems. A "subsystem" is a cohesive cluster of code with a recognizable responsibility: the API layer, the data access layer, the auth system, the job queue, the CLI, etc.

For each subsystem, note:
- **Directory/files**: Where it lives
- **Responsibility**: What it does (one sentence)
- **Key abstractions**: The 2-3 most important types, interfaces, or functions
- **Dependencies**: What other subsystems it calls or is called by

Don't read every file. Read entry points and public interfaces to understand boundaries. Read one representative implementation per subsystem to understand internal patterns.

**Monorepo scoping.** For monorepos with multiple packages or services, scope your architecture mapping to the package or service relevant to your first task — don't attempt to document every package in a single onboarding pass. Note the monorepo's top-level package dependency graph (e.g., from the root `package.json` workspaces, Cargo workspace members, or Go module layout) so you know which adjacent packages interact with yours. List all packages you did *not* examine in Known Unknowns (step 9) with a note that they were out of scope for the current task.

**Data-serialization projects.** When the project is fundamentally about converting one structured representation into another — board game rules → digital game state, website DOM → accessibility tree, document → embeddings, legacy schema → modern schema — treat the source and target formats as first-class entries in the Architecture Map alongside the conversion subsystem. The conversion *is* the architecture; persistence, UI, and tooling hang off of it. For each of these projects, document:

- **Source format**: What it is, where it's defined (spec, schema, exemplar files), and which subsystem(s) parse or ingest it. If the source is an external artifact (a physical board game, a third-party website, a legacy database), name the artifact and the canonical reference used during ingestion.
- **Target format**: What it is, where it's defined (output schema, downstream consumer expectations), and which subsystem(s) emit it.
- **Conversion locus**: Which subsystem(s) own the transformation, and whether it's single-pass, multi-stage, or interactive (human-in-the-loop). Note any partial / streaming / incremental conversion behavior — these reshape how data flows and where errors surface.
- **Lossy vs. lossless decisions**: For each meaningful source concept, whether it round-trips intact, is approximated, or is dropped — and where the decision is made (code path, config flag, or implicit behavior). This is usually the most consequential design surface for these projects; surfacing it during onboarding prevents later tasks from silently re-litigating settled tradeoffs or introducing new losses.

If lossy-vs-lossless decisions aren't documented anywhere in the codebase, log them as Known Unknowns (step 9) for team verification — don't infer them from a single code reading. The same applies to format definitions that exist only as exemplar files: note the gap rather than reverse-engineering an implicit schema and treating it as authoritative.

**Accessible-output target.** For projects in the accessibility domain (web-accessibility serialization, screen-reader tooling, refreshable-braille drivers, structured-data export for assistive tech, etc.), the architecture map must name the concrete accessible-output target rather than treating accessibility as a generic concern. State which screen reader (NVDA, JAWS, VoiceOver, Orca, TalkBack), which braille protocol or stack (BRLTTY, Liblouis translation tables, USB HID Braille Display, refreshable-braille over Bluetooth), and/or which structured-data format (DAISY, EPUB Accessibility, MathML, WAI-ARIA roles, accessible PDF tags) each subsystem is built to drive. Different targets impose different invariants — an NVDA-targeted serializer can't substitute for a JAWS-targeted one without re-validation, and Liblouis braille tables aren't interchangeable across grade-1/grade-2 contractions. List the target(s) alongside the relevant subsystem(s) in the inventory; if multiple targets coexist, note which subsystem owns which, and flag any subsystem that claims to be target-agnostic in Known Unknowns (step 9) for verification.

If the codebase is large enough to warrant it (>20 files in multiple directories), use sub-agents to explore subsystems in parallel — one agent per subsystem, each producing the notes above for its area.

**Sub-agent briefing template.** A sub-agent starts with zero prior context, so its brief must be self-contained. Use the following template per dispatch — one filled brief per subsystem:

- **Onboarding intent**: paste `<onboarding-intent>` from above verbatim under a `## What this onboarding is for` heading at the top of the brief. This lets the sub-agent scope its key abstractions and surprise-flagging to the stated purpose rather than treating the subsystem in isolation. If the intent names this subsystem as load-bearing for the upcoming task, the sub-agent should err toward depth in the relevant areas; if the intent is "general orientation, no specific task", the sub-agent should default to broad coverage.
- **Subsystem name**: the cluster being investigated (e.g., "auth", "job queue", "API layer").
- **Files to read**: explicit paths or globs — entry points relevant to this subsystem, public interfaces, and 1–2 representative implementation files. Don't ask the sub-agent to discover its own scope; it will waste a turn searching.
- **Questions to answer**: what is the subsystem's one-sentence responsibility? What are its 2–3 key abstractions (types, interfaces, or functions, with file paths)? Which other subsystems does it call or is called by? Are there inconsistencies or surprises worth flagging — especially ones that matter for the stated onboarding intent?
- **Output schema** (the sub-agent fills these fields and nothing else):
  - `Subsystem`: <name>
  - `Directory/files`: <where it lives>
  - `Responsibility`: <one sentence>
  - `Key abstractions`: <2–3 items, each with a file path>
  - `Dependencies`: <inbound and outbound, with subsystem names>
  - `Representative file read`: <path of the implementation file used to confirm internal patterns>
  - `Goal-Alignment Note`: per the [orchestrated review pattern](../patterns/orchestrated-review.md#goal-alignment-self-report) (three bullets: Answered / Out of scope / Escalate)

This output drops directly into the Architecture Map without restructuring. If a sub-agent returns prose instead of the schema, re-dispatch with the schema repeated — don't do the synthesis work yourself.

**Suggested output structure.** When assembling your findings into the Architecture Map section of the orientation document, consider organizing around these areas. This isn't a mandatory format — adapt it to fit the codebase — but it provides a useful default that downstream RPI research can quickly parse:

- **Subsystem inventory**: A table or list of each subsystem with its name, one-line responsibility, and 2-3 key files (entry points or central modules). This gives future sessions a lookup table for "where does X live?"
- **Data flow**: How subsystems connect — which calls which, what data passes between them, and in what direction. A simple text diagram or arrow notation (e.g., `API layer → Service layer → Database`) is often enough. This answers "if I change subsystem A, what else might be affected?"
- **External dependencies**: Databases, third-party APIs, message queues, shared services, or any system outside the codebase boundary. Note what each is used for and which subsystem owns the integration. This surfaces coupling that isn't visible from code structure alone.
- **Subsystem coupling matrix** (optional): A small table or list naming pairs of subsystems that share state or call each other directly — e.g., `auth ↔ session-store: shared Redis keys`, `jobs → db: writes to users table`, `api → auth: direct function calls`. List only direct couplings; transitive impact is what downstream consumers derive from this matrix. Format flexibly — a 2-column list, an adjacency table, or annotated bullets all work. This complements Data flow's directional view with a pairwise quick-lookup optimized for change scoping. **When to consult**: downstream RPI research phases scoping a change to subsystem A should read this matrix first to identify the immediate blast radius — which other subsystems may need to be read, tested, or coordinated with — before tracing flows in detail.

**Done when...**
- [ ] `<onboarding-intent>` paragraph is written (or explicitly marked "general orientation, no specific task") and included in every sub-agent brief that was dispatched
- [ ] Every major subsystem is identified with its directory/files, responsibility, key abstractions, and dependencies
- [ ] At least one representative implementation per subsystem has been read (not just interfaces)
- [ ] Dependencies between subsystems are documented (what calls what)

### Pre-synthesis status banner

After the parallel subsystem sub-agents in step 2 return — and before step 3
begins the execution-surface inventory and the rest of the orientation-doc
synthesis — emit a single one-line status banner directly in the chat. This
gives the user a chance to see subsystem coverage and gaps and decide whether
to interrupt before synthesis runs silently to completion. Mirrors the
between-stage banner spec in
[`skills/code-review/SKILL.md`](../skills/code-review/SKILL.md#between-stage-status-banner).

**Format:** `Step 2 (subsystem map) complete: <coverage counts> — <next action>`

- One line, plain text in the chat. Do **not** write the banner into the
  orientation doc or any saved artifact under `docs/working/`.
- `<coverage counts>` is the smallest summary that helps the user judge
  whether to intervene — e.g., N/M subsystems mapped (with names), any
  sub-agents that failed or returned partial results, packages explicitly
  deferred (monorepo scope), and escalations or out-of-scope items flagged
  in sub-agents' Goal-Alignment Notes.
- `<next action>` names what comes next — e.g., "proceeding to
  execution-surface inventory in step 3" or "inventorying execution surface
  (step 3) then tracing flows, drafting Conventions and Known Unknowns".

**Worked example:**

> Step 2 (subsystem map) complete: 5/5 subsystems mapped (auth, api, jobs, db, cli), 2 packages deferred (out-of-scope monorepo), 1 escalation (auth↔jobs dependency unclear) — proceeding to execution-surface inventory in step 3.

**Scope:** Emit this banner *only* between step 2 and step 3. Do **not** emit
equivalent banners after later steps — the orientation doc produced in step
12 is itself the user-facing synthesis output, and a "step N complete" banner
would duplicate or compete with it (mirrors code-review's "no banner after
Stage 3" rule).

When step 2 was completed without sub-agents (small codebases, single
orchestrator pass), still emit the banner — the coverage counts come from
the orchestrator's own subsystem mapping rather than sub-agent reports. The
user-facing checkpoint value is the same.

### 3. Inventory the execution surface — enumerate entry points by execution mode

**Skip criterion (at top of step).** Skip this step entirely if the project has *no* execution surface — a pure library whose runtime is driven entirely by consumers via its public API, a from-scratch project where execution paths have not yet been wired, or any other codebase that does not yet contain CLI commands, HTTP handlers, scheduled jobs, message consumers, or equivalent runtime triggers.

When the criterion applies, the orientation doc's Execution Surface section is **not** omitted — it contains a single one-line note in this format:

> `Execution Surface: none — <one-sentence reason>.`

Examples:
- `Execution Surface: none — pure library; consumers drive execution via the public API documented in Entry Points.`
- `Execution Surface: none — from-scratch project, no runtime wiring yet.`

When the skip fires on a from-scratch project, the orientation doc may instead use DD's Double Diamond variant (sections 1a-3a) to produce a problem-framing record before architecture concerns exist.

**Partial-skip rule.** If *some* execution modes exist (e.g., a CLI but no HTTP server, or HTTP handlers but no scheduled jobs), do **not** skip the step. Inventory the modes that exist and explicitly mark absent modes as "none" rather than silently omitting them. Only the all-absent case justifies the one-line skip note.

---

When the step applies, enumerate every runtime entry point in the project, grouped by execution mode. For each entry point capture:

- **Trigger**: what fires it — e.g., HTTP route `POST /api/users`, CLI command `myapp ingest <file>`, cron schedule `0 3 * * *`, Kafka topic `orders.created`.
- **Location**: file path and handler/function name.
- **Owning subsystem**: which subsystem from the Architecture Map (step 2) the entry point belongs to. Entry points that don't map cleanly to a listed subsystem are gaps — record them in Known Unknowns (step 9).
- **One-line purpose**: what running it does (not how).

Cover at minimum these four modes. Absent modes get the line "none" rather than being silently omitted, so a future reader can distinguish "we checked and there are no scheduled jobs" from "we forgot to look":

- **CLI commands** — every subcommand exposed by the project's CLI entry point(s).
- **HTTP handlers** — every route registered on every HTTP server (REST, GraphQL endpoints, gRPC services).
- **Scheduled jobs** — cron entries, scheduled tasks, recurring workers.
- **Message consumers** — queue/topic subscribers, webhook receivers, event listeners.

If the project has additional execution modes (signal handlers, file watchers, daemon ticks, language-server protocol handlers, etc.), add them as further categories rather than forcing them into the four above.

The execution-surface inventory is the bridge between the structural Architecture Map (step 2) and the behavioral Key Flows (step 5): step 2 says "what subsystems exist," this step says "what makes them run," and step 5 says "what happens when one of them runs." If a flow traced in step 5 doesn't start at an entry point listed here, that mismatch is itself a gap to record in Known Unknowns (step 9).

**Done when...**
- [ ] Either the skip criterion applies and the Execution Surface section contains exactly one line in the documented format, *or* every existing execution mode is enumerated with trigger, location, owning subsystem, and one-line purpose
- [ ] When not skipped, absent modes are explicitly marked "none" rather than silently omitted
- [ ] When not skipped, every entry point maps to a subsystem from the Architecture Map (step 2); orphans are recorded in Known Unknowns (step 9)
- [ ] Flow tracing in step 5 starts from entry points listed here (or from the documented skip-note when applicable)

### 4. Identify guarded invariants — observe what the design protects against

Working from the Architecture Map and Execution Surface, list 2-3 failure modes this codebase is visibly designed to prevent and the code construct that guards each one — for example, transactions guarding partial writes, validation guarding malformed input, locks guarding concurrent updates, retries guarding transient network failures, idempotency keys guarding double-execution. The exercise is not exhaustive enumeration; it surfaces the implicit invariants the original authors considered important enough to enforce in code by reading the guards they wrote. The output doubles as a prior for debugging — these are the failure modes the authors knew to watch for, which composes with the failure-pattern library (`docs/failure-patterns.md`) — and as a list of invariants you must not silently break when changing nearby code. Record each as `failure mode → guarding construct → file path:function`.

**Done when...**
- [ ] 2-3 failure modes are listed, each paired with the code construct that guards it
- [ ] Each guard is anchored to a specific file path and function/type
- [ ] Guards are observed from code, not assumed from convention or domain knowledge

### 5. Trace key flows — follow data through the system

Pick 2-3 representative operations (e.g., "user signs up", "report is generated", "webhook is processed") and trace them end-to-end through the codebase. This reveals:

- How subsystems actually connect (not just how the directory structure implies they connect)
- Where the real complexity lives
- Which abstractions are load-bearing vs. ceremonial
- Where data transforms happen

For each flow, produce a numbered sequence of steps: "1. Request hits `routes/auth.ts:handleSignup` → 2. Validates input via `lib/validation.ts:validateUser` → 3. ..." Include file paths and function names.

**Done when...**
- [ ] 2-3 representative flows are traced end-to-end with file paths and function names at each step
- [ ] Flows reveal how subsystems actually connect (not just how the directory structure implies)
- [ ] Each flow covers the complete path from entry point to final effect (no gaps marked "somehow")

### 6. Identify conventions — learn the local dialect

Every codebase has conventions that aren't in any style guide. Identify:

- **Naming patterns**: How are files, functions, types, and variables named? Is there a convention for handlers, models, utilities?
- **Error handling**: Exceptions? Result types? Error codes? Where are errors caught vs. propagated?
- **Configuration**: How is config loaded? Environment variables? Config files? Feature flags?
- **Patterns and idioms**: Dependency injection? Repository pattern? Middleware chains? What design patterns appear repeatedly?

Testing conventions get their own dedicated step (step 8) because they need to capture more than a single bullet — directory layout, mocking strategy, and runnable commands.

Note any conventions that are inconsistent (the codebase uses two different approaches for the same thing) — these are important for knowing which pattern to follow when adding new code.

**Done when...**
- [ ] All four convention categories are addressed (naming, error handling, configuration, patterns/idioms)
- [ ] Inconsistencies between competing conventions are explicitly noted
- [ ] Each convention includes a concrete example from the codebase (file path and pattern)

### 7. Document build & run — capture install, dev loop, and test commands

For a new contributor to be productive they need three commands they can copy-paste from a clean checkout: install dependencies, start a local dev loop, and run the test suite. Without these, the rest of the orientation doc is unactionable — a reader can find the right file but not run the change they made to it. Test Patterns (step 8) refines the test command for selecting a single test and documenting fixture/mock setup; this step captures the broader question of how to build and run the system at all.

Capture each as a concrete, runnable command. If the project ships a `make` target, a `./scripts/*.sh` wrapper, or a package-manager script (`npm run dev`, `cargo run`, `python -m foo`), name the wrapper rather than its expansion.

- **Install command** — the command that installs dependencies from a clean checkout (e.g., `npm install`, `pip install -e .`, `bundle install`, `cargo fetch`). If install requires multiple steps (system packages, language version managers, container builds), capture them in order.
- **Dev-loop command** — the command that starts the local development server, watcher, or REPL the author uses while iterating (e.g., `npm run dev`, `cargo watch -x run`, `./bin/server`, `flask run --debug`). For library projects without a runnable server, name the build/test loop the author iterates on (e.g., `cargo build` + `cargo test`, `tsc --watch`).
- **Test command** — the full-suite command (e.g., `npm test`, `pytest`, `cargo test`, `go test ./...`). Test Patterns' (step 8) "How to Run" dimension goes deeper on single-test selection and environment setup; this entry is the at-a-glance command.
- **Dev server URL/port** *(if applicable)* — when the dev-loop command starts a server that binds to a port, record the URL and/or port the server listens on (e.g., `http://localhost:3000`, `localhost:8080`, `:5173`). Omit for projects whose dev loop is not a network server (CLI-only tools, library builds, batch jobs).

Verify each command runs from a clean checkout. If a command was not run, flag it as unverified in Known Unknowns (step 9).

**Empty-build skip note.** If the project has no build/run/test surface — pure-data repository, doc-only repository, schema-only repository — the Build & Run section is **not** omitted; it contains a single one-line note in this format (mirrors step 3's, step 8's, and step 10's skip-note convention):

> `Build & Run: none — <one-sentence reason>.`

Examples:
- `Build & Run: none — doc-only repository, no runnable code.`
- `Build & Run: none — schema-definitions repo, consumers handle build/install in their own projects.`

**Partial-skip rule.** If *some* items exist but others do not (e.g., a library has install and test but no dev-loop server), do **not** skip the step. Capture what exists and explicitly mark absent items "none" rather than silently omitting them. Only the all-absent case justifies the one-line skip note.

**Done when...**
- [ ] All applicable commands are captured (install, dev-loop, test, and dev server URL/port if the dev loop binds to one), OR the documented `Build & Run: none — <reason>.` skip note applies
- [ ] Absent items are explicitly marked "none" rather than silently omitted
- [ ] Each captured command has been executed at least once from a clean checkout and verified to work, OR the unverified status is explicitly flagged in Known Unknowns (step 9)

### 8. Document test patterns — capture how the codebase is tested

A new contributor needs to run the existing suite, add a test that fits in, and understand what the tests do and don't guarantee. Capture three dimensions:

- **Organization** — directory layout (where tests live, how they mirror or diverge from `src/`), naming conventions (`*.test.ts`, `*_test.go`, `tests/test_*.py`, etc.), and how test scope is signaled (unit vs integration vs e2e — separate directories, separate runners, file-name tags, framework-level marks like `@pytest.mark.integration`). Cite at least one example file path per layer that exists.
- **Mocked vs real** — for each external dependency the suite touches (databases, third-party APIs, message queues, file I/O, filesystem, system time, network), state whether the test code uses the real thing, a fake/stub, an in-memory replacement, or a mock library. Cite at least one representative test file as evidence. This is the dimension where teams quietly make choices that produce both false confidence and unexpected CI failures — record what the codebase actually does, not what its README claims.
- **How to run** — the concrete commands a fresh contributor would type. Include: the full-suite command, the single-file or single-test command (with framework-specific selector syntax), required environment setup (DB containers, fixtures, `.env` files, seed scripts, language-version managers), and any pre-flight steps that aren't automated (e.g., `make test-db-up`). If the project ships a wrapper script (`./scripts/test.sh`) or a `make test` target, name it. Verify each command runs from a clean checkout; if a command was not run, flag it as unverified in Known Unknowns (step 9).

**No-tests skip note.** If the project has no tests at all, the Test Patterns section is **not** omitted — it contains a single one-line note in this format (mirrors step 3 and step 10's skip-note convention):

> `Test Patterns: none — <one-sentence reason>.`

Examples:
- `Test Patterns: none — early-stage prototype, no test suite has been written yet.`
- `Test Patterns: none — pure-data repository, validation happens in consumer projects.`

The skip note is reserved for the *all-absent* case. If some tests exist (unit but no integration, integration but no e2e), inventory what exists and explicitly mark the absent layers as "none" inside the Organization dimension.

**Done when...**
- [ ] All three dimensions (organization, mocked-vs-real, how to run) are populated with concrete file paths and commands, OR the documented `Test Patterns: none — <reason>.` skip note applies
- [ ] No dimension is left as TODO, "see XYZ later", or empty placeholder text — if a dimension is genuinely unknown, capture what *is* known here and record the gap in Known Unknowns (step 9) by name
- [ ] At least one representative test file is cited as evidence for the mocked-vs-real characterization
- [ ] Run commands have been executed at least once from a clean checkout and verified to work, OR the unverified status is explicitly flagged in Known Unknowns (step 9)

### 9. Catalog the unknowns — document what you don't understand

After steps 1-8, explicitly list:

- **Modules you didn't read deeply** and why (too large, seemed peripheral, unclear purpose). In monorepos, explicitly list every package or service you scoped out of the architecture map — these are known unknowns by design, not oversights.
- **Connections you couldn't trace** (subsystem A calls subsystem B somehow, but the mechanism is unclear)
- **Decisions that seem surprising** (why is this done this way? Was it intentional or accidental?)
- **External dependencies you don't understand** (third-party services, internal APIs, shared databases)

This is the most important section for future work. It tells you where your understanding has gaps so you don't unknowingly build on wrong assumptions.

**Done when...**
- [ ] At least one item exists in each category (modules not read, connections not traced, surprising decisions, unclear dependencies)
- [ ] Each unknown includes a reason why it's unknown (not just "didn't look at it")
- [ ] No unknown is actually answerable from work already done in steps 1-8

### 10. Build the watch signals — link decision records to the architecture map

The orientation document is a snapshot of the codebase at a point in time. The decision records under `docs/decisions/` capture *why* things are the way they are, and may include a `## Revisit triggers` section that names the conditions under which the decision should be re-examined. The Watch Signals section ties these together so a future reader of the orientation doc can see at a glance which decisions are most likely to need attention next — bridging the static onboarding map to ongoing maintenance.

**Recipe:**

1. `grep '## Revisit triggers' docs/decisions/*.md` to find decision records that name re-examination conditions. For each match, read the section and extract the trigger condition (one or more sentences).
2. Apply the relevance filter — keep a decision only if **either** of the following holds:
   - The decision's `Last verified` field falls within the last 6 months (recent enough that the trigger is plausibly still actionable), **OR**
   - The decision's `Relevant paths` overlap with the subsystem paths inventoried in the Architecture Map (step 2) — i.e., the decision still governs code on the onboarding doc's beat.
3. For each surviving decision, emit one row of the form `[decision-NNN] if <trigger condition>` — where `NNN` is the decision's number and `<trigger condition>` is the named trigger (collapse multi-sentence triggers to a single readable clause; preserve the decision record's own wording where possible).

Decisions without a `## Revisit triggers` section, without a `Last verified` field, and without a `Relevant paths` overlap are silently skipped — there is no maintenance signal to surface. If the project has no `docs/decisions/` directory, or no decision survives the filter, the Watch Signals section contains a single line in the format `Watch Signals: none — <one-sentence reason>.` (mirrors step 3's skip-note convention).

**Done when...**
- [ ] `docs/decisions/*.md` has been grep'd for `## Revisit triggers`
- [ ] The relevance filter (Last-verified within 6 months OR Relevant-paths overlap with the Architecture Map) has been applied to every match
- [ ] Each surviving decision appears as a `[decision-NNN] if <trigger condition>` row, or the section contains the documented `none — <reason>` note

### 11. Preload the decision inventory — enumerate decision records by recency

Step 10 surfaces *which* decisions still carry maintenance triggers; this step provides the orientation doc with a flat **inventory** of every decision on file, so a future reader can see what has already been decided without re-scanning `docs/decisions/`. The two are complementary: Watch Signals is filtered and goal-driven, the inventory is exhaustive (up to a cap) and reference-only.

**Recipe:**

1. Enumerate files matching `docs/decisions/NNN-*.md` — three-digit numeric prefix, hyphen, free-form slug, `.md` extension. Exclude `log.md` and any other file that doesn't match the `NNN-*.md` pattern.
2. If the enumeration is empty (no matching files, or the `docs/decisions/` directory doesn't exist), the section contains exactly one line: `Prior decisions: none on file`. Skip the remaining steps.
3. Sort the matched files by most-recent update time, descending. Use `git log -1 --format=%aI -- <file>` per file to get the last commit timestamp (same `git log` primitive used in step 10 and the lightweight-refresh process). Fall back to filesystem mtime when a file has no git history (e.g., uncommitted).
4. For each of the **10 most recent** files, read the first H1 heading (the `# ...` line at the top of the file) and extract two fields:
   - **NNN**: the three-digit prefix from the filename (or equivalently, the leading number in the H1).
   - **Goal line text**: the part of the H1 after the `NNN:` prefix, trimmed. Decision records have two title format variants both in active use — `# Decision NNN: <title>` and `# NNN: <title>`. Strip any leading case-insensitive `Decision ` token before splitting on the first colon, so both variants yield the same Goal line text.
5. Emit one row per file in the form `[NNN]: <Goal line text>`, in the recency-sorted order from step 3.
6. If the total file count from step 1 exceeds 10, append a final summary line: `+ N older decisions (see docs/decisions/)` where `N = total - 10`. Omit this line when the total is 10 or fewer.

**Worked example.** A `docs/decisions/` directory containing files numbered 001 through 013 (13 total), with 013 the most recently updated, would produce:

```
[013]: Failure-pattern library after bug-diagnosis removal
[012]: Hypothesis Grammar for User-Surfaced Evaluation
[011]: Draft-Review Critic Selection — Sequence Description Fix Before Rubric Reframe
... (7 more rows, recency-ordered) ...
+ 3 older decisions (see docs/decisions/)
```

A `docs/decisions/` directory containing nothing (or no `NNN-*.md` files) would produce:

```
Prior decisions: none on file
```

**Done when...**
- [ ] `docs/decisions/` has been enumerated for files matching `NNN-*.md` (or the directory's absence has been confirmed)
- [ ] If the enumeration is empty, the section contains exactly the line `Prior decisions: none on file`
- [ ] Otherwise, the section contains one `[NNN]: <Goal line text>` row per decision in recency-sorted order, capped at 10, followed by the `+ N older decisions (see docs/decisions/)` summary line when the total exceeds 10

### 12. Produce the orientation document

**RPI Research Seed (task-scoped handoff).** The onboarding doc maps the terrain broadly, but the value it promises downstream is a *head start on RPI research* (see "When to pivot → RPI" above and the "Codebase onboarding → RPI" composition note in `guides/workflow-selection.md`). The RPI Research Seed section makes that promise a concrete artifact instead of prose: given the user's **first named task**, it scopes the just-built onboarding sections down to the task-relevant subset and arranges them to drop straight into the RPI research doc's body sections (`workflows/research-plan-implement.md` step 2 — *What exists / Invariants / Prior art*). Build it by selecting, not re-researching:

- **Relevant files** (→ RPI *What exists*): from the Architecture Map, Execution Surface, and Suggested Starting Points, the files the first task will actually read or change — each with the one-line note on why it's in scope.
- **Invariants in scope** (→ RPI *Invariants*): from Guarded Invariants, the `failure mode → guarding construct → file:function` entries the task must not break. Copy only the ones the task touches.
- **Prior art** (→ RPI *Prior art*): from Key Flows and Conventions, the existing flow(s) or idiom(s) that already solve a similar problem, so the RPI implementation stays consistent with them.
- **Open questions** (→ RPI research starting points): from Known Unknowns, the gaps the first task will have to resolve before or during its research phase.

The seed is a **derived artifact** — it contains no new information, only a scoping of sections produced in steps 2, 4, 5, 6, and 9 onto the task. It is distinct from Suggested Starting Points: that section is a *task-category* lookup ("to add an endpoint, start in `routes/`"), whereas the seed is scoped to one *specific named task* and pre-mapped onto RPI's research sections.

**When no first task is named** — the common case for broad new-team-member orientation — the section is **not** omitted; it carries a single one-line deferred note in this format (mirroring the `<Section>: none — <reason>.` skip-note convention used by Execution Surface, Build & Run, Test Patterns, and Watch Signals):

> `RPI Research Seed: deferred — no first task named at onboarding time; populate when the first RPI task is scoped.`

The deferred note is a first-class outcome, not a failure: the section is self-justifying as a documented handoff convention even before any task exercises it.

Compile steps 1-11 into `docs/working/onboarding-{project}.md` with these sections:

```markdown
# Codebase Orientation: {project name}

**Date:** {date}
**Last verified:** {date}
**Relevant paths:** {repo-relative paths this document covers — e.g., src/, lib/, configs/}

- **Goal**: One sentence — what this orientation doc covers (e.g., "full repo", "backend only", "packages/api + packages/shared only").
- **Project state**: <what this branch delivers> · <position in larger initiative, or "standalone"> · <blocked on, or "not blocked">.
- **Task status**: [in-progress | blocked | paused | complete] (optional phase note in parens, e.g., `in-progress (lightweight refresh after auth subsystem changes)`)

## Entry Points
{bullet list from step 1}

## Architecture Map
{subsystem descriptions from step 2, with a text diagram if helpful}

## Execution Surface
{enumerated entry points from step 3, grouped by execution mode — CLI commands, HTTP handlers, scheduled jobs, message consumers, plus any project-specific modes. Absent modes marked "none". If step 3's skip criterion applied, this section contains exactly the one-line skip note: `Execution Surface: none — <reason>.`}

## Guarded Invariants
{2-3 failure modes from step 4 paired with their guarding constructs and file path:function anchors}

## Key Flows
{2-3 traced flows from step 5}

## Conventions
{patterns identified in step 6}

## Build & Run
{install command, dev-loop command, test command, and dev server URL/port (if applicable) from step 7. Absent items marked "none". If step 7's skip criterion applied, this section contains exactly the one-line skip note: `Build & Run: none — <reason>.`}

## Test Patterns
{test patterns from step 8 — Organization (where tests live, naming, scope-layer separation), Mocked vs Real (per external dependency, with a representative test file cited), How to Run (full-suite command, single-test command, env setup, un-automated pre-flight steps). If the project has no tests, the section contains exactly the one-line skip note: `Test Patterns: none — <reason>.`}

## Known Unknowns
{gaps identified in step 9}

## Watch Signals
{revisit triggers harvested in step 10, one `[decision-NNN] if <trigger condition>` per row; or, if no decision survives the relevance filter, the single line `Watch Signals: none — <reason>.`}

## Decisions on file
{inventory built in step 11, one `[NNN]: <Goal line text>` row per decision in recency-sorted order, capped at 10 with a trailing `+ N older decisions (see docs/decisions/)` summary line when the total exceeds 10; or, if no decision records exist, the single line `Prior decisions: none on file`.}

## Suggested Starting Points
{for common task types, where to look first — e.g., "to add a new API endpoint, start with routes/ and follow the pattern in routes/users.ts"}

## RPI Research Seed
{the task-scoped handoff to RPI research. If a first task is named, fill the four mapped bullets below by selecting (not re-researching) from the sections above; each bullet drops into the named RPI research-doc section. If no first task is named, this section contains exactly the one-line deferred note: `RPI Research Seed: deferred — <reason>.`}

*First task: {one-sentence statement of the user's first named task}*

- **Relevant files** (→ RPI *What exists*): {task-relevant files from Architecture Map / Execution Surface / Suggested Starting Points, each with a one-line why-in-scope note}
- **Invariants in scope** (→ RPI *Invariants*): {the Guarded Invariants entries this task must not break, copied with their `failure mode → guarding construct → file:function` anchors}
- **Prior art** (→ RPI *Prior art*): {the Key Flows / Conventions entries that already solve a similar problem, so the implementation stays consistent}
- **Open questions** (→ RPI research starting points): {the Known Unknowns entries this task will need to resolve}
```

The three-line header (Goal · Project state · Task status) below the metadata block is the same drift-surfacing convention RPI working docs use (see `workflows/research-plan-implement.md` step 2). Lifecycle keyword vocabulary is identical: `in-progress | blocked | paused | complete`. For a long-lived orientation doc, the Task status line typically reads `complete` after gate sign-off in step 13, switching back to `in-progress` during a re-run or lightweight refresh. Update it whenever the doc is read or revised; if any line no longer matches reality, fix it before doing anything else with the doc. The Goal line replaces the previous standalone `Scope:` field — same content, unified anchor.

**Done when...**
- [ ] `docs/working/onboarding-{project}.md` exists, opens with the three-line header (Goal · Project state · Task status) below the metadata block, and includes all required sections (Entry Points, Architecture Map, Execution Surface, Guarded Invariants, Key Flows, Conventions, Build & Run, Test Patterns, Known Unknowns, Watch Signals, Decisions on file, Suggested Starting Points, RPI Research Seed)
- [ ] The Decisions on file section either lists every `docs/decisions/NNN-*.md` (capped at 10 most-recently-updated, with the `+ N older decisions (see docs/decisions/)` summary when the total exceeds 10) in the documented `[NNN]: <Goal line text>` format, or contains exactly the line `Prior decisions: none on file` when the directory has no matching files
- [ ] The Task status line accurately reflects current lifecycle (re-read it; if it lies, fix it)
- [ ] `Last verified` and `Relevant paths` fields are populated in the frontmatter
- [ ] **Build & Run finalization check**: the section is fully populated — no `TODO`, no "see XYZ later", no empty placeholder, no bullet whose body is only a heading. If a command is genuinely unknown, the section records what *is* known and the gap is filed in Known Unknowns by name; otherwise the section contains the documented `Build & Run: none — <reason>.` skip note. A bare `## Build & Run` heading with no body is treated as a blocking failure of this check.
- [ ] **Test Patterns finalization check**: the section is fully populated — no `TODO`, no "see XYZ later", no empty placeholder, no bullet whose body is only a heading. If a dimension is genuinely unknown, the section records what *is* known and the gap is filed in Known Unknowns by name; otherwise the section contains the documented `Test Patterns: none — <reason>.` skip note. A bare `## Test Patterns` heading with no body is treated as a blocking failure of this check.
- [ ] **RPI Research Seed check**: if a first task is named, the section scopes it to that task via the four mapped bullets (Relevant files → *What exists*, Invariants in scope → *Invariants*, Prior art → *Prior art*, Open questions → research starting points), each selected from a real `##` section above and not re-researched; if no first task is named, the section contains exactly the one-line `RPI Research Seed: deferred — <reason>.` note. A bare `## RPI Research Seed` heading with no body is treated as a blocking failure of this check.
- [ ] Document is committed to the repo

### 13. Gate — validate with the team

If possible, have someone familiar with the codebase review the orientation doc. They can correct misunderstandings cheaply here — a wrong mental model carried into implementation is expensive to fix later.

If no reviewer is available, treat the Known Unknowns section as a list of things to verify during your first RPI research phase.

Also settle the project's **build-loop policy** with the user: may the autonomous build loops the dev cycle starts for its briefs merge on their own (`self-merge`; it covers only paths a brief lists that are outside what takes effect on merge with no later review, such as instruction files, dot paths and the gate's own code, plus any the project adds to its `Self-merge never:` line, which self-merge requires: `Self-merge never: none` for an empty list), or must each stop for the user's review (`review`: one "merge?" entry in the questions doc per finished branch; a branch that changes `docs/constraints.md` or the cycle's own files ends stopped under either policy)? It depends on the project's structure and who reviews its changes, so it is the user's call, not inferred. Record it as `Build-loop policy: <value>` in `docs/dev-cycle.md`, creating the file from the template in the dev-cycle skill's "Project settings" if missing. Until it is set, it counts as `review`.

Also ask the user for the project's **constraints doc**, `docs/constraints.md`: hard constraints (`H1: …`, each with a `success:` line naming an observable outcome) and soft ones (`S1: …`). Every build loop's design choices are seeded with it, and the dev cycle dispatches no build loop in a repo without one that holds a hard constraint. Writing it is the user's work, not inferred from the code: the `constraints-builder` skill drafts it from the repo's decision history (or, in a new repo, from an interview) for the user to ratify and commit. Without it, record its absence in Known Unknowns.

**Done when...**
- [ ] A codebase-familiar reviewer has approved the orientation doc, OR Known Unknowns are flagged for verification during the first RPI research phase
- [ ] `docs/dev-cycle.md` records the build-loop policy the user chose
- [ ] `docs/constraints.md` exists, or its absence is in Known Unknowns
- [ ] Any reviewer corrections have been incorporated into the document
- [ ] The onboarding doc is ready to serve as input for RPI research phases

## Onboarding sufficiency

Before handing off to RPI, verify the onboarding doc meets these criteria. If any fail, the doc has gaps that will slow down task work.

1. **"Where would I look?" test.** For any likely task category (add a feature, fix a bug, change config, add a test), you can name the directory, file, or subsystem to start in — without re-reading code. If you can't, the Architecture Map or Suggested Starting Points section has gaps.
2. **Unknowns are on-demand only.** Every item in Known Unknowns is something you'd investigate *when a task requires it*, not something that blocks general navigation. If any unknown would block multiple unrelated tasks, resolve it before handing off.
3. **Conventions are actionable.** The Conventions section has enough detail that new code written following it would pass review without style corrections. If a convention is noted but not exemplified, add a file path and example.
4. **System is buildable and runnable from the doc alone.** The Build & Run section names the install and dev-loop commands specifically enough that a new contributor can install dependencies and start the system without searching elsewhere. If the dev loop binds to a network port, the URL/port is captured. If any applicable item is missing or vague, the Build & Run section has gaps. (Skipped if the doc carries the `Build & Run: none — <reason>.` note.)
5. **Tests are runnable from the doc alone.** The Test Patterns section names the run commands and environment setup specifically enough that a new contributor can execute the suite without searching elsewhere. The Mocked-vs-Real dimension names what is faked so that a new contributor can predict which test failures imply real-system bugs and which imply mock drift. If either is missing or vague, the Test Patterns section has gaps. (Skipped if the doc carries the `Test Patterns: none — <reason>.` note.)

These criteria also apply when judging whether a *returning* onboarding session (triggered by staleness) has restored the doc to a usable state.

## Relationship to other workflows

- **Feeds into task decomposition**: The architecture map helps identify which subsystems a large task touches, enabling better decomposition.

See also "When to pivot" above for RPI and DD handoff guidance.

## When to re-run

- When you return to a project after a long absence and suspect significant structural changes
- When a major refactoring or migration has landed
- When the orientation doc's Known Unknowns section is mostly resolved and you want a fresh scan for new unknowns
- When the **freshness check** shows changes to tracked paths (see below)

### Staleness signals

These are concrete triggers that indicate the onboarding doc needs a refresh. Check for them before relying on an existing doc, especially at the start of a new session.

1. **Major dependency upgrade.** A framework or runtime version bump (e.g., React 18→19, Python 3.11→3.12, Rails major version) can change conventions, entry points, and key abstractions. Check `git log --oneline --all --since="<Last verified>" -- '*lock*' 'package.json' 'requirements*.txt' '*.gemspec' 'go.mod'` for dependency changes since `Last verified`.
2. **New subsystem added.** A new top-level directory, service, or module that didn't exist when the doc was written means the Architecture Map is incomplete. Check `git log --oneline --diff-filter=A --since="<Last verified date>" -- <Relevant paths>` for newly added files in structural locations.
3. **High churn since last update.** If >30% of files under tracked `Relevant paths` have been modified since `Last verified`, the doc likely has stale descriptions. Check with `git diff --stat <last-verified-commit>..HEAD -- <Relevant paths>` and compare against total file count. The doc stores a date, not a commit — derive the commit with `git rev-list -1 --before="<Last verified>" HEAD` (the last commit before that date).
4. **Doc age with active development.** If `Last verified` is >30 days old and the repo has had active commits in that period, refresh even if no single trigger above fires — accumulated small changes can silently invalidate the mental model.

When a signal fires, decide whether a **full re-run** or a **lightweight refresh** is appropriate (see below). Update `Last verified` to today's date after either type of refresh, and note which signal triggered it in the commit message (e.g., `docs: refresh onboarding — new subsystem added`).

### Lightweight refresh

When staleness signals fire but changes are **incremental** — no new subsystems, no major dependency upgrades, no architectural shifts — a targeted refresh is proportionate. A full 13-step re-run is overkill when the existing orientation doc is fundamentally sound and just needs updating in the areas that changed.

**When to use lightweight refresh (all must be true):**
- Staleness signal #3 (high churn) or #4 (doc age) fired, but NOT #1 (major dependency upgrade) or #2 (new subsystem)
- Changes are within existing subsystems, not across subsystem boundaries
- The Architecture Map's subsystem inventory is still complete (no new top-level modules)

**When to use full re-run instead:**
- Signal #1 or #2 fired (new subsystems or major dependency changes)
- Changes span multiple subsystem boundaries in ways that may have altered data flow
- You're unsure whether the changes are incremental — when in doubt, full re-run

**Lightweight refresh process:**

1. **Review recent changes.** Run `git log --oneline --since="<Last verified date>" -- <Relevant paths>` and read the commits to understand what changed and where. If any step-1 entry points have moved or been deleted since `Last verified`, escalate from lightweight refresh to a full re-run — entry-point churn signals the architecture map likely needs revisiting end-to-end.
2. **Update Architecture Map.** For each subsystem touched by recent changes, verify that its responsibility, key abstractions, and dependencies are still accurate. Update any that have drifted.
3. **Update Known Unknowns.** Remove unknowns that have been resolved by recent work. Add new unknowns surfaced by the changes you reviewed.
4. **Rebuild Watch Signals.** Re-run step 10's grep + relevance filter against `docs/decisions/*.md`. Decisions may have gained new `## Revisit triggers`, refreshed their `Last verified` date, or shifted `Relevant paths` since the last verification — any of those changes can add or remove rows from the section.
5. **Rebuild Decisions on file.** Re-run step 11's enumeration against `docs/decisions/NNN-*.md`. New decision records may have been added or existing ones updated since the last verification — either changes the recency order and may shift the 10-row cap or the trailing `+ N older` summary.
6. **Bump `Last verified`.** Set to today's date. Add a note in the commit message indicating this was a lightweight refresh (e.g., `docs: lightweight refresh onboarding — updated auth subsystem after session handling changes`).

**Done when...**
- [ ] `git log` since `Last verified` has been reviewed
- [ ] Architecture Map reflects current state for all changed subsystems
- [ ] Known Unknowns section is current (stale items removed, new gaps added)
- [ ] Watch Signals section has been regenerated against the current decision records
- [ ] Decisions on file section has been regenerated against the current `docs/decisions/NNN-*.md` listing
- [ ] `Last verified` date is updated
- [ ] Onboarding sufficiency criteria still pass (the "Where would I look?" test, etc.)

A lightweight refresh should take significantly less time than a full re-run — if you find yourself re-reading most of the codebase, abort and do a full re-run instead.

### Freshness check

Before relying on an existing onboarding doc, check whether the codebase has changed since it was last verified:

```bash
git log --oneline --since="<Last verified date>" -- <Relevant paths>
```

If commits appear, read them to decide whether they invalidate the document. If they do, re-run the onboarding workflow. If not, update `Last verified` to today's date. See `guides/doc-freshness.md` for the full heuristic.
