# Pre-mortem: the memory review finishes on a long change

**Proposal:** `docs/working/plan-2026-12-29-memory-review-large-diff.md`
**Date:** 2026-12-29
**Upstream what-if analysis:** none

The threat model is S1 in `docs/constraints.md`: gates stop honest slips by a loop, and outside parties' text stays in scope. Here the session inside the container is the outside party: it writes the memory files, and an injection can turn it. A hostile loop, branch or commit is out of scope.

## Bypass families

How unreviewed memory could be loaded, or the exit scan skipped, through this function.

| Family | Covered? |
|---|---|
| A change so long that the review ends the launcher, and with it the scan | Yes: the pipe is read to its end; tests on the function and on `main` |
| A harmful line placed past the shown part | Partly, by design of the limit: the owner is told how many bytes were not shown before being asked, and the default answer is discard |
| Any other step made to fail so that the scan is skipped (unreadable folder, broken index, failed move) | Yes: the call in `main` handles every status; a test for each git step and each move, those inside the discard too (not for `mkdir` and `rmdir`, which share the same handler) |
| A step that never ends, so that the scan waits for ever (a FIFO named `.gitattributes`) | Yes for a tree at rest, found by the second review pass: special files are looked for before git runs, and git runs from the store and not from the launcher's current folder, where a session can leave one too; tests. A process that plants one between the check and `git add` can still do it |
| Host-side writes in a folder a running container can change: a folder swapped for a link leads git, or `chmod -R`, to a file outside | Yes, found by the second review pass in this branch's own first version: git works beside the folder and the result is moved in; test, and a probe with a live process. For the `chmod`, narrowed: it is no longer recursive (test), and what is left can only add the owner's own permissions to a file the owner has |
| A step fails and the review goes on to ask about something not shown | Yes: each such step returns before the question, a `head` that cannot write included (found by the third review pass); tests |
| A failed review before a session, and the session starts anyway | Yes: the launch refuses; test |
| A folder git cannot read, left out of the diff without a word | Yes: `find` fails on it, and the tree is discarded |
| An edit git takes for no change (same size, same times), so nothing is shown | Yes, found by the last fact-check: each review starts from a fresh index; test |
| Text that imitates the launcher's own lines ("memory: kept.", or a false notice) | Unchanged: file lines carry a leading `+`, `-` or space (a long line can wrap), and the real notice comes last, right before the question |
| The memory folder changes while the review runs (another session on the same project, or a process left in the container) | Unchanged: a keep stages the tree again, so it can hold more than was shown, and a file can come back after a discard. This was so before and is outside this brief |
| Ctrl-C during the review after a session | Yes: while the change is printed, the review returns and the scan runs; at the question the launcher waits for Enter; while git stages the tree, or `find` checks it, the change is discarded without a question and kept aside, and the scan runs |
| A discard that does not reach the running container, because the mounted folder was moved | Yes, found by the first review pass: the folder is emptied in place; test |
| The ERROR line's advice followed while the container still has the old folder mounted | Yes, found by the same pass: the line names the command that recreates the container |
| A `.gitattributes` with `ident` that hides text when git stages it | Not covered; the same on main. In the research doc, "For the dev cycle" |
| The launcher itself is killed | Not covered; nothing in the function can help |

## Failure narratives

1. **"The owner kept what they never saw."** The change was 210,000 bytes. The notice was computed from what `head` left in the pipe, and that `head` had read past its limit, so nothing seemed left. The owner answered keep, and a planted instruction in the last lines steered the next session. Root cause: a count that depends on how `head` reads. **Severity:** high. **Plausibility:** low. Mitigation: the plan counts the whole text in a separate run (`total` in `memory_review`), and a test checks a one-byte cut.
2. **"The question came with nothing above it."** The call in `main` gained `||`, which turned errexit off inside the review. The diff failed on a full disk, the function went on, and the owner was asked to keep a change that was not shown. Root cause: errexit lost without explicit returns. **Severity:** high. **Plausibility:** medium. Mitigation: `|| return 1` on each diff and on `read-tree`, with a `launch:` test row for each; the rows `count` and `shown` each fail one of the two full diffs alone.
3. **"A new step was added and its failure ignored."** Months later someone added a step to the review and relied on errexit, as the rest of the file does. Root cause: a local rule that differs from the file's. **Severity:** medium. **Plausibility:** medium. Mitigation: the comment above `memory_review` states the rule.
4. **"The launch refused every morning."** The store was corrupt, so the review before each session failed, and the old launcher had said nothing. Root cause: a refusal with no way forward. **Severity:** medium. **Plausibility:** low. Mitigation: the ERROR line in `main` names the folder to move aside.
