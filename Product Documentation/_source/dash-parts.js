// Mock dashboard screens shared by the ward inspector and administrator brochures. Sample data only.
const k = require('./kit');
const { icon, dash, laptop, avatar, CAST } = k;
const MENU = [['layout-dashboard', 'Dashboard'], ['map-pin', 'Live map'], ['layout-grid', 'Planning'], ['siren', 'Spot checks'], ['user-check', 'Attendance'], ['chart-column', 'Reports'], ['bell', 'Alerts'], ['calendar-check', 'Leave & corrections'], ['message-square-warning', 'Complaints'], ['clipboard-list', 'Tasks'], ['messages-square', 'Chat'], ['network', 'Hierarchy'], ['calendar', 'Calendar'], ['users', 'Staff']];
const ADMIN_MENU = [...MENU, ['landmark', 'Wards and offices']];
const idx = (m, l) => m.findIndex((x) => x[1] === l);
const screen = (menu, label, title, who, body, w, style) => laptop(dash(menu, idx(menu, label), title, body, who), w, style);
const kpis = (a) => `<div class="kpis">${a.map(([n, l, c]) => `<div class="card"><b style="color:${c || 'inherit'}">${n}</b><small>${l}</small></div>`).join('')}</div>`;
/** Light street-style map of one ward with staff dots. */
const PEOPLE = [[150, 110, 'P'], [232, 84, 'P'], [318, 120, 'P'], [402, 92, 'P'], [186, 190, 'P'], [276, 212, 'L'], [372, 186, 'P'], [448, 170, 'P'], [226, 286, 'P'], [338, 280, 'P'], [420, 262, 'P'], [474, 220, 'X']];
const COL = { P: '#1E8E4E', L: '#E08A00', X: '#C8242B' };
const wardMap = (o = {}) => `<svg viewBox="0 0 600 360" preserveAspectRatio="xMidYMid slice" style="width:100%;height:100%;border-radius:.7em;background:#E9EDE6">
 <path d="M-10 60L610 20M-10 190L610 150M-10 320L610 290M120-10L90 370M260-10L250 370M400-10L420 370M540-10L555 370" stroke="#fff" stroke-width="12" fill="none"/>
 <path d="M-10 125L610 85M-10 255L610 222M190-10L170 370M330-10L335 370M470-10L490 370" stroke="#fff" stroke-width="5" fill="none"/>
 <rect x="268" y="130" width="54" height="50" rx="6" fill="#CFE3C2"/><rect x="112" y="268" width="46" height="36" rx="6" fill="#CFE3C2"/>
 <path d="M-10 345C140 290 260 400 420 330S560 340 620 300" stroke="#A9D0EE" stroke-width="20" fill="none"/>
 <path d="M96 70L300 34 480 60 498 200 452 306 220 326 108 236Z" fill="#2B62C4" fill-opacity=".13" stroke="#2B62C4" stroke-width="4" stroke-linejoin="round"/>
 ${o.route ? `<path d="M186 190L190 130 232 84 318 78 330 120 402 92" fill="none" stroke="#2B62C4" stroke-width="4" stroke-dasharray="1 8" stroke-linecap="round"/>` : ''}
 ${PEOPLE.map(([x, y, s]) => `<circle cx="${x}" cy="${y}" r="17" fill="${COL[s]}" opacity=".2"/><circle cx="${x}" cy="${y}" r="9" fill="${COL[s]}" stroke="#fff" stroke-width="3"/>`).join('')}
</svg>`;
const person = (key, name, sub, right) => `<div class="li">${avatar(CAST[key], '2.5em')}<div><b>${name}</b><small>${sub}</small></div><span>${right || ''}</span></div>`;
const tag = (t, c) => `<em class="tg ${c}">${t}</em>`;
/** Muster roll sheet. */
const muster = (rows, days, cell = 13) => {
  const C = { P: ['#DFF3E7', '#1E8E4E'], L: ['#FDEFD3', '#9A5B00'], H: ['#FDEFD3', '#9A5B00'], A: ['#FBE1E2', '#C8242B'], LV: ['#E3EBFA', '#2B62C4'] };
  const pat = ['P P P L P P P P P P P P A P P', 'P P P P P P P P LV LV P P P P P', 'P A P P P H P P P P P L P P P', 'P P P P P P P P P P P P P P P', 'L P P P P P P P P A P P P P P', 'P P LV P P P P P P P P P P H P'];
  const W = 74 + days * cell;
  return `<svg viewBox="0 0 ${W} ${16 + rows * cell}" style="width:100%">${Array.from({ length: days }, (_, d) => `<text x="${74 + d * cell + cell / 2}" y="10" font-size="6" text-anchor="middle" fill="#5C6880">${d + 1}</text>`).join('')}
  ${Array.from({ length: rows }, (_, r) => `<rect x="0" y="${20 + r * cell}" width="${[58, 50, 62, 46, 55, 60][r]}" height="5" rx="2.5" fill="#C9D2E0"/>${pat[r].split(' ').slice(0, days).map((c, d) => `<rect x="${75 + d * cell}" y="${16 + r * cell}" width="${cell - 2}" height="${cell - 2}" rx="2" fill="${C[c][0]}"/><text x="${74 + d * cell + cell / 2}" y="${16 + r * cell + 8}" font-size="6" font-weight="700" text-anchor="middle" fill="${C[c][1]}">${c}</text>`).join('')}`).join('')}</svg>`;
};
const CSS = `
.dash aside p{padding:.33em .6em;font-size:.9em}.dash aside{padding:.8em .6em}.dash .card{min-width:0}
.li{display:flex;align-items:center;gap:.7em;padding:.5em 0;border-bottom:.1em solid #EDF0F5}.li:last-child{border:0}.li b{font-size:1em;font-weight:600;display:block;white-space:nowrap}.li>span{margin-left:auto;white-space:nowrap}
.tg{font:600 .85em var(--disp);font-style:normal;padding:.2em .7em;border-radius:9em;display:inline-block}.tg.ok{background:#DFF3E7;color:var(--ok)}.tg.warn{background:#FDEFD3;color:#9A5B00}.tg.bad{background:#FBE1E2;color:var(--bad)}.tg.blue{background:#E3EBFA;color:#2B62C4}
.mb{font:600 .9em var(--disp);background:#2B62C4;color:#fff;border-radius:.5em;padding:.35em .9em;display:inline-block}.mb.g{background:#EDF0F5;color:var(--ink)}
.ct{font:600 1.1em var(--disp);display:block;margin-bottom:.4em}`;
module.exports = { MENU, ADMIN_MENU, screen, kpis, wardMap, person, tag, muster, CSS };
