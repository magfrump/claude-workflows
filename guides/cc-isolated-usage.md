# cc-isolated — usage guide

Last verified: 2026-10-20
Relevant paths: `devcontainer-config/cc-isolated.sh`, `devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/cc-gitdir.sh`, `devcontainer-config/cc-push.sh`, `test/cc-push.bats`, `devcontainer-config/cc-verify.sh`, `devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, `devcontainer-config/egress/`, `devcontainer-config/Dockerfile`, `test/cc-isolated-functions.bats`, `hooks/live-verify-gate.sh`, `scripts/paper-queue.sh`, `test/paper-queue.bats`

`cc-isolated` launches an isolated Claude Code session inside a devcontainer for
**any** git repo on this host, from one central host-side config (decision 016).
This is the day-to-day command reference. For the security model, one-time host
setup, and boundary-verification procedure, see
[`devcontainer-setup.md`](devcontainer-setup.md) — this guide assumes that setup
is already done.

> **Always run from the HOST** (your normal WSL terminal), never from inside a
> session. Claude Code blocks AF_UNIX sockets for its whole process tree, so
> `docker`/`devcontainer` cannot work from within a session by design.

## Command reference

A table rather than a code block with `# …` notes, so a copied command carries
no note (see the paragraph after it).

| Command | What it does |
|---|---|
| `cc-isolated` | session for the git repo containing `$PWD` |
| `cc-isolated ~/code/other-project` | session for an explicit repo |
| `cc-isolated --list` | blessed config hash + verified-live status, host-tool state, registered projects |
| `cc-isolated --register ~/code/api --profile python` | widen egress, then re-bless |
| `cc-isolated --bless` | re-bless the installed config after YOU reviewed it |
| `cc-isolated --probe-only [REPO]` | RECREATE REPO's container from the blessed config, run the self-probe and the mod check, record the config verified live on a pass |
| `cc-isolated --trust-config DIGEST [REPO]` | load REPO's own Claude Code settings from the next launch (see [Project settings](#project-settings-the-first-open-check)) |
| `cc-isolated --help` | usage header, exit status included |
| `cc-push --remote <url> [REPO]` | push a session's commits via a host-only clone; first time. `--remote` is sticky: stored in the clone, reused |
| `cc-push [REPO]` | later pushes (REPO defaults to the checkout holding `$PWD`) |
| `cc-push --branch NAME [REPO]` | a branch other than the one HEAD names |
| `cc-push --yes [REPO]` | no [y/N] prompt (the preview still prints) |
| `cc-push --clone DIR [REPO]` | a host-only clone other than the default |
| `cc-push --allow-running [REPO]` | go on although the session's container runs (warns) |
| `cc-push --help` | usage header, exit codes included |
| `cc-verify --check FILE REPO BRANCH` | live-verify BRANCH's config without installing it (below) |
| `cc-verify --clean` | remove what an interrupted `cc-verify` run left |

`cc-push` takes one checkout (`cc-push A B` and `cc-push A -- B` are usage
errors), and `cc-isolated` one workspace, under the same rule. Before `--`,
`cc-isolated` also refuses a word starting with `#`, a `--profile` value
starting with `#` or `-`, and a `--trust-config` value that is not the 64-hex
digest a launch printed. Copy the command, not a `# …` note after it or a `#`
line above it: unless `setopt interactive_comments` is on, interactive zsh passes
the note as arguments and tries to run a `#` line as a command. The launcher used
to take the note's last word as the workspace; now a `cc-isolated` line that
carries a note exits 2 and names the offending value (after `--help` it prints
the usage instead). A directory whose name starts with `#` is `./#name` or
`-- '#name'`. Both tools follow `install.sh`'s exit-status convention (decision
log #58): 1 for an error, or for a prompt you declined; 2 for bad usage.

The target is always resolved to a **git toplevel**; pointing it at a non-repo
directory is a hard error (it refuses rather than guessing another repo).

### Verify a branch without installing it: cc-verify

`cc-verify --check FILE REPO BRANCH` stages the merge of `main` and BRANCH (from
REPO's objects, never its working tree; REPO is a path to a git repo, or a URL or `host:path`
git can clone, and a relative path is resolved before the run starts), runs your installed `cc-isolated` on that
stage and a scratch clone named `VERIFY-<tree8>` under `~/cc-verify`, runs FILE in
the container, and removes what it created at exit (an image that existed
before the run is kept); nothing is installed and other
sessions keep running. It refuses a staged `devcontainer.json` that reaches the host
differently from your installed one, shows the `devcontainer.json` and `Dockerfile`
diffs, and asks y/N (it lists other changed items, such as a seccomp profile, but
does not judge their content: diff those yourself before the y). A pass prints the `Live-verified:` trailer for the merge. Add
`~/cc-verify` to your agents' sandbox `denyWrite` first. `cc-verify --help` has the
rest; what the first host run must show is in
`docs/working/research-2026-10-20-cc-verify-host-tool.md` §6.

## What a launch does, in order

1. Resolve the target argument (or `$PWD`) to its git toplevel.
2. Read the project's egress profile **from host-side registration only** — never
   from the repo.
3. Check the installed config against the blessed trust manifest (refuses if
   anything host-side rewrote the boundary), and derive the **blessed config hash**
   from it. Before the note below, the **first-open check** reads the checkout's
   Claude Code configuration and decides whether the session loads it (see
   [Project settings](#project-settings-the-first-open-check)). If no live probe
   has recorded the hash yet, say so: this launch is the verification.
4. `devcontainer up --override-config … --id-label cc-project=<id>` — bind-mounts
   the repo at `/workspace`. First run builds the image (~minutes). The hash is a
   build arg, baked to `/etc/cc-config-hash`.
5. If the running container's baked hash is not the blessed one (you re-blessed
   since it was built), recreate it with `--remove-existing-container`. `devcontainer
   up` alone never rebuilds.
6. Run the **boundary self-probe**, then the **mod check** (see below for both). Passing
   both writes the hash to `verified-live.sha256` next to the manifest.
7. `devcontainer exec … claude`, between two runs of the
   [memory review](#the-memory-review). Before step 4 the launcher snapshots what
   host git reads to decide what to run (hooks, configs, attributes, submodule
   and embedded git dirs, local remotes, rebase todo lists); when claude exits
   it compares, and exits **3** naming anything the session added, removed or
   changed. A linked worktree added or removed in git's own layout (an agent
   worktree left behind) is not a finding: one `note:` line, and the exit
   status is claude's. It exits 4 when the exit scan cannot list or read any of it, and
   refuses to launch (exit 1) when the baseline snapshot cannot be taken — also
   when `.git` is already not a git directory git accepts, or the checkout root
   already looks like one, so a plant from an earlier session cannot become the
   baseline. The scan is a tripwire, not a guarantee: push with `cc-push`
   either way (see [Pushing: cc-push](#pushing-cc-push)).

**Exit status.** 0 on success; 1 an error (a refused launch included); 2 bad
usage; 3 the exit scan found a change (a note about standard worktrees is not
one); 4 the exit scan could not finish. Two
things to know when a script reads it. After a clean scan the launcher passes
**claude's own exit status** through, so a 1, 2, 3 or 4 can come from claude
rather than the launcher; a 3 or 4 from the scan replaces claude's status. And a
checkout whose `.git` cannot be read exits **1 at launch** (the baseline was
never taken and no session ran) but **4 at exit** (the session ran; its result
is unknown).

Target repos get **zero** new files — nothing is committed into them.

### The memory review

Claude saves notes for its later sessions ("auto memory"). A session can write
anything there, and the next one loads it, so the launcher shows you what changed
and asks before it counts as yours. It runs twice: before Claude starts, for
whatever is still unreviewed, and when Claude exits, before the exit scan. When
nothing changed it prints nothing.

| You answer | What happens |
|---|---|
| `k`, `K` or `keep` | what the review covered becomes the last kept state, a commit in a git store on the host |
| anything else, `y` and Enter included | discard: the memory goes back to the last kept state, and the changed copy is moved aside |
| nothing, because there is no terminal | before a session: discard. After one: the change stays, and the next launch reviews it |

Everything is in `~/.local/state/claude-devcontainer/memory/<project-id>/` (under
`$XDG_STATE_HOME` if you set it, or in `$CC_MEMORY_ROOT/<project-id>/`; the id is on
the launch's `Project:` line): the notes in `tree/`, the host's git store in `git/`, and each discarded copy in
`discarded/<time>.<number>/`. A discard prints the path of its copy. Nothing deletes
those copies; remove them when you like.

**When the review is cut or refused:**

- *"this change is too long to show in full"*: only the first 200,000 bytes were
  printed, and the line says how many were not. A keep takes the unseen part too.
  Read the files in `tree/` in an editor before you answer (not with `cat`: a
  note can hold terminal codes), or discard.
- *"the tree is over 500000 bytes or 5000 files and folders"*: the notes together are too
  big to review, or, if they are plainly small, `find` or `awk` failed on the host.
  They are discarded without a question and moved aside. To save some of them, copy
  those from `discarded/` into `tree/` between sessions; the next launch shows them
  as a change. If the last *kept* state is itself too big, this line comes back at
  every launch: delete files and folders in `tree/` until it is under the limit,
  launch, and answer `k`.
- *"the tree holds a symlink, special file, .git or unlistable folder"*: the review
  cannot show what is behind these (`.git` counts in any letter case), so the notes
  are discarded in the same way.
- *"could not stage the tree"* or *"commit failed"*: git could not read or save the
  notes, warned about them, or needed over 30 seconds to read them (an unreadable
  file, a path too long, an odd `.gitattributes`, a full disk), or you pressed Ctrl-C
  meanwhile after a session. They are discarded in the same way. *"commit failed"*
  comes after you answered `k`: the notes were not kept.
- *"review did not finish"*: a step failed. Before a session, Claude is not started:
  launch again first. If the line comes back, the message gives the commands that
  start again with an empty memory. After a session the exit scan still runs, and the
  next launch reviews what is then in the folder. If *"the discard did not finish"*
  stands above it, what was already moved is at the path that line prints, and the
  next review can show kept notes as deleted: answer `d` to get them back.

**What it cannot promise.** The container is running during the review. A process
left in it, or a second session on the same project, can write to `tree/` after you
answered. A keep never commits such a change, and the next review shows it, but a
session that starts in between can load it. The name of an empty folder is not
shown, since git keeps only files. The review also shows you text; it does
not judge it. A note that reads as harmless can still steer a later session, so
discard what you would not have written.

## Egress profiles (the registrable "languages")

Egress is default-deny. Every project gets `base` (Anthropic API/OAuth, npm,
GitHub IP ranges). Language toolchains are granted per project, **host-side only**:

| Profile | Opens | Auto-suggested from repo contents |
|---------|-------|-----------------------------------|
| `base`  | Claude Code's documented hosts (`api.anthropic.com`, `claude.ai`, `claude.com`, `platform.claude.com`, `downloads.claude.ai`, `mcp-proxy.anthropic.com`, `code.claude.com`; `console.anthropic.com` kept pending one verified login without it; the zone `.frame.claudeusercontent.com` for Artifact reads), `registry.npmjs.org`, GitHub ranges | always applied |
| `python`| `pypi.org`, `files.pythonhosted.org` | `pyproject.toml` · `requirements.txt` · `setup.py` |
| `rust`  | `crates.io`, `index.crates.io`, `static.crates.io` | `Cargo.toml` |
| `lean`  | Lean release hosts, mathlib olean cache | `lean-toolchain` · `lakefile.toml` · `lakefile.lean` |
| `android`| Google Maven (`dl.google.com`, `maven.google.com`), Maven Central, `services.gradle.org`, `plugins.gradle.org`, `plugins-artifacts.gradle.org` | `gradlew` · `build.gradle[.kts]` · `settings.gradle[.kts]` |
| `dotnet` | `api.nuget.org` | `ProjectSettings/ProjectVersion.txt` · `Packages/manifest.json` · top-level `*.sln` / `*.csproj` |
| `llm`   | `openrouter.ai` | never — deliberate opt-in |
| `scholar`| Literature APIs (OpenAlex, Crossref, Semantic Scholar, Unpaywall) and open-access full-text hosts (arXiv, PMC / Europe PMC, bioRxiv/medRxiv, OpenReview) | never — deliberate opt-in |
| `claude-config` | `json.schemastore.org` (+ `www.schemastore.org`, in case it redirects there) for the settings.json `$schema`; `docs.anthropic.com`, `docs.claude.com` (legacy docs hosts whose links redirect to `code.claude.com`) | never — deliberate opt-in |
| `vscode`| VS Code marketplace hosts | never (IDE-attach is unsupported) |

Profiles compose — but `--profile` **sets** the whole grant, it does not add to it:

```bash
cc-isolated --register ~/code/tool --profile rust,lean
```

Re-registering with `--profile lean` alone would leave that project with `lean` and
drop `rust`. That is deliberate (a grant you can only widen is not a grant), so name
every profile the project needs on every `--register`. `cc-isolated --list` shows the
current grant per project, and `--register` prints the transition
(`base,rust -> base,lean`) plus an explicit note for anything it drops.

A name must match the base name of a file in the installed `egress/` directory exactly
(`python` for `egress/python.txt`; the names are the table's first column). A path such as
`../egress/python`, a different case, a glob, a space, an empty item (`python,` or
`,python`) and a symlinked profile file are all refused before anything is written, and the
error lists the available names. `--register` with no `--profile` (or `--profile ''`) is
refused rather than recorded as an empty grant. To narrow a project back to base egress
only, register `--profile base`.

Two rules that are load-bearing for the security model:

- **The repo never chooses its own egress.** `cc-isolated` will *suggest* a profile
  from what it sees (`pyproject.toml` → `python`) but never applies it. Letting an
  untrusted workspace grant itself network access would defeat the isolation.
- **`llm` is never in `base` and never suggested.** An LLM API is a general-purpose
  outbound channel — anything the agent can put in a prompt leaves the boundary.
  Grant it deliberately or not at all.

Registering re-blesses the manifest (a project's egress *is* boundary config), which
changes the blessed hash, so the next launch of **every** project recreates its
container from the new config (step 5 above) and re-verifies it.

### What is NOT covered

There is no profile — and no image toolchain — for non-Android JVM, Go, Ruby, etc.
Supporting a new ecosystem is a real change, not a config toggle: it needs a new
`egress/<name>.txt`, toolchain layers in the central `Dockerfile`, and a detection
clause in `suggest_profiles()` (see decision log #18/#19 for the uv and Android
precedents). The current registrable language toolchains are **Python, Rust, Lean,
Android, and .NET**.

### Why `WebSearch` works everywhere and `WebFetch` almost nowhere

This surprises people, and it is not a policy choice — it falls out of *where each
tool's HTTP request originates*:

- **`WebSearch` is executed server-side.** The only socket the container opens is to
  `api.anthropic.com`, which `base` admits for every project. So search works in
  every project, including base-only ones, and no amount of egress tightening will
  break it.
- **`WebFetch` fetches from the container.** It is an ordinary outbound request to
  the URL you name, so it is subject to the allowlist and the SNI proxy exactly like
  `curl`. It works for `code.claude.com` (listed in `base`, which is why the docs are
  readable) and for whatever a granted profile adds — and fails for everything else.
  Redirects are the sharp edge: a fetch of an admitted host that 302s to a
  non-admitted one fails at the second hop.

The practical rule inside the boundary: **search freely, fetch only what your profile
lists**, and treat a `WebFetch` failure as "not in my allowlist", not as "the site is
down". `curl` and `pdftotext` are the better tools for admitted hosts anyway, since
they give you the bytes rather than a summary.

**This is orthogonal to web taint.** `hooks/web-taint-mark.py` marks a session that
has ingested web content (via either tool) so `guard-trusted-writes.py` can gate
writes to trusted-policy files afterwards. Each fetch that sets the taint is shown
as a `⚠ web taint:` message naming the tool and URL (or search query), and is
logged one JSON line per fetch in the session's marker,
`${CC_WEB_TAINT_DIR:-/tmp/cc-web-taint}/<session_id>`; the guard's review prompt
lists the last five and points at that file for the rest. The main thread is asked;
a subagent's Bash command is refused instead, with a message that says how to go on,
since a background agent's prompt can wait unseen; its Edit or Write still asks. In
`bypassPermissions` mode, or one the guard does not know or is not told, the main thread
and subagents are both refused instead of asked, because a question can be lost there. Neither
is asked about an Edit or Write in the session's own scratch folders, unless the file
is in a git worktree checked out there (conditions: the guard's header, "Scratch").
The taint check is a *content-provenance* control
inside the session; the egress allowlist is a *reachability* control at the network
boundary. They compose but neither implements the other — taint does not widen or
narrow what is reachable, and the allowlist does not care what a response says.
Granting `scholar` therefore means: the container can reach those hosts, and any
session that reads a paper is thereafter taint-marked like any other web read.

## First session per project

Run `claude` login once inside the container. Credentials persist in
that project's **own** named volume (`cc-<project-id>-claude-config`, mounted at
`/home/node/.claude`) and survive rebuilds. Each project gets its own volume, so
a compromised session in one project cannot read another's credentials.

Git push auth: the container gets no host SSH keys by design, and no GitHub
token unless you export one — see
[Working with collaborators](#working-with-collaborators-github-credentials).
Commit inside the container; push from the host with `cc-push` (next section).

## Project settings: the first-open check

A repository's own `.claude/settings.json`, `.claude/settings.local.json` and
`.mcp.json` hold commands (hooks, helper commands, a status line, MCP servers) that
Claude Code runs as you from the first session. So, until you acknowledge what a checkout holds, the launcher starts
`claude --setting-sources user`: your harness's user-level hooks, deny rules,
skills and `~/.claude/CLAUDE.md` load; the project's settings files, `.mcp.json`
servers, skills, subagents, `.claude/rules/` **and its `CLAUDE.md`** do not
(probed on Claude Code 2.1.336; every subagent the session starts inherits it).
A headless `claude -p` started inside the session gets no flag of its own. The
harness's two keep project settings out by other means: `scripts/lite-review.py`
runs in an empty temp directory, and `test/skills/generate-reports.bash` runs in a
temp copy of its fixture with `--restricted --safe-mode`.

**When settings are on without asking.** A checkout with no `.claude/` settings,
skills, subagents, commands or workflows, no link under a `.claude/` and no
`.mcp.json` at any depth (in any letter case; the check's code is the full list):
there is nothing to run, so its `CLAUDE.md`, `.claude/CLAUDE.md` and
`.claude/rules/` load as before, with no screen. A checkout nested under
`.claude/worktrees/` counts its configuration (any `.claude/` or `.mcp.json` in it,
and a linked instruction file) like any checkout; links, non-ASCII names and
instruction or advisory files elsewhere in it (installed packages, say) do not.
Instruction files and their `@` imports are not gated (the screen lists them when
one prints), except one that is a link, one in a skill, subagent, command or
workflow tree, or one under a `.claude/` other than its `rules/` and `CLAUDE.md`
(outside a nested checkout's other files): those count as configuration and are
digested, and a link leaving the checkout cannot be acknowledged.

**What a launch prints otherwise.** Before `devcontainer up`, on the host, the
check (`cc-first-open.sh`, a hash-checked host tool) reads the checkout with plain
file reads, `find` and `jq` (it runs no git and no project code, and reads no
file's contents outside the checkout) and prints, grouped
by when each thing acts: what runs as a command once you acknowledge (each command
with the in-checkout script it resolves to), what cannot be acknowledged, what is
fetched from outside and not inspected (plugins, marketplaces, remote MCP
servers), the instruction files, the install/build/test files at the root
(advisory), `.devcontainer/` (unused), `.vscode/tasks.json` and `.envrc` (act on
the host), `-diff`/`binary` attributes, submodule and LFS URLs, every settings
file in full (up to 200 lines each), then a digest and, when nothing in it is unacknowledgeable, the command to acknowledge it. Every string from
the checkout is escaped to one line. The session still starts, narrowed.

**Acknowledging.** After reading the screen, run the command it printed, which has
this shape (the 64-hex digest it showed, then the checkout):

```text
cc-isolated --trust-config <digest> <repo>
```

It re-reads the checkout and records the digest only if it still matches (so a
change between reading and acknowledging is never recorded as seen), in
`~/.config/claude-devcontainer/projects/<project-id>.first-open`, outside every
bind mount. The digest covers path, resolved path, executable bit and content of
everything the check counts (every settings file, `.mcp.json`, skill, subagent,
command and workflow file, link or other counted name under a `.claude/`, linked
instruction file) and of every in-checkout script a command names. A counted path it refuses (another
spelling, a device, a link leaving the checkout) has no record, and keeps the digest unacknowledgeable.

**What cannot be acknowledged** (settings stay off, and the screen says why): a
command that is not an in-checkout file or `bash`/`sh`/`node`/`python3`/`python`
running one (`npx`, `uvx`, `python3 -m`, a URL, `sh -c`, a variable other than
`$CLAUDE_PROJECT_DIR`, a pipe); a hook, helper or status-line script not anchored
at `"$CLAUDE_PROJECT_DIR"/` (or `/workspace/`), since Claude Code runs it from the
session's current directory; a hook type other than `command`; a settings key the
check does not model; a front-matter `hooks:`/`mcpServers:` key in a skill or
subagent (plain, quoted or tagged), or any front-matter line holding a backslash or
an explicit-key, alias, anchor or directive mark (`?`, `*`, `&`, `%`) where a key
starts; a device, FIFO or socket where a file is expected; an `@` in a command, or a `$` in
an MCP server's command or arguments (Claude Code expands those); a command
that starts with an assignment; a project `env` entry off its short reviewed list (`PATH`,
`NODE_OPTIONS`, `LD_PRELOAD`, `PYTHONPATH`, `GIT_CONFIG_*` and the like would
change what a command resolves to); a link leaving the checkout, an
instruction file or rule included; a configuration name in another letter case
or spelling (`.MCP.json`, `.Claude/skills/`), or a non-ASCII name where one stands.

**What turns settings off again.** Any change to what the digest covers (a pull,
a branch switch, an edit) at the next launch; anything the check cannot read or
model (no `jq` on the host, an unparseable file, a settings file or `.mcp.json` over 1 MiB, an unreadable path, more than
5,000 matching files, deeper than 40 levels, either walk over 60 s or failing, or
reading the matched files over another 60 s, or any one of them over 64 MiB). To withdraw an
acknowledgement yourself, delete the `.first-open` file the acknowledging command
named.

**Residual risks.** Code that installs, tests and reviews run (listed only as
advisory; the container bounds it). Instruction text, once settings are on.
An acknowledged repository: a branch switch or fetch inside a running container
loads the new settings until the next launch, and code an acknowledged script
imports, sources or reads is not in the digest. A hook planted in the
per-project user-level `~/.claude/settings.json` by code that did run: the flag
keeps loading user settings. A `claude` started by hand in a second `devcontainer
exec` shell does not carry the flag. A link to a directory outside every `.claude/` (in a nested checkout,
outside its `.claude/` directories) is not followed, so what lies behind it is not walked. Plugin content is never
inspected, and host-side routes (opening the checkout in an editor) are listed
only.

## Pushing: cc-push

**Why not `git push` in the checkout.** The container writes the checkout,
`.git` included, through the bind mount. Host git run *in* the checkout — a
plain `git push`, even `git status` — runs whatever the session left there, as
you and with your keys: hooks, `core.fsmonitor`, filter drivers,
`remote.*.receivepack`, a remote repointed at a repo with its own hooks, an
`exec` line in an interrupted rebase's todo list. And some routes need no
`.git` change at all: a hook that was already there when you launched and runs
a tracked file (husky's `core.hooksPath=.husky/_`, the pre-commit framework,
`exec ./scripts/check.sh`) runs whatever the session wrote into that file.
`git -c core.hooksPath=/dev/null -c core.fsmonitor=false push` is **not** a
safe alternative: it still runs a planted `remote.*.receivepack`, pushes to a
repointed `remote.*.url`/`pushurl` (whose hooks then run), and uses planted
credential helpers and `core.sshCommand`, including ones in included config
files. (It runs no clean/smudge filter: a push refreshes no index.)

**What `cc-push` does.** It keeps a separate, bare clone that only the host
writes (default `$XDG_DATA_HOME/cc-isolated/clones/<repo>-<id>`, which is
`~/.local/share/cc-isolated/clones/<repo>-<id>` when `XDG_DATA_HOME` is unset;
override with `--clone` or `CC_PUSH_CLONES_DIR`), and runs no git command in the
checkout — its one contact with it is the fetch in step 1:

```bash
docker stop <container>
# first time: names the real remote
cc-push --remote git@github.com:me/app.git ~/code/app
cc-push ~/code/app
cc-push --branch feat/x ~/code/app
```

`docker stop <container>` comes first: it stops the session's container.
`cc-push ~/code/app` is for afterwards (or from inside it: `cc-push` alone, on
the host, takes the checkout holding `$PWD`), and `--branch` is for a branch
other than HEAD's.

`--remote` is **sticky**: it is stored in the clone, every later `cc-push` of
that checkout uses it, and giving it again replaces it for all later runs (the
preview always prints the remote it will push to).

1. Resolves the branch (`--branch`, or the one the checkout's `HEAD` names,
   via `git ls-remote --symref`) and `git fetch`es **that branch only** from
   the checkout into the clone (`refs/cc/heads/<branch>`): other branches the
   session made are never copied to host disk. For a local path git starts
   upload-pack in the checkout's `.git`, which **reads** there — its refs,
   objects and config (and your global config) — but runs no hook, fsmonitor
   or filter; nothing is checked out, no submodule is fetched.
2. `git fetch origin` — the real remote, as configured **in the clone** by
   `--remote`. Remotes are never read from the checkout.
3. Prints the commits the push adds, and a diff stat when origin already has
   the branch (no external diff or textconv, no signature check; every string
   from the checkout — branch name, commit text, git's and the remote's
   messages — with anything outside printable ASCII shown as `?`, so C1
   controls and bidi overrides too), and asks `[y/N]` unless `--yes`.
4. `git push origin refs/cc/heads/<branch>:refs/heads/<branch>` from the clone.
   It never forces; a rewritten branch is refused by the remote as usual.

Exit codes: 0 pushed (or nothing to push); 1 an error (a refused checkout,
container or git version, a failed fetch, a rejected push, an interruption —
git's own status is never passed through) or declined at the prompt (`n`, or
Ctrl-C); 2 bad usage. One exception comes first: when the installed `cc-push.sh` or
the `cc-gitdir.sh` beside it differs from the bless (`host-tools.sha256`, decision
log row 71), cc-push prints `ERROR: cc-push refuses to run:` and exits 1 before
parsing anything, so `--help` exits 1 too and prints no usage.

No hook runs on the push, so **git-lfs's `pre-push` upload does not run
either**: `cc-push` does not upload LFS objects. Push those from a normal clone
once you trust the content.

**What it refuses first.** A **git older than the fixed releases** of the May
2024 git security update (2.39.4, 2.40.2, 2.41.1, 2.42.2, 2.43.4, 2.44.1,
2.45.1, or 2.46 and later — this list is from git's release notes as recalled,
not re-checked offline): that update hardened what a local clone or fetch
trusts in the repository it reads. And a **running `cc-isolated` container for
the checkout** (`docker ps`, label `cc-project=<id>`): while it runs, a process
the session left behind can change `.git` between `cc-push`'s checks and its
fetch. Stop it with `docker stop`. When `docker` is missing or does not answer,
`cc-push` cannot tell, and refuses too. `--allow-running` goes on in both cases,
with a warning; use it only when you know the container is idle.

**What it refuses in the checkout.** upload-pack's reads are not confined to the checkout: a
`.git` that is a `gitdir:` file or a symlink, a `commondir`, an
`objects/info/alternates` (or `http-alternates`) file, or a symlink inside
`.git` can point it at any repository on this machine that you can read, and
`cc-push` would then offer that repository's history for push; an `[include]`
naming a FIFO, or a FIFO in `.git`, blocks it forever. So before fetching,
`cc-push` checks the checkout with plain file tests (no git) and refuses, with
the reason, a `.git` that is not a real directory, or that holds a
`commondir`, alternates, a symlink outside `hooks/`, a FIFO, socket or device,
or an `[include]`/`[includeIf]` section in `config` or `config.worktree`. The
one `commondir` it accepts is a regular file holding exactly `.` (or `.` and a
newline): git reads that as `.git` itself, as if the file were absent, and a
host tool keeps writing one into the main checkout (Q-093). It
also refuses a `.git` that git itself would not accept as a git directory (a
HEAD that is not `ref: refs/…`, a commit id or a link into `refs/`, or no
searchable `objects/` and `refs/`), and a checkout root that looks like a
repository (a `HEAD` next to `objects/`, or a `commondir` file): with `.git`
invalid, git falls back to reading the root as a bare repository, which the
session can plant (`cc-gitdir.sh`). It then fetches from `<checkout>/.git` by
name with `git-upload-pack --strict`, which uses exactly that directory or
fails. Run it on the main checkout the session was launched on. It also
refuses a **partial clone** (`remote.*.promisor` or `extensions.partialClone`
in `.git`'s config, read as text): upload-pack there cannot send the objects the
clone never downloaded, and `cc-push` will not let it fetch them, so the fetch
could only fail. Launch sessions on a full clone. What remains is upload-pack
reading the checkout's own refs, objects and (include-free) config.

Every git command it runs passes `core.hooksPath=/dev/null` and
`core.fsmonitor=false`. `test/cc-push.bats` plants every hook `githooks(5)`
lists, fsmonitor, clean/smudge/process filters, receive-pack and upload-pack
commands, `uploadpack.packObjectsHook`, `core.alternateRefsCommand`,
`core.sshCommand`, `core.gitProxy`, a credential helper, a legacy remotes file
and a repointed `origin` in the checkout, and asserts that a `cc-push` fires
none of them and pushes the fetched commit (git 2.39); it also covers each
refusal above.

**Keep the clone hook-free.** It holds content the container wrote. It is bare,
so nothing is checked out and no `npm install` installs husky into it. If you
ever check out a working tree from it and run husky, pre-commit or lefthook
there, the fetched files run on your next commit. Do your own host-side work in
a normal clone of the real remote after the push, like any collaborator's
commits — and read what you pull before you run it.

### The exit scan is a tripwire (Q-069 [3], Q-076)

`cc-isolated` also snapshots, before the session, what host git reads to decide
what to run, compares when claude exits, and exits **3** naming anything added,
removed or changed (4 when it cannot read something; it refuses to launch, exit
1, when it cannot take the baseline or `.git` is already invalid). A clean scan
passes claude's own exit status through (see "Exit status" above). It hashes files (content, mode, symlink target)
rather than checking a list of keys, so any change is a finding, even
`user.name`. It records, for every git dir it reaches — the checkout's git and
common dir, git dirs nested at `modules/**` and `worktrees/*`, every embedded
`.git` in the working tree, every common dir a `commondir` file names, every
local-path remote — `config`, `config.worktree`, `commondir`,
`info/attributes`, the hooks dir and each hook (except `*.sample`), legacy
`remotes/*` and `branches/*` files, in-progress `rebase-merge/`,
`rebase-apply/` and `sequencer/` state, and every symlink. It follows what those
configs name: `core.hooksPath` dirs, include and `includeIf` targets,
`core.attributesFile`, and local-path remotes inside the checkout
(`remote.*.url`/`pushurl`, `remote.pushDefault`, `branch.*.remote`/`pushRemote`,
`url.<base>.insteadOf`, `file://localhost/`, relative paths such as `sub/a:b`,
resolved in the working tree of the repo whose config names them). A relative
`core.hooksPath` in a repo's config (husky's `.husky/_`), set there or in a
file it includes, is walked in every
working tree that uses that config: the repo's own and each linked worktree or
other `.git` entry in the checkout (an agent worktree runs
`<worktree>/.husky/_`), and in every git dir it reaches, where receive hooks
run for a push into that repo (`git push .` runs `.git/.husky/_/pre-receive`).
A relative remote URL, remote name or legacy URL in a repo's config is likewise
walked as resolved in each of those working trees (`../up.git` from an agent
worktree is `.claude/worktrees/up.git`, inside the checkout), and in an
embedded repo made with `--separate-git-dir`, in its working tree. Every remote
URL it meets, local or not (legacy files' included, `insteadOf` bases not), and
each `remote.*.url`/`pushurl` in your own config, is also rewritten by every `url.<base>.insteadOf` and `pushInsteadOf`
rule whose value it starts with — from any config the scan reads, your own
global and system config included — and the rewritten URL is walked the same
way: git uses only the longest matching rule, the scan walks every match.
Your own global and system config is read with its includes evaluated for each
git dir (`includeIf "gitdir:…"` and `gitdir/i:` matched against the physical
path and against the path you launched on, symlinks kept, as git matches both;
`onbranch:` and `hasconfig:` taken as matching), so a relative
`core.hooksPath` or `core.attributesFile` there is walked in the top-level
working tree and in every embedded repo or linked worktree (a relative
`core.hooksPath` also in each one's git dir, for receive hooks). Those, your `insteadOf` rules and your
remote URLs are the only entries of your own config it follows; none is recorded. It also records whether git would
accept the checkout's git dir (and the kind of its `HEAD` — a branch, a commit
id or a link — not which branch, so switching branches is not a finding) and
whether the checkout root looks like a repository; a change in either is a
finding, and a git dir git would not accept at exit is a finding even if it was
so at launch (git would fall back to reading the root). It runs nothing from the checkout
(plain file reads, `git config --file … --no-includes` from `/`, and host tools:
`find` without following symlinks, `stat`, `readlink`, `realpath`,
`sha256sum`, `cat`, `tr`, `sort`, `awk`, `sed`, `grep`, `cut`, `mktemp`, `dirname`,
`rm`), and every name, value and error it prints is reduced to printable ASCII,
line breaks included (`find`'s and `git config`'s own error text is kept, as
one such line). A file
it would hash that is over 64 MiB (a sparse file counts at its apparent size),
or more than 1 GiB to hash in all, fails the scan (exit 4: treat the checkout as
unsafe) rather than stalling it; so does a `.git` file or `commondir` over 64 MiB,
before its first line is read, and so do a remote URL (or its working tree) or
`insteadOf` rule over 4,096 bytes, more than 100,000 URL-and-rule comparisons, or more than 2,000
rewritten URLs to walk (one per URL-and-rule match). (At launch any of these
refuses the launch instead, exit 1.)

**Linked worktrees left behind (Q-094).** When the only differences are
worktrees added (`git worktree add`, as agent worktrees are) or removed
(`git worktree remove`: git dir and `.git` file both gone) in the exact layout
git writes, the scan prints one `note: exit scan: only linked worktrees
in git's standard layout changed (added: agent-x) …` line (or `removed: …`,
or `added: …; removed: …`) instead of the warning and returns claude's status. A linked worktree takes its config, hooks
and `info/attributes` from the checkout's own `.git`, never from its private
dir (tested on git 2.39.5), except `config.worktree`, which refuses the note.
For a removal, "exact" means the private dir is gone and the removed records
are the ones git's layout makes (the `.git` file named that dir), nothing is at
the old `.git` path, and the old working-tree directory is gone or does not look
like a git dir (no `HEAD` next to `objects/`, no `commondir` file). A
working-tree path with a tab or other byte that bash's `%q` quotes as `$'…'`
is a note when added but warns when removed; one with a newline warns either
way. For an added
worktree (`scan_std_worktrees` has the full rule): the private dir is the
checkout's own `.git/worktrees/<name>` (`<name>` of letters, digits, `.`, `_`,
`-`) with `commondir` exactly `../..\n` and no `hooks/`, `config`,
`config.worktree` or symlink; its working tree is inside the checkout; and that
tree's `.git` file is exactly `gitdir: <private dir>\n`, by host path or by the
container's `/workspace/…` path (which, if it exists on the host, must be the
same directory). Anything else warns as before, worktree lines included — also
any other change in the session, a working tree deleted without a prune, and **any
checkout whose config holds a relative `core.hooksPath` or
`core.attributesFile` (husky's `.husky/_`) or a relative local remote** (a
remote of `.` is fine; an `insteadOf` base of `.` or `""` is not, nor a remote
any `insteadOf` rule, yours included, rewrites to a relative path, nor a
relative remote URL in your own config), which git
would resolve in the new worktree's tree, unscanned. That includes the config
of any repo embedded in the checkout. A relative `core.hooksPath` or
`core.attributesFile` in your own config is walked in each new worktree, also
one whose `.git` names the container's `/workspace/…` path (as
`git worktree repair` would point it here), so its paths refuse the note too:
with such a setting, adding or removing a worktree always warns.

It catches the common plants. It **cannot** be complete, so a clean exit is not
permission to run git in the checkout.

#### Known routes it does not see

This is the one list of what the scan and `cc-push` do not cover
(`cc-exit-scan.sh` and `cc-push.sh` point here); update it here when a change
opens or closes a route. The boundary (Q-172 [2]): a route that needs only
ordinary setup plus what a session can write in the checkout is one to close,
and stays listed here until it is; a route that needs some unusual state
present at launch stays here by design. Push with `cc-push`, which runs no git
in the checkout, whatever the scan says.

- **A hook that runs a tracked file.** A hook present at launch that runs a
  file from the working tree (husky, the pre-commit framework, lefthook,
  `exec ./scripts/check.sh`): the session edits the tracked file and nothing
  in `.git` changes. The same holds in a linked worktree the session leaves
  behind: its tracked files are not scanned, only its layout (see above).
- **Anything present at launch.** The launch-time state is the baseline: an
  earlier session's plant you did not remove, a rebase left in progress, or a
  config value that names a program by path inside the checkout
  (`core.pager = ./tools/pager.sh`: the session can rewrite `tools/pager.sh`).
  (A `.git` git would not accept, or a root that looks like a repository, is
  refused at launch rather than taken as the baseline.)
- **After the scan.** The container keeps running when claude exits; a process
  the session left behind can plant after the scan. Only a stopped container
  (`docker stop`) cannot. `cc-push` refuses while the container runs.
- **No scan.** A launcher killed before claude exits (closed terminal,
  SIGTERM) scans nothing. Ctrl-C that ends the session still scans; a Ctrl-C
  *during* the scan stops it and exits 4 ("the exit scan was interrupted").
- **A slow scan.** The cost is forks per git dir, not I/O: about 2–4 s per
  snapshot on a ~400k-file repository, and about 30 ms more for each embedded
  repository or linked worktree (the tree walk itself is ~0.05 s per 100k files), paid at launch
  and again at exit. Hashing is capped (64 MiB a file, 1 GiB in all), but a
  session can still plant many files or embedded repos to make the exit scan
  take a long time; at the `insteadOf` caps, rewritten URLs alone add 10-80 s
  (a WSL2 host; the most when each is a planted repository). If you stop it,
  treat the checkout as unscanned.
- **Remote names and legacy remote files, read loosely.** If present at launch,
  each of these can name a path the scan does not walk, as it resolves names
  and legacy `.git/remotes`/`.git/branches` URLs more simply than git: a remote
  with no `url` (git pushes to its name), an empty `branches` file, a legacy
  file whose name holds a `/` (git never reads it), a name defined in another
  repo of the checkout, a legacy URL's spaces or CR (trimmed differently, also
  by locale), `file://host/` or percent-encoded `file://` URLs, a path-valued
  `pushRemote`/`pushDefault` in your own config, and a local remote that is a
  `gitdir:` file (git follows it; the scan records only the file).
- **A local path holding `@[`, or starting with `[`, present at launch.** Git
  cuts such a path at the `]` (`./decoy@[x]plant` pushes to `./]plant`); the
  scan walks the path as written. This holds for a remote URL, an undefined
  remote name, a legacy remotes file and an `insteadOf` result (Q-168 rubric R4).
- **A relative `insteadOf` base, present at launch.** A rule such as
  `url.../mirror/.insteadOf = gh:` turns an absolute-looking remote into a
  relative path, which a push from a linked worktree resolves in that
  worktree (`<worktree>/../mirror/…`, inside the checkout); the scan walks the
  rewritten path only in the repo's main working tree.
- **Your own relative `core.hooksPath` in a repository reached only as a
  remote.** It is walked in the checkout's git dir and in each `.git` entry's,
  but not in a bare repository the scan reaches as a local remote, whose
  receive hooks a push into it runs from `<that repo>/<path>`.
- **A `core.worktree` elsewhere, present at launch.** A relative
  `core.hooksPath` or relative remote is walked in the directory holding each
  `.git` entry (and, for an embedded repo, in the `core.worktree` its own
  config names); the checkout or a linked worktree whose `core.worktree` (in
  `config.worktree`, say) names another directory runs hooks from, and
  resolves remotes in, `<that directory>/<path>`, which is not walked.
- **A repo config that is a symlink to another repo's, present at launch.**
  Git resolves a relative `include.path` against the directory of the path it
  opened; the scan reads each config file once, by its real path, so the
  second repo's include (and the relative `core.hooksPath` it may set) is
  never walked.
- **One unlistable directory blocks the scan.** The embedded-repo search walks
  the whole working tree and fails closed: a single directory you cannot list
  (a container-owned `pgdata` at mode 700, a root-owned build cache) refuses
  the launch (exit 1) or, at exit, reports exit 4. Move such data outside the
  checkout.
- **A repository in a working-tree directory not named `.git`.** Embedded
  repositories are found by a `.git` entry. A bare-layout directory (`HEAD`,
  `objects/`, `refs/`) under another name is not walked; host git run *inside*
  that directory would use it and run its hooks. (Only the checkout root is
  checked for that layout.)
- **A symlink to a directory outside the checkout.** The embedded-repo search
  does not follow symlinked directories, so a link in the working tree to a
  repository outside the checkout (somewhere the container can write, such as
  a rootless-Docker volume) is not walked; host git run through that link
  would use the repository behind it. (A removed worktree's old `.git` path is
  checked directly, so the note is refused there.) This stays open (Q-097): a
  plant there is a write outside the checkout, which the boundary above does
  not cover. The container's other writable places are its own layer and its
  two named volumes, and a link can reach those only where their host path is
  readable (rootless Docker or podman, say). A link a session makes for its
  own use names a container path, which means something else on the host, and
  a link to one of your own repositories exposes nothing the session wrote.
  The scan could learn which outside paths the container can write only by
  asking the Docker daemon, a dependency it does not have, and warning on
  every outward directory link would fire on ordinary ones such as `npm link`.
  Revisit if a launch ever mounts a host path outside the checkout writable,
  or if a rootless runtime becomes the supported default.
- **A `.git` file naming the container's path, present at launch.** One that
  reads `gitdir: /workspace/<path>` names nothing on a host whose checkout is
  elsewhere; the scan maps it to `<checkout>/<path>` and walks only your own
  config there and that git dir's `core.hooksPath` (a relative one in the
  worktree), not the git dir itself (and nothing at all when the line ends in a
  CR, which git strips: Q-168 tech-debt T1). `git worktree repair` may point it at a
  different git dir (it goes by the worktree's name), and a git dir the scan
  never walked (one outside `.git/`, say) then runs its hooks. A `.git` added
  during the session is either git's exact form, which maps to its own private
  dir, or a finding; the gap is one left by an earlier session. Delete a
  non-standard one (not a standard agent worktree's, whose git dir the scan
  walks) rather than repairing it: `git worktree repair` is host git in the
  repository behind the file, which the scan may never have walked, and a new
  session takes whatever is there as its baseline.
  This stays open by design (Q-097): it needs that leftover at launch, which a
  session usually warns about (not one whose scan never ran, or one launched
  on a different repo of a nested pair), and then host git run in a repository
  that connects it. When that is a bare repository in the working tree, the
  bullet "A repository in a working-tree directory not named `.git`" already
  covers running git there. Walking the mapped git dir
  would not close this: a plant in a bare repository no `.git` names, a repair
  run from another repository, and a path such as
  `/workspace/gone/../.git/worktrees/x` would all stay silent. Revisit on a
  report of such a file left by ordinary use; the fix then is to warn on the
  leftover itself at every exit, as for a git dir git would not accept, rather
  than model the repair.
- **`~` forms.** Only a leading `~/` in a config path value
  (`core.hooksPath`, `include.path`, `core.attributesFile`, an `includeIf`
  pattern) is expanded to your home. `~user/…`, a bare `~`, and a `~` in a
  local remote URL (or one an `insteadOf` rule rewrites to) are taken as
  relative paths, not as git expands them.
- **A URL you type.** `git push <url>` (or `git fetch <url>`) uses a URL no
  config holds, and an `insteadOf` rule can rewrite it to a local path inside
  the checkout; the scan only sees URLs in config and legacy remotes files.
- **Tracked `.gitattributes` and `.gitmodules`.** Not scanned. An attribute
  selects a driver that config defines; the repository configs are scanned,
  but your own global config's entries are not recorded, so an attribute that
  selects a driver defined there (`filter.lfs.*`) runs it on session-written
  content with no finding. `.gitmodules` URLs and `update` settings act on
  `git submodule update`.
- **Another route to the checkout.** `includeIf "gitdir:"` is evaluated for
  the physical path and the path you launched on; running git through a
  different symlinked route can match a condition the scan did not evaluate.
- **Another git version.** The scan and `cc-gitdir.sh` model git 2.39's rules
  (repository discovery, `is_git_directory`, `includeIf` matching, what counts
  as a local URL). A git that reads a file those rules do not, or discovers a
  repository differently, can act on something the scan never recorded.
- **Host programs pointed at the checkout.** Anything on the host that reads a
  path inside the checkout (an editor plugin, a language server, `direnv`, a
  build tool) is outside what the scan looks at.
- **What `cc-push` still trusts.** It runs only when `.git` is a valid git
  directory with none of the refused entries, the session's container is
  stopped, and the host git is at or above the May 2024 fixed releases (see
  [Pushing: cc-push](#pushing-cc-push)). Within that, upload-pack still
  **reads** the checkout's refs, objects and include-free config (and your
  global config): a bug in git's handling of a hostile repository it reads is
  not something `cc-push` can rule out. Its push runs no hook, so git-lfs's
  `pre-push` does not upload LFS objects.
- **Your PATH, and `--yes` without `--branch`.** `cc-push` drops relative PATH
  entries and entries inside the checkout, then works from `/`. The few tools
  it runs before it has located the checkout (`readlink`, `dirname`,
  `realpath`) are still looked up on your absolute PATH entries. With `--yes`
  and no `--branch`, the checkout's HEAD, which the session controls, picks the
  branch that is pushed; pass `--branch` when scripting it.

`install.sh` guards only its own git calls against a planted `.git`. Decision
034 set "the host never reads a container-written `.git`" for the benchmark
harness; `cc-push` applies the same rule to pushing.

## Working with collaborators: GitHub credentials

GitHub is reachable from **every** session — `base` carries GitHub's published
CIDRs because git needs them — and GitHub hosts arbitrary writable repos and
gists. No firewall rule scopes that to "only my repos". What a credential
decides is therefore not *whether* the agent can talk to GitHub, but *which
repos it can push to or read privately*. Pick the narrowest tier that fits:

- **No credentials (default).** Nothing is exported; `gh` and authenticated
  `git push` fail. Commit inside the container, then push from the host with
  your own keys. This is the right default for solo work and for public repos:
  the agent gets the whole workflow except the one step that needs trust.
  Push with **`cc-push`**, never with host git in the checkout: see
  [Pushing: cc-push](#pushing-cc-push).
- **Read-only PAT — for private fetches.** When the repo, or a dependency, is
  private, export a fine-grained PAT with *Contents: read* on the named repos
  only: `GH_TOKEN=github_pat_… cc-isolated ~/code/api`. `devcontainer.json`
  passes it through opt-in, exactly like `OPENROUTER_API_KEY`, and it is empty
  unless the host exports it. Still push from the host.
- **Write PAT — only when the agent must push.** Fine-grained, *Contents: write*
  on the named repos only, expiry measured in days, and **branch protection on
  `main`** (require PRs, no force-push) so the token can open branches and PRs
  but cannot rewrite history. Export it for that one session and revoke after.

Be honest about what this buys. Scoping the token bounds *credential* misuse — a
compromised session with a read-only PAT cannot push to your repos, and with a
scoped write PAT cannot touch repos it was not named on. It does **not** close
the network-level exfiltration channel: GitHub is writable for every session
regardless of what you export, and a token the *attacker* supplies (injected
through a prompt, a dependency, a fetched page) works just as well as one you
did not. The real fix is a host-side git proxy that replaces the GitHub CIDRs
with an authenticating endpoint restricted to named push targets — noted as
future work in the 2026-08-29 egress security review (finding 3), not something
a config edit can deliver.

## Python inside the container

The image ships `uv` (not pip — the `node:22` base has no `ensurepip`, so
`python3 -m venv` fails outright). After registering `--profile python`:

```bash
uv venv
uv pip install pytest
.venv/bin/pytest
```

`uv venv` makes `.venv` on the image's python3.11. Then `uv pip install pytest`,
or `uv sync` if the repo has a uv lockfile.

- `Network is unreachable` for `pypi.org` on `uv pip install` means the project was
  never registered with `--profile python` (`uv venv` itself touches no network and
  succeeds under `base`). Registration is host-side by design.
- `uv venv --python 3.12` fails loudly rather than fetching an interpreter —
  `UV_PYTHON_DOWNLOADS=never` is baked in. A different Python version needs a
  different base image, not a wider allowlist.

## Android inside the container

The image bakes **JDK 17** plus an Android SDK (cmdline-tools, `platform-tools`,
`platforms;android-35`, `build-tools;35.0.0`) at `/opt/android-sdk`, with
`ANDROID_HOME`/`ANDROID_SDK_ROOT` set and the tools on `PATH`. After registering
`--profile android`:

```bash
# opens Google Maven / Central / Gradle
cc-isolated --register ~/code/app --profile android
cc-isolated ~/code/app
# inside the container:
./gradlew assembleDebug
```

Two failure modes worth recognizing on sight:

- **`Could not resolve …` / `Network is unreachable` for `dl.google.com` or
  `repo.maven.apache.org`** means the project was never registered with
  `--profile android`. Dependency resolution is a runtime step and needs the
  profile; registration is host-side by design (an agent cannot grant itself
  Google Maven).
- **`sdkmanager` fails to install a missing platform/build-tools version.** The SDK
  dir is root-owned, so a build that wants an *unbaked* API level fails loudly
  rather than fetching it — mirroring uv's `UV_PYTHON_DOWNLOADS=never`. That is a
  central-image rebuild (bump `ANDROID_PLATFORM`/`ANDROID_BUILD_TOOLS` in
  `devcontainer.json`, re-install, re-bless), not a wider allowlist. The SDK
  download itself happens at **build** time (before the firewall exists), so it
  needs no egress profile.

## Rust inside the container

The image bakes a **pinned stable Rust toolchain** (rustup + `rustc`/`cargo`, with
`clippy` and `rustfmt`) under a root-owned `/opt/rustup` + `/opt/cargo`, on `PATH`.
After registering `--profile rust`:

```bash
# opens crates.io / index / static
cc-isolated --register ~/code/crate --profile rust
cc-isolated ~/code/crate
# inside the container:
cargo build
cargo test
```

On `cargo build`, the registry cache lands in `/home/node/.cargo` (node-writable).

The toolchain binaries are root-owned (like uv and the Android SDK) — `node` compiles
against them but cannot rewrite the compiler it runs. `CARGO_HOME` is repointed to a
node-writable `/home/node/.cargo` so the crate registry cache, config, and `cargo
install` output have somewhere to go; that only affects where cargo *writes*, not
which toolchain it runs.

Two failure modes worth recognizing on sight:

- **`Network is unreachable` / `error: failed to get … crates.io`** means the project
  was never registered with `--profile rust`. Crate resolution is a runtime step and
  needs the profile; registration is host-side by design (an agent cannot grant itself
  crates.io).
- **`rustup update` / `rustup toolchain install …` fails** (can't write the root-owned
  `RUSTUP_HOME`). The toolchain is pinned and baked at **build** time from
  `static.rust-lang.org` — a host deliberately absent from `rust.txt`, since a pinned
  toolchain never self-updates. A different Rust version is a central-image rebuild
  (bump `RUST_VERSION` in `devcontainer.json`, re-install, re-bless), mirroring uv's
  `UV_PYTHON_DOWNLOADS=never` and the Android SDK's root-owned dir — not a wider
  allowlist.

## .NET / Unity inside the container

The image bakes a **pinned .NET SDK** (LTS, currently 10.0.400) root-owned at
`/opt/dotnet`, on `PATH`, with telemetry opted out. After registering
`--profile dotnet`:

```bash
# opens api.nuget.org
cc-isolated --register ~/code/game --profile dotnet
cc-isolated ~/code/game
# inside the container:
dotnet build path/to/GameLogic.csproj
dotnet test  path/to/GameLogic.Tests.csproj
```

**The Unity editor is out of scope by design.** It is GUI-bound, licensed, and
runs on the HOST — play-mode tests, scene work, and UPM package resolution
(`packages.unity.com`) all happen there. What the agent runs in-container is the
editor-independent slice: plain C# class libraries (game rules, data models,
algorithms) and their NUnit/xUnit test projects, restored from NuGet. Structuring
game logic into such libraries — referenced from Unity via asmdefs or copied
DLLs — is what makes a Unity project agent-testable at all.

Failure modes worth recognizing on sight:

- **`Unable to load the service index for source https://api.nuget.org/…` /
  `Network is unreachable`** means the project was never registered with
  `--profile dotnet`. Restore is a runtime step and needs the profile;
  registration is host-side by design (an agent cannot grant itself NuGet).
- **`dotnet workload install` fails**, or a build demands an SDK version other
  than the baked one. The SDK dir is root-owned and its host
  (`builds.dotnet.microsoft.com`) is build-time-only, deliberately absent from
  `dotnet.txt` — mirroring rust's `static.rust-lang.org`. That is a central-image
  rebuild (bump `DOTNET_SDK_VERSION` + both SHA-512 args in `devcontainer.json`,
  re-install, re-bless), not a wider allowlist. Pin `global.json` to a
  `rollForward` policy compatible with the baked SDK rather than an exact older
  version.
- **A `.csproj` that references `UnityEngine.dll` fails to build.** Unity
  assemblies live in the host's editor installation, not in NuGet or the image.
  Either keep agent-testable code Unity-free (the clean split), or vendor the
  reference DLLs into the repo.

## Lean / mathlib inside the container

The image bakes **elan** (the Lean toolchain manager) at `/home/node/.elan`, on
`PATH`. After registering `--profile lean`:

```bash
cc-isolated --register ~/code/proofs --profile lean
cc-isolated ~/code/proofs
# inside the container:
lake exe cache get
lake build
```

`lake exe cache get` is there to download mathlib's precompiled oleans (minutes,
not hours).

**Lean is the one toolchain that is not pinned root-owned**, and the reason is
structural rather than an oversight: a Lean project pins its exact compiler in its
own `lean-toolchain` file, mathlib moves that pin every few weeks, and two repos on
one image routinely want different ones. So elan's toolchain store (`ELAN_HOME`) is
node-writable, and a repo whose pin is not baked into the image fetches it at
runtime. Everything the other layers protect is unchanged: `/opt/{rustup,cargo,dotnet}`,
`/usr/local/bin`, `/usr/local/share/cc-egress` and `/etc/cc-egress-profile` stay
root-owned, so this widens what a session can install for *itself*, not the boundary.

To pay that download at build time instead, set `LEAN_TOOLCHAINS` in
`devcontainer.json` to the pins your repos use (space-separated; the first becomes the
default), re-install and re-bless. Build time is not subject to `init-firewall.sh`, so
a baked pin needs no egress at all.

**`lake exe cache get` is not optional in practice.** Without the cache host in the
profile a mathlib-dependent repo compiles the whole library from source — hours per
repo, per clone, every time `.lake` is cleaned.

Failure modes worth recognizing on sight:

- **`elan` hangs or times out resolving a toolchain.** Either the project was never
  registered with `--profile lean`, or the release hostname in `egress/lean.txt` is
  the wrong one. That file ships two candidates (`release.` and `releases.`
  `lean-lang.org`) precisely because it was authored without egress to confirm which
  elan uses; the SNI proxy matches names **exactly**, so a near-miss is rejected
  rather than redirected. Watch one fetch succeed, then delete the loser.
- **`lake exe cache get` downloads nothing, and `lake build` starts compiling
  `Mathlib.Init`.** The cache host is missing or wrong. Confirm it against
  `Cache/Requests.lean` in a mathlib4 checkout on the host — it has moved before —
  then correct `egress/lean.txt`, re-install, re-bless.
- **`lake` cannot resolve a dependency required by bare name.** That path goes through
  Reservoir, not GitHub. `reservoir.lean-lang.org` was removed from the profile on
  2026-09-23 because its front end allows domain fronting (Q-051). Switch the require to
  a git URL. Git `require`s (what mathlib itself uses) resolve to GitHub, which every
  session already reaches.

## Editing a session's own Claude Code configuration

`claude-config` is for a project whose sessions read up on and edit Claude Code's own
configuration (`settings.json`, hooks, permissions) from inside the session those
settings govern. `base` already reaches the current docs (`code.claude.com`) and
GitHub; this profile adds only what a config edit reaches beyond them: the
SchemaStore host that serves the settings.json `$schema`
(`https://json.schemastore.org/claude-code-settings.json`), so an edit can be
validated before the harness rejects it at startup, and the legacy docs hosts
(`docs.anthropic.com`, `docs.claude.com`), whose old links redirect to
`code.claude.com` and otherwise fail at the first hop.

Grant it when sessions in a repo routinely change Claude Code configuration; leave
it off otherwise, since `code.claude.com` answers most questions without it. Because
`--profile` sets the whole grant, name every profile the project already has. For
this repo, currently registered with `llm`:

```bash
cc-isolated --register <path-to-claude-workflows> --profile llm,claude-config
```

The four names were chosen on 2026-10-06 from a sandbox with no egress and are **not
yet verified live**. `egress/claude-config.txt` says how to confirm them, and it
carries the same unprobed CDN/Host-header caveat as the other opt-in profiles.

## Literature search inside the container

`scholar` is the one profile that is not a language toolchain: it grants the
academic metadata APIs and the open-access hosts that actually serve full text, and
the image bakes `pdftotext` (poppler-utils) so a downloaded paper can be read
without any further install.

```bash
cc-isolated --register ~/code/lit-review --profile scholar
cc-isolated ~/code/lit-review
# inside the container:
curl -s 'https://api.openalex.org/works?search=sparse+autoencoder&per_page=5' | jq '.results[].title'
curl -sL https://export.arxiv.org/pdf/2509.20645 -o paper.pdf
pdftotext -layout paper.pdf - | head -40
```

`curl`/`wget` are the right tools here rather than `WebFetch` — see the note below on
why `WebFetch` is unreliable inside the boundary.

**What is reachable, and what only looks reachable.** Metadata is the easy half
(OpenAlex, Crossref, Semantic Scholar, Unpaywall); full text is the half that
disappoints. A paper is readable here only when its *bytes* live on a listed host —
arXiv, PubMed Central, Europe PMC, bioRxiv/medRxiv, OpenReview. Unpaywall will
cheerfully return a PDF URL on `sciencedirect.com` or an institutional repository,
and the SNI proxy rejects it. `doi.org` is deliberately not listed: a DOI resolves by
redirecting to a publisher host, so admitting the resolver buys a hop to a host that
is still blocked. Resolve identifiers through Crossref/OpenAlex instead.

**Google Scholar is commented out in `egress/scholar.txt`, on purpose.** It has no
API, serves a CAPTCHA interstitial to non-browser clients, and its terms forbid
scraping — listing it opens a Google front in exchange for HTML that reliably is not
results. Uncomment, re-install, re-bless and rebuild if you want to try anyway;
expect a CAPTCHA page rather than a network error, which is a *different* failure
from the ones in the table below.

**`pdftotext` does not OCR.** A born-digital paper (everything on arXiv) extracts
cleanly; a scanned page extracts to nothing at all, which looks like a silent parse
failure rather than an error. No OCR stack is baked in — adding one is a
central-image change.

**Being allowlisted is not being welcome.** arXiv asks for one request per three
seconds on a single connection; Crossref and Unpaywall want a contact email in the
query string for their "polite" pools. The firewall enforces none of that, and a
harvest loop that ignores it gets the *host's* rate limiter, not ours.

Failure modes worth recognizing on sight:

- **Connection closes instantly on a host you believe is listed.** The usual cause is
  the exact-name rule: `arxiv.org` does not cover `export.arxiv.org` (both are listed
  for that reason), and Europe PMC's REST service lives under `www.ebi.ac.uk`, not
  `europepmc.org`. Check `/run/cc-sni-proxy/proxy.log`.
- **A metadata query works and every full-text link 000s out.** Expected: the links
  point at publisher hosts. Filter results to the OA hosts above, or fetch the arXiv
  or PMC version of the same paper. When neither exists, queue the paper rather than
  dropping it — see below.

**The escape hatch is a queue, not a wider allowlist.** A session that wants a paper
it cannot fetch records the request instead of losing it:

```bash
~/.claude/scripts/paper-queue.sh add 10.1016/j.neuron.2024.01.007 "cited by the review, no preprint"
~/.claude/scripts/paper-queue.sh add https://www.sciencedirect.com/science/article/pii/S0896627324000012
# what is still outstanding
~/.claude/scripts/paper-queue.sh list
# counts, plus any request whose PDF has arrived
~/.claude/scripts/paper-queue.sh status
```

The queue is a five-column TSV at `papers/requests.tsv` in the project (override with
`$PAPER_QUEUE`), created on the first `add` and idempotent on the identifier, so a
loop that rediscovers the same DOI does not pile up duplicates. On the **host**, the
human works the list: fetch each PDF however they normally would — browser session,
institutional proxy, interlibrary loan — drop it into the project's `papers/`
directory named after the identifier's slug (`10.1016-j.neuron.2024.01.007.pdf`), and
run `~/.claude/scripts/paper-queue.sh done <identifier>`. `status` notices a dropped-in file on
its own by matching that slug, so a forgotten `done` shows up as a nudge rather than
as a lost paper. Next session, `pdftotext` reads it like any other local PDF.

This is deliberately a workaround and not a fix: the boundary is **not** widened for
it. One human retrieval step covers the whole tail at once — institutional proxies,
CAPTCHA interstitials, paywalls that are inconsistent per article — where each new
allowlist entry would buy exactly one publisher and leave a permanent hole behind.

## The boundary self-probe

Every launch refuses to `exec claude` unless all of these pass:

- **Image provenance** — built from the central Dockerfile (`/usr/local/share/cc-egress/`
  present, `/etc/cc-egress-profile` matches the registered profile). Catches the
  target repo's own `.devcontainer/Dockerfile` being built instead.
- **H1 (credential denial)** — `~/.ssh/canary` and host home are invisible inside.
- **Egress** — `https://example.com` is unreachable (default-deny is live).
- **Workspace identity** — `/workspace` really is the repo you asked for (git
  HEAD+remote fingerprint compared host-side vs in-container). Catches an
  `--id-label` alias attaching you to another project's container.
- **H6 (volume not shared)** — `/home/node/.claude` is stamped with this project's
  id; a mismatch means two projects share one credential volume.
- **Config identity** — `/etc/cc-config-hash` in the image equals the hash of the
  manifest that is blessed *now*. Catches a container built before a re-bless, which
  is silently the old boundary (the launcher recreates it rather than failing).
- **Firewall complete** — `/run/cc-firewall/complete` exists, meaning the baked
  `init-firewall.sh` reached its sentinel on its last run, *including its node-run
  probes* (`dig` and `curl https://api.anthropic.com` as `node`, through the steering).
  The script fails closed, and a closed container passes every egress check while
  `node` has no DNS and no HTTPS — that is exactly what the 2026-09-09 outage looked
  like from the old five-check probe. The marker is root-written and is removed before
  every flush, so it vouches for the current ruleset. It is world-readable (0644) in a
  root 0711 directory: the probe reads it as `node`, and the missing write bit on the
  directory — not a denial of traversal — is what stops `node` forging or removing it.
- **Mods refused** — the mod check, run last: the Claude Code about to start refuses
  planted mods, even if it has updated itself since the image was built. See
  [Mods do not load](devcontainer-setup.md#mods-do-not-load).

**Blessed is not verified.** `--bless` (and `install.sh`, which blesses) hashes
files; it cannot know whether a container built from them works. Only a passing
self-probe and mod check on a container whose baked hash *is* the blessed hash write
`~/.config/claude-devcontainer/verified-live.sha256`. The receipt does not cover a Claude
Code that updates itself later; the check at each launch does. `cc-isolated --list` shows
the blessed hash and whether it is verified. Run the verification explicitly after any boundary change — it always recreates
the container first, so it can never verify a leftover container:

```bash
cc-isolated --probe-only ~/code/api
```

The repo-side half of the same gate is `hooks/live-verify-gate.sh`: a `git commit`
that includes any manifest-hashed file under `devcontainer-config/`, `install.sh` there,
or `scripts/cc-mod-check.sh` is blocked unless
its message carries a `Live-verified:` trailer — the hash `--list` shows after a
passing probe, or `Live-verified: no — <reason>` (a change to comments or blank lines only
passes without one). The host-only tools
(`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh`, `cc-first-open.sh`) carry `Host-tool-tested:`
instead. The hook is a backstop with known gaps, so write the trailer on every commit that
changes a gated file: it reads only the index of the worktree it runs in (plus, when `-a`,
`--all` or a cluster such as `-am` has a blank (or the start or end of the command) on each side, that worktree's unstaged changes to tracked files), so a commit made in
another checkout (`git -C DIR commit`, `cd DIR && git commit`) goes unchecked (or is judged by
the wrong index), and so do some commits from the right place; the
[hook's header](../hooks/live-verify-gate.sh) ("WHICH COMMITS IT SEES") names the main ones. The full loop is in
[`devcontainer-setup.md`](devcontainer-setup.md) → "Changing the boundary".

Profile entries are `domain[:port[,port...]]`; a domain needs two or more labels (a
bare `com` would become a whole-TLD resolver zone and is rejected). **Entries are
exact names for 443.** The resolver admits a zone (so `foo.claude.ai` resolves when
`claude.ai` is listed) but the SNI proxy admits only the literal entry (so the
connection is then rejected). List every name a client actually uses; a subdomain
is not covered by its parent. The one exception is a **zone entry**, `.zone`
(leading dot, three or more labels, tcp 443 only), which admits the zone and every
name under it at all three layers — only for per-object subdomains the operator
assigns and no list can enumerate. The three-label rule does not catch a
multi-tenant apex such as `.s3.amazonaws.com`; never zone a namespace users can
claim. `base`
carries one, `.frame.claudeusercontent.com` (decision log #55); each new one needs
its residual written beside it.

## SNI filtering (tcp/443)

The allowlist matches addresses, and CDN fronts put thousands of unrelated names
behind one address. So `init-firewall.sh` also runs a small SNI-filtering proxy
(`cc-sni-proxy.py`, stdlib Python, its own unprivileged uid) and steers every
tcp/443 connection the agent makes through it. The proxy reads the TLS
ClientHello's server name, admits it only if it is an allowlisted name (or a
subdomain of a GitHub zone), resolves that name itself, connects there, and
splices bytes. Nothing is decrypted.

**What it closes:** opening a connection *by name* to a non-allowlisted host that
happens to share an address with an allowlisted one (a Cloudflare neighbour of
`api.anthropic.com`). The TLS server name must be on the list.

**What it does not cover:**

- Ports other than 443. GitHub SSH on 22 and a host model server on 11434 stay
  address+port matched only.
- A name under an allowlisted *zone* that an attacker can obtain. GitHub zones
  don't hand those out.
- Domain fronting through an exact name. The proxy sees only the SNI; the HTTP
  `Host` header travels encrypted. A client can send `SNI: dl.google.com` with
  `Host: <another tenant>`, and the front end decides where it goes. Host tests
  (2026-09-23, questions-archive Q-045, except where a result names its own
  test) found:
  - **Routes by Host (fronting works):** the Google front end behind
    `dl.google.com` and `maven.google.com` (so the Google-hosted surface,
    writable `storage.googleapis.com` included, is reachable in principle);
    `elan.lean-lang.org` (across GitHub Pages, read from its error pages: no
    Pages site was fetched); `reservoir.lean-lang.org`
    (served an unrelated third-party site). The two lean names were removed from
    the profile on 2026-09-23 (Q-051); the Google names stay under an accepted
    risk (Q-052).
  - **Routes by Host to Gradle's own portal; refused the outside Hosts tried:**
    `plugins-artifacts.gradle.org` (added to `android` on 2026-10-20 as the plugin
    portal's redirect target). On 2026-12-15 (watch Q-393 in
    `docs/working/watching.md`) it served `plugins.gradle.org`, Gradle's own plugin
    portal, which is already on the `android` profile, so this adds no reach. It
    answered 403 to each outside Host tried (`GET /` only): `www.google.com`,
    `www.python.org`, `www.cloudflare.com` and `github.com` on 2026-11-07, with no
    direct comparison (questions-archive Q-255), and `registry.npmjs.org`,
    `repo.maven.apache.org` and `www.cloudflare.com` on 2026-12-15, each of which
    answered 200 directly. A Host nobody tried, such as another Gradle site, is not
    covered.
  - **Refuses (403) or ignores Host:** `repo.maven.apache.org`,
    `repo1.maven.org`, `services.gradle.org`, `plugins.gradle.org`,
    `release.lean-lang.org`; `releases.lean-lang.org` serves its default page
    for any Host.
  - **Refuses a different account:** `lakecache.blob.core.windows.net` returned
    `AccountNotFound` for another storage account's Host (Q-053).

  A 403 here is a refusal for the Hosts tried (five on 2026-09-23, four on
  2026-11-07, three on 2026-12-15), not for every tenant of those front ends: a
  front end that routes by Host among its own tenants refuses a foreign Host too.
  The 2026-09-23 test covered only the `android` and `lean` names; `base`'s names
  were not tested.
  Closing the residual needs TLS interception, which the design rules out.
- Root inside the container. The firewall script's own fetch and its two general
  reachability probes run as root and bypass the steering; its two SNI probes are
  run as `node` on purpose so they do not. The agent runs as `node` and is always
  subject to the steering.

Both the proxy and the filtering resolver bind the container's **own** address, not
`127.0.0.1`, and the nat rules DNAT there. That detail is load-bearing rather than
stylistic: an iptables `REDIRECT` on the OUTPUT chain hardcodes `127.0.0.1`, and such
packets are matched by the rule and then discarded by the kernel before reaching any
socket — which on 2026-09-09 left every session with no DNS and no HTTPS while every
root-run boundary probe passed. If you are reading the rules and wondering why they
are not the more obvious `REDIRECT`, that is why; see decision log #44.

The same rules also carry three `OUTPUT -d <container-address> --dport {53/udp,53/tcp,
3443/tcp} -j ACCEPT` entries that look redundant next to the `-o lo -j ACCEPT` above
them. They are not. A packet the nat table rewrote to a local address is *not* matched
by `-o lo`: the LOCAL_OUT hook point fixes the out-device before any chain runs, and
the nat hook's re-route updates the route cache but not the state the filter chain is
matching against — so filter still sees the original destination's device. Without the
destination-scoped accepts, every steered packet reaches the terminal REJECT. Do not
"simplify" them away.

**Debugging a blocked connection:** the proxy logs every decision to
`/run/cc-sni-proxy/proxy.log` as `ALLOW`, `REJECT` (either `sni=<name> … not in
allowlist`, or without an `sni=` field when the bytes were not a parseable TLS
ClientHello), or `FAIL` (the name could not be resolved — the filtering resolver
refused it — or the address it resolved to could not be connected to, typically
because the ipset does not admit it). A `curl` that
fails instantly with an empty reply, while the same host is in your profile,
usually means the name in the URL differs from the name in the profile (a CDN
alias, an `--resolve` override, or an HTTP/2 connection being coalesced onto a
different hostname). Add the exact name to the profile.

**Held connections and `Too many open files`:** when a program ends its sending side
but may still be waiting for the answer, the proxy holds the connection until the
server finishes. If the program has in fact gone, the proxy notices within about
two and a half minutes and lets the connection go, unless the server has stopped reading what was
sent. Each held connection uses two of the proxy's 8,192 file descriptors (1,024 in
older containers), so at about 4,000 connections of any kind it can accept no more,
and *every* name fails, allowed or not. The log then shows `Too many open files`, in
a Python traceback or in a `FAIL` line whose own text wrongly blames the name or the
address. If it was a burst of programs that have gone, it clears by itself within a
few minutes. If it does not clear, programs that are still running hold the
connections, usually waiting on servers that never answer: end those programs. Do
not leave it: a full proxy can write megabytes of log a second. Restarting the proxy
(inside the container: `sudo /usr/local/bin/init-firewall.sh`) also clears it, but
cuts every open HTTPS connection and empties the log, so copy
`/run/cc-sni-proxy/proxy.log` first.

## Troubleshooting

| Symptom | Cause / fix |
|---------|-------------|
| A line that starts with `memory:`, or `ERROR: the memory review did not finish` | See [The memory review](#the-memory-review). |
| `ERROR: could not prepare the auto-memory store` | The launcher could not write to the project's memory folder on the host: a full disk, wrong permissions, or `git/` or `tree/` is a symlink. The line above it says which, and usually names the path. Fix that and launch again. |
| `devcontainer CLI not found` | `npm install -g @devcontainers/cli` on the host. |
| `no blessed manifest` / `installed config changed` | Review `~/.config/claude-devcontainer/` by hand, then `cc-isolated --bless`. Re-run `install.sh` after any canonical-config change. |
| `ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge` | A host tool the launcher runs or sources (`cc-exit-scan.sh`, `cc-gitdir.sh` or `cc-first-open.sh`) changed since the last bless, or `host-tools.sha256` is missing, unreadable or malformed (the indented lines say which); the launcher sources neither the scan nor the first-open check. Review the named files, then run the bless command the message prints (it names the dir). If the boundary config changed too, its diff is shown above: review that as well. `--list` shows which entry points refuse. |
| `ERROR: cc-push refuses to run:` … `no host-tool manifest`, right after upgrading | Expected once on an install that predates host-tools.sha256 (decision log row 71): re-run `install.sh`, or review the tools and run the bless command cc-push prints. |
| `WARNING: … cc-push.sh changed since the last bless` at launch | The launch goes on (the launcher does not run cc-push), but do not run `cc-push` until you have reviewed it and re-blessed. |
| `host-tool manifest … is unreadable or malformed` | `host-tools.sha256` itself is the anomaly. Inspect it before any bless overwrites it; re-run `install.sh` to restore it. |
| `unknown egress profile 'x'` | Typo — valid profiles are the files in `devcontainer-config/egress/`. `--list` and the error message enumerate them. |
| Connection closes immediately on a 443 host that is in your profile | SNI mismatch — see "SNI filtering" above and `/run/cc-sni-proxy/proxy.log`. A *subdomain* of a listed name is the common case: the resolver admits the zone, the proxy admits only the exact entry. Add the exact name. |
| `NOTE: blessed config … has NOT been verified in a live container` at launch | Expected after `install.sh`, `--bless` or `--register`. The launch recreates the container if it was built from another config, then verifies; if it fails, read the `PROBE FAIL` line. `cc-isolated --list` shows whether the current config has ever passed. |
| `Blessed config changed since this container was built — rebuilding` | Expected once per project after a re-bless. The container is recreated (repo and `~/.claude` volume are unaffected). |
| `PROBE FAIL (firewall): init-firewall.sh did not complete` | The baked firewall script aborted and failed closed: egress is denied *and* `node` has no DNS/HTTPS. Read the `devcontainer up` output for the `ERROR:` line, or run `sudo /usr/local/bin/init-firewall.sh` inside to see it. If it cannot bootstrap any more, recreate it from the host with the launcher: `cc-isolated --probe-only <repo>` (recreates the container from the blessed config and re-probes), then `cc-isolated <repo>`. Not a bare `devcontainer up --remove-existing-container …` from your own shell: it drops the variables the launcher exports, and each one dropped has its own effect (among them base-only egress and an empty config hash, see the "newly registered profile has no effect" row below; a `~/.claude` volume shared across projects; and a build pointed at `/Dockerfile`), and the launcher's probe never runs. |
| `PROBE FAIL (mods)` | The Claude Code in the container loaded a planted mod (exit 3), the check could not tell (other exits), or the image lacks the check script or cannot run it (127 or 126: run `install.sh`). The message prints the script's own lines, the rebuild command, and the edit that stops Claude Code updating itself. See [When the mod check fails](devcontainer-setup.md#when-the-mod-check-fails). |
| `OAuth error: getaddrinfo …` at `/login`, launch probe passed | Historically the steering-to-loopback bug (decision log #44); the firewall-complete check now catches that class at launch. If it recurs with the check passing, suspect a host missing from `egress/base.txt` — including a subdomain of a listed name. |
| Artifact tool: `EAI_AGAIN … <uuid>.frame.claudeusercontent.com`, or an "update" publishes a second artifact | The container predates decision log #55 (the `.frame.claudeusercontent.com` zone in `base`). Re-install, re-bless, `--probe-only`. Resolver refusals are not logged, so this shows as a DNS error, not a proxy REJECT. |
| `Network is unreachable` mid-session for a CDN host (e.g. openrouter.ai), or `FAIL sni=<name> … not admitted by the ipset` in `/run/cc-sni-proxy/proxy.log` (if that line says `Too many open files`, see the next row) | Exact names are pinned in the resolver to the addresses admitted at start (decision 039), so this means a pinned address went out of service, or the name is under a `.zone` entry, which cannot be pinned. Inside the container: `sudo /usr/local/bin/init-firewall.sh` re-resolves. If it recurs for an exact name within hours, record it against decision 039's revisit trigger. |
| Every outside host fails at once, and `/run/cc-sni-proxy/proxy.log` shows `Too many open files` | The proxy holds too many connections. Copy the log before any restart: see "Held connections" under "SNI filtering" above. |
| `docker`/probe fails only inside a Claude Code session | Expected — CC blocks AF_UNIX sockets. Run `cc-isolated` from a normal host terminal. |
| Claude Code auto-update fails every launch in ONE project (`.last-update-result.json` shows `install_failed`; npm log shows `ENOTEMPTY … rename … .claude-code-XXXXXXXX`) | An earlier update was interrupted (e.g. session exited mid-update), leaving npm's retire-staging dir behind in that project's container. The staging name is derived from the path, so every later update collides with the same leftover. Inside the container: `rm -rf /usr/local/share/npm-global/lib/node_modules/@anthropic-ai/.claude-code-*`, then `claude update`. |
| A newly registered profile has no effect — the container's egress is still base-only (`/etc/cc-egress-profile` empty, `/etc/cc-config-hash` empty, proxy startup line reports too few names) | The container was rebuilt with a bare `devcontainer up --remove-existing-container …` from your own shell. `devcontainer.json` reads `CC_EGRESS_PROFILE` and `CC_CONFIG_HASH` via `${localEnv:…}`, and only `cc-isolated` exports them — run by hand they resolve to the empty string, so the image bakes base-only egress and rebuilds "successfully". Relaunch with `cc-isolated <repo>`, which recreates it with both set. The error messages now print the assignments inline for the by-hand form. |
| Probe fails on image provenance after migrating from the 015 launcher | A leftover `.devcontainer/Dockerfile` in the target repo shadows the central one. Delete `.devcontainer/` **before** verifying (see `devcontainer-setup.md` → Migrating). |

## Related

- [`devcontainer-setup.md`](devcontainer-setup.md) — security model, one-time host
  setup, manual boundary verification, known limits.
- `docs/decisions/015-cc-process-isolation-docker-devcontainer.md` — the isolation
  decision.
- `docs/decisions/016-multi-project-devcontainer-central-config.md` — central
  host-side config, per-project volumes and egress.
