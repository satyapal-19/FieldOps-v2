const k = require('../kit'), d = require('../dash-parts');
const { icon, tile, page, head, brand, personSvg, CAST, skyline, feature, phone, avatar } = k;
const { MENU, screen, kpis, wardMap, person, tag, muster } = d;
const who = 'Ward 12';
const live = (w, style) => screen(MENU, 'Live map', 'Live map', who, `<div style="display:flex;gap:.7em">${tag('Silent 30+ min: 1', 'bad')}${tag('No update 15+ min: 1', 'warn')}${tag('Active: 10', 'ok')}</div><div style="flex:1;min-height:0;display:flex;gap:.8em"><div style="flex:1;min-width:0">${wardMap({ route: false })}</div><div class="card" style="width:15em;padding:.7em .8em"><b class="ct">On duty</b>${[['worker', 'M. Jadhav', '30+ min', 'bad'], ['worker2', 'L. Mane', '15+ min', 'warn'], ['worker', 'V. Sawant', 'Active', 'ok'], ['worker2', 'S. Pawar', 'Active', 'ok'], ['worker', 'R. Shinde', 'Active', 'ok'], ['worker2', 'K. More', 'Active', 'ok']].map(([c, n, st, t]) => person(c, n, 'seen ' + (t === 'bad' ? '09:08' : t === 'warn' ? '09:24' : '09:41'), tag(st, t))).join('')}</div></div>`, w, style);

const cover = page(`
<svg class="abs" viewBox="0 0 297 210" style="inset:0;width:100%;height:100%"><circle cx="196" cy="112" r="132" fill="#fff" opacity=".045"/><circle cx="196" cy="112" r="98" fill="#fff" opacity=".05"/><circle cx="196" cy="112" r="64" fill="#fff" opacity=".06"/></svg>
<svg class="abs" viewBox="0 0 1200 160" preserveAspectRatio="none" style="left:0;bottom:0;width:100%;height:34mm">${skyline('rgba(255,255,255,.07)')}</svg>
<div class="abs" style="left:16mm;top:15mm">${brand()}</div>
<div class="abs" style="left:16mm;top:44mm;width:110mm"><h1>Your whole ward.<br><span style="color:#FFB547">One screen.</span></h1><p style="font-size:6mm;margin-top:8mm;opacity:.85">For ward inspectors</p></div>
${live('152mm', 'position:absolute;right:13mm;top:50mm')}
<div class="abs" style="left:103mm;bottom:-3mm">${personSvg({ ...CAST.wardInspector, prop: 'tablet' }, '98mm')}</div>`, 'dark cover');

const p2 = page(`
${head('See your ward as it happens')}
${live('188mm', 'margin-left:6mm')}
<div class="lg"><span><i style="background:#1E8E4E"></i>Active</span><span><i style="background:#E08A00"></i>No update 15+ min</span><span><i style="background:#C8242B"></i>Silent 30+ min</span></div>
<div class="abs col" style="right:16mm;top:43mm;width:49mm;gap:11mm">
 <div style="text-align:center"><svg viewBox="0 0 120 120" style="width:40mm;margin:0 auto"><circle cx="60" cy="60" r="50" fill="none" stroke="#fff" stroke-width="10"/><path d="M60 10a50 50 0 1 1-43 25" fill="none" stroke="var(--accent)" stroke-width="10" stroke-linecap="round"/><text x="60" y="70" text-anchor="middle" class="num" font-size="34" fill="var(--ink)">30</text><text x="60" y="86" text-anchor="middle" font-size="12" fill="#5C6880">seconds</text></svg><small style="margin-top:2mm">The map refreshes itself</small></div>
 ${feature('route', 'Replay a route', 'Any shift, last 90 days')}
 ${feature('bell', 'Alerts find you', 'Late, absent, out of ward, silent phone')}
 ${feature('siren', 'Order a spot check', 'Face and location in 10 minutes')}
</div>`, 'tint');

const squad = (name, n, c) => `<div class="card" style="flex:1"><div style="display:flex;gap:.6em;align-items:center">${avatar(CAST.inspector, '2.7em')}<div><b style="white-space:nowrap">${name}</b><small>Inspector</small></div></div><div style="display:flex;flex-wrap:wrap;gap:.35em;margin:.7em 0">${Array.from({ length: n }, (_, i) => avatar(i % 2 ? CAST.worker2 : CAST.worker, '2.5em', '#FDEBDD')).join('')}</div>${tag(c, 'ok')}</div>`;
const row = (key, name, sq) => person(key, name, `Squad: ${sq} · 06:00 to 14:00`, `${tag('Approved', 'ok')} <span class="mb g">Remove</span>`);
const planning = screen(MENU, 'Planning', 'Planning', 'Tomorrow', `<div style="display:flex;gap:.6em;align-items:center"><span class="mb">Place someone</span><span class="mb g">Create from standing squads</span></div><div style="display:flex;gap:.8em">${squad('S. Patil', 8, 'Approved')}${squad('R. Kamble', 7, 'Approved')}${squad('A. Shaikh', 8, 'Approved')}</div><div class="card" style="flex:1">${row('worker', 'M. Jadhav', 'S. Patil')}${row('worker2', 'L. Mane', 'R. Kamble')}${row('worker', 'V. Sawant', 'A. Shaikh')}</div>`, '144mm', 'margin-left:5mm');
const clock = `<svg viewBox="0 0 200 200" style="width:60mm"><circle cx="100" cy="100" r="84" fill="#fff"/><circle cx="100" cy="100" r="84" fill="none" stroke="#DDE3EC" stroke-width="13"/><path d="M100 16A84 84 0 1 1 27 142" fill="none" stroke="var(--accent)" stroke-width="13" stroke-linecap="round"/>${Array.from({ length: 24 }, (_, i) => `<path d="M100 32v${i % 6 ? 5 : 10}" stroke="#9AA6B8" stroke-width="2" transform="rotate(${i * 15} 100 100)"/>`).join('')}<text x="100" y="112" text-anchor="middle" class="num" font-size="54" fill="var(--ink)">24</text><text x="100" y="134" text-anchor="middle" font-size="16" fill="#5C6880">hours</text></svg>`;
const yn = `<i class="yn">${icon('check')}</i><i class="yn n">${icon('x')}</i>`;
const p3 = page(`
<div class="abs" style="right:0;top:0;bottom:0;width:102mm;background:var(--tint)"></div>
<div style="position:relative;display:grid;grid-template-columns:157mm 1fr;gap:30mm;height:100%">
<div><h2>Tomorrow is planned by tonight</h2>
 <div class="tl"><i></i>${[['users', 'Standing squads', 'Set once'], ['moon', 'About 8 pm', 'All placed for you'], ['pencil', 'Adjust', 'Remove or place'], ['sunrise', 'Morning', 'Squads check in']].map(([a, b, c]) => `<div>${tile(a, '13mm')}<b>${b}</b><small>${c}</small></div>`).join('')}</div>
 ${planning}</div>
<div><h2 style="font-size:9.5mm">Every request gets an answer</h2><div style="display:flex;justify-content:center;margin:6mm 0">${clock}</div>
 <div style="background:#fff;border-radius:4mm;padding:2mm 4mm;font-size:3.5mm">${person('worker2', 'Correction', '21 h waiting', yn)}${person('worker', 'Leave, 2 days', '6 h waiting', yn)}${person('inspector', 'Correction', '2 h waiting', yn)}</div>
 <p style="margin-top:4mm;font-size:4mm;color:var(--mute)">Corrections past 24 hours are flagged on your dashboard.</p></div></div>`);

const spot = phone(`<div style="flex:1;background:#C8242B;color:#fff;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.7em;padding:1em;text-align:center">${icon('siren', '4.5em')}<b style="font:700 1.9em/1.1 var(--disp)">Spot check</b><span style="font:700 2.8em/1 var(--disp)">09:42</span><div class="pbtn ghost" style="width:100%;border:0;color:#C8242B">Answer now</div></div>`, '33mm', 'margin:5mm auto 0');
const step = (ic, t, s) => `<div class="cs">${tile(ic, '17mm', 'soft')}<div><b>${t}</b><small>${s}</small></div></div>`;
const p4 = page(`
<div class="abs" style="left:0;right:0;top:0;height:74mm;background:var(--deep)"></div>
<div style="position:relative;color:#fff" class="dark"><h2>From complaint to closed</h2><div class="cflow">${[step('message-square-warning', 'Citizen reports', 'On the public portal'), step('clipboard-list', 'You assign', 'Complaint to task'), step('camera', 'Team fixes', 'Photo proof'), step('badge-check', 'You approve', 'Citizen can track it')].join(`<span>${icon('arrow-right', '7mm')}</span>`)}</div></div>
<div class="grid g3" style="position:relative;margin-top:29mm">
 <div class="bx"><h3>Spot check on demand</h3><small>Full-screen alert on their phone</small>${spot}</div>
 <div class="bx"><h3>Enrol a face</h3><small>3 to 5 clear photos, after consent</small><div style="display:flex;justify-content:center;margin:11mm 0 12mm">${[0, 1, 2].map((i) => `<div class="ph" style="transform:rotate(${(i - 1) * 8}deg) translateY(${i === 1 ? -2 : 0}mm);z-index:${i === 1 ? 2 : 1}">${avatar(CAST.worker, '25mm', '#FDEBDD')}</div>`).join('')}</div><div style="display:flex;justify-content:center;gap:2mm"><span class="pill ok">${icon('shield-check')}Consent first</span><span class="pill" style="background:#fff">${icon('image-off')}Photos not kept</span></div></div>
 <div class="bx"><h3>Muster roll, ready</h3><small>Your ward, any month</small><div style="background:#fff;border-radius:3mm;padding:4mm;margin:8mm 0 7mm;box-shadow:0 1mm 4mm rgba(20,40,80,.12)">${muster(5, 8, 13)}</div><div style="display:flex;gap:3mm;justify-content:center"><span class="pill bad">${icon('file-down')}PDF</span><span class="pill ok">${icon('sheet')}CSV with Marathi</span></div></div>
</div>`);
module.exports = {
  file: 'FieldOps_Brochure_03_Ward_Inspector', title: 'FieldOps SMKMC: for ward inspectors', name: 'For ward inspectors', accent: '#2B62C4', deep: '#153468', tint: '#E8EFFB', pages: [cover, p2, p3, p4],
  css: d.CSS + `
.tl{position:relative;display:grid;grid-template-columns:repeat(4,1fr);margin:9mm 0 10mm}.tl>i{position:absolute;left:18mm;right:18mm;top:6.2mm;height:.8mm;background:#BFD0EE}.tl>div{text-align:center;position:relative}.tl b{display:block;font:600 4.6mm/1.1 var(--disp);margin-top:2.5mm}
.lg{display:flex;gap:9mm;margin:9mm 0 0 6mm;font-size:4.2mm}.lg span{display:flex;align-items:center;gap:2.5mm}.lg i{width:5mm;height:5mm;border-radius:50%;border:.8mm solid #fff}.lg u{width:11mm;border-top:1mm dotted var(--accent)}
.yn{display:inline-grid;place-items:center;width:7mm;height:7mm;border-radius:50%;background:#DFF3E7;color:var(--ok);margin-left:1.5mm}.yn.n{background:#FBE1E2;color:var(--bad)}
.cflow{display:flex;justify-content:space-between;align-items:center;margin-top:11mm}.cs{display:flex;align-items:center;gap:3.5mm}.cs b{font:600 5mm/1.1 var(--disp);white-space:nowrap}.cflow>span{opacity:.5}
.bx{background:var(--tint);border-radius:6mm;padding:6mm;height:99mm;overflow:hidden}.bx .pill{white-space:nowrap;font-size:3.3mm;padding:1.2mm 2.6mm}.ph{margin:0 -3mm;background:#fff;padding:1.5mm;border-radius:3mm;box-shadow:0 1mm 4mm rgba(20,40,80,.2);position:relative}.ph .av{border-radius:2mm}`,
};
