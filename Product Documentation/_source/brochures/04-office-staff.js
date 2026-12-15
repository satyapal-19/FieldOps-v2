const k = require('../kit');
const { icon, iconAt, tile, page, head, brand, personSvg, avatar, CAST, phone, laptop, dash, pin, skyline, feature } = k;
const mr = (t, s = '') => `<span class="mr" style="${s}">${t}</span>`;

/** Office block, viewBox units; base at y=0, centred on x=0. */
const office = (wall = '#fff', glass = '#B79BE0', trim = '#D9C9F0') => `
<path d="M-110 0V-150H110V0z" fill="${wall}"/><path d="M-124 -150H124V-166H-124z" fill="${trim}"/><path d="M-46 -166V-196H46V-166z" fill="${wall}"/><path d="M-56 -196H56V-206H-56z" fill="${trim}"/>
<path d="M0 -206V-262" stroke="${trim}" stroke-width="5"/><path d="M3 -260h44l-10 13 10 13H3z" fill="#FFB547"/>
${[-92, -52, 24, 64].map((x) => [-136, -92].map((y) => `<rect x="${x}" y="${y}" width="28" height="30" rx="3" fill="${glass}"/>`).join('')).join('')}
<rect x="-92" y="-46" width="28" height="30" rx="3" fill="${glass}"/><rect x="64" y="-46" width="28" height="30" rx="3" fill="${glass}"/>
<path d="M-30 0V-58a30 22 0 0 1 60 0V0z" fill="${glass}"/><path d="M0 0V-78" stroke="${wall}" stroke-width="4"/><path d="M-12 -136h24v30h-24z" fill="${glass}"/><path d="M-44 0h88v7h-88z" fill="${trim}"/>`;

const inScreen = `<div class="pbar">FieldOps</div><div class="pbody">
<div class="pcard" style="text-align:center;padding:1.5em .8em"><div style="color:var(--ok)">${icon('circle-check', '5em', 1.6)}</div><b style="font:600 1.5em var(--disp);display:block;margin-top:.3em">Checked in</b><small>Main office</small></div>
<div class="pcard" style="display:flex;justify-content:space-between;text-align:center"><div><small>Time in</small><b class="num" style="font-size:1.4em">09:56</b></div><div><small>Time out</small><b class="num" style="font-size:1.4em">—</b></div><div><small>Shift</small><b class="num" style="font-size:1.4em">10–18</b></div></div>
<div class="pbtn bad">Check out</div></div><div class="ptabs"><span class="on">${icon('house')}</span>${icon('calendar')}${icon('message-circle')}${icon('menu')}</div>`;

const cover = page(`
<svg class="abs" viewBox="0 0 700 600" style="right:-20mm;top:0;height:210mm">
 <defs><radialGradient id="g"><stop offset="0" stop-color="#9A6BE0" stop-opacity=".75"/><stop offset="1" stop-color="#7446B8" stop-opacity=".12"/></radialGradient></defs>
 <g transform="translate(350 430)"><ellipse rx="345" ry="138" fill="none" stroke="rgba(255,255,255,.12)" stroke-width="2"/><ellipse rx="262" ry="104" fill="url(#g)" stroke="#FFB547" stroke-width="4" stroke-dasharray="3 12" stroke-linecap="round"/><ellipse rx="180" ry="62" fill="rgba(255,255,255,.1)"/>
 <g transform="translate(-30 10) scale(1.2)">${office()}</g></g>
</svg>
<svg class="abs" viewBox="0 0 1200 160" preserveAspectRatio="none" style="left:0;bottom:0;width:100%;height:30mm">${skyline('rgba(255,255,255,.05)')}</svg>
<div class="abs" style="left:16mm;top:15mm">${brand()}</div>
<div class="abs" style="left:16mm;top:58mm;width:130mm"><h1>At your<br>desk.<br><span style="color:#FFB547">On record.</span></h1><p style="font-size:6mm;margin-top:7mm">For office staff</p><p class="mr" style="font-size:5.4mm;opacity:.8">कार्यालयीन कर्मचाऱ्यांसाठी</p></div>
<div class="abs" style="right:70mm;bottom:5mm">${personSvg({ ...CAST.office, prop: 'laptop' }, '88mm')}</div>
<div class="abs" style="right:15mm;bottom:15mm">${phone(inScreen, '52mm')}</div>`, 'dark cover');

const step = (n, ic, t, m, s) => `<div class="st"><em>${n}</em>${tile(ic, '21mm')}<div><b>${t}</b>${mr(m)}<small>${s}</small></div></div>`;
const checkin = page(`${head('Check in from your office', mr('तुमच्या कार्यालयातूनच चेक-इन'))}
<svg class="abs" viewBox="0 0 560 520" style="left:12mm;top:47mm;width:152mm">
 <circle cx="280" cy="262" r="238" fill="#F1EBFA" stroke="#7446B8" stroke-width="4" stroke-dasharray="3 12" stroke-linecap="round"/>
 <path d="M66 366C170 330 380 420 496 358M180 46C210 200 130 350 190 480" stroke="#fff" stroke-width="18" fill="none" stroke-linecap="round"/>
 <g fill="#DCCDF2"><rect x="80" y="170" width="62" height="52" rx="6"/><rect x="400" y="120" width="74" height="54" rx="6"/><rect x="230" y="420" width="90" height="46" rx="6"/><rect x="92" y="256" width="50" height="66" rx="6"/><circle cx="440" cy="230" r="22"/><circle cx="400" cy="440" r="18"/><circle cx="252" cy="80" r="18"/></g>
 <g transform="translate(290 322) scale(.95)"><ellipse rx="150" ry="16" fill="rgba(53,32,90,.14)"/>${office('#fff', '#7446B8', '#35205A')}</g>
 <g transform="translate(398 366)">${pin(0, 0, 1.5, '#1E8E4E')}</g>${iconAt('check', 388, 309, 20, '#1E8E4E', 3.5)}
 <g transform="translate(506 104)">${pin(0, 0, 1.3, '#C8242B')}</g>
</svg>
<div class="abs" style="left:16mm;bottom:17mm"><span class="pill ok">${icon('map-pin-check')}Inside: accepted</span></div><div class="abs" style="left:127mm;top:43mm"><span class="pill bad">${icon('map-pin-x')}Outside: refused</span></div>
<div class="abs" style="left:184mm;top:50mm;width:98mm;display:grid;gap:13mm">
${step(1, 'smartphone', 'Open the app', 'ॲप उघडा', 'Sign in with your mobile number and OTP')}
${step(2, 'map-pin', 'Stand inside', 'कार्यालयात उभे रहा', 'GPS accuracy of 100 m is enough')}
${step(3, 'scan-face', 'Blink and smile', 'डोळे मिचकवा, हसा', 'A live face, matched on the server')}
${step(4, 'clock', 'Done', 'झाले', 'The server sets the time, not the phone')}</div>`);

const X = (h) => 90 + (h - 9) * 94; // 09:00..19:00
const bar = (a, b, c, t, tc = '#fff') => `<rect x="${X(a)}" y="92" width="${X(b) - X(a) - 4}" height="62" rx="10" fill="${c}"/><text x="${(X(a) + X(b) - 4) / 2}" y="130" text-anchor="middle" fill="${tc}" font-family="Bahnschrift" font-weight="600" font-size="20">${t}</text>`;
const day = page(`${head('Your day, marked fairly', mr('तुमचा दिवस, अचूक नोंद'))}
<svg viewBox="0 20 1120 190" style="width:265mm;margin-top:0">
 ${bar(9, 10, '#CDB8EC', 'Open', '#35205A')}${bar(10, 10.25, '#1E8E4E', '')}${bar(10.25, 14, '#E08A00', 'Late')}${bar(14, 18, '#8C5FCB', 'Half day')}${bar(18, 19, '#35205A', 'Closes')}
 ${iconAt('check', X(10) - 1 , 112, 20, '#fff', 3)}
 <path d="M${X(10) + 10} 86V66h-2" stroke="#1E8E4E" stroke-width="3" fill="none"/><text x="${X(10) + 10}" y="56" text-anchor="middle" fill="#1E8E4E" font-family="Bahnschrift" font-weight="700" font-size="22">On time</text>
 ${[[9, '09:00'], [10, '10:00'], [10.25, ''], [14, '14:00'], [18, '18:00'], [19, '19:00']].map(([h, l]) => `<path d="M${X(h) - 2} 160v10" stroke="#8a7aa6" stroke-width="2.500"/><text x="${X(h) - 2}" y="194" text-anchor="middle" fill="#5C6880" font-family="Bahnschrift" font-size="19">${l}</text>`).join('')}
</svg>
<p style="text-align:center;font-size:3.5mm;color:var(--mute);margin:3mm 0 9mm">When you check in decides the mark. Example: a 10:00 to 18:00 shift, 15 minutes of grace.</p>
<div class="grid g3" style="gap:7mm">
 <div class="pc"><svg viewBox="0 0 300 150">${['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((d, i) => `<g transform="translate(${6 + i * 42} 40)"><rect width="36" height="70" rx="9" fill="${i === 6 ? '#FFB547' : '#F1EBFA'}"/><text x="18" y="27" text-anchor="middle" font-family="Bahnschrift" font-weight="700" font-size="18" fill="#35205A">${d}</text>${iconAt(i === 6 ? 'coffee' : 'check', 8, 40, 20, i === 6 ? '#35205A' : '#7446B8', 2.4)}</g>`).join('')}</svg><b>Sundays and holidays off</b>${mr('रविवार व सुट्ट्या')}<small>Marked as holidays, never as absent</small></div>
 <div class="pc"><svg viewBox="0 0 300 150"><path d="M30 112C90 30 150 140 270 46" fill="none" stroke="#D5C8EA" stroke-width="7" stroke-dasharray="1 16" stroke-linecap="round"/>${pin(38, 118, 1.15, '#7446B8')}${pin(264, 62, 1.15, '#7446B8')}<circle cx="150" cy="78" r="38" fill="#fff"/><circle cx="150" cy="78" r="34" fill="#C8242B"/>${iconAt('route-off', 130, 58, 40, '#fff', 2)}</svg><b>No tracking in between</b>${mr('दिवसभर लोकेशन नोंद नाही')}<small>Location is read only to check in and out</small></div>
 <div class="pc"><svg viewBox="0 0 300 150"><circle cx="106" cy="76" r="50" fill="#F1EBFA" stroke="#7446B8" stroke-width="7"/><path d="M106 76V106M106 76V42" stroke="#35205A" stroke-width="7" stroke-linecap="round"/><circle cx="106" cy="76" r="6" fill="#35205A"/>${iconAt('arrow-right', 168, 62, 28, '#7446B8', 2.4)}<rect x="204" y="46" width="62" height="62" rx="16" fill="#1E8E4E"/>${iconAt('check', 217, 59, 36, '#fff', 3)}</svg><b>Forgot to check out?</b>${mr('चेक-आउट विसरलात?')}<small>Closed an hour later, recorded at your shift end</small></div>
</div>`, 'tint');

const MENU = [['layout-dashboard', 'Dashboard'], ['message-square-warning', 'Complaints'], ['message-circle', 'Chat']];
const rows = [['trash', 'Garbage not collected', 'W04', 'Received', ''], ['droplets', 'Water supply or leak', 'W02', 'Assigned', 'warn'], ['construction', 'Road or pothole', 'W07', 'Assigned', 'warn'], ['trees', 'Fallen or dangerous tree', 'W01', 'Resolved', 'ok'], ['waves-horizontal', 'Blocked drain', 'W05', 'Resolved', 'ok']];
const web = page(`<div class="head"><h2>One place for citizens&rsquo; calls</h2><p>${mr('नागरिकांच्या तक्रारी एका नजरेत')}</p></div>
<div class="abs" style="left:22mm;top:44mm">${laptop(dash(MENU, 1, 'Complaints', rows.map(([i, t, w, s, c]) => `<div class="card" style="display:flex;align-items:center;gap:1em;padding:.7em 1em">${tile(i, '3em', 'soft')}<div style="flex:1"><b style="font-size:1.25em">${t}</b><small>SMK-2026-&bull;&bull;&bull;&bull;&bull;&bull;</small></div><span style="font-size:1.1em">${w}</span><span class="pill ${c}" style="font-size:1.05em;padding:.35em .9em;width:8em;justify-content:center">${s}</span></div>`).join(''), 'Office staff'), '166mm')}</div>
<div class="abs" style="left:206mm;top:56mm;width:76mm;display:grid;gap:13mm">
${feature('layout-dashboard', 'Dashboard', 'Your own attendance today', '')}
${feature('message-square-warning', 'Complaints', 'See every ward, answer callers. Ward teams do the work.', '')}
${feature('message-circle', 'Chat', 'Message your administrator, with photos and voice notes', '')}
</div>
<div class="abs lv"><div><b>Need leave or a correction?</b>${mr('रजा किंवा दुरुस्ती')}</div>${[['smartphone', 'Ask in the app'], ['user-check', 'Senior decides'], ['badge-check', 'Record updates']].map(([i, t]) => `<span>${icon(i, '8.5mm', 1.7)}${t}</span>`).join(icon('arrow-right', '6mm', 2.2, 'opacity:.6'))}</div>`);

module.exports = { file: 'FieldOps_Brochure_04_Office_Staff', title: 'FieldOps SMKMC: office staff brochure', name: 'For office staff', accent: '#7446B8', deep: '#35205A', tint: '#F1EBFA', css: `
.st{display:flex;gap:5mm;align-items:center;position:relative}.st em{position:absolute;left:-2.5mm;top:-2.500mm;z-index:1;width:7mm;height:7mm;border-radius:50%;background:#35205A;color:#fff;font:700 3.8mm/7mm var(--disp);text-align:center}.st b{font:600 7.4mm/1.1 var(--disp);display:block}.st small{font-size:3.9mm}.st .mr{font-size:4.8mm;color:var(--accent)}
.pc{background:#fff;border-radius:5mm;padding:6mm 6mm 8mm;text-align:center}.pc svg{width:100%;height:41mm}.pc b{font:600 5.6mm/1.15 var(--disp);display:block}.pc .mr{display:block;font-size:4.1mm;color:var(--accent);margin:.5mm 0 1mm}
.lv{left:16mm;right:16mm;bottom:17mm;height:22mm;border-radius:5mm;background:var(--deep);color:#fff;display:flex;align-items:center;justify-content:space-between;padding:0 9mm}.lv b{font:600 5.4mm var(--disp);display:block}.lv .mr{font-size:4mm;opacity:.8}.lv>span{display:flex;align-items:center;gap:3mm;font:600 4.7mm var(--disp)}`, pages: [cover, checkin, day, web] };
