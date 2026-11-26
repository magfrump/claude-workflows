#!/usr/bin/env python3
"""Index the claims of code-fact-check replicate reports (collation aid for the merge)."""
import re, sys, json
def parse(path):
    text = open(path).read()
    parts = re.split(r'(?m)^(?=## Claim )', text)
    claims = []
    for p in parts[1:]:
        # a claim section ends at the next level-2 heading that is not a claim
        m_end = re.search(r'(?m)^## (?!Claim )', p)
        body = p[:m_end.start()] if m_end else p
        head = body.splitlines()[0]
        m = re.match(r'## Claim ([0-9]+[a-z]?)[:.]?\s*(.*)', head)
        def field(name):
            mm = re.search(r'(?m)^\*\*' + re.escape(name) + r':\*\*\s*(.*)$', body)
            return mm.group(1).strip() if mm else ''
        claims.append(dict(id=m.group(1) if m else head, title=(m.group(2) if m else '').strip(),
                           location=field('Location'), verdict=field('Verdict'), confidence=field('Confidence'),
                           mode=field('Verification mode'), scope=field('Scope'), body=body.rstrip() + '\n'))
    return claims
if __name__ == '__main__':
    out = {}
    for path in sys.argv[1:]:
        rep = re.search(r'-(r[0-9])\.md$', path).group(1)
        cl = parse(path); out[rep] = cl
        for c in cl:
            print(f"{rep}\t{c['id']}\t{c['verdict']} ({c['confidence']})\t{c['mode']}\t{c['location'][:70]}\t{c['title'][:110]}")
