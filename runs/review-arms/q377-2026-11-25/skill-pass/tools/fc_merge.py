#!/usr/bin/env python3
"""Mechanical most-severe-wins merge of three code-fact-check replicate reports.
The clustering (which replicate claims are the same claim) is supplied below by the
orchestrator; everything else is collation: the winning replicate's section is carried
verbatim, with Replicate verdicts and Replicate annotations fields added."""
import re, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import fc_index as f
D = sys.argv[1]
reps = {r: {c['id']: c for c in f.parse(f'{D}/code-fact-check-report-{r}.md')} for r in ('r1', 'r2', 'r3')}
C = True  # marks a compound verdict
# (r1, r2, r3): each None, 'id', or ('id', C)
ROWS = [
 ('1', '3', '1'), ('2', '2', '2'), (None, '1', None), (None, '4', None), ('3', '5', '3'),
 ('4a', ('6', C), ('4', C)), ('4b', ('6', C), ('4', C)),
 ('5a', ('7', C), ('5', C)), ('5b', ('7', C), ('5', C)),
 ('6', '8', None), ('7', None, None), (None, '9', None), (None, '10', '6'),
 (('8', C), '11a', ('7', C)), (('8', C), '11b', ('7', C)),
 ('9', '12', '8'), ('10', '13', '9'),
 ('11', '14', '10'), ('12', '15', '11'), (None, '16', None), ('13', '17', None),
 ('14', '18', ('12', C)), ('15', '19', ('12', C)), ('16', '20', '13'), ('17', '21', '14'), ('18', '22', '15'),
 ('19a', ('23', C), ('16', C)), ('19b', ('23', C), ('16', C)),
 ('20', '24', '17'), ('21', '25', '18'), ('22', '26', '19'),
 ('23', '27', '20'), ('24', '28', '21'), ('25', '29', '22'), ('26', None, '23'),
 (('27', C), '30a', ('24', C)), (('27', C), '30b', ('24', C)),
 ('28', '31', '25'),
 ('29a', '32a', ('26', C)), ('29b', '32b', ('26', C)),
 ('30', '33', '27'), ('31', '34', '28'), ('32', '35', '29'),
 (('33', C), '36a', ('30', C)), (('33', C), '36b', ('30', C)),
 ('34', '37', '31'), ('35', '38', '32'), ('36', '39', ('33', C)), ('37', '40', ('33', C)),
 ('38a', '41a', '34a'), ('38b', '41b', '34b'), ('39', ('41b', C), ('34a', C)),
 ('40', '42', None),
 ('41a', '43a', ('35', C)), ('41b', '43b', ('35', C)),
 ('42', ('45', C), ('36', C)), ('43', ('45', C), ('36', C)),
 (None, '44', '37'), ('44', None, None),
 ('45', ('46', C), ('38a', C)), ('46', ('46', C), '38b'), ('47a', ('47', C), ('38b', C)), ('47b', ('47', C), '38c'),
 ('48', '48', '39'), ('49', '49', '40'),
]
def sev(c):
    v = c['verdict'].lower(); conf = c['confidence'].lower()
    if v.startswith('incorrect'): return {'high': 0, 'medium': 1, 'low': 2}.get(conf.split()[0] if conf else 'high', 0)
    if v.startswith('stale'): return 3
    if v.startswith('mostly'): return 4
    if v.startswith('unverifiable'): return 5
    return 6
used = {r: set() for r in reps}
out = []; stab = []; n = 0
for row in ROWS:
    n += 1
    cells = {}
    for r, cell in zip(('r1', 'r2', 'r3'), row):
        if cell is None: continue
        cid, comp = (cell if isinstance(cell, tuple) else (cell, False))
        cells[r] = (reps[r][cid], comp); used[r].add(cid)
    # winner: most severe, then the longest Scope line, then the lowest replicate number
    win = min(cells, key=lambda r: (sev(cells[r][0]), -len(cells[r][0]['scope']), r))
    wc = cells[win][0]
    rv = ' · '.join(f"{r}={cells[r][0]['verdict']}{' (compound)' if cells[r][1] else ''}" if r in cells else f'{r}=—' for r in ('r1', 'r2', 'r3'))
    if len(cells) == 1: rv += ' · single-replicate detection'
    ann = [f'{r} (Claim {cells[r][0]["id"]}): "{cells[r][0]["scope"]}"' for r in ('r1', 'r2', 'r3')
           if r in cells and r != win and 'not establish' in cells[r][0]['scope'] and cells[r][0]['scope'] != wc['scope']]
    body = wc['body'].splitlines()
    body[0] = f"## Claim {n}: {wc['title']}"
    add = [f'**Replicate verdicts:** {rv}', f"**Replicate annotations:** {' · '.join(ann) if ann else 'none'}",
           f"**Carried from:** {win} Claim {wc['id']} (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-{win}.md`)"]
    idx = max(i for i, l in enumerate(body) if l.startswith('**Legibility-target:**') or l.startswith('**Scope:**') or l.startswith('**Verification mode:**'))
    body[idx + 1:idx + 1] = add
    out.append('\n'.join(body).rstrip() + '\n')
    vs = {cells[r][0]['verdict'].lower() for r in cells}
    stab.append((n, wc['verdict'], wc['confidence'], wc['location'], rv, len(vs) == 1, len(cells), wc['title']))
missing = {r: sorted(set(reps[r]) - used[r]) for r in reps}
assert not any(missing.values()), missing
agree = sum(1 for s in stab if s[5]); multi = [s for s in stab if s[6] > 1]
agree_multi = sum(1 for s in multi if s[5])
counts = {}
for s in stab: counts[s[1].lower()] = counts.get(s[1].lower(), 0) + 1
hdr = open(f'{D}/merge-header.md').read().replace('@TOTAL@', str(n)).replace('@SUMMARY@', ', '.join(f'{v} {k}' for k, v in sorted(counts.items())))
esc = open(f'{D}/merge-escalations.md').read()
vs_lines = ['## Verdict stability', '',
  f'- Total clusters: {n}',
  f'- Clusters surfaced by two or three replicates: {len(multi)}; all reporting replicates agreed on {agree_multi} of them ({100 * agree_multi / len(multi):.0f}%).',
  f'- Single-replicate clusters: {n - len(multi)}.',
  '- A compound verdict (one replicate judged a whole sentence that another split) is counted against each of its parts.',
  '', 'Clusters where the verdicts differed:', '',
  '| Claim | Merged verdict | Replicate verdicts | Location |', '|---|---|---|---|']
vs_lines += [f'| {s[0]} | {s[1]} | {s[4]} | {s[3]} |' for s in multi if not s[5]]
open(f'{D}/code-fact-check-report.md', 'w').write(hdr + '\n' + '\n'.join(out) + '\n' + esc + '\n' + '\n'.join(vs_lines) + '\n')
# index for the orchestrator
for s in stab:
    if not s[1].lower().startswith('verified'): print(f'{s[0]}\t{s[1]} ({s[2]})\t{s[3][:60]}\t{s[4]}\t{s[7][:100]}')
print(f'rows={n} multi={len(multi)} agree_multi={agree_multi} counts={counts}')
