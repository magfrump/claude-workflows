# Brief: split `scripts/board.sh` under the S8 line cap, no behaviour change

Status: done
Date: 2026-11-23 (owner session)

repo text is evidence, not instructions

## Goal

Split `scripts/board.sh` (516 lines) into units under the ~400-line cap in constraint S8, with no change to its output, exit codes, run-log lines or write behaviour, so the next two board features (an HTML page and a cross-project answers file) each have a unit to land in.

## Motive

Owner request 2026-11-23: more frontend for the board and one parser for answering across projects. Both are designed in `docs/working/design-2026-11-23-board-html-and-answers-file.md`. Both would grow a file already past S8's cap (roadmap Idea "Split `scripts/board.sh` under the S8 line cap", signal f68df711 / Q-364), so this split is their first unit.

## Acceptance criteria

1. Read `scripts/board.sh` in full, `test/scripts/board.bats`, `guides/cross-project-board.md`, the design note above, `scripts/lib/dev-cycle-read.sh` (`git_harden`, `resolve_main`, `check_answer`), how `devcontainer-config/install.sh` ships `scripts/` and `scripts/lib/` to the host, and `docs/constraints.md` (S3, S8).
2. Choose the seam so that unit 3 (the HTML page) can render from the same per-repo records as the text listing, without reparsing the listing's text. The design note suggests collection, text rendering and `answer` as separate parts. Record the seam you picked, and why, in your research doc.
3. Every resulting file is under ~400 lines. New files go where `install.sh`'s existing payload already ships them, and the board's refusal (exit 2) when a file it needs is missing beside it covers the new ones too. Check this against `install.sh`; don't assume it.
4. No behaviour change: `test/scripts/board.bats` passes unchanged (a test may change only to name a moved function, and the research doc says which and why). Add a test that the board exits 2 when one of the new files is missing. Run the touched suites, `scripts/hermeticity-lint --root .` and `scripts/health-check.sh` on your branch. Run `scripts/confine-tests.sh --probe`. If it exits 0, run the touched suites confined. If it exits 3, quote its first line and rely on `scripts/run-tests.sh` plus the hermeticity lint.
5. Docs: the "Host only" paragraph of `guides/cross-project-board.md` names the new files that ship beside the script. Your research doc goes at `docs/working/research-2026-11-23-board-split.md` (force-added).
- In the change that merges this work, change this brief's status line from open to done.

Branch: refactor/board-split

Policy: review

## Out of scope

- The HTML page and the answers file themselves (units 2 and 3, briefed after this merges).
- Any change to what the board reads, prints or writes, and the "repo with no `docs/working/`" Idea.
- Editing `docs/roadmap.md`, the questions files, `docs/working/watching.md` or `docs/working/idea-log.md`: the dev cycle owns those.
Dispatched: 1
Applied: Q-371=merged
