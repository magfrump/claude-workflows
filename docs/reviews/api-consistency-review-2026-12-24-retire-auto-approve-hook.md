Commit: 5e089c4a

# API Consistency Review — chore/retire-auto-approve-hook

**Scope:** `git diff main...HEAD` (full branch): the wiring schema and its comment, the installed hook set, the image's tools, and the documents that describe them
**Date:** 2026-12-24
**Based on:** the merged fact-check of this pass, as given in the shared context (k=3; `docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md`)

This is the loop's third and last pass and replaces pass 2's report. Rubric rows C8 to C10, C14 and C15 have entries in `docs/reviews/override-log.md` and are not raised again.

### Baseline Conventions

- **Wiring schema.** `hooks/wiring.json` has `_comment`, `hooks` (event, then groups of `matcher` and `hooks`) and `permissions` (mode, then rule strings). Commands are `bash|python3 {{CLAUDE_DIR}}/hooks/<file>`. `hooks/lib/wiring-merge.jq` defines the merge; the guide's §2 restates it.
- **Hook set.** A hook appears in `hooks/`, in `hooks/wiring.json` and in the README's Hooks list, and has tests. Adding or removing one touches all four.
- **Reading settings.** The merge program treats a hook entry with no command as an empty string (`.command // ""`).
- **Image tools.** A pinned download has `ARG <TOOL>_VERSION`, with a comment saying why it is there and how it is verified.
- **Decision records.** An amendment is a lettered, dated section, also listed in the header. A log row that retires earlier rows names them; the earlier rows stay as history.

### Name-Pattern Audit

The diff adds no hook, command, flag, schema key, event, permission rule or image variable. The new reader-facing labels are:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Amendment C (2026-12-24): …` | record section | `Amendment A (2026-07-30): …`, `Amendment B (2026-07-30): …` | `docs/decisions/023-wire-hooks-from-the-image.md` | Consistent; header line updated too |
| Row 97, "The auto-approve hook is removed: …" | log row | rows 95 and 96 | `docs/decisions/log.md` | Consistent: says what goes and which rows it retires |
| "the retired auto-approve hook leaves already-merged settings; … (Q-475)" | test name | "a stale version of one of our groups is replaced, not duplicated", "… for the credentials file (Q-077)" | `test/link-claude-home-wiring.bats` | Consistent |

Removed names: `auto-approve-allowed-commands.sh`, `SHFMT_VERSION`, `SHFMT_SHA256_AMD64`, `SHFMT_SHA256_ARM64` and the `shfmt` binary.

### Findings

No findings.

### What Looks Good

- **Pass 2's minor finding is fixed.** The after-release check now reads `.command // ""`. On a settings object holding a `prompt` hook with no command beside the old entry, it prints `1`; with no hooks it prints `0` (both executed).
- **The schema changes only by the removed entry.** With `_comment` dropped, the only difference between main's `hooks/wiring.json` and this one is that hook entry (executed). The `Bash` group keeps its matcher and the commit gate; no permission rule changes.
- **The hook set agrees.** Eight scripts in `hooks/`, the same eight wired, all eight in the README (executed).
- **The merge contract reads the same** in `hooks/lib/wiring-merge.jq`, the wiring comment, the guide's §2 and amendment C: our groups are matched by where their commands live, for each event the wiring carries, and permission rules by text.
- **The opt-out pointer holds.** The comment sends readers to decision 023 for `CC_SKIP_HOOK_WIRING=1`, which that record describes.
- **Upgrades are covered.** `test/link-claude-home-wiring.bats` passes, 18 of 18, including the case that starts from the old merged settings.
- **`UNWIRE hook:`** in the guide is the text `devcontainer-config/install.sh:1081` prints.
- **The image's tools agree with their descriptions.** `shfmt` is named nowhere in `devcontainer-config/`, `scripts/`, `test/`, `hooks/`, `workflows/`, `skills/`, `guides/` or the README. elan's version and digests match between the Dockerfile and `devcontainer.json`.
- **The behaviour change is stated.** Prompts that return outside `auto` mode follow from the owner's choice (Q-475 [1]). Row 97 and the guide both cover them, so this is not filed as breaking.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

### Overall Assessment

The branch removes the hook from every place this repository lists one, leaves the wiring schema otherwise unchanged, and carries existing settings over without a hand edit in the normal case. The guide lists the cases that still need one. Consumers lose only what the owner chose to give up. Nothing here holds the merge.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/api-consistency-review-2026-12-24-retire-auto-approve-hook.md, structured per the api-consistency-reviewer skill.
- **Answered:** the wiring schema and its comment, the hook set, the image's tools and the documents that describe them were checked against each other, the merge program and `install.sh`. No findings.
- **Out of scope:** the write guard's behaviour, old records, the rows already in the override log, and the fact-check's own open items (claims 7b, 22 and 1b). The image was not built.
- **Escalate:** nothing new. The fact-check's test gap (no wiring case for a group mixing our hook with a user's) is for the test reviewer; the merge program is unchanged here.
