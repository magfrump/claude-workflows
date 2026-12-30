# Pre-mortem: the memory review shows what it keeps

**Proposal:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md`
**Date:** 2026-12-29
**Upstream what-if analysis:** none

The threat model is S1 in `docs/constraints.md`: gates stop honest slips by a loop, and outside parties' text stays in scope. Here the session inside the container is the outside party: it writes the memory files, and an injection can turn it. A hostile loop, branch or commit is out of scope. The families the earlier build listed (`pre-mortem-2026-12-29-memory-review-large-diff.md`, in this folder) still hold; this list adds to them.

## Bypass families

How text nobody was shown could be kept, or the exit scan held up.

| Family | Covered? |
|---|---|
| An attribute that makes git stage other text than the file holds: `ident`, `text`, `crlf`, `eol`, `working-tree-encoding`, `filter`, in any folder | Yes: the store's host-only `info/attributes` outranks them; test for each, top folder and subfolder |
| The same in a store made before this change, with hidden text already kept | Yes: the file is written at every launch, and the hidden text shows as a change; test |
| A macro in the tree's `.gitattributes` that sets one of these | Yes: a macro sets the same attributes, which the store's file has set first |
| An attribute that changes how the diff is drawn (`-diff`, `diff=x`) | Yes, from before: `--text`, `--no-textconv`, `--no-ext-diff`; test for `-diff` |
| A file changed between the question and the keep | Yes: the keep commits the tree object that was shown; test |
| A second launcher on the project that stages, or keeps, while the first waits for its answer | Yes: the keep uses the tree object that was shown, not an index; test for the staging |
| A second launcher that resets the index between the first one's `git add` and `git write-tree` | Yes, found by the first review pass: each launcher has its own index; test |
| A file git cannot open and only warns about, such as one below a very long path | Yes, found by the same pass: anything `git add` prints is a refusal; test |
| A file changed after the keep, before Claude loads it | Not covered: the next review shows it. In the guide and the research doc |
| A sparse or large file, many files with a large total, one file under many names | Yes: apparent sizes are added up before git runs; tests |
| Text under the limit that git compares slowly | Narrowed: at the limit, the slowest text found took about 7 s |
| A `.gitattributes` whose patterns git matches slowly (one line of 49 bytes: about half an hour, and ten times more for each five bytes) | Yes, found by the second review pass: `git add` is ended after 30 s, which is a refusal; test |
| Very many locked folders, which the discard has to open | Yes, found by the same pass: opened in batches, not one process each; test |
| A folder named `.GIT` in a store on a disk that ignores case, which git skips in silence | Yes, found by the same pass: refused whatever its case; test |
| A size that cannot be added up (`find` fails, no `awk`, a sum past 2^63) | Yes: a failed step refuses, test for `awk`; `awk` adds in floating point, so a sum does not wrap |
| A file that grows, or a FIFO planted, between the checks and `git add` | Narrowed: needs a live process and a window of milliseconds, and `git add` is ended after 30 s. In the research doc |
| A folder swapped for a link while `git add` runs, so that git reads a host file and a keep stores it | Not covered, on main already, found by the third review pass: needs a live process, and the diff shows the text. In the research doc, "For the dev cycle" |
| Very many files or folders | Yes: more than 5,000 are refused; tests |
| Text in the name of an empty folder | Not covered: git does not record it. In the guide |

## Failure narratives

1. **"The attributes file was missing for one review."** Two launches started together; one had just emptied the file to rewrite it when the other staged the tree, and `ident` hid a line again. Root cause: a file rewritten in place. **Severity:** high. **Plausibility:** low. Mitigation: `memory_prepare` writes beside it and moves it in.
2. **"Kept, but not what I read."** Two terminals, one project. The owner answered keep in the first while the second had restaged a newer state in the shared index. Root cause: committing the index. **Severity:** high. **Plausibility:** low. Mitigation: `memory_review` commits the tree object it showed; test "keep commits what was shown".
3. **"Every note was thrown away."** A project's memory grew past the limit and each session's notes went to the kept copies; the owner read the line weeks later. Root cause: a limit with no way out. **Severity:** medium. **Plausibility:** low. Mitigation: the line names the limit and the path, and the guide says how to trim.
4. **"The review took minutes on a small file."** A kept file of one-letter lines was rewritten and git's comparison grew with the square of its length. Root cause: a limit chosen from reading speed. **Severity:** medium. **Plausibility:** low. Mitigation: the limit was chosen from the slowest comparison found (research doc, "The limit").
