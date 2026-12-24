# Plan: the mod check as gate code

- **Goal**: Treat `scripts/cc-mod-check.sh` as gate code everywhere the repo lists gate code.
- **Project state**: This branch adds one path to the gate-code and enforcement lists · follow-up to merges f54d2405 and df82044d · not blocked (cite: docs/working/briefs/2026-12-23-mod-check-gate-code.md)
- **Task status**: in-progress (implementation and review)

Research: [research-2026-12-23-mod-check-gate-code.md](research-2026-12-23-mod-check-gate-code.md)

**Approach**: One alternative joins `GATE_CODE` and one joins the hook's `enforcement` pattern. Every copy, count and prose list follows. The skill's "PATHS' nine" gains a pin; the `build-loop.sh` header and the comment above `GATE_CODE` stay kept by hand.

**Steps** (order: `[1, 2] → 3`)

1. Gate code: the lib's pattern and comment, the `build-loop.sh` header, the skill's PATHS line, paste count, prose counts and heading rule; the orchestrator pins, plus cases in `build-loop-check.bats` and `build-loop-merge.bats`. ~25 lines.
2. Enforcement: the hook's pattern and comments; hook and scan cases; the root instruction file's caller list, README and the two guides where they say what the hook gates. ~50 lines.
3. Text: the script's header, the Dockerfile comment, the `cc-verify.sh` heading, the setup guide's "seen to pass" sentence, a decision-log row. ~20 lines.

**Estimated context cost**: Research ~70k, Implementation ~30k, Review ~100k.

**Test specification**

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| PATHS, `GATE_CODE` and the heading rule | equal the literal; the paste's count is PATHS + 3 | contract | prints the differing pattern or paste |
| The paste, stub installer | installs when all agree; refuses and names `scripts/cc-mod-check.sh` when only it changed | integration (existing case, one more path) | the refusal text |
| Floor, approved-merge heading | `scripts/cc-mod-check.sh` is gate code; `scripts/cc-mod-check.sh.orig` is not | unit | the floor's word |
| Hook | blocks without `Live-verified:`; `Host-tool-tested:` alone does not pass; comment-only passes; a rename blocks | unit | exit status and the listed path |
| Scan | lists a commit to the script with no trailer | unit | the `missing` line |

**Failure modes considered**: in the pre-mortem, `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md` (required: the plan changes enforcement files). `/architecture-review`: not triggered as a separate run, since no module boundary moves.

**Risks**: `skills/dev-cycle/SKILL.md` can conflict with the build that edits it now; this work keeps to the pinned lines.
