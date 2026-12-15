const k = require('../kit');
const { icon, iconAt, tile, page, head, brand } = k;

const A = '#0891B2', D = '#0B1B2B', T = '#E6F4F8', INK = '#16213A', MU = '#5C6880', OR = '#F29E38', OK = '#1E8E4E', BAD = '#C8242B', LN = '#C9DBE4';
// SVG helpers; every viewBox below is in millimetres, so font sizes are real sizes.
const t = (x, y, s, size = 4, o = {}) => `<text x="${x}" y="${y}" font-size="${size}" fill="${o.f || INK}" text-anchor="${o.a || 'start'}" font-family="${o.body ? 'Segoe UI' : 'Bahnschrift'},Segoe UI,sans-serif" font-weight="${o.w || (o.body ? 400 : 600)}">${s}</text>`;
const box = (x, y, w, h, f = '#fff', o = {}) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${o.r ?? 3}" fill="${f}" ${o.s ? `stroke="${o.s}" stroke-width="${o.sw || 0.5}"` : ''} ${o.x || ''}/>`;
const ic = (n, x, y, s, c = A) => iconAt(n, x, y, s, c, 1.7);
const badge = (n, cx, cy, r, bg = A, c = '#fff') => `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${bg}"/>${ic(n, cx - r * 0.58, cy - r * 0.58, r * 1.16, c)}`;
const mk = (id, c) => `<marker id="${id}" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="4.5" markerHeight="4.5" orient="auto-start-reverse"><path d="M1 1l8 4-8 4z" fill="${c}"/></marker>`;
const defs = `<defs>${mk('ar', A)}${mk('aw', '#7FD8EC')}</defs>`;
const arrow = (d, o = {}) => `<path d="${d}" fill="none" stroke="${o.c || A}" stroke-width="${o.w || 0.9}" marker-end="url(#${o.m || 'ar'})" ${o.both ? `marker-start="url(#${o.m || 'ar'})"` : ''}/>`;
const PALE = { c: '#7FD8EC', m: 'aw' };
const svg = (w, h, inner) => `<svg viewBox="0 0 ${w} ${h}" style="width:${w}mm;height:${h}mm">${defs}${inner}</svg>`;

const svgs = (W, H, w, h, inner) => `<svg viewBox="0 0 ${w} ${h}" style="width:${W}mm;height:${H}mm">${defs}${inner}</svg>`;

/* ---------- 1 cover: the system as an isometric stack ---------- */
const iso = (x, y, cx, cy) => [cx + (x - y) * 0.866, cy + (x + y) * 0.5];
const poly = (pts, f, x = '') => `<polygon points="${pts.map((p) => p.map((n) => n.toFixed(2)).join(',')).join(' ')}" fill="${f}" ${x}/>`;
function slab(cx, cy, w, d, [top, left, right], icons) {
  const a = iso(-w, -w, cx, cy), b = iso(w, -w, cx, cy), c = iso(w, w, cx, cy), e = iso(-w, w, cx, cy), dn = ([x, y]) => [x, y + d];
  return poly([e, c, dn(c), dn(e)], left) + poly([c, b, dn(b), dn(c)], right) + poly([a, b, c, e], top, 'stroke="rgba(255,255,255,.5)" stroke-width=".5"')
    + icons.map(([n, x, y, s, col]) => { const p = iso(x, y, cx, cy); return `<g transform="matrix(.866 .5 -.866 .5 ${p[0].toFixed(2)} ${p[1].toFixed(2)})"><rect x="${-s * 0.75}" y="${-s * 0.75}" width="${s * 1.5}" height="${s * 1.5}" rx="${s * 0.3}" fill="rgba(255,255,255,.16)"/>${iconAt(n, -s / 2, -s / 2, s, col || '#fff', 1.6)}</g>`; }).join('');
}
const CX = 193;
const grid = Array.from({ length: 19 }, (_, i) => { const v = -135 + i * 15; const p = (x, y) => iso(x, y, CX, 148).map((n) => n.toFixed(1)).join(' '); return `<path d="M${p(v, -135)}L${p(v, 135)}M${p(-135, v)}L${p(135, v)}"/>`; }).join('');
const posts = (cy) => [[-23, 23], [23, -23]].map(([x, y]) => { const p = iso(x, y, CX, cy); return `<path d="M${p[0]} ${p[1]}v36" stroke="#7FE7FB" stroke-width="1" stroke-dasharray="1.2 2.6" stroke-linecap="round"/>`; }).join('');
const tag = (y, a, b) => `<path d="M242 ${y}H249" stroke="#7FE7FB" stroke-width=".6"/><circle cx="242" cy="${y}" r="1.2" fill="#7FE7FB"/>${t(251, y + 0.6, a, 6, { f: '#fff', w: 700 })}${t(251, y + 6.4, b, 4, { f: 'rgba(255,255,255,.75)', body: 1 })}`;
const cover = page(`
<svg class="abs" viewBox="0 0 297 210" style="left:0;top:0;width:297mm;height:210mm">
<defs><radialGradient id="gl"><stop offset="0" stop-color="#0891B2" stop-opacity=".55"/><stop offset="1" stop-color="#0891B2" stop-opacity="0"/></radialGradient><linearGradient id="fd"><stop offset="0" stop-color="${D}"/><stop offset=".3" stop-color="${D}"/><stop offset=".52" stop-color="${D}" stop-opacity="0"/></linearGradient></defs>
<g stroke="rgba(127,231,251,.15)" stroke-width=".35" fill="none">${grid}</g><circle cx="${CX}" cy="105" r="110" fill="url(#gl)"/><rect width="297" height="210" fill="url(#fd)"/>
${slab(CX, 161, 27, 9, ['#1F3A57', '#122538', '#182F47'], [['database', -11, 11, 12, '#7FE7FB'], ['hard-drive', 13, 13, 10]])}
${posts(124)}${slab(CX, 124, 27, 6, ['#0B6F8A', '#064457', '#085669'], [['shield-check', -14, 14, 9], ['map-pinned', 14, -14, 9], ['scan-face', 14, 14, 10]])}
${posts(87)}${slab(CX, 87, 27, 4, ['#12A9CC', '#08728C', '#0A88A6'], [['webhook', 9, 9, 15]])}
${posts(50)}${slab(CX, 50, 27, 3, ['#F2A23C', '#A9681A', '#C97F26'], [['smartphone', -10, 3, 14], ['monitor', 13, 0, 12]])}
${tag(50, 'Apps', 'Flutter, Next.js')}${tag(87, 'REST API', 'JSON over HTTPS')}${tag(124, 'Services', 'NestJS')}${tag(161, 'Database', 'Standard SQL')}
</svg>
<div class="abs" style="left:16mm;top:15mm">${brand()}</div>
<div class="abs" style="left:16mm;top:60mm;width:128mm"><h1 style="font-size:20mm">Simple<br>by design.<br><span style="color:#7FE7FB">Strong by rule.</span></h1><p style="font-size:6mm;margin-top:8mm;max-width:75mm;opacity:.85">Technical overview for the SMKMC IT team</p></div>`, 'dark cover');

/* ---------- 2 architecture ---------- */
const client = (x, w, n, a, b) => box(x, 0, w, 25, '#fff', { s: LN }) + badge(n, x + 14, 12.5, 8.5, OR) + t(x + 27, 11.5, a, 5.6, { w: 700 }) + t(x + 27, 18.3, b, 3.8, { f: MU, body: 1 });
const col = (x, n, a, b, i) => box(x, 78, 45, 31, i === 2 ? '#0E7490' : '#16324A', { r: 2.5 }) + ic(n, x + 4, 82, 8, '#7FE7FB') + t(x + 4, 98, a, 5.2, { f: '#fff' }) + t(x + 4, 104.2, b, 3.6, { f: 'rgba(255,255,255,.8)', body: 1 }) + (i < 3 ? arrow(`M${x + 46} 93.5h6`, PALE) : '');
const arch = svg(265, 146, `
${client(0, 88, 'smartphone', 'Mobile app', 'Flutter, for field staff')}${client(95, 88, 'monitor', 'Web dashboard', 'Next.js 15, for offices')}${client(190, 75, 'globe', 'Citizen portal', 'Next.js, no sign-in')}
${arrow('M44 25.5v9')}${arrow('M139 25.5v9')}${arrow('M227 25.5v9')}
${box(0, 36, 265, 15, A)}${ic('webhook', 6, 39, 9, '#fff')}${t(19, 45.6, 'One contract: REST + JSON at /api/v1', 5.6, { f: '#fff', w: 700 })}${t(259, 45.3, '114 operations in OpenAPI; clients are generated', 4, { f: '#fff', a: 'end', body: 1 })}
${arrow('M132.5 51.5v8')}
${box(0, 61, 265, 54, D, { r: 4 })}${t(7, 71.5, 'NestJS modular monolith', 5.6, { f: '#fff', w: 700 })}${t(211, 71.5, 'Same four steps in every module', 3.9, { f: 'rgba(255,255,255,.75)', body: 1, a: 'end' })}
${col(7, 'log-in', 'Controller', 'Checks input and role', 0)}${col(60, 'layers', 'Service', 'One transaction', 1)}${col(113, 'scale', 'Policy', 'Pure rules, no database', 2)}${col(166, 'database', 'Repository', 'TypeORM queries', 3)}
${box(219, 67, 40, 42, 'rgba(255,255,255,.08)', { r: 2.5 })}${[['clock', 'Scheduled jobs'], ['scan-face', 'Face engine'], ['scroll-text', 'Audit'], ['lock-keyhole', 'Sign-in']].map(([n, l], i) => ic(n, 222.5, 69.6 + i * 9.8, 6, '#7FE7FB') + t(230.5, 74 + i * 9.8, l, 3.8, { f: '#fff' })).join('')}
${arrow('M132.5 115.5v8')}
${box(0, 125, 265, 20, T, { r: 4 })}${badge('database', 14, 135, 7.5)}${t(26, 134, 'SQL database', 5.6, { w: 700 })}${t(26, 140.2, 'Stores. Never decides.', 3.8, { f: MU, body: 1 })}
${['Tables', 'Keys', 'Constraints', 'Indexes', 'Transactions'].map((l, i) => box(86 + i * 35.5, 130, 32, 10, '#fff', { r: 5 }) + t(102 + i * 35.5, 136.5, l, 4, { a: 'middle', f: A })).join('')}`);
const p2 = page(head('Clients ask. The server decides.') + arch);

/* ---------- 3 check-in ---------- */
const lane = (x, n, a, b, i, c = A) => `${badge(n, x, 19, 8.8, c)}<circle cx="${x + 7.4}" cy="11.6" r="3.4" fill="#fff"/>${t(x + 7.4, 13.1, i, 4, { a: 'middle', f: D, w: 700 })}${t(x, 35.5, a, 5, { a: 'middle', f: '#fff' })}${b.map((l, j) => t(x, 41.5 + j * 4.9, l, 3.8, { a: 'middle', f: 'rgba(255,255,255,.78)', body: 1 })).join('')}`;
const XS = [29, 80, 132.5, 185, 236];
const seq = XS.slice(0, -1).map((x, i) => arrow(`M${x + 12} 19H${XS[i + 1] - 11}`, PALE)).join('');
const lanes = (first, c, steps) => seq + steps.map(([n, a, b], i) => lane(XS[i], n, a, b, first + i, c)).join('');
const check = svg(265, 149, `
${box(0, 0, 265, 59, 'rgba(255,255,255,.07)', { r: 4 })}${t(6, 9, 'On the phone', 4.8, { f: OR })}
<g transform="translate(0 4)">${lanes(1, '#C97F26', [['map-pin', 'Settle GPS', ['50 m field staff', '100 m office staff']], ['timer', 'Get a challenge', ['One use only', 'Valid for 2 minutes']], ['eye', 'Prove it is live', ['Blink and smile', 'ML Kit on the phone']], ['scan-face', 'Crop the face', ['Small JPEG', 'up to about 70 kB']], ['send', 'Send', ['Client UUID makes', 'a retry safe']]])}</g>
${arrow('M236 60v7H29V73', { ...PALE, w: 1.1 })}
${box(0, 75, 265, 74, 'rgba(8,145,178,.28)', { r: 4 })}${t(6, 84, 'On the SMKMC server', 4.8, { f: '#7FE7FB' })}
<g transform="translate(0 78)">${lanes(6, A, [['calendar-check', 'Check the plan', ['Placement, shift', 'and leave']], ['map-pinned', 'Check the ward', ['Point in polygon', '+ 25 m at the edge']], ['cpu', 'Check the face', []], ['clock', 'Stamp the time', ['Server clock, UTC', 'IST shift date']], ['database', 'Save', ['Attendance + audit', 'in one transaction']]])}</g>
<path d="M132.5 116v14" stroke="#fff" stroke-width=".7"/>${box(69, 130.5, 127, 13.5, '#fff', { r: 6.5 })}${[['YuNet', 'finds the face', 91], ['MiniFASNet', 'rejects fakes', 132.5], ['AuraFace', 'compares', 174]].map(([a, b, x]) => t(x, 136.4, a, 4.4, { a: 'middle', f: D, w: 700 }) + t(x, 141.4, b, 3.6, { a: 'middle', f: MU, body: 1 })).join('')}${ic('chevron-right', 109, 134.6, 5)}${ic('chevron-right', 151, 134.6, 5)}`);
const p3 = page(head('Anatomy of one check-in') + check, 'dark');

/* ---------- 4 security ---------- */
const shield = svgs(104, 145, 92, 128, `<path d="M46 2C60 12 74 15 90 16v46c0 34-20 52-44 64C22 114 2 96 2 62V16C18 15 32 12 46 2z" fill="${D}"/><path d="M46 17c11 7 21 10 33 11v34c0 26-15 41-33 51C28 103 13 88 13 62V28c12-1 22-4 33-11z" fill="#0E7490"/><path d="M46 33c7 5 14 7 22 8v21c0 18-10 29-22 37-12-8-22-19-22-37V41c8-1 15-3 22-8z" fill="#12A9CC"/>${ic('lock-keyhole', 33, 47, 26, '#fff')}
${t(46, 13.5, 'HTTPS', 4.4, { a: 'middle', f: '#fff' })}${t(46, 28.5, 'Session', 4.4, { a: 'middle', f: '#fff' })}${t(46, 82, 'Role + scope', 4.4, { a: 'middle', f: '#fff' })}`);
const keep = (n, a, b, pct, c) => `<div class="keep"><span style="color:${c}">${icon(n, '9mm')}</span><div><b>${a}</b><i><u style="width:${pct}%;background:${c}"></u></i></div><em>${b}</em></div>`;
const p4 = page(head('Guarded at every layer. Private by default.') + `<div style="display:grid;grid-template-columns:104mm 1fr;gap:12mm;align-items:center">
${shield}<div><div class="grid g2" style="gap:9mm 5mm">
${k.feature('cookie', 'httpOnly cookies', 'Page scripts never see a token')}${k.feature('rotate-cw', 'Rotating tokens', '15 min access; reuse ends the session')}
${k.feature('user-check', 'Role and scope', 'Own ward, own team, every request')}${k.feature('scroll-text', 'Audit trail', 'Who did what, and when')}
${k.feature('lock', 'Sign-in limits', 'Guesses are capped, then locked')}${k.feature('handshake', 'Consent first', 'Withdraw: face data deleted at once')}</div>
<h3 style="margin:13mm 0 4mm">How long data stays</h3>
${keep('scan-face', 'Face crop from a check-in', 'Never stored', 0, BAD)}${keep('timer', 'Used challenge', '7 days', 8, OR)}${keep('map-pin', 'Raw GPS points and voice notes', '90 days', 60, A)}${keep('route', 'Daily route totals, no coordinates', 'Kept', 100, OK)}</div></div>`, 'tint');

/* ---------- 5 reliability ---------- */
const bo = [['30 s', 8], ['1 min', 12], ['2 min', 17], ['4 min', 23], ['8 min', 30], ['16 min', 38], ['30 min', 46]];
const offline = svg(265, 60, `
${box(0, 0, 130, 60, T, { r: 4 })}${badge('wifi-off', 18, 18, 10, OR)}${arrow('M30 18h11')}${badge('inbox', 54, 18, 10)}${arrow('M66 18h11')}${badge('send', 90, 18, 10)}${arrow('M102 18h5')}${badge('server', 118, 18, 8.5, D)}
${t(18, 36, 'No signal', 4.4, { a: 'middle' })}${t(54, 36, 'Outbox', 4.4, { a: 'middle' })}${t(54, 41.5, 'SQLite on phone', 3.6, { a: 'middle', f: MU, body: 1 })}${t(89, 36, 'Retry', 4.4, { a: 'middle' })}${t(89, 41.5, 'same UUID', 3.6, { a: 'middle', f: MU, body: 1 })}${t(116, 36, 'Saved once', 4.2, { a: 'middle' })}${t(65, 53.5, 'GPS points, tamper events, task updates, corrections', 3.8, { f: MU, body: 1, a: 'middle' })}
${t(140, 5, 'Wait before each retry', 4.8)}
${bo.map(([l, h], i) => box(140 + i * 18, 54 - h, 14, h, i === 6 ? A : '#8CCFDF', { r: 1.5 }) + t(147 + i * 18, 59.2, l, 3.8, { a: 'middle', f: MU })).join('')}`);
const hx = (h) => h * 11.04;
const day = svg(265, 70, `
${box(0, 0, 66.2, 62, '#0F2A42', { r: 0 })}${box(66.2, 0, 154.6, 62, T, { r: 0 })}${box(220.8, 0, 44.2, 62, '#0F2A42', { r: 0 })}
${[0, 3, 6, 9, 12, 15, 18, 21, 24].map((h) => `<path d="M${hx(h)} 62v2" stroke="${MU}" stroke-width=".4"/>` + t(hx(h), 68.6, `${String(h).padStart(2, '0')}:00`, 3.7, { a: h === 0 ? 'start' : h === 24 ? 'end' : 'middle', f: MU })).join('')}
${[['00:15', 'Archive chat', 0.25, 10], ['01:30', 'Daily totals', 1.5, 23], ['02:30', 'Purge GPS', 2.5, 36], ['03:15', 'Purge voice', 3.25, 49]].map(([h, l, x, y]) => `<path d="M${hx(x)} ${y}V62" stroke="${OR}" stroke-width=".3" opacity=".6"/><circle cx="${hx(x)}" cy="${y}" r="1.9" fill="${OR}"/>${t(hx(x) + 2.7, y + 1.2, `${h} ${l}`, 3.3, { f: '#fff' })}`).join('')}
${ic('repeat', 73, 4, 8, OR)}${t(84, 10, 'Every few minutes, day and night', 4.8)}
${[['Spot checks', 5], ['Silent phones', 15], ['Not checked in', 15], ['Correction time limits', 15], ['Auto check-out', 30], ['Close the day', 30]].map(([l, m], i) => { const x = 73 + (i % 2) * 72, y = 16 + Math.floor(i / 2) * 14.6; return box(x, y, 69, 12, '#fff', { r: 2, s: LN }) + t(x + 4, y + 7.5, l, 4.1) + t(x + 65, y + 7.5, `${m} min`, 4.3, { a: 'end', f: A, w: 700 }); }).join('')}
${ic('moon', 226, 4, 8, '#fff')}${t(226, 21, '20:00', 5, { f: OR, w: 700 })}${t(226, 27, 'Place teams for', 3.8, { f: '#fff' })}${t(226, 32, 'tomorrow', 3.8, { f: '#fff' })}${ic('lock', 226, 41, 6, '#7FE7FB')}${t(226, 53, 'A database lock', 3.6, { f: '#fff' })}${t(226, 57.6, 'runs each job once', 3.6, { f: '#fff' })}`);
const p5 = page(head('Nothing lost. Nothing counted twice.') + offline + `<h3 style="margin:13mm 0 4mm">A day of automatic jobs <span style="color:var(--mute);font-weight:400;font-size:4.2mm">24 hours, IST</span></h3>` + day);

/* ---------- 6 data ---------- */
const groups = [['users', 'People', ['staff', 'wards', 'corporation_offices', 'standing_rosters', 'daily_assignments', 'shifts', 'holidays']], ['calendar-check', 'Attendance', ['attendance_logs', 'liveness_challenges', 'location_pings', 'tamper_events', 'spot_checks', 'route_summaries', 'ward_daily_summaries']], ['clipboard-check', 'Work', ['tasks', 'task_updates', 'citizen_complaints', 'leave_requests', 'regularization_requests', 'alerts', 'uploads']], ['message-circle', 'Messages', ['conversations', 'conversation_participants', 'messages', 'notifications', 'push_tokens']], ['shield-check', 'Trust', ['auth_otps', 'auth_sessions', 'audit_log', 'face_templates', 'privacy_consents', 'job_locks']]];
const no = ['Triggers', 'Stored procedures', 'JSONB or arrays', 'PostGIS, pgvector', 'TIMESTAMPTZ'];
const yes = ['30-letter names', 'UUIDs as text', 'All times in UTC', 'Rules in the app', 'One setting to switch'];
const p6 = page(head('One schema. Two databases.') + `<div class="port"><div class="db">${icon('database', '17mm', 1.4)}<b>PostgreSQL 16+</b><span>Production and development</span></div>
<div class="mig"><strong>18</strong><span>shared migrations</span>${svg(62, 8, arrow('M3 4H59', { both: 1, w: 1.2 }))}<small>335 end-to-end tests pass on both</small></div>
<div class="db o">${icon('database', '17mm', 1.4)}<b>Oracle XE 21c</b><span>Tested, for a later move to 12c</span></div></div>
<div class="rules"><div><strong>Always</strong>${yes.map((x) => `<p>${icon('circle-check', '5.5mm', 2, 'color:var(--ok)')}${x}</p>`).join('')}</div><div><strong>Never</strong>${no.map((x) => `<p>${icon('circle-x', '5.5mm', 2, 'color:var(--bad)')}${x}</p>`).join('')}</div></div>
<div class="tabs">${groups.map(([n, g, l]) => `<div><h4>${icon(n, '6mm')}${g}</h4>${l.map((x) => `<code>${x}</code>`).join('')}</div>`).join('')}</div><p style="margin-top:4mm;font-size:3.8mm;color:var(--mute)">32 tables. Oracle 12c itself has not been tried yet, so check the first migration run there.</p>`);

/* ---------- 7 scale ---------- */
const W = 190, sc = (ms) => (ms / 500) * W;
const bench = svg(265, 54, `
${[['PostgreSQL', 10.8, 8], ['Oracle XE 21c', 14.2, 26]].map(([l, v, y]) => t(0, y + 7.2, l, 5, { f: '#fff' }) + box(40, y, W, 11, 'rgba(255,255,255,.1)', { r: 1 }) + box(40, y, sc(v), 11, '#7FE7FB', { r: 1 }) + t(40 + sc(v) + 3, y + 7.8, `${v} ms`, 6.4, { f: '#fff', w: 700 })).join('')}
<path d="M230 4v37" stroke="${OR}" stroke-width=".9" stroke-dasharray="2 1.6"/>${t(234, 21, '500 ms', 7, { f: OR, w: 700 })}${t(234, 27.5, 'upper limit', 4, { f: 'rgba(255,255,255,.78)', body: 1 })}
${[0, 100, 200, 300, 400, 500].map((m) => t(40 + sc(m), 47, m, 3.8, { f: 'rgba(255,255,255,.65)', a: m ? 'middle' : 'start' })).join('')}`);
const dots = Array.from({ length: 200 }, (_, i) => `<circle cx="${2 + (i % 40) * 3.05}" cy="${2 + Math.floor(i / 40) * 4.2}" r="1.15" fill="#7FE7FB"/>`).join('');
const p7 = page(head('The 6 am rush, tested.') + `<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:13mm"><div style="width:124mm">${svg(123, 21, dots)}<p style="margin-top:2mm;opacity:.8">4,000 staff check in (each dot is 20 people)</p></div>${k.stat('50 / s', 'check-ins, with GPS running')}${k.stat('0', 'duplicates')}</div>
<h3 style="margin-bottom:3mm">95 of 100 check-ins answered within</h3>${bench}
<p style="font-size:3.9mm;opacity:.8;margin-bottom:14mm">k6 load test on one API process. Face models were bypassed, so face matching time is not included.</p>
<div class="tests"><div>${tile('flask-conical', '13mm', 'soft')}<b>983</b><span>unit tests<br>pass</span></div><div>${tile('workflow', '13mm', 'soft')}<b>335</b><span>end-to-end tests<br>pass on both databases</span></div><div>${tile('git-branch', '13mm', 'soft')}<b>CI</b><span>lint, tests, migrations<br>on every push</span></div></div>`, 'dark');

/* ---------- 8 deployment ---------- */
const nd = (x, y, w, n, a, b, bg = '#fff', fg = INK) => box(x, y, w, 20, bg, { s: bg === '#fff' ? LN : null }) + ic(n, x + 4, y + 5.5, 9, bg === '#fff' ? A : '#fff') + t(x + 16, y + 9, a, 4.6, { f: fg }) + t(x + 16, y + 15, b, 3.7, { f: bg === '#fff' ? MU : 'rgba(255,255,255,.85)', body: 1 });
const dep = svg(265, 79, `
${badge('smartphone', 10, 22, 8, OR)}${t(10, 35.5, 'App', 4.2, { a: 'middle' })}${badge('monitor', 10, 51, 8, OR)}${t(10, 64.5, 'Browser', 4.2, { a: 'middle' })}
${box(38, 0, 227, 79, T, { r: 4 })}${t(44, 9, 'SMKMC Windows Server', 4.5, { f: A, w: 700 })}
${arrow('M19 22H31V32H48')}${arrow('M19 51H31V45H48')}
${box(50, 18, 34, 42, D)}${ic('shield-check', 60, 22, 14, '#7FE7FB')}${t(67, 44, 'IIS', 6.4, { a: 'middle', f: '#fff', w: 700 })}${t(67, 50, 'HTTPS only', 3.7, { a: 'middle', f: 'rgba(255,255,255,.85)', body: 1 })}${t(67, 55, 'one address', 3.7, { a: 'middle', f: 'rgba(255,255,255,.85)', body: 1 })}
${arrow('M85 24H102')}${arrow('M85 54H102')}
${box(99, 9, 71, 62, 'none', { s: A, x: 'stroke-dasharray="2 1.5"' })}${t(134.5, 76.3, 'PM2 keeps both running', 3.8, { a: 'middle', f: A })}
${nd(104, 14, 61, 'server', 'API, port 3000', '2 processes', A, '#fff')}${nd(104, 46, 61, 'monitor', 'Web, port 3001', '1 process, local only')}${arrow('M134.5 45.5V35')}
${arrow('M165.500 21H188')}${arrow('M165.5 27H179V52H188')}
${nd(190, 14, 69, 'database', 'PostgreSQL 16+', 'Never open to the Internet')}${nd(190, 42, 69, 'hard-drive', 'Photos, maps, models', 'On the server disk')}
${t(224.5, 71.5, 'Optional phone push (FCM): ids only', 3.7, { a: 'middle', f: MU })}`);
const tree = [['backend/', 'NestJS API'], ['web/fieldops-next/', 'Dashboard, portal'], ['mobile/fieldops_mobile/', 'Flutter app'], ['openapi/', 'API contract'], ['database/', 'Schema, ER diagram'], ['deploy/', 'IIS, PM2, backups']];
const lic = [['MIT', 353, A], ['BSD', 173, '#0E5A78'], ['Apache 2.0', 31, OR], ['Other', 53, '#9FB4C2']];
const p8 = page(head('Built to run on your own server') + dep + `<div class="last"><div><h3>${icon('folder-tree', '7mm')} Where the code lives</h3>${tree.map(([a, b]) => `<p><code>${a}</code><span>${b}</span></p>`).join('')}</div>
<div><h3>${icon('scale', '7mm')} 610 open packages</h3><div class="lic">${lic.map(([l, n, c]) => `<i style="flex:${n};background:${c}"></i>`).join('')}</div>${lic.map(([l, n, c]) => `<p><em style="background:${c}"></em>${l}<span>${n}</span></p>`).join('')}</div>
<div><h3>${icon('list-checks', '7mm')} Still to do before go-live</h3>${['Rehearse IIS on Windows Server', 'Install your TLS certificate', 'Connect your SMS gateway', 'Benchmark face matching', 'Trial run on staff phones'].map((x) => `<p>${icon('square', '5mm', 1.8, 'color:var(--accent);margin-right:2.5mm')}${x}</p>`).join('')}</div></div>`);

const css = `
.page{padding-top:13mm}.head{margin-bottom:7mm}
.keep{display:flex;align-items:center;gap:4mm;padding:2.4mm 0}.keep div{flex:1}.keep b{font:600 4.2mm var(--disp);display:block;margin-bottom:1.3mm}.keep i{display:block;height:2.6mm;border-radius:2mm;background:#fff;overflow:hidden}.keep u{display:block;height:100%;border-radius:2mm}.keep em{width:28mm;font:600 4.6mm var(--disp);text-align:right}
.port{display:flex;justify-content:space-between;align-items:stretch}.db{width:84mm;background:var(--accent);color:#fff;border-radius:4mm;padding:5mm 6mm;display:grid;grid-template-columns:21mm 1fr;align-items:center}.db.o{background:var(--deep)}.db svg{grid-row:1/3}.db b{font:700 6.6mm/1 var(--disp);align-self:end;padding-bottom:1.5mm}.db span{font-size:3.7mm;opacity:.85;align-self:start}
.mig{text-align:center;width:84mm;display:flex;flex-direction:column;align-items:center}.mig strong{font:700 11mm/1 var(--disp);color:var(--accent)}.mig span{font:600 4.2mm var(--disp)}
.rules{display:grid;gap:3mm;margin:9mm 0}.rules strong{font:700 4.6mm var(--disp)}.rules div{align-items:center;display:grid;grid-template-columns:24mm repeat(5,1fr);background:#EAF6EF;border-radius:3mm;padding:3.8mm 4mm}.rules div+div{background:#FBEDED}.rules p{display:flex;align-items:center;gap:1.6mm;font:600 3.9mm var(--disp)}
.tabs{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:4mm}.tabs>div{border:.4mm solid #C9DBE4;border-radius:3mm;padding:4mm 2.6mm}.tabs h4{font:600 4.8mm var(--disp);color:var(--accent);display:flex;gap:2mm;align-items:center;margin-bottom:2mm}.tabs code{display:block;font:3.15mm/2.05 Consolas,monospace;white-space:nowrap}
.tests{display:grid;grid-template-columns:repeat(3,auto);justify-content:space-between}.tests div{display:flex;align-items:center;gap:3.5mm}.tests b{font:700 11mm/1 var(--disp)}.tests div>span:last-child{font-size:3.9mm;line-height:1.25;opacity:.85}
.last{display:grid;grid-template-columns:1.2fr .8fr 1fr;gap:13mm;margin-top:12mm}.last h3{font-size:5.2mm;display:flex;align-items:center;gap:2mm;margin-bottom:3mm;white-space:nowrap}.last h3 svg{color:var(--accent)}.last p{display:flex;align-items:center;padding:1.35mm 0;font-size:4mm}.last p span{margin-left:auto;color:var(--mute);font-size:3.8mm}.last code{font:600 3.8mm Consolas,monospace}.last em{width:3.5mm;height:3.5mm;border-radius:1mm;margin-right:2.5mm}.lic{display:flex;height:9mm;gap:.6mm;border-radius:2mm;overflow:hidden;margin-bottom:2mm}`;
module.exports = { file: 'FieldOps_Brochure_07_Technical_Team', title: 'FieldOps SMKMC: technical brochure', name: 'Technical overview', accent: A, deep: D, tint: T, css, pages: [cover, p2, p3, p4, p5, p6, p7, p8] };

// Let borders drawn on the edge of a diagram show in full.
module.exports.css = (module.exports.css || '') + '.page svg:not(.av){overflow:visible}';
