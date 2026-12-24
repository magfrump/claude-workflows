# Pre-mortem: the write guard passes this session's scratch files

Subject: `docs/working/plan-2026-12-24-guard-pass-scratch-files.md`. No what-if analysis was run first. Prior art: `docs/working/research-2026-12-23-auto-approve-widening.md`, option G2.

## Bypass families

Threat model, from constraint S1 (`docs/constraints.md`) and the guard's own purpose line: the guard defends against honest slips and against web text that steers an agent, not against a deliberately hostile session. The question for each family: can a Write or Edit now change a file that a later session trusts, with no ask?

| # | Family | Covered? |
|---|---|---|
| 1 | A link in scratch, file or folder, that leads to a skill or memory | Yes: the resolved path must be in the folder |
| 2 | The scratch folder, or a folder above it, is itself a link | Yes below the temp folder or config dir; those two may be links |
| 3 | A second hard link to a policy file | Yes: an existing file must have one name |
| 4 | `..`, a relative path, doubled slashes | Yes: `..` and relative paths ask. Doubled slashes inside a path are folded, then judged as the same path; a leading `//` asks |
| 5 | A linked git worktree checked out in scratch, reached directly or by a link into or out of it | Yes: `.git` is looked for above both spellings |
| 6 | A **full clone** checked out in scratch | **No.** Accepted by the brief; stated in the guard's header. Its changes still pass review before they merge. The same for a checkout with no `.git`, and for a scratch folder that itself lies inside a worktree (through `CLAUDE_CODE_TMPDIR` or the config dir) |
| 7 | Another session's scratchpad, another job's `tmp`, other files under `jobs/` | Yes: the scratchpad carries this session's number, and the job is the one `CLAUDE_JOB_DIR` names. A session started from a job's shell may inherit that job |
| 8 | A folder named to look like scratch | Yes: the folder is worked out, not matched by shape |
| 9 | A hard path (global hooks, settings, `CLAUDE.md`) reached through scratch | Yes: hard is decided first |
| 10 | A later session started in the scratch folder, which would load a planted `CLAUDE.md` or `.claude/settings.json`; or a skill installed as a link into scratch, edited by its scratch path | **No.** The risk the owner accepted in Q-515 [1] |
| 11 | A planted file in scratch that the same session then copies over a real policy file with a shell command | **Partly.** The copy is judged as before, so one that names the policy file still asks. One that does not (`cp -r <scratch>/out/. <repo>/`, or into the config dir) never asked, and now the Write before it does not ask either: one ask becomes none. Main had an equal route (a plain diff, then `git apply`), and the copy gap is the guard's `TODO(N2)` |
| 12 | A link swapped in between the check and the write | **No**, as for every path this guard judges |
| 13 | A worktree added in scratch after the file is written | **No.** The file would have to be written first, into a folder git then refuses to use because it is not empty |
| 14 | `CLAUDE_JOB_DIR` or `CLAUDE_CODE_TMPDIR` set by a project's settings file | Bounded: a job must be directly under the config dir's `jobs/`, and a scratchpad must still carry this session's number. Changing that settings file asks in a marked session, though in `bypassPermissions` mode that ask did not stop it (research, "For the dev cycle") |
| 15 | A session that rewrites its own environment or folders on purpose | Out of scope (S1) |

No family is uncovered beyond what the brief or the owner accepted (6, 10), what the guard never covered (12, and the copy in 11), or what git itself refuses (13).

## Failure stories

1. **The asks came back.** A Claude Code release changed the folder's number. Every scratch write with a policy-like name asked again, and a build sat for 20 minutes. Cause: a copied rule with no owner. It fails safe. The research doc's "For the dev cycle" says what to look for.
2. **A skill edit reached main unseen.** An agent cloned the repository into scratch, not as a worktree, after a web fetch, and edited a skill there with nobody asked. Review caught the wording only in part. Cause: family 6. The guard's header says so, and review still reads the change.
3. **A probe session obeyed a planted file.** A test started Claude Code in a scratch folder where an earlier step had written a `CLAUDE.md` from web text. Cause: family 10. Only this repository's own probes start sessions there.
4. **A hook error passed a write.** A folder could not be read, the check raised, and the hook ended without an answer. Prevented: every error in the check means "ask", and the guard's own handler denies anything uncaught.
