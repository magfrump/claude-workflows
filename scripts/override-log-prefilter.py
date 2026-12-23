#!/usr/bin/env python3
"""override-log-prefilter: print the override-log rows a code review must consider.

Step 3.5 of skills/code-review/SKILL.md runs this instead of reading the log
whole; it never writes the log. Design, measurements, recall check:
docs/working/research-2026-12-14-override-log-prefilter.md.

Usage: override-log-prefilter.py --range A..B|A...B [--log PATH] [--branch NAME]
Each row printed is verbatim after `L<line> <rules> `. A row is printed if it:
  path       names a changed file (a rename as both names), a trailing part of
             its path or a directory holding it (Step 3.5's location rule)
  subsystem  names a file in a changed file's directory (the category rule),
             other than directly in docs/working/, its briefs/ or docs/reviews/
  mention    names a path a changed line names, outside docs/reviews/
  ident      names a name that passes distinctive() below, from a code file:
             defined or a snake/SCREAMING_CASE word on a changed line, or in a
             hunk header (git's funcname line, or a diff driver's; not always
             the enclosing function) (substantive rule)
  branch     has the branch under review as its PR ref (earlier loop passes)
  commit     names a commit in the range (Accepted-immutable rows)
  nopath     holds no path-like token. A row whose only path is its PR ref
             (405 of 1052 on 2026-12-14) is reached by the other rules or not
             at all; the research doc's recall check covers that gap.
Exit 0: a `#` summary line (and `# no row reaches...` if none), the table
header, the rows; --help also exits 0. Exit 2 (bad arguments or range, git
failed, an empty diff, an unreadable log, no `## Entries` heading or no
`| Date |` header below it, a `|` between the two, no |---| line right under
the header, any later non-blank line that does not start as a dated row or that
holds a second YYYY-MM-DD cell): a stderr line names the gap; the caller reads
the log in full, as on exit 1 (a crash), so an unread table line is never "no
rows" (FP-070, FP-120). A row joined to a dated one on its line counts as part
of it when its own date is missing or in another form. Only LF or CR LF ends a
line of the log, so L<line> is the number `sed -n` counts.
"""

import argparse
import os
import re
import subprocess
import sys

DEFAULT_LOG = "docs/reviews/override-log.md"
# Every unit adds its own records here, so sharing the directory says nothing.
RECORD_DIRS = {"docs/working", "docs/working/briefs", "docs/reviews"}
# Review output (rubrics, reports, this log) cites every path the log does.
REVIEW_DIR = "docs/reviews/"
ROW_RE = re.compile(r"^\| ?\d{4}-\d\d-\d\d ?\|")
DATED_RE = re.compile(r"\|\s*\d{4}-\d\d-\d\d\s*(?=\|)")  # a date cell anywhere on a line
# The table header (letters, spaces and | only) and the line under it.
HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")
RULE_RE = re.compile(r"\|---[-|: ]*")
# A path: a token with a slash, or a bare file name with a known extension.
PATH_RE = re.compile(r"(?<![\w./~-])((?:[\w.~-]+/)+[\w.-]*|[\w.-]+\.(?:sh|py|md|bats"
                     r"|bash|json|txt|ya?ml|toml|js|ts|tsx|jsx|cfg|conf|ini|lock|env))")
SHA_RE = re.compile(r"(?<![0-9a-fA-F])([0-9a-f]{7,40})(?![0-9a-fA-F])")
# Definitions in python, bash and bats, and snake_case or SCREAMING_CASE words.
NAME_RES = (re.compile(r"\b(?:def|class)\s+([A-Za-z_]\w*)"),
    re.compile(r"\bfunction\s+([A-Za-z_][\w-]*)"),
    re.compile(r"^\s*([A-Za-z_][\w-]*)\s*\(\)\s*\{"),
    re.compile(r"(?<![\w-])([A-Za-z][A-Za-z0-9]*_[A-Za-z0-9_]*[A-Za-z0-9])(?![\w-])"))
# Prose has no definitions: its hunk headers and lines are sentences.
PROSE_EXT = (".md", ".txt", ".json", ".yml", ".yaml", ".toml")
COMMON_IDENTS = {"setup", "teardown", "setup_file", "teardown_file", "main", "usage"}
HUNK_RE = re.compile(r"^@@ [^@]* @@ ?(.*)$")


class PrefilterError(Exception):
    """The pre-filter cannot vouch for its output; the caller reads in full."""


def git(args, cwd):
    try:
        # Bytes: text mode would turn a stray \r inside a line into a newline.
        res = subprocess.run(["git", *args], cwd=cwd, capture_output=True)
    except OSError as exc:
        raise PrefilterError(f"git could not run: {exc}") from exc
    if res.returncode != 0:
        last = (res.stderr.decode(errors="replace").strip().splitlines() or ["no message"])[-1]
        raise PrefilterError(f"git {' '.join(args)} exited {res.returncode}: {last}")
    return res.stdout.decode(errors="replace")


def diff_facts(diff_text):
    """Paths the changed lines name, and identifiers (from code files only:
    names defined, and snake_case words). Changed paths come from
    --name-only, which also lists binary, mode-only and quoted names."""
    mentions, idents = set(), set()
    prose, review_record, in_hunk = True, False, False
    for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line
        if line.startswith("diff --git "):
            prose, review_record, in_hunk = True, False, False
            continue
        if not in_hunk and line.startswith(("--- ", "+++ ")):  # file header, not "-- x"
            name = line[4:].strip().strip('"')  # git quotes unusual names
            if name != "/dev/null" and name[:2] in ("a/", "b/"):
                prose = name.endswith(PROSE_EXT)
                review_record = name[2:].startswith(REVIEW_DIR)
            continue
        m = HUNK_RE.match(line)
        if m:
            text, in_hunk = m.group(1), True
        elif line[:1] in ("+", "-"):
            text = line[1:]
            if not review_record:
                mentions |= clean_paths(PATH_RE.findall(text))
        else:
            continue
        if not prose:
            idents.update(n for rx in NAME_RES for n in rx.findall(text)
                          if distinctive(n))
    return mentions, idents


def distinctive(name):
    """Plain words such as `land` or `check` name functions here too, but
    each matches dozens of rows' prose, so a name needs 4+ characters, one of
    _, -, a digit or an inner capital, and to be outside COMMON_IDENTS."""
    return (len(name) >= 4 and name not in COMMON_IDENTS
            and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))


def clean_paths(found):
    return {t.rstrip(".,;:)") for t in found} - {""}


def names_any(tokens, paths):
    """A token is one of paths, a trailing part of one, or a directory of one."""
    return any(p == b or p.endswith("/" + b) or p.startswith(b + "/")
               for b in (t.rstrip("/") for t in tokens) if b for p in paths)


def read_rows(log_path):
    try:
        # newline="" keeps a lone \r; not splitlines(), as in diff_facts().
        with open(log_path, encoding="utf-8", newline="") as fh:
            lines = fh.read().replace("\r\n", "\n").split("\n")
    except (OSError, UnicodeDecodeError) as exc:
        raise PrefilterError(f"cannot read the log {log_path}: {exc}") from exc
    if "## Entries" not in lines:
        raise PrefilterError(f"no '## Entries' heading in {log_path}")
    rows, header, rule = [], None, None
    for i in range(lines.index("## Entries") + 1, len(lines)):
        line = lines[i]
        if header is None:
            if HEADER_RE.fullmatch(line):
                rule = i + 1
                header = (line, lines[rule] if rule < len(lines) else "")
                if not RULE_RE.fullmatch(header[1]):
                    raise PrefilterError(
                        f"{log_path}:{rule + 1} is not the |---| line under the table header")
            elif "|" in line:  # a row, whatever stands before it on the line
                raise PrefilterError(f"{log_path}:{i + 1} may hold a row above the table header")
        elif line.strip() and i != rule:
            if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
                raise PrefilterError(
                    f"{log_path}:{i + 1} is not a dated table row; read the log in full")
            if len(DATED_RE.findall(line)) > 1:  # judged as one row, it would hide the second
                raise PrefilterError(f"{log_path}:{i + 1} may hold two rows; read the log in full")
            rows.append((i + 1, line))
    if header is None:
        raise PrefilterError(f"no entries table header ('| Date |') in {log_path}")
    return header, rows


def row_tags(row, facts, branch, commits):
    paths, mentions, dirs, idents = facts
    cells = row.split("|")
    tokens = clean_paths(PATH_RE.findall(row))
    tags = []
    if names_any(tokens, paths):
        tags.append("path")
    elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):
        tags.append("subsystem")
    if names_any(tokens, mentions):
        tags.append("mention")
    if idents & set(re.findall(r"[\w-]+", row)):  # whole-word match, one pass per row
        tags.append("ident")
    if branch and len(cells) > 2 and cells[2].strip().strip("`") == branch:
        tags.append("branch")
    if any(c.startswith(sha) for sha in SHA_RE.findall(row) for c in commits):
        tags.append("commit")
    if not tokens:
        tags.append("nopath")
    return tags


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--range", required=True, dest="rng", metavar="RANGE")
    ap.add_argument("--log")
    ap.add_argument("--branch")
    try:
        args = ap.parse_args(argv)
    except SystemExit as exc:
        if exc.code == 0:  # --help
            return 0
        print("override-log-prefilter: bad arguments; read the log in full", file=sys.stderr)
        return 2
    try:
        if args.rng.startswith("-") or ".." not in args.rng:
            raise PrefilterError(f"range {args.rng!r} is not A..B or A...B")
        top = git(["rev-parse", "--show-toplevel"], os.getcwd()).strip()
        log = args.log or os.path.join(top, DEFAULT_LOG)
        branch = (args.branch if args.branch is not None
                  else git(["branch", "--show-current"], top).strip())
        # --no-renames: a renamed file is its old and its new path.
        names = git(["diff", "--name-only", "-z", "--no-renames", args.rng, "--"], top)
        paths = set(names.split("\0")) - {""}
        # Diff config is input: fixed prefixes, no textconv, all text; -M: a move is no edit.
        diff = git(["diff", "--no-color", "--no-ext-diff", "--no-textconv", "--text", "-M",
                    "--src-prefix=a/", "--dst-prefix=b/", args.rng, "--"], top)
        # A...B lists both sides' commits unless asked for the right side only.
        side = ["--right-only"] if "..." in args.rng else []
        commits = git(["rev-list", *side, args.rng, "--"], top).split()
        mentions, idents = diff_facts(diff)
        mentions -= paths
        if not paths:
            raise PrefilterError(f"git diff {args.rng} names no changed file; read the log in full")
        dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}
        header, rows = read_rows(log)
    except PrefilterError as exc:
        print(f"override-log-prefilter: {exc}", file=sys.stderr)
        return 2
    facts = (paths, mentions, dirs, idents)
    tagged = ((n, row, row_tags(row, facts, branch, commits)) for n, row in rows)
    out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]
    body = "\n".join([header[0], header[1], *out]) + "\n"
    print(f"# override-log-prefilter: {len(out)} of {len(rows)} rows "
          f"(log {os.path.getsize(log)} bytes, rows below {len(body.encode())} bytes); "
          f"range {args.rng}, {len(paths)} changed paths, {len(commits)} commits, "
          f"branch {branch or '(none)'}")
    if not out:
        print("# no row reaches this diff by any rule")
    sys.stdout.write(body)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
