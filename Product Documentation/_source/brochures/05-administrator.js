const k = require('../kit'), d = require('../dash-parts');
const { icon, tile, page, head, brand, personSvg, CAST, WARDS, WARD_C, feature, avatar } = k;
const { ADMIN_MENU, screen, kpis, tag, muster } = d;

// Isometric city: ward polygons and one bar per ward, projected from the flat schematic map.
const iso = (x, y, z = 0) => [(x - y) * 0.82 + 345, (x + y) * 0.46 + 60 - z];
const H = [96, 120, 70, 88, 110, 150, 104, 80, 92, 126];
const isoCity = () => {
  const poly = (p, z) => p.split(' ').map((q) => iso(...q.split(',').map(Number), z).map((n) => n.toFixed(1)).join(',')).join(' ');
  const bars = WARD_C.map(([x, y], i) => ({ x, y, h: H[i], i })).sort((a, b) => a.x + a.y - b.x - b.y).map(({ x, y, h, i }) => {
    const s = 15, P = (a, b, z) => iso(x + a, y + b, z).join(','), c = i === 5 ? ['#FFB547', '#E08A00', '#FFD28A'] : ['#D8404A', '#8E1C25', '#F2868D'];
    return `<polygon points="${P(-s, s, 0)} ${P(s, s, 0)} ${P(s, s, h)} ${P(-s, s, h)}" fill="${c[0]}"/><polygon points="${P(s, -s, 0)} ${P(s, s, 0)} ${P(s, s, h)} ${P(s, -s, h)}" fill="${c[1]}"/><polygon points="${P(-s, -s, h)} ${P(s, -s, h)} ${P(s, s, h)} ${P(-s, s, h)}" fill="${c[2]}"/>`;
  }).join('');
  return `<svg class="abs" viewBox="0 0 840 560" style="right:-8mm;top:20mm;width:212mm">${WARDS.map((p) => `<polygon points="${poly(p, -16)}" fill="#0E1528"/>`).join('')}${WARDS.map((p, i) => `<polygon points="${poly(p, 0)}" fill="${i % 2 ? '#34416A' : '#2B375C'}" stroke="#7F8DB5" stroke-width="1.8" stroke-linejoin="round"/>`).join('')}${bars}</svg>`;
};
const cover = page(`
<svg class="abs" viewBox="0 0 297 210" style="inset:0;width:100%;height:100%"><circle cx="195" cy="108" r="128" fill="#fff" opacity=".03"/><circle cx="195" cy="108" r="96" fill="#fff" opacity=".035"/></svg>
${isoCity()}
<div class="abs" style="left:16mm;top:15mm">${brand()}</div>
<div class="abs" style="left:16mm;top:56mm;width:130mm"><h1>One city.<br>One clear<br><span style="color:#FFB547">picture.</span></h1><p style="font-size:6mm;margin-top:8mm;opacity:.85">For administrators</p></div>
<div class="abs" style="right:20mm;bottom:-3mm">${personSvg({ ...CAST.admin, prop: 'tablet' }, '98mm')}</div>`, 'dark cover');

const alertRow = (sev, t, text, time) => `<div style="display:flex;gap:.8em;align-items:center;padding:.62em 0;border-top:.1em solid #EDF0F5">${tag(sev, t)}<span>${text}</span><small style="margin-left:auto">${time}</small></div>`;
const cityScreen = screen(ADMIN_MENU, 'Dashboard', 'Today', 'All wards', `${kpis([['3,402', 'Present', '#1E8E4E'], ['159', 'Late', '#E08A00'], ['34', 'Half day', '#7446B8'], ['117', 'Absent', '#C8242B']])}
<div style="display:grid;grid-template-columns:1fr 1fr;gap:.8em"><div class="card"><small>Attendance corrections to answer</small><b style="font:700 2em/1.1 var(--disp)">14</b></div><div class="card" style="background:#FDF0F0;box-shadow:0 0 0 .1em #F0B4B7"><small style="color:#8E1C25">Past their time limit</small><b style="font:700 2em/1.1 var(--disp);color:#8E1C25">2</b></div></div>
<div class="card" style="flex:1;min-height:0"><b class="ct">Latest alerts</b>${[['HIGH', 'bad', 'Spot check missed, Ward 7', '09:52'], ['HIGH', 'bad', 'Phone silent for 30 minutes, Ward 3', '09:44'], ['MEDIUM', 'warn', 'Outside the ward, Ward 9', '09:31'], ['MEDIUM', 'warn', 'Third late mark this month, Ward 1', '06:22'], ['LOW', 'blue', 'Late check-in, Ward 5', '06:19']].map((a) => alertRow(...a)).join('')}</div>`, '190mm', 'margin-left:6mm;margin-top:4mm');
const p2 = page(`${head('The whole corporation, this morning')}
${cityScreen}
<div class="abs col" style="right:16mm;top:47mm;width:51mm;gap:13mm">
 <div class="stat" style="color:var(--accent)"><b>4,000</b><span style="color:var(--mute);opacity:1">field staff, by design</span></div>
 ${feature('map', 'Every ward', 'Live on one map')}
 ${feature('chart-column', 'Every night', 'Reports prepared')}
 ${feature('bell', 'Every exception', 'One alert list')}
</div>`, 'tint');

const node = (key, label, x, y, s = 23) => `<div class="nd" style="left:${x}mm;top:${y}mm">${avatar(CAST[key], s + 'mm', '#fff')}<b>${label}</b></div>`;
const setup = (ic, t, s, art) => `<div class="su">${tile(ic, '13mm')}<div style="flex:1"><b>${t}</b><small>${s}</small></div><span class="fl">${art}</span></div>`;
const p3 = page(`
<div class="abs" style="left:0;top:0;bottom:0;width:140mm;background:var(--tint)"></div>
<div class="abs" style="left:16mm;top:15mm;width:115mm"><h2>Everyone has a place</h2></div>
<div class="abs" style="left:12mm;top:37mm;width:120mm;height:150mm">
 <svg class="abs" viewBox="0 0 120 150" style="left:0;top:0;width:120mm;height:150mm"><path d="M45 14V130M45 35H96V56M22 126V112H68V126" fill="none" stroke="#D59AA0" stroke-width="1"/></svg>
 ${node('admin', 'Administrator', 45, 0)}${node('office', 'Office staff', 96, 48)}${node('wardInspector', 'Ward inspector', 45, 39)}${node('inspector', 'Inspector', 45, 78)}
 ${node('worker', '', 22, 119, 20)}${node('worker2', 'Field workers', 45, 117)}${node('worker', '', 68, 119, 20)}
</div>
<div class="abs" style="left:154mm;right:16mm;top:15mm"><h2>Set up a city from simple files</h2><div class="col" style="margin-top:7mm;gap:3.6mm">
${setup('map', 'Wards', 'Load all boundaries at once', `${icon('file-text')}GeoJSON`)}
${setup('landmark', 'Offices', 'Premises and allowed distance', `${icon('map-pinned')}On the map`)}
${setup('users', 'Staff', 'Import many, or add one', `${icon('file-text')}CSV`)}
${setup('clock', 'Shifts', 'Per person, with one-day changes', '06:00 to 14:00')}
${setup('calendar-days', 'Holidays', 'One calendar for the city', `${icon('calendar-check')}26 Jan`)}
${setup('layout-grid', 'Standing squads', 'Placed every evening', `${icon('moon')}8 pm`)}
</div></div>`);

const trust = (art, t, s) => `<div class="tr"><div class="ta">${art}</div><b>${t}</b><small>${s}</small></div>`;
const p4 = page(`
<div class="abs" style="left:0;right:0;top:0;height:99mm;background:#fff"></div>
<div style="position:relative;color:var(--ink);display:grid;grid-template-columns:78mm 1fr;gap:12mm;height:78mm"><div><h2>Reports that are ready to use</h2><p style="font-size:4.6mm;color:var(--mute);margin:5mm 0 7mm">Monthly muster roll for any ward. Daily reports for up to 92 days.</p><div style="display:flex;gap:3mm"><span class="pill bad">${icon('file-down')}PDF</span><span class="pill ok">${icon('sheet')}CSV with Marathi</span></div></div>
<div class="sheet"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:3mm"><b style="font:600 5mm var(--disp)">Muster roll, Ward 6</b><span style="display:flex;gap:2mm;font-size:3mm">${tag('P Present', 'ok')}${tag('L Late', 'warn')}${tag('A Absent', 'bad')}${tag('LV Leave', 'blue')}</span></div>${muster(5, 15, 13)}</div></div>
<div style="position:relative;margin-top:16mm"><h2 style="font-size:9.5mm">Control you can prove</h2><div class="grid g4" style="margin-top:5mm;gap:5mm">
${trust(`<svg viewBox="0 0 120 70"><path d="M14 4v62" stroke="#8790A6" stroke-width="2"/>${[10, 35, 60].map((y, i) => `<circle cx="14" cy="${y}" r="5" fill="${['#FFB547', '#fff', '#fff'][i]}"/><rect x="28" y="${y - 7}" width="${[84, 66, 76][i]}" height="14" rx="4" fill="#fff" opacity="${[0.95, 0.35, 0.22][i]}"/>`).join('')}</svg>`, 'Audit log', 'Who changed what, and when')}
${trust(`<svg viewBox="0 0 120 70"><circle cx="60" cy="35" r="34" fill="#fff" opacity=".12"/><circle cx="60" cy="43" r="25" fill="#fff" opacity=".2"/><circle cx="60" cy="51" r="15" fill="#FFB547"/><text x="60" y="12" text-anchor="middle" font-size="8" fill="#fff">City</text><text x="60" y="31" text-anchor="middle" font-size="8" fill="#fff">Ward</text><text x="60" y="54" text-anchor="middle" font-size="8" font-weight="700" fill="#1A2238">Squad</text></svg>`, 'Role limits', 'Each person sees only their part')}
${trust(`<svg viewBox="0 0 120 70"><rect x="14" y="6" width="32" height="58" rx="6" fill="#E8EBF2"/><rect x="18" y="12" width="24" height="44" rx="2" fill="#1A2238"/><path d="M55 35h16" stroke="#fff" stroke-width="3" stroke-dasharray="4 4"/><circle cx="96" cy="35" r="19" fill="#D8404A"/>${k.iconAt('power', 85, 24, 22)}</svg>`, 'Remote sign-out', 'End a person’s sessions')}
${trust(`<svg viewBox="0 0 120 70"><text x="4" y="33" class="num" font-size="34" fill="#FFB547">90</text><text x="47" y="32" font-size="13" fill="#fff">days</text><rect x="4" y="46" width="112" height="11" rx="5.5" fill="#fff" opacity=".15"/><rect x="4" y="46" width="84" height="11" rx="5.5" fill="#FFB547"/>${k.iconAt('trash', 96, 16, 20)}</svg>`, 'Location history', 'Then deleted automatically')}
</div></div>`, 'dark');
module.exports = {
  file: 'FieldOps_Brochure_05_Administrator', title: 'FieldOps SMKMC: for administrators', name: 'For administrators', accent: '#B3202A', deep: '#1A2238', tint: '#F8EAEB', pages: [cover, p2, p3, p4],
  css: d.CSS + `
.nd{position:absolute;width:44mm;margin-left:-22mm;text-align:center}.nd .av{margin:0 auto;box-shadow:0 0 0 1mm var(--accent)}.nd b{display:inline-block;background:var(--accent);color:#fff;font:600 4mm var(--disp);padding:1mm 3.5mm;border-radius:9mm;margin-top:-2mm;position:relative}.nd b:empty{display:none}
.su{display:flex;align-items:center;gap:4mm;border:.35mm solid var(--line);border-radius:4.5mm;padding:2.8mm 4mm 2.8mm 3mm}.su b{font:600 5.2mm/1.1 var(--disp);display:block}.fl{display:inline-flex;align-items:center;gap:1.5mm;background:var(--tint);color:var(--accent);font:600 3.8mm var(--disp);padding:1.8mm 2.8mm;border-radius:2.5mm;white-space:nowrap}
.sheet{background:#fff;border-radius:4mm;padding:5mm 6mm;box-shadow:0 1mm 6mm rgba(20,30,60,.2);align-self:start}
.tr{background:#272F47;border-radius:5mm;padding:4mm 5mm}.tr b{font:600 4.9mm/1.1 var(--disp);display:block}.ta svg{height:29mm;margin:2mm auto 5mm}.lg{display:flex;gap:8mm;margin:9mm 0 0 6mm;font-size:4mm;align-items:center}.lg span{display:flex;align-items:center;gap:2mm}.lg i{width:6mm;height:6mm;border-radius:1.5mm}.lg b{font-family:var(--disp);font-weight:600}`,
};
