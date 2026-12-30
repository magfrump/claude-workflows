# Owner Questions Guide

The full rules for entries in `docs/working/questions.md` and `docs/working/watching.md`. Read this before writing, answering or closing an entry. The "Gloss every reference" rule stays in the global instructions, because it also covers text outside these files. Everything below the line was moved from there on 2026-12-25. Later edits aside, it is unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag.

---

During any autonomous or long-running work — /away mode, Ralph loops, `/loop` runs, overnight sessions — questions for the user that don't justify stopping must not evaporate. Maintain a running questions doc at `docs/working/questions.md`, with answered entries in `docs/working/questions-archive.md`. It holds only what is blocked on the user: agent work goes on the roadmap (`docs/roadmap.md`), and watches go in `docs/working/watching.md` (see "Route, don't rank").

**Every entry has a stable ID and a name**, so the user can answer with `Q-014: [2]` and never restate the question, and so two entries are never confused while reading. Get the next ID from `~/.claude/scripts/questions.sh next-id`; the grammar is:

```text
### Q-NNN · <short-slug>
**Needs:** <route> · **Opened:** YYYY-MM-DD · **Status:** OPEN

<the question in one line>

- **Why it's yours:** <what only the user can decide — omit if obvious>
- **Read:** <links to the docs, findings or code that bear on it>

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] <name>** | <what changes> | <their cost, in their time> | <the consequence they eat> |
| **[2] <name>** | ... | ... | ... |

- **Blocks:** <what is waiting on this — omit if nothing is>
- **Interim:** <what was chosen in the meantime, and why nothing is burning>
- **If the answer differs:** <what gets redone>
```

**The options table is the format, not a suggestion** — confirmed 2026-09-17
(Q-020 in the claude-workflows repo). Prose options make the user re-derive a comparison you have already done;
the four columns force the two things an ask usually omits — *what it costs
them* and *what they eat if they pick wrong*. Two options earn a table as
readily as four. Omit it only when the question has no option space (a fact
only they can supply), and then the entry is a `you: terminal` paste instead.

A `you: terminal` entry carries **one copy-pasteable block** in place of the
table: the whole command, runnable as-is, with the interim line saying what
holds until it runs. Several terminal entries collect into a single paste,
never asked one at a time.

**Answering costs one line.** The user writes `Q-NNN: <answer>` anywhere — a
reply, a file, a commit — and the ID is the whole handle, so they never restate
the question. Honour that: a bare `[2]` is a complete instruction, and
everything needed to act on it must already be in the entry.

- **Route, don't rank.** `Needs:` is one of the four owner routes: `you: judgment` (taste or authority — the only real attention spend), `you: terminal` (their machine, not their mind — collect these into ONE paste, never ask them separately), `you: walkthrough` (a hands-on walkthrough or playtest only they can do), `you: fyi` (a quick read to acknowledge, answered `seen`; keep it rare). Nothing else goes in the questions doc, and `check` refuses it there: mechanical agent work is a roadmap item, and a watch — `trigger` (a watched condition, not a question yet) or `deferred` (waiting on an event) — is an entry in `docs/working/watching.md`, same grammar, which agents close themselves (`Status: ANSWERED`, moved under its `## Closed`). Rationale and evidence: `docs/working/triage-2026-09-17-backlog.md` §3 in the claude-workflows repo. **Before routing to `you: judgment`, check the item actually needs a human** — most don't, and an unrouted queue consumes the whole attention budget regardless of what is in it.
- **Present the decision space, not just the question.** An ask without its options, its links and its interim choice makes the user reconstruct the context you already have. Enumerate the options so they can answer with a number.
- **A go to build is not an entry where the repo has a priority list.** Once `docs/working/priorities.md` is on the default branch, the owner sorts items there (or says so in session), and a line under `## 1, build` is the go. No `approve-` or `reapprove-` entry is filed, but for a brief that already has one: that one keeps its answers and its questions.
- **One judgment per entry.** If an entry's options split along two independent axes, it is two entries — split it and give each its own ID. In claude-workflows, Q-009 and Q-022 were one entry until the split; neither was answerable until it happened, and both were answered the day it did.
- **Never route a number from an instrument with a known under-counting history** to `you: judgment` without re-validating it first — the ask presumes the number is real (see `Q-017` in the claude-workflows questions archive).
- **Never close an entry by inference when its own closure criterion names an observation.** "Delete the wrong host once a fetch has been *watched* succeed" is not discharged by a fetch that succeeded against a list holding both hosts. Read the entry's criterion before closing it; if it asks to see something, it stays open until someone has seen it. This is the one misroute that widens exposure instead of wasting a minute (triage §1.3).
- **Append, don't block.** Add the entry and keep working.
- The **interim choice** goes in the entry AND in the commit body (`Confidence`/`Notes` lines), so the question and the provisional decision stay traceable to each other.
- **Maintenance is scripted, not remembered**: `~/.claude/scripts/questions.sh` acts on the `docs/working/` of the repo you run it from. `init` creates the live, archive and watching files if missing, `index` regenerates the indexes, `archive` moves answered entries out so the live file stays short, `check` validates, and `migrate` moves old `agent`, `trigger` and `deferred` entries out of the questions doc (watches to the watching file, agent work to `docs/working/roadmap-from-questions.md` to fold into the roadmap). Run `index` after editing entries and `check` before committing them. `check` is a gate only in claude-workflows itself (`scripts/health-check.sh`); elsewhere nothing runs it for you except the owner's board, which shows a failure and no warning. It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table, or that the fence reader stopped in or right after, so its table is unchecked.
- **Loop iterations**: reviewing and appending to this doc is part of each iteration's exit checklist — commit it with the iteration so the next iteration (and the user) sees it in `git log`.
- **Surfacing**: when the user returns (switch to /active, or the end-of-run summary), list the open `you: judgment` entries by ID, name and a plain line on what each asks — don't make them go read it. Record answers inline, set `Status: ANSWERED`, run `archive`, and move anything with lasting significance to `docs/decisions/` or `docs/thoughts/`.
- Only questions meeting the stop-and-wait bar in the global instructions' "/away" section interrupt work; everything else accumulates here.
