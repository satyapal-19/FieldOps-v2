const k = require('../kit');
const { icon, iconAt, tile, page, brand, personSvg, CAST, phone, laptop, pin, skyline, city } = k;
const bi = (m, e) => `<div class="head"><h2 class="mr">${m}</h2><p>${e}</p></div>`;
const form = `<div class="pbar mr" style="font-family:var(--mr)">नागरिक पोर्टल</div><div class="pbody mr" style="gap:.65em"><b style="font-size:1.35em">तक्रार नोंदवा</b>
<div><small>समस्या काय आहे?</small><div class="in">कचरा उचलला नाही ${icon('chevron-down')}</div></div>
<div><small>समस्या व ठिकाण (खूण) सांगा</small><div class="in" style="height:5.2em;align-items:flex-start">बस स्थानकाजवळ तीन दिवसांपासून कचरा पडून आहे.</div></div>
<div><small>प्रभाग (माहीत असल्यास)</small><div class="in">माहीत नाही ${icon('chevron-down')}</div></div>
<div class="in" style="justify-content:center;color:var(--ok);font-weight:600">ठिकाण जोडले ✓</div>
<div><small>मोबाइल क्रमांक (ऐच्छिक)</small><div class="in">&nbsp;</div></div>
<div class="pbtn" style="font-family:var(--mr);margin-top:auto">तक्रार नोंदवा</div></div>`;
const done = `<div class="pbar mr" style="font-family:var(--mr)">नागरिक पोर्टल</div><div class="pbody mr" style="justify-content:center"><div class="pcard" style="text-align:center;padding:2em .8em"><div style="color:var(--ok)">${icon('circle-check', '6em', 1.5)}</div><b style="font-size:1.35em;display:block;margin:.5em 0">तक्रार नोंदवली. धन्यवाद.</b><small>तुमचा मागोवा क्रमांक</small><b class="num" style="font-size:1.45em;color:var(--accent);white-space:nowrap">SMK-2026-7K3QX9</b></div><div class="pbtn" style="font-family:var(--mr)">तक्रारीची स्थिती</div></div>`;

const cover = page(`
<svg class="abs" viewBox="0 0 1123 794" style="inset:0;width:100%;height:100%">
 <circle cx="820" cy="330" r="300" fill="#1F8A4C" opacity=".55"/><circle cx="820" cy="330" r="215" fill="#37A765" opacity=".5"/>
 <svg x="0" y="476" width="1123" height="170" viewBox="0 0 1200 160" preserveAspectRatio="none">${skyline('rgba(255,255,255,.13)')}</svg>
 <path d="M0 640H1123V794H0z" fill="#07301A"/><path d="M0 640H1123V654H0z" fill="#CFE8D8" opacity=".5"/><path d="M30 722H1123" stroke="#fff" stroke-width="6" stroke-dasharray="52 40" opacity=".35"/>
 <g transform="translate(560 640)"><rect x="-5" y="-190" width="10" height="190" fill="#9CC9AE"/><path d="M0 -188h50" stroke="#9CC9AE" stroke-width="8" stroke-linecap="round"/><path d="M40 -184h30l8 12H32z" fill="#FFCF6B"/></g>
 <g transform="translate(660 640)"><rect x="-8" y="-80" width="16" height="80" fill="#7A5434"/><circle cy="-120" r="52" fill="#2FA262"/><circle cx="-32" cy="-96" r="32" fill="#279055"/><circle cx="32" cy="-98" r="34" fill="#37B36E"/></g>
 <g transform="translate(985 648)"><path d="M-44 0l-8-78H52L44 0z" fill="#4B5A66"/><path d="M-60 -78H60v-13H-60z" fill="#34404A"/><path d="M-24 -62l5 50M0 -62v50M24 -62l-5 50" stroke="#34404A" stroke-width="5"/><path d="M-46 -90c4-26 26-34 40-24 10-20 46-12 50 24z" fill="#8C6F4E"/><circle cx="-18" cy="-106" r="13" fill="#B7C4CE"/><path d="M14 -126l22 8-8 26-22-8z" fill="#E0B458"/><path d="M52 0c10-24 34-26 42 0z" fill="#8C6F4E"/><path d="M-100 0c6-20 30-22 38 0z" fill="#A9825A"/></g>
 ${pin(985, 512, 2.6, '#C8102E')}
</svg>
<div class="abs" style="left:16mm;top:15mm">${brand()}</div>
<div class="abs" style="left:16mm;top:50mm;width:150mm"><h1 class="mr" style="font-size:19.5mm">समस्या दिसली?<br><span style="color:#FFCF6B">आम्हाला कळवा.</span></h1><p style="font:600 8mm var(--disp);margin-top:5mm">See a problem? Tell us.</p></div>
<div class="abs" style="right:73mm;bottom:17mm">${personSvg({ ...CAST.citizen, prop: 'phone' }, '118mm')}</div>`, 'dark cover');

const cats = [['trash', 'कचरा', 'Garbage'], ['waves-horizontal', 'गटार', 'Drain'], ['construction', 'रस्ता / खड्डा', 'Road'], ['droplets', 'पाणी', 'Water'], ['trees', 'झाड', 'Tree'], ['paw-print', 'भटकी जनावरे', 'Stray animals'], ['circle-ellipsis', 'इतर', 'Other']];
const free = [['log-in', 'लॉगिन नाही', 'No sign-in'], ['smartphone', 'कोणताही ब्राउझर', 'Any browser'], ['languages', 'मराठी / English', 'Two languages']];
const report = page(`${bi('तक्रार नोंदवा, लॉगिनशिवाय', 'Report a problem without signing in')}
<div style="width:158mm;margin-top:12mm"><div class="cats">${cats.map(([i, m, e]) => `<div>${tile(i, '23mm')}<b class="mr">${m}</b><small>${e}</small></div>`).join('')}</div>
<div class="free">${free.map(([i, m, e]) => `<div>${icon(i, '9mm', 1.7)}<div><b class="mr">${m}</b><small>${e}</small></div></div>`).join('')}</div>
</div>
<div class="abs" style="right:51mm;top:20mm;z-index:1">${phone(form, '63mm')}</div><div class="abs" style="right:10mm;top:65mm;z-index:2">${phone(done, '57mm')}</div>`, 'tint');

const S = [['inbox', 'प्राप्त', 'Received'], ['users', 'पथकाकडे सोपवली', 'Assigned to a team'], ['hammer', 'काम सुरू', 'Work in progress'], ['circle-check-big', 'निकाली', 'Resolved']];
const track = page(`${bi('तुमची तक्रार कुठे पोहोचली?', 'Follow it with your tracking ID')}
<div class="tick"><div>${icon('ticket', '17mm', 1.4)}</div><div><span class="mr">मागोवा क्रमांक</span><small>Tracking ID</small></div><b class="num">SMK-2026-7K3QX9</b></div>
<svg class="abs" viewBox="0 0 1000 160" style="left:16mm;top:113mm;width:265mm"><path d="M0 96C120 40 200 140 375 90S640 50 750 90 900 120 1000 70" fill="none" stroke="rgba(255,255,255,.16)" stroke-width="34" stroke-linecap="round"/><path d="M0 96C120 40 200 140 375 90S640 50 750 90 900 120 1000 70" fill="none" stroke="#FFCF6B" stroke-width="3.500" stroke-dasharray="14 12" stroke-linecap="round"/></svg>
<div class="stp">${S.map(([i, m, e], n) => `<div><span class="${n === 3 ? 'end' : ''}">${icon(i, '17mm', 1.5)}</span><b class="mr">${m}</b><small>${e}</small></div>`).join('')}</div>`, 'dark');

const D = [[46, 41], [46, 43], [45, 38], [46, 42], [44, 40], [46, 44], [45, 41]];
const bars = `<svg viewBox="0 -70 560 250" style="width:100%;flex:1;min-height:0">${D.map(([a, p], i) => { const x = 22 + i * 77, h = (v) => v * 4.3; return `<rect x="${x}" y="${150 - h(a)}" width="26" height="${h(a)}" rx="4" fill="#CFE5D8"/><rect x="${x + 29}" y="${150 - h(p)}" width="26" height="${h(p)}" rx="4" fill="#1F8A4C"/><text x="${x + 42}" y="${144 - h(p)}" text-anchor="middle" font-family="Bahnschrift" font-size="15" font-weight="700" fill="#0C4426">${p}</text><text x="${x + 27}" y="172" text-anchor="middle" font-family="Bahnschrift" font-size="14" fill="#5C6880">${i + 1}</text>`; }).join('')}<path d="M10 150.500H550" stroke="#A9B4C6" stroke-width="1.500"/></svg>`;
const wardPage = `<div class="pub mr"><div class="top"><img src="${k.LOGO}"><b>नागरिक पोर्टल</b></div><div class="bd"><div class="card" style="width:20em;display:flex;flex-direction:column"><b style="font-size:1.4em">प्रभाग W04</b><svg viewBox="0 0 600 420" style="width:100%;margin:auto">${city({ hi: 5, fill: '#E6F5EC', line: '#8DBFA2', roads: '#fff', river: '#A8D4F2', hiFill: '#1F8A4C' })}</svg></div><div class="card" style="flex:1;display:flex;flex-direction:column"><b style="font-size:1.25em">मागील ७ दिवसांतील कामावरील कर्मचारी</b><div style="font-size:1.05em;margin:.5em 0;color:#5C6880"><i class="dot" style="background:#CFE5D8"></i> नेमलेले &nbsp; <i class="dot" style="background:#1F8A4C"></i> उपस्थित</div>${bars}</div></div></div>`;
const never = [['id-card', 'नावे', 'Names'], ['camera', 'फोटो', 'Photos'], ['map-pin', 'ठिकाणे', 'Locations']];
const open = page(`${bi('तुमच्या प्रभागात किती कर्मचारी?', 'See how many staff work in your ward, day by day')}
<div class="abs" style="left:22mm;top:52mm">${laptop(wardPage, '163mm')}</div>
<div class="abs" style="left:207mm;top:50mm;width:74mm"><b class="mr" style="font-size:6.2mm;line-height:1.25">फक्त संख्या.<br>हे कधीही नाही:</b><small style="font-size:4mm">Counts only. Never published:</small><div class="nev">${never.map(([i, m, e]) => `<div><span>${icon(i, '10mm', 1.6)}</span><div><b class="mr">${m}</b><small>${e}</small></div></div>`).join('')}</div></div>
<div class="abs prv">${icon('shield-check', '10mm', 1.7)}<div><b class="mr">तुमचे नाव व क्रमांक ऐच्छिक आहेत आणि कधीही सार्वजनिक दाखवले जात नाहीत.</b><small>Your name and number are optional and never shown publicly.</small></div></div>`);

module.exports = { file: 'FieldOps_Brochure_06_Citizen', title: 'FieldOps SMKMC: citizen brochure', name: 'नागरिकांसाठी · For citizens', lang: 'mr', accent: '#1F8A4C', deep: '#0C4426', tint: '#E6F5EC', css: `
.in{display:flex;justify-content:space-between;align-items:center;background:#fff;border:.08em solid #C9D2DF;border-radius:.6em;padding:.5em .7em;font-size:1.02em}
.cats{display:grid;grid-template-columns:repeat(4,1fr);gap:10mm 4mm;text-align:center}.cats b{display:block;font-size:5mm;margin-top:2.500mm}.cats small{font-size:3.8mm}
.free{display:flex;gap:4mm;margin-top:14mm}.free>div{flex:1;display:flex;align-items:center;gap:3mm;background:#fff;border-radius:4mm;padding:4mm;color:var(--accent)}.free b{font-size:4.3mm;color:var(--ink);white-space:nowrap}
.tick{display:flex;align-items:center;gap:8mm;background:#fff;color:var(--ink);border-radius:6mm;padding:8mm 14mm;width:max-content;margin:4mm auto 0;position:relative}.tick:before,.tick:after{content:"";position:absolute;width:11mm;height:11mm;border-radius:50%;background:var(--deep);top:calc(50% - 5.5mm)}.tick:before{left:-5.5mm}.tick:after{right:-5.5mm}.tick svg{color:var(--accent)}.tick span{font-size:5mm;font-weight:600}.tick small{color:var(--mute);font-size:4mm}.tick>b{font-size:15mm;letter-spacing:.02em;border-left:.6mm dashed #B9C6BE;padding-left:8mm}
.stp{position:absolute;left:16mm;right:16mm;top:114mm;display:grid;grid-template-columns:repeat(4,1fr);text-align:center}.stp span{display:grid;place-items:center;width:36mm;height:36mm;border-radius:50%;margin:0 auto 5mm;background:#fff;color:var(--deep);box-shadow:0 0 0 3mm var(--deep)}.stp .end{background:#FFCF6B}.stp b{font-size:6.6mm;display:block}.stp small{font-size:4.4mm}
.pub{height:100%;display:flex;flex-direction:column;background:#F3F5F9}.pub .top{background:#1F3864;color:#fff;display:flex;gap:.7em;align-items:center;padding:.6em 1.2em;font-size:1.25em}.pub .top img{width:2em}.bd{flex:1;display:flex;gap:1em;padding:1em;min-height:0}
.nev{display:grid;gap:5mm;margin-top:6mm}.nev>div{display:flex;gap:5mm;align-items:center}.nev span{position:relative;width:19mm;height:19mm;border-radius:50%;display:grid;place-items:center;color:var(--bad);border:1.100mm solid var(--bad)}.nev span:after{content:"";position:absolute;width:1.100mm;height:17mm;background:var(--bad);transform:rotate(45deg)}.nev b{font-size:5.4mm}.nev small{font-size:3.9mm}
.prv{left:16mm;right:16mm;bottom:15.500mm;display:flex;gap:5mm;align-items:center;background:var(--tint);border-radius:4mm;padding:2.500mm 7mm;color:var(--accent)}.prv b{font-size:4.6mm;color:var(--ink)}`, pages: [cover, report, track, open] };
