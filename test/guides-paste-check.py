#!/usr/bin/env python3
"""Paste check for the fenced shell blocks of guides/*.md (run by guides-paste-check.bats).

Each block a reader would paste is fed to an interactive zsh twice, line by
line on stdin: with interactive_comments off (zsh's default: a `# note` after a
command becomes arguments, and a `#` line's words are parsed as shell) and on
(how bash reads it). It passes when both runs log the same commands and
arguments, leave the same files, print the same output and get the same zsh
errors, and the comments-on run has no zsh error and something to compare.

"The same zsh errors" means the stderr lines that hold `zsh: `; an error a
function or a builtin prints under its own name is not compared.

What keeps a guide's commands from running: PATH is /nonexistent and
read-only, so a command name reaches command_not_found_handler, which logs it;
a builtin outside KEEP is disabled, so it is logged too (the KEEP ones, echo,
printf, read and the like, do run); a path written out plainly in the block
gets a stand-in that logs, a stub file for a relative path and a function for
an absolute one. HOME, TMPDIR and the working directory are temp dirs, and a
variable that is not set is an error (nounset), not an empty word. A block is
refused, not run, when it redirects to a literal absolute path, gives a
variable one, holds an absolute path that is not written out plainly (a
pattern, a brace list, a variable or `~user` in it), or names a `..` path that
leaves the temp dirs.

Not contained, so a guide must not hold it: a path that becomes absolute only
inside zsh, such as one a `print` or a `read` in the block builds. A command or
a redirect made from it would run, or write, for real. This guards against
slips, it is not a sandbox.

Exit: 0 every block passes; 1 a block fails or is not classed; 2 nothing was
pasted (no zsh, no readable directory, no shell block), whatever else failed.
"""
import argparse, collections, os, re, shutil, subprocess, sys, tempfile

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
KEEP = ': [ break continue echo export false let local print printf pwd read return shift test true typeset unset'
MARK = '___PASTE_BLOCK___'
PREAMBLE = r'''emulate -R zsh
setopt nounset
unsetopt prompt_sp prompt_cr
PS1= PS2= PS3= PS4= RPS1= RPS2=
unalias -m '*'
unfunction -m '*'
_paste_log() { local a s="CMD $1"; shift; for a in "$@"; do s+=" [$a]"; done; print -r -- "$s" >> "$PASTE_LOG"; return 0 }
command_not_found_handler() { _paste_log "$@" }
%s
PATH=/nonexistent
typeset -r PATH path
%s interactive_comments
_paste_keep=(%s)
disable ${(k)builtins:|_paste_keep}
unset _paste_keep
print -u2 -r -- %s
'''
STUB = '#!/bin/sh\ns="CMD $0"\nfor a in "$@"; do s="$s [$a]"; done\nprintf \'%s\\n\' "$s" >> "$PASTE_LOG"\n'
# A path word: at the start of a line or after a blank, a quote or one of = ; | & ( { ` !
REL = re.compile(r'(?:(?<=[\s"\'=;|&({`!])|^)(~/[\w.*/+-]+|[\w.*+-]+/[\w.*/+-]*)', re.M)
ABS = re.compile(r'(?:(?<=[\s"\'=;|&({`!])|^)(/+[\w.+-]+(?:/+[\w.+-]+)*)', re.M)
# What the stand-ins cannot contain, so a block that holds one is refused, not run.
REFUSED = (
    (re.compile(r'>[>|!&]?\s*["\']?/(?!dev/null\b)\S*'), 'it redirects to an absolute path, which the check cannot keep in its temp dirs'),
    (re.compile(r'(?:(?:(?<=[\s;|&(])|^)\w+=|\$\{(?!(?:HOME|TMPDIR|PWD)\b)\w+:?[-=])["\']?/\S*', re.M),
     'it gives a variable an absolute path, which the check cannot follow into a command or a redirect'),
    (re.compile(r'(?:(?<=[\s"\'=;|&({`!])|^)(?:~[\w+-]|/+[\w.+-]+(?:/+[\w.+-]+)*/*[^\s"\';|&()<>}`:=\w.+/-])\S*', re.M),
     'it holds an absolute path with a pattern, a variable or another character the check has no stand-in for'),
)
PLACEHOLDER = re.compile(r'<(\w[\w-]*(?: [\w-]+)*)>')


def fences(path):
    """Return (line of the opening fence, tag, body lines) per fence; raise on one left open."""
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
        raise ValueError(f'the fence opened at line {opened[0]} is never closed')
    return found


def snapshot(work):
    files = {}
    for dp, _, names in os.walk(work):
        for n in names:
            with open(os.path.join(dp, n), 'rb') as f:
                files[os.path.relpath(os.path.join(dp, n), work)] = f.read()
    return files


def stand_ins(text, work):
    """Return (stub paths, function names, None) for the path words REL and ABS find in
    text, or (None, None, word) for a relative path that leaves work."""
    paths = set()
    for w in REL.findall(text):
        p = os.path.join(work, 'home', w[2:]) if w.startswith('~/') else os.path.join(work, 'cwd', w)
        p = os.path.normpath(p).replace('*', 'x')  # so a glob with `*` has a match
        if p != work and not p.startswith(work + os.sep):
            return None, None, w
        paths.add((p, w.endswith('/')))
    return sorted(paths, key=lambda e: len(e[0]), reverse=True), sorted(set(ABS.findall(text))), None  # deepest first


def run(zsh, text, comments_on, root, stand, timeout):
    """Paste text into zsh under root; None on a timeout, else what it logged, wrote and printed."""
    shutil.rmtree(root, ignore_errors=True)
    work, log = os.path.join(root, 'work'), os.path.join(root, 'log')
    home, cwd, tmp = (os.path.join(work, d) for d in ('home', 'cwd', 'tmp'))
    for d in (home, cwd, tmp):
        os.makedirs(d)
    open(log, 'w').close()
    # Each relative path word exists: a file that logs when it is run, or a directory for `name/`.
    for p, is_dir in stand[0]:
        if is_dir:
            os.makedirs(p, exist_ok=True)
        elif not os.path.exists(p):
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p, 'w') as f:
                f.write(STUB)
            os.chmod(p, 0o755)
    before = snapshot(work)
    funcs = 'function %s { _paste_log "$0" "$@" }' % ' '.join(stand[1]) if stand[1] else ''
    script = PREAMBLE % (funcs, 'setopt' if comments_on else 'unsetopt', KEEP, MARK) + text + '\n'
    env = {'HOME': home, 'TMPDIR': tmp, 'PASTE_LOG': log, 'PATH': '/nonexistent', 'TERM': 'dumb', 'LC_ALL': 'C.UTF-8'}
    try:
        r = subprocess.run([zsh, '-f', '-i'], input=script.encode(), cwd=cwd, env=env,
                           stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout)
    except subprocess.TimeoutExpired:
        return None
    err = r.stderr.decode(errors='replace').split(MARK, 1)[-1]
    with open(log, encoding='utf-8', errors='replace') as f:
        commands = collections.Counter(f.read().splitlines())
    return {'commands': commands, 'before': before, 'files': snapshot(work), 'output': r.stdout.decode(errors='replace'),
            'errors': collections.Counter(re.sub(r'^.*?zsh: ', 'zsh: ', l) for l in err.splitlines() if 'zsh: ' in l)}


def check(zsh, body, root, timeout):
    """Return the reasons a block fails, [] when it passes."""
    # A <placeholder> is a redirect to zsh; stand a plain word in for it, as a reader would.
    text = PLACEHOLDER.sub(lambda m: m.group(1).replace(' ', '-') + '-placeholder', '\n'.join(body))
    for pattern, reason in REFUSED:
        if pattern.search(text):
            return [f'not run: {reason}: {pattern.search(text).group(0)}']
    work = os.path.join(root, 'work')
    stand = stand_ins(text, work)
    if stand[2]:
        return [f'not run: the path {stand[2]} leaves the check\'s temp dirs, where it could name a real file']
    runs = {}
    for mode in ('on', 'off'):
        runs[mode] = run(zsh, text, mode == 'on', root, stand, timeout)
        if runs[mode] is None:
            return [f'did not finish in {timeout} s with comments {mode}: nothing was compared']
    on, off = runs['on'], runs['off']
    why = [f'zsh refuses a line even with comments on, so the check cannot model the block: {e}' for e in sorted(on['errors'])]
    if not on['commands'] and not on['output'] and on['files'] == on['before']:
        why.append('nothing to compare: with comments on it runs no command, prints nothing and writes no file')
    # Counted, not ordered: the members of a pipeline log at once. The `#`
    # pseudo-command a comment line logs with comments off is the one expected difference.
    ran = collections.Counter({c: n for c, n in off['commands'].items() if c != 'CMD #' and not c.startswith('CMD # ')})
    why += [f'only with comments on:  {c}' for c in sorted((on['commands'] - ran).elements())]
    why += [f'only with comments off: {c}' for c in sorted((ran - on['commands']).elements())]
    why += [f'zsh error only with comments off: {e}' for e in sorted((off['errors'] - on['errors']).elements())]
    names = sorted(n for n in set(on['files']) | set(off['files']) if on['files'].get(n) != off['files'].get(n))
    why += [f'file differs with comments off (absent, extra or other contents): {n}' for n in names]
    if on['output'] != off['output']:
        why.append(f'output differs: {on["output"]!r} with comments on, {off["output"]!r} off')
    return [w.replace(work, 'ROOT') for w in why]


def listed(table, name, first):
    return next((k for k in table if k[0] == name and first.startswith(k[1])), None)


def seconds(text):
    if not text.isdigit() or int(text) < 1:
        raise argparse.ArgumentTypeError('a whole number of seconds, 1 or more')
    return int(text)


def main():
    ap = argparse.ArgumentParser(description='Paste every shell block of the guides in GUIDES into zsh.')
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
            except ValueError as e:
                found = []
                counts['FAIL'] += 1
                print(f'FAIL guides/{name}: {e}')
            for start, tag, body in found:
                first = body[0] if body else ''
                left_out, pasted = listed(NOT_PASTED, name, first), listed(UNTAGGED_PASTED, name, first)
                used |= {left_out, pasted}
                if left_out:
                    verdict, why = 'LEFT OUT', [NOT_PASTED[left_out]]
                elif tag in SHELL_TAGS or (not tag and pasted):
                    counts['pasted'] += 1
                    why = check(zsh, body, os.path.join(tmp, 'run'), args.timeout)
                    verdict = 'FAIL' if why else 'PASS'
                elif tag in OTHER_TAGS:
                    counts['not shell'] += 1
                    continue
                else:
                    verdict = 'FAIL'
                    why = [f'not classed (tag: {tag or "none"}): tag the fence `sh` for commands to paste or `text` '
                           f'for anything else, or list it in test/guides-paste-check.py']
                counts[verdict] += 1
                print(f'{verdict} guides/{name}:{start} ({first[:60]})' + ''.join(f'\n    {w}' for w in why))
    if not counts['pasted']:
        print(f'guides-paste-check: {nothing}, so no block was pasted and nothing was checked', file=sys.stderr)
        return 2
    for key in sorted((set(UNTAGGED_PASTED) | set(NOT_PASTED)) - used):
        counts['FAIL'] += 1
        print(f'FAIL test/guides-paste-check.py lists a block no guide has: {key[0]}: {key[1]}')
    print(f'guides paste check: {counts["PASS"]} blocks pass, {counts["FAIL"]} fail, '
          f'{counts["LEFT OUT"]} left out, {counts["not shell"]} not shell')
    return 1 if counts['FAIL'] else 0


if __name__ == '__main__':
    sys.exit(main())
