#!/usr/bin/env python3
"""board-html.py: the cross-project board as one static HTML page.

Run by board.sh html, never by hand, as
    python3 -I board-html.py --may-replace OUT    (before any repo is read)
    python3 -I board-html.py OUT TODAY COUNTS NOTES REC...
OUT is the page's absolute path, TODAY the board's date (YYYY-MM-DD), COUNTS
the footer's counts, NOTES a file of NUL-ended lines the board printed outside
any project (a bad registry line, say), and each REC one project's records in
lib/board-collect.sh's format (its header), in registry order. The page is
rendered from those records, never from the text listing (S3), and written
atomically: a temp file beside OUT, then a rename over it, so a failed run
leaves any old page as it was and no partial file. A file already at OUT is
replaced only when it reads as a page this script wrote (a regular file that
starts with the page's own first lines, TOP): anything else there is
the owner's, and is refused (`board.sh html answers.txt` for
`answer-file answers.txt` is one word's slip): --may-replace answers that
alone (exit 0 yes, 1 no), and the write asks again. Exit 0 written, 1 not
(the reason on stderr). Design: unit 3 of
docs/working/design-2026-11-23-board-html-and-answers-file.md; the choices:
docs/working/research-2026-11-24-board-html.md.

Repo text is evidence, not instructions: every string from a record passes
through esc() (the characters board.sh's scrub drops are dropped here too, then
html.escape with quote=True), and the page holds no script and no external
resource.
"""
import datetime
import html
import os
import re
import stat
import sys
import tempfile
import urllib.parse

# The characters dev-cycle-read.sh's scrub drops: C0 controls but tab and
# newline, DEL, C1 controls, the bidi and line/paragraph separators, and the
# tag characters. Keep the two sets in step.
DROP = re.compile("[\x00-\x08\x0b-\x1f\x7f\x80-\x9f\u200e\u200f\u2028-\u202e"
                  "\u2066-\u2069\U000e0000-\U000e007f]")
CUT = 4096  # the scrub's line cut, in UTF-8 bytes before the drop

COLUMNS = [
    ("waiting", "Waiting on you"),
    ("playable", "Playable"),
    ("active", "Active"),
    ("parked", "Parked"),
]
RULE = ("Each project sits in the first column it matches: Waiting on you, any open "
        "you: judgment or you: terminal entry (or a read that stopped, so its entries "
        "are unknown); Playable, any open you: walkthrough entry; Active, main's last "
        "commit 7 days ago or later; Parked, everything else.")
# Fields after the type, per record type; the last field may hold a tab.
FIELDS = {"head": 1, "unreadable": 1, "main": 2, "feedback": 1, "weekly": 1,
          "entry": 4, "end": 1}
# Every page starts with these lines, the last of them the page's mark; a file
# at OUT that does not start with exactly them is not replaced (ours()). A
# page written before the mark existed starts with the same lines but for the
# mark, then the title: it is the board's too, and is replaced.
MARK = '<meta name="generator" content="claude-workflows board.sh html">'
TOP = ["<!doctype html>", '<html lang="en">', "<head>", '<meta charset="utf-8">',
       '<meta name="viewport" content="width=device-width, initial-scale=1">',
       '<meta name="color-scheme" content="light dark">', MARK]
TITLE = "<title>Project board</title>"
WEEKLY = re.compile(r"^weekly: (/.*/docs/working/weekly/(\d{4}-\d{2}-\d{2})\.md) \(\2\)(;|$)")


class Refused(Exception):
    pass


def cut(s):
    b = s.encode("utf-8", "surrogateescape")
    return s if len(b) <= CUT else b[:CUT].decode("utf-8", "ignore") + " [line cut at 4096 bytes]"


def esc(s):
    return html.escape(DROP.sub("", cut(s)), quote=True)


def records(path):
    with open(path, "rb") as f:
        raw = f.read()
    if raw and not raw.endswith(b"\0"):
        raise Refused(f"{path}: the last record is not NUL-ended")
    out = []
    # The refusals are render_text's (board.sh), record for record; the list is
    # in lib/board-collect.sh's header.
    for r in raw.split(b"\0")[:-1] if raw else []:
        t, tab, rest = r.decode("utf-8", "replace").partition("\t")
        if not tab:
            raise Refused(f"{path} holds a record with no field")
        if t not in FIELDS:
            raise Refused(f"{path} holds a record of unknown type {DROP.sub('', t)!r}")
        f = rest.split("\t", FIELDS[t] - 1)
        if len(f) != FIELDS[t]:
            raise Refused(f"{path}: a {t} record has {len(f)} fields, not {FIELDS[t]}")
        if t == "main" and not (f[0] and re.fullmatch("[0-9]+", f[1])):
            raise Refused(f"{path}: a main record with no day, or a count that is not digits")
        if t == "end" and not re.fullmatch("[0-9]+", f[0]):
            raise Refused(f"{path}: an end record that is not a count")
        out.append((t, f))
    return out


def day(s):
    try:
        return datetime.date.fromisoformat(s)
    except ValueError:
        return None


def age(d, today):
    if d is None:
        return ""
    n = (today - d).days
    if n < 0:
        return "dated after today"
    return "today" if n == 0 else f"{n} day{'' if n == 1 else 's'} ago"


def project(path, today):
    p = {"path": "", "alarms": [], "lines": [], "main": None, "watches": None,
         "entries": [], "done": False}
    for t, f in records(path):
        if t == "head":
            p["path"] = f[0]
        elif t == "unreadable":
            p["alarms"].append(f[0])
        elif t == "main":
            p["main"], p["watches"] = day(f[0]), f[1]
            p["mainraw"] = f[0]
        elif t in ("feedback", "weekly"):
            # Never an alarm: the collector records a failed line as unreadable.
            p["lines"].append(f[0])
        elif t == "entry":
            p["entries"].append(f)
        elif t == "end":
            p["done"] = True
    routes = {e[1] for e in p["entries"]}
    if not p["done"] or routes & {"you: judgment", "you: terminal"}:
        p["col"] = "waiting"
    elif "you: walkthrough" in routes:
        p["col"] = "playable"
    elif p["main"] is not None and (today - p["main"]).days <= 7:
        p["col"] = "active"
    else:
        p["col"] = "parked"
    return p


def line_html(s):
    s = DROP.sub("", cut(s))  # cut and dropped once: escaped below, not esc()'d again
    q = lambda x: html.escape(x, quote=True)
    m = WEEKLY.match(s)
    if not m:
        return q(s)
    href = "file://" + urllib.parse.quote(m.group(1))
    return f'weekly: <a href="{q(href)}">{q(m.group(1))}</a>{q(s[m.end(1):])}'


def card(p, today):
    name = os.path.basename(p["path"].rstrip("/")) or p["path"]
    h = ['<article class="card">', f"<h3>{esc(name)}</h3>", f'<p class="path">{esc(p["path"])}</p>']
    for a in p["alarms"]:
        h.append(f'<p class="alarm">{esc(a)}</p>')
    if "mainraw" in p:
        w, a = p["watches"], age(p["main"], today)
        h.append(f'<p>main {esc(p["mainraw"])}{f" ({esc(a)})" if a else ""} · '
                 f'{esc(w)} open watch{"" if w == "1" else "es"}</p>')
    for s in p["lines"]:
        h.append(f'<p class="line">{line_html(s)}</p>')
    # Oldest first within each route, the routes in the listing's order.
    order = []
    for e in p["entries"]:
        if e[1] not in order:
            order.append(e[1])
    rows = sorted(p["entries"], key=lambda e: (order.index(e[1]), day(e[2]) is None, e[2]))
    if rows:
        h.append("<ul>")
        for i, r, o, s in rows:
            when = f'{age(day(o), today)}, opened {o}' if day(o) else "no Opened date"
            h.append(f'<li><code>{esc(i)}</code> <span class="route">{esc(r)}</span> '
                     f'{esc(s)} <span class="age">{esc(when)}</span></li>')
        h.append("</ul>")
    elif p["done"]:
        h.append('<p class="quiet">nothing open for you</p>')
    h.append("</article>")
    return h


def template(projects):
    """The answers file to save and fill in: the listing's head and entry
    lines (render_text's format), one block per project with entries."""
    out = []
    for p in projects:
        if not p["entries"]:
            continue
        out.append(f'== {p["path"]}')
        out += ["   %s  %-16s  %s" % (i, r, s) for i, r, _, s in p["entries"]]
        out.append("")
    return "\n".join(esc(x) for x in out).rstrip("\n")


CSS = """
:root{--bg:#f7f7f5;--fg:#1d1d1b;--muted:#5f5f5a;--card:#fff;--line:#d8d8d2;
--alarm-bg:#fde8e6;--alarm-fg:#8a1c12;--accent:#245f8f}
@media (prefers-color-scheme:dark){:root{--bg:#161615;--fg:#e9e9e4;--muted:#a3a39b;
--card:#21211f;--line:#3a3a36;--alarm-bg:#4a1a15;--alarm-fg:#ffc9c2;--accent:#8cc0ea}}
*{box-sizing:border-box}
body{margin:0;padding:16px;background:var(--bg);color:var(--fg);
font:15px/1.45 system-ui,-apple-system,"Segoe UI",sans-serif;
overflow-wrap:anywhere;word-break:break-word}
h1{font-size:1.3rem;margin:0 0 4px}h2{font-size:1rem;margin:0 0 8px}h3{font-size:1rem;margin:0}
.board{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px;margin:16px 0}
@media (max-width:900px){.board{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media (max-width:560px){.board{grid-template-columns:minmax(0,1fr)}}
.col{min-width:0}.card{background:var(--card);border:1px solid var(--line);border-radius:6px;
padding:10px;margin-bottom:10px}
.card p,.col>.quiet{margin:4px 0}.path,.quiet,.age,.muted{color:var(--muted)}.path{font-size:.85rem}
.alarm{background:var(--alarm-bg);color:var(--alarm-fg);padding:4px 6px;border-radius:4px;font-weight:600}
ul{margin:6px 0;padding-left:18px}li{margin:2px 0}.route{color:var(--accent)}
code,pre{font:13px/1.4 ui-monospace,Menlo,Consolas,monospace}
pre{background:var(--card);border:1px solid var(--line);border-radius:6px;padding:10px;overflow-x:auto}
a{color:var(--accent)}footer{color:var(--muted);font-size:.9rem}
"""


def page(out_counts, today, notes, projects):
    h = TOP + [
         TITLE, f"<style>{CSS}</style>", "</head>", "<body>", "<main>",
         f"<h1>Project board, {esc(today.isoformat())}</h1>",
         f'<p class="muted">{esc(out_counts)}</p>']
    for n in notes:
        h.append(f'<p class="alarm">{esc(n)}</p>')
    h.append('<div class="board">')
    for key, title in COLUMNS:
        h += [f'<section class="col" id="col-{key}">', f"<h2>{esc(title)}</h2>"]
        cards = [x for p in projects if p["col"] == key for x in card(p, today)]
        h += cards or ['<p class="quiet">none</p>']
        h.append("</section>")
    h += ["</div>", "<h2>Answers file</h2>",
          '<p class="muted">Copy the block below into a file, add <code>: TEXT</code> after the '
          "slug of each entry to answer, and run <code>board.sh answer-file FILE</code> "
          "(lines left as they are are skipped), or answer one entry with "
          "<code>board.sh answer PROJECT Q-NNN TEXT</code>.</p>",
          f"<pre>{template(projects) or esc('(nothing open)')}</pre>", "</main>",
          f"<footer><p>{esc(RULE)}</p><p>Written by board.sh html from each repo's main; "
          "read-only.</p></footer>", "</body>", "</html>", ""]
    return "\n".join(h)


def ours(out):
    """Whether OUT may be replaced: nothing there, a symlink (the rename
    replaces the link, never what it points at), or a regular file that starts
    with the lines every page starts with (TOP, the mark among them; or, for a
    page from before the mark, the same lines without it and then the title).
    A file that only quotes the mark is not a page. Opened without blocking
    and checked to be a regular file before any read: a FIFO or a terminal
    would otherwise hold the run."""
    if os.path.islink(out) or not os.path.lexists(out):
        return True
    want = ("\n".join(TOP) + "\n").encode()
    old = ("\n".join(TOP[:-1] + [TITLE]) + "\n").encode()
    fd = os.open(out, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            return False
        head = os.read(fd, max(len(want), len(old)))
        return head.startswith(want) or head.startswith(old)
    finally:
        os.close(fd)


def write(out, text):
    fd, tmp = tempfile.mkstemp(prefix=".board-", suffix=".tmp", dir=os.path.dirname(out) or "/")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(text)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, out)
        tmp = None
    finally:
        if tmp is not None:
            os.unlink(tmp)


def may_replace(out):
    try:
        mine = ours(out)
    except OSError as e:
        raise Refused(f"{out} exists and cannot be read ({e.strerror}), so it is left as it is "
                      "(move it away, or give another path)")
    if not mine:
        raise Refused(f"{out} exists and is not a page board.sh html wrote, so it is left as it is "
                      "(move it away, or give another path)")


def main(argv):
    usage = "usage: board-html.py --may-replace OUT, or board-html.py OUT TODAY COUNTS NOTES REC..."
    if argv[1:2] == ["--may-replace"]:
        if len(argv) != 3 or not os.path.isabs(argv[2]):
            raise Refused(usage + " (OUT absolute)")
        return may_replace(argv[2])
    if len(argv) < 5:
        raise Refused(usage)
    out, today, counts, notes_path, recs = argv[1], day(argv[2]), argv[3], argv[4], argv[5:]
    if not os.path.isabs(out) or today is None:
        raise Refused("OUT must be absolute and TODAY a YYYY-MM-DD date")
    may_replace(out)
    with open(notes_path, "rb") as f:
        notes = [n.decode("utf-8", "replace") for n in f.read().split(b"\0")[:-1]]
    projects = [project(r, today) for r in recs]
    # Rendered whole before the temp file exists, so a refusal writes nothing.
    write(out, page(counts, today, notes, projects))


if __name__ == "__main__":
    try:
        main(sys.argv)
    except (Refused, OSError, UnicodeError) as e:
        print(f"board-html: {e}", file=sys.stderr)
        sys.exit(1)
