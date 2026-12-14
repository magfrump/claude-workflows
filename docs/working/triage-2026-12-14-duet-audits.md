# Triage: the three Duet audits of 2026-12-14

Last verified: 2026-12-14 against main at dd57ed65 (21 commits past the audited 97d22f96)
Relevant paths: docs/working/feedback/claude-workflows*.md

Sources (owner-supplied, written by a Duet session outside the container, read-only clone at 97d22f96):

- **[N]** `docs/working/feedback/claude-workflows harness audit vs native Claude Code Duet.md`: what native Claude Code now covers.
- **[D]** `docs/working/feedback/claude-workflows upstream-drift audit.md`: upstream changes from 2.1.301 to 2.1.346 that touch the harness. It also seeds a Duet routine, "Harness drift check", which posts to the owner on Mondays and Thursdays.
- **[S]** `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md`: instructions written for weaker models.

These files are not in the F-NNN grammar, so `harness-feedback.py ingest` does not apply. This doc does the ingest by hand. It removes duplicates across the three audits, checks the claims they rest on, and routes each cluster to one of four places: a roadmap Agent item, a roadmap Idea, a watch, or an owner question. Item IDs below (N3, D4, S-C1 ...) are the audits' own numbers. S-items use the scaffolding audit's table IDs, prefixed `S-`.

## What was checked against current main

Confirmed as of dd57ed65:

- `scripts/lite-review.py:70` still pins `claude-haiku-4-5-20251001`.
- `docs/reviews/override-log.md` is 469 KB. `skills/code-review/SKILL.md:173` says to read it "in full" on every run.
- `docs/decisions/log.md` is 157 KB. `workflows/divergent-design.md:77` scans all of it.
- Four places still state the #39344 premise that "a hook ask overrides deny": `hooks/guard-trusted-writes.py:17,401,570`, `hooks/auto-approve-allowed-commands.sh:55` and `hooks/wiring.json:40`.
- `devcontainer-config/Dockerfile:19` and `devcontainer.json:29` install `CLAUDE_CODE_VERSION=latest`.
- There is no managed-settings file in the image, and the guard does not mention `plugins`.
- Residue of the retired self-improvement loop remains at `workflows/pr-prep.md:110,126` and `workflows/divergent-design.md:344,445`.
- `skills/arithmetic-eval/SKILL.md:324` says "even for `2+2`". `hooks/dd-routing-reminder.sh:47` matches a bare `vs`.
- `workflows/branch-strategy.md:150` says "3-4 larger PRs".
- `scripts/cross-model-review.py:69` has `claude-opus-4.5` as its example model.
- `docs/reviews/` is 64 MB across 2,057 files.
- `OPENROUTER_API_KEY` is opt-in (`cc-verify.sh:314` unsets it, and `cc-isolated.sh:575` documents it).

Not checked here, because the sandbox has no egress: the upstream changelog lines and the native-docs claims. Treat them as Duet's reading, not as verified facts. Everything native that a change would rely on gets a live probe first.

## Where the audits disagree

1. **`auto-approve-allowed-commands.sh`.** [N2] says retire it after a differential test (75%). [S] puts it in "security, keep, out of scope". **Resolution:** neither audit tested anything. Run the differential test (A2 below), then decide.
2. **`cross-model-review.py` and `dd-cross-model-sweep.py`.** [N] says keep (80%). [S-C19] says archive (60%), citing log row 48. **Resolution:** nothing runs them and the key is opt-in, so keeping them costs nothing. Leave them alone. An archive can wait until the owner asks for one.
3. **Routing layer.** [N6] says replace it with native skills (70%). [S-G1–G3] says loosen the wording (75%). **Resolution:** both point the same way, and the difference is depth. It is one owner decision (Q below).
4. **`lite-review.py`.** [N] says replace it with `claude -p "/code-review low"`. [S-C2] says re-pin or drop it. [D10] says model currency. **Resolution:** all three say the Haiku 4.5 pin is stale. Row 92 settled *what* the fix-drift check looks for, not which model runs it. The first step is a replay on a current model (A5).

## Routing

### Security: roadmap Agent items (the cycle can build these, behind the enforcement-file gate)

- **A1 · Mod gap in cc-isolated** ([N1], [N] managed-settings row, guard row, config-audit row). The audit says mods have been on by default since 2.1.287. Without managed settings they can outrank deny rules and hooks, and `~/.claude/plugins/` is ungated. First step: a live probe in cc-isolated with three questions:
  1. Does the container's login load `cc-plugin-sec-default`?
  2. Can a session plant a mod without a prompt?
  3. Does a root-owned `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly` load?

  The fix comes after the probe. In the guard, `~/.claude/plugins/**` goes in the HARD tier. In the config-audit hook, `--include-plugins` goes on. The managed file goes in the image, possibly through the Q-125 plumbing. The fix touches enforcement files, so it needs `Live-verified:`.
- **A2 · Re-test the permission premises on the running version** ([D1], [D2], [N2], [N3], deny-rule comments). The #39344 "ask overrides deny" premise is in four files, and the audits say it is obsolete. The #53 accepted gaps may be closed natively. First step:
  1. Settle which version the container runs (it installs `latest`, so read `claude --version` inside).
  2. Re-run Q-176's ask-vs-deny setup and the #53 reproductions.
  3. Run the auto-approve bats corpus against native matching alone.

  The output is a research doc. Comments change only where the live result disagrees with them. Retiring a hook is an owner question that comes after the data.
- **A3 · Does the harness `code-review` or the built-in `/code-review` win?** ([D4], collision-related). 2.1.346 changed which one the `/` menu runs. First step: a live probe of what `/code-review`, the Skill tool and `pr-prep`'s call each resolve to on the running version. A rename touches the owner's instruction files, so it is an owner question only if the probe shows the wrong one wins.
- **A4 · Auto memory and remembered go-aheads vs /active** ([D6]). This is a probe, not a change. Can a remembered "always push" skip /active approval across sessions? This session runs with auto memory, so it is testable here.

### Functional: roadmap Agent items

- **A5 · The fix-drift check's model** ([D10], [S-C2], [S-C3], [N] lite-review row). Replay row 92's ten ranges with the current Haiku and with Sonnet, and report against row 92's 25 diff-enough rows (constraint S7 requires a recall comparison before any model move). Also label the code-review model-tier tables "measured on <models, date>". Swap the `cross-model-review.py:69` example while there.
- **A6 · Override-log pre-filter** ([S-C1], 85%). This is the largest recurring token cost found: about 117k tokens per code-review run. A script pre-filters rows by path and category, and the model judges only the candidates. Append-only and the `Accepted-immutable` write path stay. It overlaps the owner's 2026-12-09 token-saving Ideas, so check those first.
- **A7 · Small dead-text sweep** ([S-W6] self-improvement residue; [S] hygiene `branch-strategy.md:150` against pr-prep's cap; [S-W7] targeted grep instead of the full decision-log scan in DD; [D11] `mv` under acceptEdits added to the headless rule text; [D7] SSH logins in the bare-host sandbox guide). These are mechanical changes with no owner choice in them. The repo `CLAUDE.md` headless rule is an instruction file, so the [D11] line goes on the review's merge entry rather than being edited silently.

### Ideas (roadmap Ideas, not yet worth a slot)

- `permissions.blockWritesOutsideWorkingDirectories` and `denyInsteadOfPrompting` ([D5], [N3]). These would shrink the guard's file-tool HARD tier. The merge script handles only hooks and rule strings, and the setting removes `EnterWorktree`. Wait for A2.
- A native `/code-review` and `/security-review` arm in CRB ([N5], [N] security-reviewer row). This spends compute, so it waits behind the A8 measurement memory: no big compute before code and prompts settle.
- Usage logging narrowed to native `/usage`, `/skill-doctor` and OTel ([N7], [D12]). It depends on the routing decision.
- `link-claude-home.sh` shipped as one local plugin ([N], 50%). It would conflict with A1's plugin lockdown, so it waits for A1.
- A Duet routine that posts `questions.md` entries as option cards ([N8], 45%). This is an owner-facing surface, and the memory "outreach before cowork features" ranks it below outreach.
- Try `/claude-api harness-audit` once ([D9]).
- A no-workflow Opus 5.5 baseline arm on the DD and RPI fixtures ([S] pushback). This is the instrument the scaffolding cuts would need. It is the subject of the owner question below.

### Watches (`docs/working/watching.md`)

- A Linux equivalent of `sandbox.allowNewRepositories` ([N4]). This is log row 88's revisit trigger for running the sandbox in cc-isolated.
- Auto mode ignores approvals from hooks that skills ship, and checks edits to hook scripts ([D3]). This matters only if a harness hook ever ships inside a skill. Today none does, so no watch is filed. It is recorded here only.

### Owner questions (filed one decision per entry)

- **Q-455 · cc-version-pin.** Should the cc-isolated image keep installing `latest`, or pin? ([D] structural finding, [D8], A11.) This is a change to the owner's host image, so it needs the owner. Every drift-check finding is "applies now / applies later" only once the version is known.
- **Q-456 · scaffolding-cuts-evidence.** Should the instruction cuts proposed in [S] and [N6] be made on judgment, or after a baseline measurement? The cuts include over-trigger nudges, 200k-context machinery, ritual output, format policing, one owner per rule, and the routing layer. Most of them edit the owner's instruction files or change how every skill behaves. The audit itself calls most of its verdicts judgments rather than results.

### No action

- [N]'s "keep" verdicts on the container, host tools, live-verify gate, build-loop gate, confine-tests, web-taint and the config audit. They agree with the current design.
- [N] says "your memory notes still list a self-improvement loop". That refers to the Duet side's brief or memory. This repo's memory has no such note.
- [D]'s "checked, no action" list.
- `cc-first-open.sh` "wire it" ([N]): already in flight (roadmap In flight, Q-435 [3]).
- The batch-routing reminder firing on hand-backs: already a roadmap Idea (roadmap line ~300). [S-G1] adds evidence to it, and A7's sweep does not touch it.
- The plugin-shipped skills list in the global CLAUDE.md is stale (`code-simplifier` is now `/simplify`). This edits the owner's file, so it goes under Q-456 rather than being made directly.

## What the [S] clusters contain (for Q-456)

| Cluster | Items | Conf. | Edits owner's files? |
|---|---|---|---|
| Over-trigger nudges | G1, G2, G3, C12, C13, S1, S2, S6, W19 | 70-80% | Yes (G1–G3 in global CLAUDE.md) |
| 200k-window context machinery | G4, W1, W8, C8 | 60-80% | Yes (G4) |
| Ritual anti-drift output | W2, W4, W9, C9, S3, S8, W21 | 55-80% | No |
| Format policing | S4, W3, W10, W11, C14 | 65-80% | No |
| One owner per rule | W12, W17, C7, S5, S9, S17, S18 | 55-75% | No |
| Routing layer (from [N6]) | 8 router skills, decision tree, two reminder hooks | 65-70% | Yes |
| Global CLAUDE.md hygiene | G6, G8, G9, plugin list, session hygiene | 55-60% | Yes |
| Keep as is | G5, G7, G10–G12, W5, W14, W20, W22, C4, C5, C10, C11, C17, C18, S15, S16 | n/a | n/a |
