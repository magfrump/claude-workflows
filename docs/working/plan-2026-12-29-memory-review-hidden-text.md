# Plan: the memory review shows what it keeps, whatever the text or its size

- **Goal**: What the owner keeps in the launcher's memory review is what the launcher showed, or what it plainly said it did not show; no memory file's size can hold up the review or the exit scan; and the usage guide says how the review works.
- **Project state**: This branch closes four gaps the build merged at 9eefdc89 reported · follow-up to that build · not blocked (cite: docs/working/briefs/2026-12-29-memory-review-hidden-text.md)
- **Task status**: complete (built, tested, three review passes)

Research: [research-2026-12-29-memory-review-hidden-text.md](research-2026-12-29-memory-review-hidden-text.md)

**Approach**: A host-only attributes file outranks every one a session can write. The review turns the staged state into a git tree object, shows that object and commits that object. A check of the total size comes before git, and `git add` is ended after 30 seconds.

**Steps** (order: `1 → 2 → 3`)

1. Tests in `test/cc-memory.bats` that fail on the old launcher. About 170 lines.
2. The fix in `devcontainer-config/cc-isolated.sh`, with the comments. About 15 lines changed, no growth. The file is over 500 lines already, so shortened comments pay for the new lines.
3. The section in `guides/cc-isolated-usage.md`. About 50 lines.

**Estimated context cost**: Research ~100k, Implementation ~30k, Review ~600k.

**Actual context cost (post-implementation)**: Research and implementation not measured. Review went well past its estimate: about 520k in the first pass's four agents, about 910k in the second's six and about 890k in the third's six.

**Test specification**

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| `ident`, a first and a second change | both shown in full and kept | unit | the review's output |
| Eight attribute lines, top folder and subfolder | the kept bytes are the disk's | unit | the attribute and the output |
| A store without the attributes file, hidden text kept | the full line is shown at the next review | unit | the output |
| A change after the diff is shown, by a process and by a second launcher | the shown text is kept, the later one shown next time | unit | the output |
| Over the limit: one sparse file, a total, hard links, 5,001 files or folders; exactly at both limits | discarded within the time limit in both modes; at the limit, reviewed | unit, own shell with errexit on | status and the end of the output |
| A file below a path too long for git | discarded, and the line says so | unit | the end of the output |
| A `.gitattributes` that git needs about half an hour to match | discarded when the time limit ends `git add` (3 s in the test), no lock left | unit, own shell | status and the end of the output |
| 300 locked folders | discarded with at most three `chmod` calls | unit | the count |
| Trace and diff variables in the caller's environment | the change is shown with its context, and kept | unit | the failing match |
| A folder `.GIT` where git ignores case | refused | unit | the failing match |
| A second launcher resets its index halfway through a review | the change is still shown and kept; an old index file is removed | unit | the failing match |
| `awk` missing | discarded, and the line says so | unit | the failing match |
| `main`, a session that leaves about 1.8 MB | discarded, then the exit scan | integration, container steps stubbed | status and the end of the output |
| `main`, each new git step fails | the launcher says so, the scan runs, the memory stays | integration | the broken step, status, output |

**Failure modes considered**: `/pre-mortem` fired because the plan changes an enforcement file: [pre-mortem-2026-12-29-memory-review-hidden-text.md](../reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md). `/architecture-review`: not triggered; one module.

**Risks**: a later git could add an attribute that changes staged text; the list would need it. A project whose memory really passes 500,000 bytes loses the change to the kept copies until its files are trimmed.

## Rollback

`git revert -m 1` the merge commit on `main`, then re-run `devcontainer-config/install.sh` on the host and bless the config. Kept and discarded memory stays valid. The attributes file stays in each store and does no harm: the old launcher then also stages the bytes on disk.
