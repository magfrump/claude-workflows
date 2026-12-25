#!/usr/bin/env python3
"""
guard-trusted-writes.py  (v2)  — PreToolUse hook (matcher: Edit|Write|MultiEdit|Bash)

Purpose: stop untrusted content ingested this session from reaching TRUSTED-POLICY
files without review, across BOTH the file tools and Bash (which the v1 hook and the
sandbox-write-deny were the only things covering — and the sandbox is currently down).

Two tiers of policy path:
  HARD  = exactly what permissions.deny covers (hooks/wiring.json): {{CLAUDE_DIR}}/hooks/**,
          {{CLAUDE_DIR}}/settings*.json, {{CLAUDE_DIR}}/CLAUDE.md, ~/CLAUDE.md. {{CLAUDE_DIR}}
          is ONE dir, computed as the linker does (config_dir() below:
          ${CLAUDE_CONFIG_DIR:-$HOME/.claude}); when CLAUDE_CONFIG_DIR points elsewhere,
          ~/.claude is not HARD. Matching is case-sensitive, like the deny rules and
          like Linux paths: ~/.claude/HOOKS/x is not the hooks dir (it falls to SOFT).
          Claude Code issue #39344 reported that a hook's "ask" overrides
          permissions.deny. It did not on 2.1.347, 2.1.348, 2.1.354 and 2.1.358
          (headless). This hook still never asks on a HARD path: the deny rule stops it,
          and an older or later release may differ. For the file tools HARD splits in two:
            covered  = the path AS GIVEN, with no `..` segment, names a HARD entry
                       (under the config dir, or ~/CLAUDE.md) as the deny rules spell it. A deny rule
                       names that string, so the hook DEFERS to it. A spelling with
                       `..` whose folded form (normpath) is HARD, under the config
                       dir as written or resolved, is DENIED by the hook instead
                       (N13). Measured on Claude Code 2.1.347 (the 2026-12-15
                       Edit-deny probes, docs/working/research-2026-12-15-edit-deny-
                       untested-cases.md): Claude Code folds `..` lexically before
                       the hook sees the path and writes at the folded path, and a
                       deny rule matches the folded string (N3, Q-049: now verified),
                       so this hook never receives a `..` spelling from it. The deny
                       stays for a caller or release that passes `..` through: the
                       kernel follows a symlink before it applies `..`, so there
                       `~/.claude/skills/../CLAUDE.md` with a linked skills/ would
                       write outside the config dir.
            resolved = the path is HARD only after resolve() (or only under the config
                       dir's resolved form): e.g. the payload CLAUDE.md addressed by
                       its real /opt path (installed layout: hooks and CLAUDE.md link
                       into /opt/claude-workflows), a bare host's checkout
                       global-instructions/CLAUDE.md or a hook script linked one file at
                       a time into a real ~/.claude/hooks/ (N12), or a project .claude
                       symlinked to ~/.claude. No deny rule names that string; the hook
                       returns "deny" itself, and a deny cannot be approved (Q-050 [2]:
                       such files are edited outside Claude). Measured on Claude Code
                       2.1.347 (same probes): native deny refuses most of these too
                       (the /opt payload paths, the linked checkout CLAUDE.md, a project
                       link to the config dir), but not a Write to a hook linked one
                       file at a time into a real hooks/ dir, so for that checkout path
                       this deny is the only gate (Edit there was not probed). Inferred
                       from those outcomes, not read from the binary: Claude Code
                       resolves links in the call's path and in the path a rule names,
                       but does not follow the per-file links inside a real hooks/ dir.
                       A regular-file COPY in ~/.claude leaves its source out of
                       the HARD tier: a copied hook's source is ungated, a copied
                       CLAUDE.md's source is SOFT (ask when tainted).
          For Bash, which deny rules don't cover at all, HARD is "deny" outright.
  SOFT  = skills / memories / commands / agents / project CLAUDE.md|AGENTS.md / *.mdc,
          a PROJECT's own .claude/ (settings*.json, hooks/**; Q-026), and
          managed-settings.json. No deny rule names these, so deferring would leave
          them with no gate at all; they are SOFT instead.
          Legitimately edited. Gated to "ask" only when the session is web-tainted,
          or when its taint marker cannot be read (taint_state(): e.g. an
          unsearchable taint dir), and then the ask names the error. (A subagent's
          Bash command is denied instead: see the Bash tiers below. So is every such
          write in a permission mode off ASK_MODES: see "Modes" below.)
          The ask lists the session's last few fetches from the marker's log
          (fetch_summary(); web-taint-mark.py writes it) and names the marker path.
          Worktrees (file tools only): a path inside a linked git worktree under a
          `.claude/` dir (`.claude/worktrees/<name>/`, Claude Code's own; and
          `.claude/wt-*/`, which this harness no longer creates: its loops put
          worktrees under `.worktrees/` since 7b46a90e and b3e25cf1, and the shape
          is kept for any such worktree, such as one left from before in this or
          another repo) is judged by its path RELATIVE to the worktree root, so an
          ordinary file there gets no opinion, as in the main checkout. The
          worktree's own policy files stay SOFT:
          everything the SOFT name rules above match, judged on the relative path
          (_is_soft_parts: its `.claude/`, `.md`/`.txt`/extensionless files under
          skills/agents/commands/memories, CLAUDE.md, CLAUDE.local.md, AGENTS.md,
          managed-settings.json, `*.mdc`), plus its root `hooks/`, root
          `settings*.json` and root `.git`. A worktree with a skills, agents,
          commands or memories folder above its root gets no relaxation.
          The root counts only when verified from git's own files (a regular `.git`
          file whose `gitdir:` sits in a `worktrees/` dir and points back), the root
          is not a symlink, and it is not in, at or holding the config dir, nor at or
          holding home. Every candidate (as given, `..`-folded, resolved, and for a
          relative path its unresolved absolute form) is judged, and any SOFT wins.
          An absolute candidate under a verified root is judged relative to it both
          as written and resolved, so a symlinked CLAUDE.md keeps its ask and a link
          out of the worktree does too; a relative candidate as written is never a
          root and keeps the blanket rules (so `.claude/wt-x/a.md` typed relative
          still asks). Anything unverifiable or erroring keeps the blanket `.claude`
          SOFT, and a relative path with no cwd to anchor it is SOFT (fail closed).
          HARD is checked first, unchanged. Unlike the main checkout, a `hooks/`,
          `settings*.json` or `.git` at a worktree's root still asks (any case).
          Scratch (file tools only; Q-515): a SOFT path in this session's own scratch
          folder, or in the `tmp/` of the job folder that CLAUDE_JOB_DIR names
          (`<config dir>/jobs/<id>/`, background sessions), gets no opinion.
          _scratch_roots() derives both from what Claude Code gives the hook, never from
          the path it judges; another session's folder and the rest of `jobs/` keep the
          ask. HARD is decided first, so a link from scratch to a hook is still denied.
          The path must be absolute, hold no `..`, and be inside the folder both as
          written and with links resolved, and an existing file must be a regular one
          with one name (a hard link may be a skill's other name). A path in a git
          worktree checked out there keeps its ask: a `.git` that is not a real
          directory, in a folder between the file and the scratch folder, that one
          included. Anything that cannot be checked keeps the ask, and so does a Claude
          Code release that moves or renames these folders. NOT caught: a FULL CLONE in
          scratch (its `.git` is a directory), or a checkout with no `.git`; a scratch
          folder that itself lies inside a worktree (through CLAUDE_CODE_TMPDIR or the
          config dir); and a policy-named file written there, then copied out by a Bash
          command that does not name it (`cp -r <scratch>/x/. .`, TODO(N2)): no step asks.

Bash is classified by command TEXT, so it can't resolve a path, and the shell can spell
one many ways. The global tier is therefore decided by CO-OCCURRENCE in the text:
  HARD  = any `.claude/hooks`, `.claude/settings`, managed-settings fragment; OR a
          CLAUDE.md mention (any case) together with ANY home/global indicator anywhere
          in the command (`~`, `$HOME`, `${HOME…`, the literal home path, `.claude`,
          `global-instructions`, `CLAUDE_CONFIG_DIR`, the literal config dir); OR a
          settings*.json / hooks mention together with `.claude` / the config dir.
          Conservative: a heredoc that names ~/.claude/CLAUDE.md in prose is denied,
          and so is a read-only command with a quoted `>` or a `python3 -c` (F-022);
          the deny text names the Read tool and a script run by path for reads.
          No worktree exemption for Bash (the file tools have one, above, because
          their path can be resolved): Q-048 [2]'s exemption for worktrees under
          `.claude/` (`.claude/wt-*`, `.claude/worktrees/*`) was tried and withdrawn after
          three review passes each found bypasses (quote-split `..`, `cd ..`/`../`,
          same-command swaps, `-t..`, brace expansion, `env -C`, link-creating
          tools; docs/reviews/code-review-rubric-2026-09-23-ans-guard-q048-q050.md),
          so a worktree Bash write that mentions `.claude` plus a policy name is
          denied and agents there use Edit/Write, or absolute paths without a
          policy file name.
          Not gated here: Bash writes to a linked hook's CHECKOUT path (e.g.
          `echo x > <checkout>/hooks/<name>` on a bare host) get no opinion when
          the command has no `.claude` / config-dir indicator (a checkout under a
          `.claude/` dir is denied by the rules above); only Edit/Write are
          always denied there (N12). Pre-existing, alongside N2/A8.
  SOFT  = the other names in SOFT_FRAG (installed skills, memories, commands, agents;
          AGENTS.md, CLAUDE.local.md, *.mdc), and
          a CLAUDE.md with no home/global indicator anywhere (Q-035) — matching the
          Edit/Write tier, so a heredoc or commit message that merely names a project
          CLAUDE.md is no longer denied.
          A bare CLAUDE.md, CLAUDE.local.md or AGENTS.md counts at the start of the
          command, or after whitespace, a quote, a backslash, `=`, `/`, `{`, `}`, `,`,
          `)` or a redirect operator with no space (`>`, `>>`, `>|`, `>&`, zsh's `>!`).
          A `>` that closes a tag or an arrow in prose (`<code>CLAUDE.md`) counts too.
          After any other character this rule does not count it. Most of those make another
          name (`MY-CLAUDE.md`) or a mention (`HEAD:CLAUDE.md`, a backtick or `(` in
          prose), but some still write the file, among them: an expansion that ends in
          another character and gives nothing or a folder (`$1`, `$@`, `$*`, a
          closing backtick), the name as a default (`${F:-CLAUDE.md}`), an array
          (`F=(CLAUDE.md)`), a glob (`*CLAUDE.md`), and a name quoted by a backtick
          in `node -e` or by `q(...)` in `perl -e`. Also unseen: a name the text does
          not hold whole (`{CLAUDE,AGENTS}.md`, `*.md`; TODO(N2) below) and a write
          the guard does not know as one (TODO(A8) below).
          From a subagent (the input has an `agent_id`) a SOFT command that would ask is
          denied instead, with the way round in the text (BASH_DENY): a background
          agent's prompt can wait unseen, and 12 such commands waited 10 to 87 minutes in
          one session (2026-12-23). A deny lets nothing through that the ask stopped. The
          file tools still ask, in a subagent too, outside the scratch folders above:
          there the target is known. Reasons and what else can hang an agent:
          docs/working/research-2026-12-23-loops-stuck-on-approval.md.

Modes: an ask is a request, and what Claude Code does with it depends on the permission
mode. Wherever this file says a SOFT write asks, that holds in the modes ASK_MODES names;
in any other mode, or when the input names none, the same write is denied. Measured on
Claude Code 2.1.358, headless (docs/working/research-2026-12-24-guard-ask-by-mode.md):
  bypassPermissions  the ask is lost below `.claude/` and in the other places Claude Code
                     protects itself (`.git/`, `.vscode/`, `.husky/`): the hook asked
                     and the file was written. (Below `.claude/worktrees/` it held for
                     an instruction file.) Off the list.
  default, acceptEdits  every ask tried brought a prompt, so these are the two modes the
                     deny text names as a way forward. (`--permission-mode manual` reaches
                     this hook as `default`: research-2026-12-24-guard-refuse-by-mode.md.)
  dontAsk            a prompt or a refusal; nothing asked about was written.
  auto, plan         NOT PROVEN. No write landed, but the auto-mode classifier could not be
                     reached, so what follows when it approves a write this hook asks about
                     was not seen. If the ask turns out to be lost there, take both names
                     off ASK_MODES; no other code has to change.
A hook's "deny" held in all six modes.

Decisions: emit JSON only for ask/deny. For "no opinion", exit 0 with NO output — the
documented, version-independent defer (avoids the headless tool_deferred semantics of
permissionDecision:"defer").
"""
from __future__ import annotations
import sys, os, re, json, stat, unicodedata
from pathlib import Path

# Fail closed on any error this hook does not catch itself (constraint H2). A
# PreToolUse hook that exits 1 is a non-blocking error to Claude Code: the call
# goes ahead as if the hook had no opinion (FP-203, and the taint check that
# raised before any tier was decided, 2026-12-15). sys.excepthook is what Python
# calls with an uncaught exception just before it exits 1; it runs for errors at
# module level (the config-dir and hooks-dir setup below) as well as in main(),
# which a try/except around main() would miss. It prints a deny that names the
# error and leaves with os._exit(0): Claude Code reads the JSON only on exit 0,
# Python exits 1 once an excepthook returns, and os._exit does not depend on how
# a SystemExit raised inside the hook is treated. SystemExit, which emit() and
# defer() use, never reaches it. The line named is the last frame in this file
# (the innermost frame is often a stdlib one, e.g. posixpath.py), and control
# and format characters are dropped from the error text, as _clean() does below
# (which may not be defined yet when a module-level error lands here). Frames
# are matched on __file__ as given, not an abspath, which itself can raise. The
# remedy depends on where the error came from: one in main() came while judging
# this call (e.g. RecursionError on deeply nested stdin), so the next ordinary
# call is normally judged as usual (a bug in main() itself would not be, and the
# text says so); one in the module-level setup refuses every call until the
# environment is fixed. traceback is imported here, on the error path only: it
# costs ~2 ms per call at module level, and an import that fails here still
# ends in the exit 2 below.
def _deny_uncaught(exc_type, exc, tb):
    try:
        import traceback
        frames = [f for f in traceback.extract_tb(tb) if f.filename == __file__]
        where = frames[-1].lineno if frames else "?"
        what = "".join(" " if unicodedata.category(c) in ("Cc", "Cf", "Zl", "Zp") else c
                       for c in f"{exc_type.__name__}: {exc}"[:2000])
        what = " ".join(what.split())[:300]
        if any(f.name == "main" for f in frames):
            remedy = ("The error came while judging this call's input, so a call with "
                      "ordinary input should be judged as usual; if every call is refused "
                      "this way, the guard itself needs fixing, outside Claude.")
        else:
            remedy = ("It failed while setting up, so every call it gates (Bash, Edit, Write, "
                      "MultiEdit) will be refused the same way until the cause is fixed "
                      "outside Claude, in your own shell (for example the HOME or "
                      "CLAUDE_CONFIG_DIR setting, or a working directory that no longer "
                      "exists); retrying here will not help.")
        print(json.dumps({"hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason":
                f"The trusted-policy write guard (guard-trusted-writes.py) hit an error at "
                f"line {where} before it could judge this call ({what}), so it refuses the "
                f"call rather than let it through unchecked. {remedy}"}}))
        sys.stdout.flush()
    except BaseException:
        try:              # no deny could be printed: exit 2 still blocks the call
            os.write(2, b"guard-trusted-writes.py: internal error, refusing this call\n")
        finally:
            os._exit(2)
    os._exit(0)

sys.excepthook = _deny_uncaught

TAINT_DIR = Path(os.environ.get("CC_WEB_TAINT_DIR", "/tmp/cc-web-taint"))

def emit(decision, reason):
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": decision,
        "permissionDecisionReason": reason}}))
    sys.exit(0)

def defer():                      # no opinion -> normal flow (deny rules still apply)
    sys.exit(0)

# ── fetch log: name the web reads behind a taint ask ───────────────────────
# web-taint-mark.py appends one JSON line per fetch to the marker. Taint is the
# marker's EXISTENCE alone; this only enriches the ask text, so it reads the tail
# leniently (bad lines skipped) and never raises. Targets are model-chosen, so
# they are re-sanitized here too: control and format chars (ESC/ANSI, newlines,
# bidi overrides) stripped,
# each cut to 200 chars.
_LOG_TAIL_BYTES = 64 * 1024
_LOG_SHOWN = 5
_STRIP_CATS = {"Cc", "Cf", "Zl", "Zp"}   # same set as web-taint-mark.py's clean()

def _clean(s, limit=200) -> str:
    s = "".join(" " if unicodedata.category(c) in _STRIP_CATS else c for c in str(s))
    s = re.sub(r" {2,}", " ", s).strip()
    return s if len(s) <= limit else s[:limit - 1] + "…"

def fetch_summary(marker: Path) -> str:
    try:
        with open(marker, "rb") as f:
            f.seek(0, os.SEEK_END)
            size = f.tell()
            f.seek(max(0, size - _LOG_TAIL_BYTES))
            raw = f.read().decode("utf-8", "replace").splitlines()
        if size > _LOG_TAIL_BYTES:
            raw = raw[1:]                 # first line of a tail read may be partial
        events = []
        for ln in raw:
            try:
                ev = json.loads(ln)
            except Exception:
                continue
            if isinstance(ev, dict):
                events.append(ev)
        if not events:
            return f"\n(sources not recorded; marker: {marker})"
        n = len(events)
        more = "+" if size > _LOG_TAIL_BYTES else ""
        out = [f"\nWeb content this session ({n}{more} fetches, most recent last):"]
        for ev in events[-_LOG_SHOWN:]:
            t = _clean(ev.get("t", ""), 40)
            t = t[11:] if len(t) == 20 and t[10] == "T" else t   # HH:MM:SSZ
            out.append(f"  - {t} {_clean(ev.get('tool', '?'), 80)} {_clean(ev.get('target', ''))}")
        hidden = n - _LOG_SHOWN
        if hidden > 0 or more:
            out.append(f"({hidden if hidden > 0 else 0}{more} earlier not shown; full list: {marker})")
        else:
            out.append(f"(full list: {marker})")
        return "\n".join(out)
    except Exception:
        return f"\n(sources not recorded; marker: {marker})"

def taint_state(sid: str):
    """(tainted, error) for session `sid`. A marker that is not there
    (FileNotFoundError, which a missing taint dir also gives) is untainted, and so
    is a call with no usable session id, for which no marker can exist. Any
    other error (an unsearchable dir, a name too long, a dir path that is a file)
    is unknown: tainted is None and error names it, and the caller stops the call (H2).
    Called only once the call is known to be SOFT, so no HARD decision waits on
    it. os.stat rather than Path.exists(), which also returns False on some
    errors (ENOTDIR and ELOOP on Python 3.11), so it cannot tell a missing
    marker from one it cannot read."""
    if not sid:
        return False, None
    try:
        os.stat(TAINT_DIR / sid)
        return True, None
    except FileNotFoundError:
        return False, None
    except (OSError, ValueError) as e:
        return None, _clean(f"{type(e).__name__}: {e}", 300)

# The permission modes in which a SOFT write is asked about; in any other it is denied
# (header, "Modes"). It names the modes that ask, not the ones that lose the ask, so a
# new or renamed mode is refused (H2). NO_ASK_END names two of these: change both.
ASK_MODES = ("default", "acceptEdits", "dontAsk", "plan", "auto")

# The end of every deny given because the mode is off ASK_MODES.
NO_ASK_END = (
    "leave the file as it is, go on with the rest, and name the change in your report. Don't "
    "make it with another tool or a script. The owner can make it by hand, or have it made "
    "in `default` or `acceptEdits` mode, where the guard can ask. If the session is in one of "
    "those two already, the guard did not recognise it and needs fixing, outside Claude (its "
    "ASK_MODES, or how it reads permission_mode).")

# The deny for a Bash command that would ask, from a subagent or in a mode off
# ASK_MODES. It has to be enough to go on from, since the agent acts on it alone. It
# leaves out the ask's fetch list: those URLs and queries can carry web text, and this
# reader is a model that may have fetched nothing.
BASH_DENY = (
    "This Bash command looks like it writes something and names a trusted-policy file (a "
    "skill, memory, command or agent file, a CLAUDE.md, CLAUDE.local.md or AGENTS.md, or an "
    ".mdc rule), and {why}. The guard cannot tell from the text which file is written. "
    "{cause}, so the command is refused and nothing ran. Don't retry it as it is. In this "
    "session Bash must not change such a file, directly or through a script. If the command "
    "only reads or names the file, run the read and the write as two separate commands; if a "
    "read is refused on its own, use the Read tool. Put prose that names the file (a brief, a commit message), or "
    "a script that only reads it, in a file with the Write tool and pass that file by path, as "
    "in `git commit -F <file>`. Keep that file in this session's scratchpad, not named "
    "CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc and not below a folder named .claude, "
    "skills, memories, commands or agents: a command that names such a path can be refused "
    "again, and outside the scratchpad the Write can {write_too} too. If the command does "
    "change a policy file, {change}")

def soft_gate(sid: str, mode, what: str, review: str, bash: bool = False, subagent: bool = False):
    """Ask for a SOFT write when the session is web-tainted, or when its taint
    state cannot be read; return (no opinion) otherwise. Deny where it would ask when
    `mode` is off ASK_MODES, and for a subagent's Bash command. No deny rule names a
    SOFT path, so none backs the ask up, and it does not hold everywhere: see the
    header on modes."""
    tainted, err = taint_state(sid)
    if not (err or tainted):
        return
    can_ask = mode in ASK_MODES
    if not can_ask or (bash and subagent):
        why = (f"the guard could not read whether this session fetched web content ({err})"
               if err else "this session fetched web content")
        if can_ask:   # a subagent's Bash command
            text = BASH_DENY.format(
                why=why, write_too="ask",
                cause="The main thread would be asked; you are a subagent, whose prompt can "
                      "wait unseen",
                change="make that change with the Edit or Write tool, where the owner can be "
                       "asked. If no one may be there to answer, leave the file as it is, go on "
                       "with the rest, and name the change in your report.")
        else:
            cause = (f"In permission mode {_clean(mode, 40)}" if mode else
                     "With no permission mode named in this call"
                     ) + ", a question to the owner is not known to work"
            if bash:
                text = BASH_DENY.format(why=why, cause=cause, write_too="be refused",
                                        change=NO_ASK_END)
            else:
                text = (f"{why[0].upper()}{why[1:]}, and {what}. {cause}, so the write is "
                        f"refused and nothing changed. Don't retry it: {NO_ASK_END}")
        emit("deny", text + (" Name the guard's error in your report too, and leave the fix to "
                             "the owner, outside Claude." if err else ""))
    if err:
        emit("ask", f"The trusted-policy write guard could not read whether this session "
                    f"fetched web content ({err}), and {what}. Review it for {review} "
                    f"before allowing. To stop these asks, fix what the error names, "
                    f"outside Claude (for example a web-taint directory, {TAINT_DIR}, "
                    f"you cannot search, or a session id too long for a file name).")
    if tainted:
        emit("ask", f"This session fetched web content and {what}. Review it for {review} "
                    "before allowing." + fetch_summary(TAINT_DIR / sid))

# ── path classification for the FILE tools ──────────────────────────────────
HOME = Path.home()

def config_dir() -> Path:
    """The ONE global config dir: what the linker substitutes as {{CLAUDE_DIR}}.

    devcontainer-config/link-claude-home.sh uses DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}":
    an empty value falls back, `~` is NOT expanded, and there is no second dir. So
    ~/.claude is NOT global when CLAUDE_CONFIG_DIR points elsewhere (it falls to SOFT,
    since no deny rule covers it). This matches the linker for an unset, empty or
    absolute value. It DIFFERS for a relative value (including one that starts with a
    literal `~`): the linker substitutes the string as written, while this hook anchors
    it at the hook's own cwd with abspath(), so it can't match from anywhere.
    """
    cfg = os.environ.get("CLAUDE_CONFIG_DIR")
    return Path(os.path.abspath(cfg)) if cfg else HOME / ".claude"

def _safe_resolve(p: Path) -> Path:
    try: return p.resolve()
    except Exception: return p

CONFIG_DIR = config_dir()
# The dir both as written and resolved (it may itself be a symlink).
GLOBAL_DIRS = [CONFIG_DIR, _safe_resolve(CONFIG_DIR)]
# Where the deny-covered entries actually live. In the installed layout
# ~/.claude/hooks and ~/.claude/CLAUDE.md are symlinks into /opt/claude-workflows,
# so resolve() leaves GLOBAL_DIRS; these catch a candidate that resolves onto a
# link target (R4).
_HARD_FILE_TARGETS = {_safe_resolve(CONFIG_DIR / "CLAUDE.md"), _safe_resolve(HOME / "CLAUDE.md")}
try:
    _settings_names = {q.name for q in CONFIG_DIR.glob("settings*.json")}
except Exception:
    _settings_names = set()
for _n in {"settings.json", "settings.local.json"} | _settings_names:
    _HARD_FILE_TARGETS.add(_safe_resolve(CONFIG_DIR / _n))
_HARD_DIR_TARGETS = {_safe_resolve(CONFIG_DIR / "hooks")}
# N12 / Q-050: on a bare host ~/.claude/hooks is a REAL dir whose entries can be
# per-file symlinks into the checkout (README setup). Resolving only the directory
# misses them, so resolve each entry: a checkout file that IS a live hook is HARD
# (resolved tier -> deny). A regular-file copy resolves into the config dir itself,
# which leaves its checkout original out of the HARD tier, as intended (a
# CLAUDE.md original still falls to SOFT and asks when tainted).
# The `try` is per entry (C1): one unreadable entry (is_dir() raising
# PermissionError) must not stop the scan and leave the entries after it editable.
try:
    _hook_entries = list((CONFIG_DIR / "hooks").iterdir())
except Exception:
    _hook_entries = []
for _e in _hook_entries:
    _t = _safe_resolve(_e)
    try:
        (_HARD_DIR_TARGETS if _t.is_dir() else _HARD_FILE_TARGETS).add(_t)
    except Exception:
        _HARD_FILE_TARGETS.add(_t)   # unknown kind: still guard the exact target

def _rel_under(cand: Path, dirs):
    """Path of `cand` relative to the first of `dirs` that contains it, or None."""
    for g in dirs:
        try:
            return cand.relative_to(g)
        except ValueError:
            continue
    return None

def _is_hard(cand: Path, dirs) -> bool:
    """HARD == exactly what permissions.deny covers (hooks/wiring.json):
    {{CLAUDE_DIR}}/settings*.json, {{CLAUDE_DIR}}/hooks/**, {{CLAUDE_DIR}}/CLAUDE.md,
    ~/CLAUDE.md, with {{CLAUDE_DIR}} taken as each of `dirs`.

    Case-SENSITIVE, like the deny rules (N1): lowercasing here made
    ~/.claude/HOOKS/x and ~/.claude/SETTINGS.JSON "HARD", so the hook deferred onto
    a rule that does not name them and they got no gate at all."""
    rel = _rel_under(cand, dirs)
    if rel is not None and rel.parts:
        first = rel.parts[0]
        if first == "hooks":
            return True
        if len(rel.parts) == 1 and first.startswith("settings") and first.endswith(".json"):
            return True
        if len(rel.parts) == 1 and first == "CLAUDE.md":
            return True
    if cand.name == "CLAUDE.md" and cand.parent == HOME:
        return True
    return False

# ── linked worktrees under a `.claude/` dir (file tools only) ───────────────
# `.claude/worktrees/<name>/` (Claude Code's own) and `.claude/wt-*/` hold whole
# checkouts. This harness no longer makes `.claude/wt-*/` (the self-improvement
# loop moved to `.worktrees/si-wt-*` in 7b46a90e, the dev cycle's build loops use
# `.worktrees/` since b3e25cf1); the case stays for any such worktree, such as
# one left from before in this repo or another, so a write there is judged as it
# was when it was made (docs/working/research-2026-11-20-write-guard-wt-exemption.md).
# Without this, the blanket `.claude` SOFT rule makes every edit there ask once
# a session is web-tainted. A path inside one is classified by its path
# RELATIVE to the worktree root, but only when the root is
# a verified linked worktree; anything unverifiable keeps today's SOFT (H2).
_SOFT_SEGS = {"skills", "memories", "commands", "agents"}

def _is_soft_parts(parts) -> bool:
    """The SOFT name rules, applied to a sequence of path segments."""
    if not parts:
        return False
    low = [seg.lower() for seg in parts]
    name = low[-1]
    suffix = Path(name).suffix
    if set(low) & _SOFT_SEGS and suffix in (".md", ".txt", ""):
        return True
    if name in ("claude.md", "agents.md", "claude.local.md", "managed-settings.json") \
            or suffix == ".mdc":
        return True
    return ".claude" in low

def _worktree_root(cand: Path):
    """The innermost `.claude/wt-*` (e.g. a harness worktree from before
    `.worktrees/`) or `.claude/worktrees/<name>` (Claude Code's) prefix of `cand`
    (exact case: a case variant is not a worktree root and stays SOFT), or None.
    None too when a skills/agents/commands/memories segment (any case) sits above
    the root: a worktree nested in a policy folder keeps that folder's ask."""
    parts = cand.parts
    for i in range(len(parts) - 2, -1, -1):
        if parts[i] != ".claude":
            continue
        if {seg.lower() for seg in parts[:i]} & _SOFT_SEGS:
            return None
        nxt = parts[i + 1]
        if nxt.startswith("wt-") and len(parts) > i + 2:
            return Path(*parts[:i + 2])
        if nxt == "worktrees" and len(parts) > i + 3:
            return Path(*parts[:i + 3])
    return None

def _verified_worktree(root: Path):
    """The real path of `root` when it is a linked git worktree that is not in, at
    or holding the config dir, nor at or holding home; else None. Checked from the
    files git itself writes: `root/.git` is a regular file `gitdir: <G>`, G sits in
    a `worktrees/` dir, and G/gitdir points back at `root/.git`. Any error is None
    (not verified: stays SOFT)."""
    try:
        if not root.is_absolute():        # a relative candidate as written; its
            return None                   # resolved form is anchored at the hook's cwd
        if os.path.islink(root):          # a symlinked root may lead anywhere
            return None
        real = Path(os.path.realpath(root))
        dotgit = real / ".git"
        st = os.lstat(dotgit)
        if not stat.S_ISREG(st.st_mode) or st.st_size > 4096:
            return None
        with open(dotgit, encoding="utf-8") as f:
            line = f.readline().strip()
        if not line.startswith("gitdir: "):
            return None
        g = Path(line[len("gitdir: "):].strip())
        g = Path(os.path.realpath(g if g.is_absolute() else real / g))
        if g.parent.name != "worktrees" or not g.is_dir():
            return None
        gst = os.lstat(g / "gitdir")      # a FIFO here would block the hook
        if not stat.S_ISREG(gst.st_mode) or gst.st_size > 4096:
            return None
        with open(g / "gitdir", encoding="utf-8") as f:
            back = f.readline().strip()
        if not back:
            return None
        b = Path(back)        # a relative back-pointer is relative to G (worktree.useRelativePaths)
        if Path(os.path.realpath(b if b.is_absolute() else g / b)) != dotgit:
            return None
        # Never in, at or holding the config dir, nor at or holding home: their
        # SOFT-only files (memories, skills) keep the ask.
        for d in GLOBAL_DIRS:             # in, at, or holding the config dir
            if real == d or d in real.parents or real in d.parents:
                return None
        for h in (HOME, _safe_resolve(HOME)):   # at or holding home (~/CLAUDE.md)
            if real == h or real in h.parents:
                return None
        return real
    except Exception:
        return None

def _is_soft_rel(rel: Path) -> bool:
    """SOFT for a path relative to a worktree root: the SOFT name rules
    (_is_soft_parts), plus the root's own `hooks/`, `settings*.json` and `.git` (in
    this repo a checkout's root `hooks/` is the harness's own and a root
    settings*.json is the shape of a config dir; `.git` redirects git's hooks)."""
    if not rel.parts or rel.parts[0] == "..":
        return True                       # the root itself, or above it
    low = [seg.lower() for seg in rel.parts]
    if low[0] in ("hooks", ".git"):
        return True
    if len(low) == 1 and low[0].startswith("settings") and low[0].endswith(".json"):
        return True
    return _is_soft_parts(rel.parts)

def _is_soft_path(cand: Path) -> bool:
    """SOFT for `cand`. Inside a verified linked worktree under `.claude/`, judged
    relative to the root both AS WRITTEN (a symlinked CLAUDE.md or hooks/ keeps its
    policy name) and RESOLVED (a link out of the worktree keeps the ask); SOFT if
    either is. Anything that errors is SOFT (H2)."""
    try:
        root = _worktree_root(cand)
        real = _verified_worktree(root) if root is not None else None
        if real is None:
            return _is_soft_parts(cand.parts)
        try:
            lexical = Path(os.path.normpath(cand)).relative_to(os.path.normpath(root))
            resolved = Path(os.path.realpath(cand)).relative_to(real)
        except ValueError:
            return True                   # leaves its worktree: SOFT
        return _is_soft_rel(lexical) or _is_soft_rel(resolved)
    except Exception:
        return True

def classify_path(fp: str) -> str:
    """"hard" (a deny rule names this string: defer), "hard-dotdot" (an absolute
    or `~` spelling with `..` that is HARD as given or once folded: under the
    config dir as written or resolved, or the home directory's CLAUDE.md,
    whatever file it really names; no deny rule names it as given (Claude
    Code 2.1.347 folds it first, see the header): deny, with the respelling
    text), "hard-resolved" (any other path that is HARD:
    as given under the config dir's resolved form, or only after resolve(),
    which is where every relative path that is HARD lands: deny), "soft", or
    "none"."""
    p = Path(os.path.expanduser(str(fp)))
    # pathlib already collapses `//` and `/./`; normpath also folds `..` lexically,
    # so `~/.claude/x/../CLAUDE.md` is seen as `~/.claude/CLAUDE.md` (R4).
    norm = Path(os.path.normpath(str(p)))
    rp = _safe_resolve(p)
    cands = (p, norm, rp)
    # HARD first, on EVERY candidate: a HARD path must never reach the "ask" below
    # (the deny rule decides it; see the header on #39344).
    # (a) As given, under the config dir as the deny rules spell it: covered. Never
    # defer on a `..` spelling (N13): the kernel applies `..` after following a
    # symlink, so for a caller that writes the path as given, the folded string
    # need not be the file written. Deny it here instead. Claude Code 2.1.347
    # never sends one: it folds `..` before the hook, writes at the folded path,
    # and a deny rule matches that (2026-12-15 Edit-deny probes); this branch is
    # for other callers and later releases. This also denies a `..` spelling
    # whose kernel target is SOFT or ordinary (e.g. `hooks/../skills/s/SKILL.md`);
    # the deny text tells the caller to respell it without `..`.
    dotdot = ".." in p.parts
    for cand in (p, norm):
        if _is_hard(cand, [CONFIG_DIR]):
            return "hard-dotdot" if dotdot else "hard"
    # The same `..` case spelled by the config dir's resolved form: it reads as a
    # policy file once folded, and its real target need not be one.
    if dotdot and any(_is_hard(cand, GLOBAL_DIRS) for cand in (p, norm)):
        return "hard-dotdot"
    # (b) Only via the config dir's resolved form, only after resolve(), or onto the
    # target of a symlinked global entry (R4): no deny rule names this string.
    for cand in cands:
        if _is_hard(cand, GLOBAL_DIRS):
            return "hard-resolved"
    if rp in _HARD_FILE_TARGETS or any(rp == d or d in rp.parents for d in _HARD_DIR_TARGETS):
        return "hard-resolved"
    # SOFT. A project's own .claude/ (settings, hooks) lands here (Q-026), and so does
    # managed-settings.json: no deny rule names it, so deferring would leave it ungated.
    # Case-folded on purpose: SOFT stops a write only in a session that is tainted, or
    # whose taint cannot be read, so over-matching costs at most an extra ask (a deny in
    # a mode off ASK_MODES).
    # A candidate inside a verified linked worktree under `.claude/` is judged by its
    # path relative to that worktree (_is_soft_path); any candidate SOFT is SOFT.
    # A relative path is also judged in its absolute, unresolved form (anchored at the
    # hook's cwd), so a symlinked root settings.json keeps its ask (SOFT only: the
    # HARD candidates above are unchanged). abspath needs the cwd: if it is gone
    # (getcwd raises), the path cannot be judged, so it is SOFT (H2: fail closed).
    try:
        absp = Path(os.path.abspath(str(p)))
    except Exception:
        return "soft"
    for cand in cands + (absp,):
        if _is_soft_path(cand):
            return "soft"
    return "none"

# ── this session's scratch folders (file tools only) ────────────────────────
def _scratch_roots(data):
    """(base, rest) pairs: this session's scratch folders are base/rest. `base` may
    be reached through a link (macOS's /tmp); nothing in `rest` may be one.

    Measured on Claude Code 2.1.358 (docs/working/research-2026-12-24-guard-pass-
    scratch-files.md): the scratch folder is <tmp>/claude-<uid>/s/<N>/scratchpad, N
    being the first 8 bytes of sha256(session_id) as a number, modulo 10**12, in 12
    digits; before 2.1.336 it was <tmp>/claude-<uid>/<project>/<session_id>/scratchpad,
    where <project> also names the transcript's folder (drop that form once Claude Code
    no longer names it). <tmp> is /tmp, or CLAUDE_CODE_TMPDIR when set (inferred from
    another temp folder that moves with it). A background session's hooks get
    CLAUDE_JOB_DIR, its own job folder."""
    roots = []
    sid = data.get("session_id")
    if isinstance(sid, str) and re.fullmatch(r"[A-Za-z0-9_-]+", sid):
        import hashlib                    # here, not above: only a SOFT write needs it
        n = int.from_bytes(hashlib.sha256(sid.encode()).digest()[:8], "big") % 10**12
        tmp = Path(os.environ.get("CLAUDE_CODE_TMPDIR") or "/tmp")
        user = f"claude-{os.getuid()}"
        roots.append((tmp, Path(user, "s", f"{n:012d}", "scratchpad")))
        project = Path(str(data.get("transcript_path") or "")).parent.name
        if project and project != "..":
            roots.append((tmp, Path(user, project, sid, "scratchpad")))
    job = Path(os.path.normpath(os.environ.get("CLAUDE_JOB_DIR") or "."))
    if job.parent in [d / "jobs" for d in GLOBAL_DIRS]:
        roots.append((CONFIG_DIR, Path("jobs", job.name, "tmp")))
    return roots

def _under_worktree(path: Path, root: Path) -> bool:
    """True when a folder from `path`'s own up to `root` holds a `.git` that is not a
    real directory: a linked worktree's is a regular file, and any other kind cannot
    be judged. An lstat error other than "not there" is the caller's to catch.
    Not _verified_worktree: there a worktree loosens the rule and must be proved; here
    it keeps the ask, so doubt counts as one."""
    for d in path.parents:
        try:
            if not stat.S_ISDIR(os.lstat(d / ".git").st_mode):
                return True
        except FileNotFoundError:
            pass
        if d == root:
            return False
    return True                           # never met root: not judged

def _in_own_scratch(fp: str, data) -> bool:
    """True when `fp` is a plain file of this session's scratch folders (header,
    "Scratch"). Called only for a SOFT path. Any error is False: the ask stays (H2)."""
    try:
        written = Path(os.path.expanduser(fp))
        if not written.is_absolute() or ".." in written.parts:
            return False
        real = Path(os.path.realpath(written))
        try:
            st = os.lstat(real)           # still a link here: a loop
            if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1:
                return False
        except FileNotFoundError:
            pass                          # a new file
        for base, rest in _scratch_roots(data):
            if not base.is_absolute():
                continue
            real_root = Path(os.path.realpath(base)) / rest
            if real_root not in real.parents:
                continue
            for root in (base / rest, real_root):
                if root in written.parents:
                    return not (_under_worktree(written, root)
                                or _under_worktree(real, real_root))
        return False
    except Exception:
        return False

# ── write-intent detection for the BASH tool ───────────────────────────────
# TODO(N2): command TEXT that writes a global policy file but carries no
# indicator token the co-occurrence rules below look for, so it is not denied
# (pre-existing; code-review 2026-09-21 iteration 2, N2). The first two shapes
# name a CLAUDE.md, so they are SOFT (stopped when tainted, Q-035); the rest get no
# opinion. The line on bare names and the last one are about a policy file in any
# folder, and what they lack is the name:
#   - a bare `cd; echo x > CLAUDE.md` (cd to home with no `~`);
#   - `/home/$USER/CLAUDE.md`;
#   - a globbed or quoted `.claude` name: `~/.clau*/settings.json`,
#     `~/.cl""aude/...`, `D=.cl; ~/${D}aude/...`, `~/.claude/"settings".json`,
#     `hoo"ks"`;
#   - a bare instruction-file name the text does not hold whole, in any folder:
#     `{CLAUDE,AGENTS}.md`, `*.md`, `CLAU""DE.md`;
#   - `/opt/claude-workflows/hooks/...` (the payload, by its real path);
#   - whole-tree copies into the config dir: `cp -r dir/. ~/.claude/`,
#     `rsync -a dir/ ~/.claude/`, `cd ~/.claude && cp /tmp/p/* .`. These
#     replace settings.json (hook wiring + deny list) with no gate, even tainted;
#   - the same into any other folder (`cp -r <scratch>/x/. <repo>/`), where a policy
#     file in the copied folder is not named.
# Security's suggested direction: write primitive + CFG_INDICATOR -> HARD.
# TODO(A8): write primitives not recognised here (predates Q-035; code-review
# 2026-09-21 A8): `ln -sf`, `curl -o`, `wget -O`, `tar -C` / `tar -x`,
# `unzip -d`, `sponge`, `python3 script.py` (non-inline interpreters),
# a program on stdin (`python3 - <<'EOF'`), `perl -i -pe`, `sed --in-place`,
# `sed 's/a;/b/' -i` (a `;`, `|` or `&` before the `-i`), `patch`,
# `git checkout` / `git restore` over a tracked policy file, and
# `git config --global`. A command that writes only through these gets no
# opinion from this hook.
WRITE_PRIMITIVE = re.compile(
    # >, >>, 1>, 2>, &> and >&FILE to a file. Only a digit or `-` after `>&`
    # is an fd duplicate/close (2>&1, >&2, >&-); `>& word` writes to `word`.
    r">>?(?!&\s*(?:\d|-)|\s*/dev/null\b)"
    r"|\btee\b|\bsed\b[^\n|;&]*\s-\w*i\w*\b"       # tee, sed -i
    r"|\bdd\b[^\n]*\bof=|\btruncate\b"             # dd of=, truncate
    r"|\b(cp|mv|install|rsync)\b"                  # copy/move/install (dest ambiguous)
    r"|\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b"  # inline interpreters
)

# Bash is classified by command TEXT, which the shell can spell many ways
# ("$HOME"/CLAUDE.md, ~//CLAUDE.md, H=~; ... $H/CLAUDE.md, cd ~/.claude && ...).
# So the global tier is decided by CO-OCCURRENCE, not by an exact path spelling:
# a home/global indicator ANYWHERE in the command, together with a policy-file
# name, is HARD (R1, A10). Deliberately conservative.
_HOME_INDICATORS = [r"~", r"\$HOME\b", r"\$\{[!#]?HOME\b", r"\.claude\b",
                    r"global-instructions", r"CLAUDE_CONFIG_DIR"]
# `.claude` / the config dir is the indicator for settings/hooks: `~` alone plus
# the word "hooks" is too weak a signal to deny on.
_CFG_INDICATORS = [r"\.claude\b", r"CLAUDE_CONFIG_DIR"]
for _lit in {str(HOME).rstrip("/"), str(CONFIG_DIR).rstrip("/")}:
    if _lit:                      # HOME="/" would make this empty and match everything
        _HOME_INDICATORS.append(re.escape(_lit))
if str(CONFIG_DIR).rstrip("/"):
    _CFG_INDICATORS.append(re.escape(str(CONFIG_DIR).rstrip("/")))
HOME_INDICATOR = re.compile("|".join(_HOME_INDICATORS), re.I)
CFG_INDICATOR = re.compile("|".join(_CFG_INDICATORS), re.I)
CLAUDE_MD = re.compile(r"claude\.md", re.I)
SETTINGS_OR_HOOKS = re.compile(r"settings[\w.-]*\.json|\bhooks\b", re.I)
HARD_FRAG = re.compile(r"\.claude/hooks(/|\b)|\.claude/settings|managed-settings", re.I)
# What may stand before a bare instruction-file name: characters a shell lets
# directly precede it in a write, less those that mostly mark a mention, and a
# redirect operator (`>[|&!]*`: `>|`, `>&`, zsh's `>!`). `|` and `&` count only
# after a `>`, or `rg 'a|CLAUDE.md' > hits` would be stopped. The header says what
# is left out.
SOFT_FRAG = re.compile(
    r"\.claude/(skills|memories|commands|agents)"
    r"|(^|[\s\"'=/\\{},)]|>[|&!]*)(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)", re.I)

def bash_targets(cmd: str):
    has_write = bool(WRITE_PRIMITIVE.search(cmd))
    if not has_write:
        return None
    if HARD_FRAG.search(cmd):
        return "hard"
    # R1 / Q-035: CLAUDE.md plus any home/global indicator -> the global file may be meant.
    if CLAUDE_MD.search(cmd) and HOME_INDICATOR.search(cmd):
        return "hard"
    # A10: settings*.json / hooks plus the config dir named anywhere.
    if SETTINGS_OR_HOOKS.search(cmd) and CFG_INDICATOR.search(cmd):
        return "hard"
    # Only a CLAUDE.md with NO home/global indicator anywhere reaches SOFT (Q-035).
    if SOFT_FRAG.search(cmd):
        return "soft"
    return None

# ── main ────────────────────────────────────────────────────────────────────
def main():
    # Only a malformed document defers (JSONDecodeError and UnicodeDecodeError are
    # both ValueError). Anything else, e.g. RecursionError on deeply nested but
    # well-formed input, which could carry a HARD-tier write, or an unreadable
    # stdin, goes to _deny_uncaught (H2). The bytes are decoded as UTF-8 here, as
    # Claude Code sends them, not with the locale's codec: an ASCII codec
    # (PYTHONIOENCODING=ascii) would raise UnicodeDecodeError on a valid HARD
    # payload that holds one non-ASCII character, and that would defer.
    # Not covered, all ValueError and so deferred: an integer literal past
    # Python's 4300-digit limit, a byte that is not UTF-8, a UTF-8 BOM before the
    # document. Claude Code's JSON.stringify output, written as UTF-8, has none.
    try:
        data = json.loads(sys.stdin.buffer.read().decode("utf-8"))
    except ValueError:
        defer()
    if not isinstance(data, dict):  # valid JSON but not an object ([] / "x"): no opinion
        defer()
    tool = data.get("tool_name", "")
    ti = data.get("tool_input", {}) or {}
    if not isinstance(ti, dict):    # e.g. tool_input as a bare string: no opinion
        defer()
    sid = re.sub(r"[^A-Za-z0-9_-]", "", str(data.get("session_id", "")))
    mode = data.get("permission_mode")
    # Taint is read only in the SOFT branches (soft_gate), after every HARD
    # branch has decided: a taint check that raises cannot touch a HARD decision.

    if tool == "Bash":
        cmd = str(ti.get("command", ""))
        tier = bash_targets(cmd)
        if tier == "hard":
            # deny rules don't cover Bash-mediated writes; block outright.
            # "deny" wins over any auto-approve hook's "allow" (deny > ... > allow).
            # One text for every target (A1): command text can't tell a project's
            # own .claude/ from the global one, so the reason must be true for both.
            # A2: the only file it suggests writing is prose passed as data. A script
            # appears only as a READ route (F-022: read-only commands with a quoted `>`
            # or `python3 -c` are denied too), with the caveat that a writing script
            # breaks the rule: the A8 gap stays a breach, never a suggested route.
            # Off ASK_MODES the file tools refuse a project's own files in a session that
            # is tainted, or whose taint cannot be read, so the text says when they work
            # and what to do when they refuse. It does not read the taint.
            only_clean = ("" if mode in ASK_MODES else
                          ", but only if this session fetched no web content: if it did, or "
                          "that tool refuses, leave the file as it is and name the change in your report")
            emit("deny", "Bash write that names a protected policy file (.claude hooks or settings, "
                         "or a CLAUDE.md next to a home or .claude reference). Bash can't write these. "
                         "For a project's or worktree's own .claude/ files or CLAUDE.md, use the Edit "
                         f"or Write tool{only_clean}. "
                         "For global ones (~/.claude, ~/CLAUDE.md), make the change outside Claude, in your own editor or shell, and review it there. If the "
                         "command only reads or tests these files, read them with the Read tool, or "
                         "write the check to a script file with the Write tool and run it by path; that "
                         "route is for reads only, and a script that writes these files breaks the same "
                         "rule. If the "
                         "path only appears in prose, such as a commit message or PR body, put that "
                         "prose in a file with the Write tool and pass it with `git commit -F <file>` "
                         "or `--body-file <file>`.")
        if tier == "soft":
            soft_gate(sid, mode, "this Bash command writes to a trusted-policy file",
                      "injected content", bash=True,
                      # Claude Code sets agent_id only for a subagent's call; agent_type
                      # is also set on the main thread of an --agent session. Absent, as
                      # in a release that drops it, means ask.
                      subagent=bool(data.get("agent_id")))
        defer()

    if tool in ("Edit", "Write", "MultiEdit"):
        fp = ti.get("file_path") or ti.get("path") or ""
        if not fp:
            defer()
        # A value that is not a string (and not empty or false, which deferred
        # above) is judged, and named in the reasons below, by its string form:
        # Path(5) raises, and a hook that exits 1 blocks nothing.
        fp = str(fp)
        tier = classify_path(fp)
        if tier == "hard":
            # Do not "ask": the deny rule decides this one (header, #39344).
            # Defer and let the deny rule, which names this path, block it.
            defer()
        # Both deny classes: no deny rule names this spelling, so a defer is a
        # gate only where Claude Code itself folds or resolves it (measured on
        # 2.1.347, header), and an ask is wrong for a HARD target. Deny outright.
        # N15: do not point at the config-dir spelling: permissions.deny blocks it.
        # Every reason names the file by its folded, absolute form: its own last
        # segment unless the path ends in `..` (any class can, relative or not),
        # and then the folder that `..` leads to.
        try:
            name = Path(os.path.abspath(os.path.expanduser(fp))).name
        except Exception:   # no cwd to anchor a relative path
            name = Path(fp).name
        if tier == "hard-dotdot":
            # N13: the `..` spelling reads as a protected file, or passes through
            # the global hooks folder, but its real target may be an ordinary
            # file, so name the respelling route. A `..` path that is HARD only
            # once resolved is "hard-resolved": a relative one, or one that
            # reaches the file through a symlink, which folded by hand would
            # name another file.
            emit("deny", f"This path ({name}) is spelled with `..` and reads as a "
                         "global hook, settings or CLAUDE.md (or as a path through the global "
                         "hooks folder), so Claude's file tools will not "
                         "edit it by that spelling. If the real file is not one of those, "
                         "spell its path without `..`. If it is, don't use Bash for it either: "
                         "make the change outside Claude, in your own editor or shell, and "
                         "review it there.")
        if tier == "hard-resolved":
            emit("deny", f"This path is a live protected policy file ({name}: a global "
                         "hook, settings or CLAUDE.md, reached here by a spelling other than "
                         "its usual one: its real path, a symlink or a relative path), so "
                         "Claude's file tools cannot edit it. Don't use Bash for it "
                         "either: make the change outside Claude, in your own editor or shell, "
                         "and review it there.")
        if tier == "soft" and not _in_own_scratch(fp, data):
            soft_gate(sid, mode, f"this write targets a trusted-policy file ({name})",
                      "injected instructions")
        defer()

    defer()

if __name__ == "__main__":
    main()
