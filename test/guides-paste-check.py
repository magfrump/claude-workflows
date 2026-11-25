#!/usr/bin/env python3
"""Paste check for the fenced shell blocks of guides/*.md (run by guides-paste-check.bats).

Each block a reader would paste is fed to an interactive zsh twice, line by
line on stdin: with interactive_comments off (zsh's default: a `# note` after a
command becomes arguments, and a `#` line's words are parsed as shell) and on
(how bash reads it). It passes when both runs log the same commands and
arguments and print the same lines on stdout and on stderr, and the comments-on
run has something to compare and nothing on stderr but zsh's refusal of a
redirect (see below).

What keeps a block from running a program or writing a file: the zsh is a
restricted shell (its RESTRICTED option, set before the block is read; setopt
is then disabled). It refuses to run a command whose name holds a `/`, to
redirect output to a file and to change PATH. PATH is /nonexistent, so a bare
command name reaches command_not_found_handler, which logs it. Every builtin
outside KEEP is disabled, so it is logged too, and no builtin in KEEP can run
a program or write a file. A path the block writes out plainly (REL, ABS) is a
function that logs, which is how `~/.claude/scripts/board.sh answer` is
compared like any command. HOME, TMPDIR and the working directory are temp
dirs. zsh runs in a session of its own, which is killed whole after each run,
so a loop the block forks does not outlive it; the run waits for the block's
background jobs (not a disowned one) before it ends; and what one run may
write to its stdout, stderr or log is capped at CAP bytes. This guards against
slips in a guide; it is not a sandbox for hostile text.

What that costs:
- A path used as a command in a form REL and ABS do not see (built from a
  variable, quoted with a blank in it) is refused by zsh, and the block fails
  as one the check cannot model. So does any other block whose comments-on run
  prints to stderr: an error from a builtin, a line that sets PATH, `echo >&2`.
- A line that redirects output to a file is refused by zsh in both runs, so its
  command is not compared. The block's result line counts those lines, and a
  `#` after a redirect on one line (with its `\` continuations) fails the block
  by a text rule.
- A stand-in prints nothing and returns 0, so a loop that waits on a command
  may never end; a block that does not end within the timeout fails.
- A block can still read real files (`< /etc/hosts`, a glob over `/usr`).

Output: one line per fence that is pasted, left out or failed, `PASS|FAIL|LEFT
OUT guides/NAME:LINE (first line)`, with the reasons indented under it, then a
summary line; a list entry that matches no fence is a FAIL line that names this
file instead of a guide.
Exit: 0 every block passes; 1 a block fails, a fence is not classed or never
closes, a guide cannot be read, or a list entry matches no fence; 2 nothing was
pasted (no zsh, no readable directory, no shell block), whatever else failed.
"""
import argparse, collections, os, re, resource, shlex, shutil, signal, subprocess, sys, tempfile, time

SHELL_TAGS = {'bash', 'sh', 'zsh', 'shell'}                  # pasted
OTHER_TAGS = {'json', 'markdown', 'python', 'text', 'yaml'}  # not shell
# A fence with no tag is classed below, by guide and by how its first line
# starts. A new fence needs no entry: tag it (`sh` to paste, `text` otherwise).
UNTAGGED_PASTED = (
    ('cross-project-board.md', '~/.claude/scripts/board.sh; echo'),
    ('cross-project-board.md', '~/.claude/scripts/board.sh answer PROJECT'),
    ('cross-project-board.md', '# save the listing'),
    ('harness-feedback.md', '# creates docs/harness-feedback.md'),
    ('harness-feedback.md', 'scripts/harness-feedback.py ingest'),
    ('harness-feedback.md', 'scripts/harness-feedback.py rename'),
)
# Blocks that are not pasted, tagged or not, each with what it is.
NOT_PASTED = {
    ('convention-changes.md', 'mig ID CONVENTION'): 'a line format',
    ('cross-project-board.md', '# one absolute repo path per line'): 'a file excerpt',
    ('cross-project-board.md', '== /home/me/code/other-project'): 'sample output',
    ('cross-project-board.md', '~/.claude/scripts/board.sh html [OUT]'): 'a synopsis: zsh reads the optional [OUT] as a pattern',
    ('harness-feedback.md', '- harness feedback, pr-prep (fails)'): 'a file excerpt',
    ('parallel-sessions.md', 'Follow the research-plan-implement workflow.'): 'a prompt',
    ('pr-prep-quick-ref.md', '## What this does'): 'a template',
    ('self-eval-baseline.md', '/self-eval '): 'a slash command',
    ('skill-format-audit.md', 'skill-name/'): 'a directory tree',
    ('skill-format-audit.md', 'ui-visual-review/'): 'a directory tree',
    ('skill-trigger-guide.md', 'code-review ──orchestrates──►'): 'a diagram',
    ('subtraction-checklist.md', 'After merge:'): 'a checklist',
    ('test-hermeticity.md', 'setup() {'): 'a bats file excerpt: it defines a function and runs nothing',
    ('test-hermeticity.md', '# @network: allowed'): 'a file excerpt',
    ('validation-gates.md', 'REJECTED: files outside declared scope:'): 'sample output',
    ('workflow-selection.md', 'Is this a brand-new or unfamiliar codebase?'): 'a diagram',
}
KEEP = ': [ break continue echo export false let local print printf pwd read return shift test true typeset unset wait'
MARK, END = '___PASTE_BLOCK___', '___PASTE_END___'
CAP = 1 << 20  # bytes one run may write to its stdout, its stderr or its log
# Fd 3 is the log: opened before the shell is restricted, which a redirect to the log file after it would not be.
PREAMBLE = r'''emulate -R zsh
unsetopt prompt_sp prompt_cr monitor
PS1= PS2= PS3= PS4= RPS1= RPS2=
unalias -m '*'
unfunction -m '*'
exec 3>>"$PASTE_LOG"
_paste_log() { local a s="CMD $1"; shift; for a in "$@"; do s+=" [$a]"; done; print -u3 -r -- "$s"; return 0 }
command_not_found_handler() { _paste_log "$@" }
%s
PATH=/nonexistent TMPPREFIX=$TMPDIR/zsh
setopt restricted
%s interactive_comments
_paste_keep=(%s)
disable ${(k)builtins:|_paste_keep}
unset _paste_keep
print -u2 -r -- %s
'''
REDIRECT_REFUSED = 'zsh: writing redirection not allowed in restricted mode'
# A path word: at the start of a line or after a blank, a quote or one of = ; | & ( { ` !
REL = re.compile(r'(?:(?<=[\s"\'=;|&({`!])|^)((?:~|\$HOME|\$\{HOME\})/[\w.*/+-]+|[\w.*][\w.*+-]*/[\w.*/+-]*)', re.M)
ABS = re.compile(r'(?:(?<=[\s"\'=;|&({`!])|^)(/+[\w.+-]+(?:/+[\w.+-]+)*)', re.M)
PLACEHOLDER = re.compile(r'<(\w[\w-]*(?: [\w-]+)*)>')
# On a line that is not a `#` line (its `\` continuations joined): a redirect, then a `#` after a blank.
NOTE_AFTER_REDIRECT = re.compile(r'^[ \t]*[^#\s][^\n]*>[^\n#]*[ \t]#(?:[ \t][^\n]*)?$', re.M)


def fences(path):
    """Return (line of the opening fence, tag, body lines) per fence; a fence left open has the tag None."""
    found, opened = [], None
    for i, line in enumerate(open(path, encoding='utf-8'), 1):
        s = line.rstrip('\n')
        m = re.match(r'^(\s*)(`{3,}|~{3,})(.*)$', s)
        if opened is None and m:
            opened = (i, m.group(2), len(m.group(1)), (m.group(3).split() or [''])[0].lower(), [])
        elif opened and m and m.group(2).startswith(opened[1]) and not m.group(3).strip():
            start, _, indent, tag, body = opened
            found.append((start, tag, [b[indent:] if not b[:indent].strip() else b for b in body]))
            opened = None
        elif opened:
            opened[4].append(s)
    if opened:
        found.append((opened[0], None, opened[4]))
    return found


def run(zsh, text, comments_on, root, timeout):
    """Paste text into zsh under root; return what it logged and printed, or a string saying why it did not end."""
    shutil.rmtree(root, ignore_errors=True)
    home, cwd, tmp, log, out, err, fed = (os.path.join(root, d) for d in ('home', 'cwd', 'tmp', 'log', 'out', 'err', 'in'))
    for d in (home, cwd, tmp):
        os.makedirs(d)
    open(log, 'w').close()
    names, files = set(ABS.findall(text)), set()
    for w in REL.findall(text):
        word = re.sub(r'^(?:~|\$HOME|\$\{HOME\})(?=/)', lambda m: home, w)  # as zsh expands it
        if '*' not in w and not w.endswith('/'):
            names.add(word)  # a function of that name logs where a file of that name would run
        if '..' not in w.split('/'):
            files.add(os.path.join(cwd, word).replace('*', 'x'))  # exists, so a glob over it has a match
    for p in sorted(files, key=len, reverse=True):  # deepest first, so a parent is a directory
        if p.endswith('/'):
            os.makedirs(p, exist_ok=True)
        elif not os.path.exists(p):
            os.makedirs(os.path.dirname(p), exist_ok=True)
            open(p, 'w').close()
    funcs = 'function %s { _paste_log "$0" "$@" }' % ' '.join(shlex.quote(n) for n in sorted(names)) if names else ''
    # After the block: wait for its background jobs, so what they log does not depend on timing, and
    # say that its last line was reached, which an open quote or here-document would swallow.
    with open(fed, 'w', encoding='utf-8') as f:
        f.write(PREAMBLE % (funcs, 'setopt' if comments_on else 'unsetopt', KEEP, MARK) + text + f'\nwait\nprint -u2 -r -- {END}\n')
    env = {'HOME': home, 'TMPDIR': tmp, 'PASTE_LOG': log, 'PATH': '/nonexistent', 'TERM': 'dumb', 'LC_ALL': 'C.UTF-8'}
    # A session of its own, so killpg reaches every process the block forked; files, not pipes, so
    # nothing the block leaves behind can hold the run open and RLIMIT_FSIZE caps what it writes.
    with open(fed, 'rb') as i, open(out, 'wb') as o, open(err, 'wb') as e:
        proc = subprocess.Popen([zsh, '-f', '-i'], stdin=i, stdout=o, stderr=e, cwd=cwd, env=env, start_new_session=True,
                                preexec_fn=lambda: resource.setrlimit(resource.RLIMIT_FSIZE, (CAP, CAP)))
        ended, deadline = f'did not finish in {timeout} s', time.monotonic() + timeout
        while ended and time.monotonic() < deadline:
            # WNOWAIT leaves zsh unreaped, so its process group id cannot have passed to another process when killpg runs.
            if os.waitid(os.P_PID, proc.pid, os.WEXITED | os.WNOWAIT | os.WNOHANG):
                ended = ''
            else:
                time.sleep(0.002)
        os.killpg(proc.pid, signal.SIGKILL)
        proc.wait()
    read = {}
    for name in (log, out, err):
        if not ended and os.path.getsize(name) >= CAP:
            ended = f'wrote {CAP} bytes or more to its {os.path.basename(name)}'
        with open(name, encoding='utf-8', errors='replace') as f:
            read[name] = f.read()
    if ended:
        return ended
    stderr = [l.replace(root, 'ROOT') for l in read[err].split(MARK, 1)[-1].splitlines() if l.strip()]
    return {'commands': collections.Counter(read[log].splitlines()), 'output': read[out],
            'errors': collections.Counter(l for l in stderr if l != END), 'reached_end': END in stderr}


def check(zsh, body, root, timeout):
    """Return (the reasons a block fails, [] when it passes; how many redirect lines zsh refused)."""
    # A <placeholder> is a redirect to zsh; stand a plain word in for it, as a reader would.
    text = PLACEHOLDER.sub(lambda m: m.group(1).replace(' ', '-') + '-placeholder', '\n'.join(body))
    note = NOTE_AFTER_REDIRECT.search(text.replace('\\\n', ' '))
    if note:
        return [f'a `#` after a redirect on one line, which the check cannot run to see what the note does: {note.group(0).strip()}'], 0
    runs = {}
    for mode in ('on', 'off'):
        runs[mode] = run(zsh, text, mode == 'on', root, timeout)
        if isinstance(runs[mode], str):
            return [f'{runs[mode]} with comments {mode}: nothing was compared'], 0
    on, off = runs['on'], runs['off']
    why = [f'stderr even with comments on, so the check cannot model the block (reword the line, or list the block in NOT_PASTED): {e}'
           for e in sorted(on['errors']) if e != REDIRECT_REFUSED]
    if not on['reached_end']:
        why.append('its last line is never reached even with comments on: a quote or a here-document is left open')
    if not on['commands'] and not on['output']:
        why.append('nothing to compare: with comments on it runs no command and prints nothing')
    modelled = len(why)
    if on['reached_end'] and not off['reached_end']:
        why.append('with comments off its last line is never reached: a `#` line opens a quote that is never closed')
    # Counted, not ordered: the members of a pipeline log at once. The `#`
    # pseudo-command a comment line logs with comments off is the one expected difference.
    ran = collections.Counter({c: n for c, n in off['commands'].items() if c != 'CMD #' and not c.startswith('CMD # ')})
    why += [f'only with comments on:  {c}' for c in sorted((on['commands'] - ran).elements())]
    why += [f'only with comments off: {c}' for c in sorted((ran - on['commands']).elements())]
    why += [f'stderr only with comments off: {e}' for e in sorted((off['errors'] - on['errors']).elements())]
    why += [f'stderr only with comments on:  {e}' for e in sorted((on['errors'] - off['errors']).elements())]
    if on['output'] != off['output']:
        why.append(f'output differs: {on["output"]!r} with comments on, {off["output"]!r} off')
    if len(why) > modelled:
        why.append('to fix: put the note on a `#` line of its own above the command if its words are plain, '
                   'otherwise in a sentence beside the block (guides/README.md)')
    return [w.replace(root, 'ROOT') for w in why], on['errors'][REDIRECT_REFUSED]


def listed(table, name, first):
    return next((k for k in table if k[0] == name and first.startswith(k[1])), None)


def seconds(text):
    if not text.isdigit() or int(text) < 1:
        raise argparse.ArgumentTypeError('a whole number of seconds, 1 or more')
    return int(text)


def main():
    ap = argparse.ArgumentParser(description='Paste every shell block of guides/ into zsh. GUIDES is guides/ or a copy of '
                                             'it: the lists in this file are for that directory, and locations print as guides/NAME:LINE.')
    ap.add_argument('guides')
    ap.add_argument('--timeout', type=seconds, default=30, help='seconds one paste may take (default 30)')
    args = ap.parse_args()
    zsh = shutil.which('zsh')
    counts, used, names = collections.Counter(), set(), []
    nothing = f'no shell block under {args.guides}' if zsh else 'zsh is not on PATH'
    try:
        names = sorted(n for n in os.listdir(args.guides) if n.endswith('.md')) if zsh else []
    except OSError as e:
        nothing = f'cannot read {args.guides} ({e.strerror})'
    with tempfile.TemporaryDirectory(prefix='guides-paste-check.') as tmp:
        for name in names:
            try:
                found = fences(os.path.join(args.guides, name))
            except OSError as e:
                found = []
                counts['FAIL'] += 1
                print(f'FAIL guides/{name}:0 (not read)\n    {e.strerror}')
            for start, tag, body in found:
                first = body[0] if body else ''
                left_out = listed(NOT_PASTED, name, first)
                pasted = None if tag else listed(UNTAGGED_PASTED, name, first)
                used |= {left_out, pasted}
                note = ''
                if tag is None:
                    verdict, why = 'FAIL', ['the fence is never closed']
                elif left_out:
                    verdict, why = 'LEFT OUT', [NOT_PASTED[left_out]]
                elif tag in SHELL_TAGS or pasted:
                    counts['pasted'] += 1
                    why, refused = check(zsh, body, os.path.join(tmp, 'run'), args.timeout)
                    verdict = 'FAIL' if why else 'PASS'
                    counts['redirect'] += refused
                    note = f' [{refused} redirect line(s) not run]' if refused else ''
                elif tag in OTHER_TAGS:
                    counts['not shell'] += 1
                    continue
                else:
                    verdict = 'FAIL'
                    why = [f'not classed (tag: {tag or "none"}): tag the fence `sh` or `bash` for commands to paste, '
                           f'`text` for anything else']
                counts[verdict] += 1
                shown = first if len(first) <= 60 else first[:60] + '…'
                print(f'{verdict} guides/{name}:{start} ({shown}){note}' + ''.join(f'\n    {w}' for w in why))
    if not counts['pasted']:
        print(f'guides-paste-check: {nothing}, so no block was pasted and nothing was checked', file=sys.stderr)
        return 2
    for key in sorted((set(UNTAGGED_PASTED) | set(NOT_PASTED)) - used):
        counts['FAIL'] += 1
        print(f'FAIL test/guides-paste-check.py lists a block no guide has: {key[0]}: {key[1]}')
    print(f'guides-paste-check: {counts["PASS"]} blocks pass, {counts["FAIL"]} fail, {counts["LEFT OUT"]} left out, '
          f'{counts["not shell"]} not shell; {counts["redirect"]} redirect line(s) not run')
    return 1 if counts['FAIL'] else 0


if __name__ == '__main__':
    sys.exit(main())
