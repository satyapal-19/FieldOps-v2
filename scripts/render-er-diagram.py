"""Draws the ER diagram (deliverable 08) as a PNG from database/exports/er-model.json.
Tables are grouped by area; only keys are listed in each box, with a count of the other columns.
The complete column list is in database/exports/er-diagram.mmd."""
import json
import pathlib
from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent / 'database' / 'exports'
model = json.loads((ROOT / 'er-model.json').read_text(encoding='utf8'))

GROUPS = [
    ('Organisation', ['wards', 'corporation_offices', 'staff', 'holidays']),
    ('Sign-in and audit', ['auth_sessions', 'auth_otps', 'audit_log', 'push_tokens', 'notifications']),
    ('Planning', ['standing_rosters', 'daily_assignments', 'shifts', 'leave_requests', 'regularization_requests']),
    ('Attendance', ['attendance_logs', 'liveness_challenges', 'face_templates', 'spot_checks', 'tamper_events', 'location_pings']),
    ('Work', ['tasks', 'task_updates', 'citizen_complaints', 'uploads', 'alerts']),
    ('Chat and summaries', ['conversations', 'conversation_participants', 'messages', 'route_summaries', 'ward_daily_summaries', 'job_locks']),
]
known = {t for _, ts in GROUPS for t in ts}
extra = [t for t in model['tables'] if t not in known]
if extra:
    GROUPS.append(('Other', extra))
GROUPS = [(g, [t for t in ts if t in model['tables']]) for g, ts in GROUPS]

font_dir = pathlib.Path('C:/Windows/Fonts')
title_font = ImageFont.truetype(str(font_dir / 'arialbd.ttf'), 18)
head_font = ImageFont.truetype(str(font_dir / 'arialbd.ttf'), 15)
body_font = ImageFont.truetype(str(font_dir / 'arial.ttf'), 13)

pk = {(p['t'], p['c']) for p in model['pks']}
fk = {(f['t'], f['c']): f['r'] for f in model['fks']}
cols = {}
for c in model['columns']:
    cols.setdefault(c['t'], []).append(c['c'])

BOX_W, COL_GAP, ROW_GAP, LINE, HEAD = 270, 90, 26, 18, 26
def lines_for(t):
    keys = [c for c in cols[t] if (t, c) in pk] + [c for c in cols[t] if (t, c) in fk and (t, c) not in pk]
    out = [('PK ' if (t, c) in pk else 'FK ') + c for c in keys]
    rest = len(cols[t]) - len(keys)
    if rest:
        out.append(f'+ {rest} more columns')
    return out

positions, x, height = {}, 40, 0
for _, tables in GROUPS:
    y = 80
    for t in tables:
        h = HEAD + LINE * len(lines_for(t)) + 8
        positions[t] = (x, y, BOX_W, h)
        y += h + ROW_GAP
    height = max(height, y)
    x += BOX_W + COL_GAP
width = x

img = Image.new('RGB', (width, height + 30), 'white')
d = ImageDraw.Draw(img)

for f in model['fks']:
    if f['t'] not in positions or f['r'] not in positions or f['t'] == f['r']:
        continue
    ax, ay, aw, ah = positions[f['t']]
    bx, by, bw, bh = positions[f['r']]
    start = (ax, ay + ah // 2) if bx < ax else (ax + aw, ay + ah // 2)
    end = (bx + bw, by + bh // 2) if bx < ax else (bx, by + bh // 2)
    if ax == bx:
        start, end = (ax + aw, ay + ah // 2), (bx + bw, by + bh // 2)
        d.line([start, (ax + aw + 26, start[1]), (ax + aw + 26, end[1]), end], fill='#9db4a0', width=1)
    else:
        mid = (start[0] + end[0]) // 2
        d.line([start, (mid, start[1]), (mid, end[1]), end], fill='#9db4a0', width=1)

gx = 40
for group, tables in GROUPS:
    d.text((gx, 36), group, font=title_font, fill='#1B5E20')
    gx += BOX_W + COL_GAP
for t, (bx, by, bw, bh) in positions.items():
    d.rectangle([bx, by, bx + bw, by + bh], fill='white', outline='#1B5E20', width=2)
    d.rectangle([bx, by, bx + bw, by + HEAD], fill='#1B5E20')
    d.text((bx + 8, by + 4), t, font=head_font, fill='white')
    for i, line in enumerate(lines_for(t)):
        color = '#6b6b6b' if line.startswith('+') else '#1c1c1e'
        d.text((bx + 8, by + HEAD + 4 + i * LINE), line, font=body_font, fill=color)

img.save(ROOT / 'er-diagram.png')
print('er-diagram.png', img.size, len(positions), 'tables')
