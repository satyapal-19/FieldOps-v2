const k = require('../kit'), b = require('../bilingual');
const { icon, tile, page, brand, personSvg, person, avatar, CAST, skyline, ring } = k;
const { bi, bhead, tabs, qr, faceCam } = b;
const phone = (inner, w, style, t = '06:20') => k.phone(inner, w, style).replace('9:41', t);
const W = CAST.worker, W2 = CAST.worker2;
const crew = [W, W2, { ...W, skin: '#8F5636' }, { ...W2, shirt: '#2E6B5E', skin: '#A96A45' }, { ...W, shirt: '#6A4A2E', skin: '#C08A62' }, { ...W2, skin: '#8F5636', shirt: '#3E5A9A' }];

// --- cover: the inspector with the squad linked around them
const N = [[560, 170, 0], [742, 92, 1], [944, 130, 2], [1040, 300, 3], [566, 372, 4], [1030, 500, 5]], C = [800, 400];
const node = ([x, y, i], n) => `<svg x="${x - 54}" y="${y - 54}" width="108" height="108" viewBox="42 44 116 116"><clipPath id="c${n}"><circle cx="100" cy="102" r="55"/></clipPath><circle cx="100" cy="102" r="57" fill="#fff"/><circle cx="100" cy="102" r="53" fill="#D3EEEA"/><g clip-path="url(#c${n})">${person(crew[i])}</g></svg><circle cx="${x + 38}" cy="${y + 38}" r="15" fill="${n === 4 ? '#F2A51D' : '#2FBF71'}" stroke="#fff" stroke-width="4"/>`;
const cover = page(`<svg class="abs" viewBox="0 0 1122 794" preserveAspectRatio="xMidYMid slice" style="inset:0;width:100%;height:100%"><defs><linearGradient id="g" x1="0" x2="1" y2="1"><stop offset="0" stop-color="#05332F"/><stop offset="1" stop-color="#0FA093"/></linearGradient></defs><rect width="1122" height="794" fill="url(#g)"/>
${[150, 265, 385, 510].map((r) => `<circle cx="${C[0]}" cy="${C[1]}" r="${r}" fill="#fff" fill-opacity=".045" stroke="#fff" stroke-opacity=".16" stroke-width="2"/>`).join('')}
<svg y="640" width="1122" height="154" viewBox="0 0 1200 160" preserveAspectRatio="none">${skyline('rgba(0,30,28,.35)')}</svg>
${N.map(([x, y]) => `<path d="M${C[0]} ${C[1]}L${x} ${y}" stroke="#fff" stroke-width="4" stroke-dasharray="3 11" stroke-linecap="round" opacity=".75"/>`).join('')}${N.map(node).join('')}</svg>
<div class="abs" style="left:16mm;top:15mm">${brand()}</div>
<div class="abs" style="left:16mm;top:52mm;width:130mm"><h1 class="mr">तुमची टीम.<br><span style="color:#8FF0DD">एका नजरेत.</span></h1><p style="font:500 7mm var(--disp);margin-top:5mm">Your team, at a glance</p></div>
<div class="abs" style="left:16mm;bottom:22mm"><b class="mr" style="font-size:6mm">निरीक्षक</b><div style="font:600 4.6mm var(--disp);opacity:.85">For inspectors</div></div>
<div class="abs" style="left:180mm;bottom:-18mm">${personSvg({ ...CAST.inspector, prop: 'tablet' }, '152mm')}</div>`, 'dark cover');

// --- my team
const mem = (o, name, tag, cls, btn) => `<div class="pcard lrow" style="padding:.5em .8em">${avatar(o, '2.7em', '#E4F4F2')}<div><b class="mr" style="font-size:1.05em">${name}</b></div>${btn ? `<span class="ci">${icon('log-in', '1em', 2.400)} Check-in</span>` : `<span class="tag ${cls} x">${tag}</span>`}</div>`;
const team = `<div class="pbar mr">माझी टीम</div><div class="pbody"><div class="tri"><span><b class="num">3</b><small class="mr">उपस्थित</small></span><span><b class="num" style="color:#B86E00">1</b><small class="mr">उशिरा</small></span><span><b class="num" style="color:var(--bad)">1</b><small class="mr">चेक-इन नाही</small></span></div>
${mem(crew[0], 'कामगार १', 'उपस्थित', '')}${mem(crew[1], 'कामगार २', 'उपस्थित', '')}${mem(crew[4], 'कामगार ३', 'उशिरा', 'w')}${mem(crew[5], 'कामगार ४', '', '', 1)}${mem(crew[2], 'कामगार ५', 'उपस्थित', '')}
<div class="pbtn mr" style="margin-top:auto">+ कामगार जोडा</div></div>`;
const alert = (ic, tone, mr, en, who) => `<div class="al ${tone}">${tile(ic, '14mm', tone)}${bi(mr, en)}${avatar(who, '13mm', '#E4F4F2')}</div>`;
const p2 = page(`<div class="p2"><div>${bhead('आज कोण, कुठे?', 'My team shows who is placed under you today')}
<div class="sumr"><div style="color:var(--ok)">${ring(60, '3', '34mm', '#1E8E4E', '#fff')}${bi('उपस्थित', 'Present')}</div><div style="color:#B86E00">${ring(20, '1', '34mm', '#E08A00', '#fff')}${bi('उशिरा', 'Late')}</div><div style="color:var(--bad)">${ring(20, '1', '34mm', '#C8242B', '#fff')}${bi('चेक-इन नाही', 'Not checked in')}</div></div>
<h3 class="mr" style="font-size:6.500mm;margin:9mm 0 4mm">सूचना लगेच मिळते <span style="font:500 4.6mm var(--disp);color:var(--mute)">&nbsp;You are alerted</span></h3>
<div class="als">${alert('clock-alert', 'warn', 'सदस्य उशिरा आला', 'Late arrival', crew[4])}${alert('user-x', 'bad', 'अजून चेक-इन नाही', 'Not checked in yet', crew[5])}${alert('siren', 'bad', 'अचानक तपासणी चुकली', 'Spot check missed', crew[2])}</div></div>
<div class="p2r">${phone(team, '78mm')}</div></div>`, 'tint');

// --- presence code + face
const codeScr = `<div class="pbar mr">माझा उपस्थिती कोड</div><div class="pbody" style="align-items:center;justify-content:center;gap:1.2em">${qr('13em')}<b class="num" style="font-size:3em;letter-spacing:.08em">482 913</b><div class="bar30"><i></i></div><small class="mr">दर ३० सेकंदांनी बदलतो</small></div>`;
const scanScr = `<div class="pbar mr">कामगार ४</div><div class="pbody"><div class="cam scan" style="height:11.5em">${qr('7.6em')}<u></u></div>${faceCam(W2, 'हसा', '<path d="M86 100c7 12 21 12 28 0z" fill="#fff" stroke="#5b2c1c" stroke-width="2"/>', '13.6em')}<div class="pbtn ok mr">${icon('check', '1.2em', 3)} चेक-इन नोंदवले</div></div>`;
const p3 = page(`${bhead('फोन नाही चालत? तुम्ही नोंद करा', 'Mark a team member who cannot do it themselves')}
<div class="duo"><div class="side"><div style="margin-bottom:-2mm">${personSvg(W2, '96mm')}</div>${bi('कामगाराचा कोड', 'Worker shows a code')}</div>
${phone(codeScr, '56mm')}<div class="link"><div class="lk">${icon('scan-line', '11mm', 1.800)}</div><i></i></div>${phone(scanScr, '56mm')}
<div class="side"><div style="margin-bottom:-2mm">${personSvg({ ...CAST.inspector, prop: 'phone' }, '96mm')}</div>${bi('निरीक्षक स्कॅन करतो', 'Inspector scans')}</div></div>
<div class="chips"><span>${icon('qr-code', '7mm')}${bi('कोड किंवा ६ अंक', 'QR or 6 digits')}</span><b>+</b><span>${icon('scan-face', '7mm')}${bi('कामगाराचा चेहरा', 'The worker’s own face')}</span><b>=</b><span>${icon('users', '7mm')}${bi('दोघेही जागेवर', 'Both are there, together')}</span></div>`, 'dark');

// --- corrections, add worker, tasks
const esc = `<div class="esc"><div class="en">${avatar(crew[4], '24mm', '#fff')}${bi('कामगार', 'Asks for a correction')}</div><div class="el"><i></i>${icon('send', '7mm')}</div>
<div class="en you">${avatar(CAST.inspector, '31mm', '#fff')}${bi('तुम्ही: २४ तास', 'You answer in 24 hours')}<div class="yn"><span class="y">${icon('check', '4.500mm', 3)} मंजूर</span><span class="n">${icon('x', '4.500mm', 3)} नाकारले + कारण</span></div></div>
<div class="el late"><em class="num">24h</em><i></i>${icon('arrow-up-right', '7mm', 2.200)}</div><div class="en">${avatar(CAST.wardInspector, '24mm', '#fff')}${bi('प्रभाग निरीक्षक', 'Told if you are late')}</div></div>`;
const add = [['user-plus', 'कामगार जोडा', 'Code, name, mobile'], ['smartphone', 'साइन इन + संमती', 'Worker signs in, agrees'], ['scan-face', 'चेहरा नोंदवा', 'Enrol 3 to 5 photos'], ['circle-check', 'पहिले चेक-इन', 'First check-in']];
const task = [['clipboard-plus', 'नवीन', 'Assign'], ['camera', 'फोटो', 'Photo proof'], ['thumbs-up', 'मंजूर', 'Approve']];
const strip = (a) => a.map(([i, m, e], n) => `<div class="s4">${tile(i, '17mm', n === a.length - 1 ? 'ok' : '')}${bi(m, e)}</div>`).join(`<div class="ar">${icon('chevron-right', '6mm', 2.400)}</div>`);
const p4 = page(`${bhead('दुरुस्ती: २४ तासांत उत्तर', 'Attendance corrections, longest waiting first')}${esc}
<div class="bot"><div><h3 class="mr">नवीन कामगार <small>New worker, ready for the squad</small></h3><div class="strip">${strip(add)}</div></div><div class="tk"><h3 class="mr">कामे <small>Tasks, start to finish</small></h3><div class="strip">${strip(task)}</div></div></div>`);

module.exports = { file: 'FieldOps_Brochure_02_Inspector', title: 'FieldOps SMKMC: inspector brochure', name: 'निरीक्षक · Inspector', accent: '#0E8F83', deep: '#07433E', tint: '#E4F4F2', lang: 'mr', pages: [cover, p2, p3, p4],
  css: b.CSS + `
.p2{display:grid;grid-template-columns:1fr 80mm;gap:16mm}.p2r{display:grid;place-items:center;height:172mm}
.sumr{display:flex;gap:10mm}.sumr>div{text-align:center}.sumr svg{margin:0 auto 1mm}.sumr .bi b,.sumr .bi small{color:var(--ink)}
.als{display:flex;flex-direction:column;gap:3mm}.al{display:flex;align-items:center;gap:5mm;background:#fff;border-radius:4mm;padding:2.500mm 5mm 2.500mm 3mm;box-shadow:0 1mm 4mm rgba(7,67,62,.1)}.al .av{margin-left:auto}
.tri{display:grid;grid-template-columns:repeat(3,1fr);background:#fff;border-radius:.9em;padding:.6em 0;text-align:center}.tri b{font-size:2.1em;color:var(--ok);line-height:1.1}.tri small{line-height:1.2}
.ci{margin-left:auto;background:var(--accent);color:#fff;border-radius:.6em;padding:.45em .8em;font:600 .9em var(--disp);display:flex;gap:.3em;align-items:center}
.duo{display:flex;align-items:flex-end;justify-content:space-between}.side{width:50mm;text-align:center}.side svg{margin:0 auto}.side .bi{margin-top:4mm}
.bar30{width:12em;height:.6em;border-radius:1em;background:#DCE4EC}.bar30 i{display:block;width:65%;height:100%;border-radius:1em;background:var(--accent)}
.scan{display:grid;place-items:center}.scan svg{width:7.6em!important;height:7.6em!important;border-radius:.4em}.scan u{position:absolute;left:18%;right:18%;top:50%;height:.25em;background:#5BE39A;box-shadow:0 0 1em #5BE39A}
.link{align-self:center;position:relative;width:24mm;display:grid;place-items:center}.link i{position:absolute;left:-2mm;right:-2mm;top:50%;border-top:.9mm dashed rgba(255,255,255,.6)}.lk{position:relative;z-index:1;width:20mm;height:20mm;border-radius:50%;background:#8FF0DD;color:var(--deep);display:grid;place-items:center}
.chips{display:flex;justify-content:center;align-items:center;gap:6mm;margin-top:5mm}.chips>span{display:flex;gap:3mm;align-items:center;background:rgba(255,255,255,.12);border-radius:4mm;padding:2mm 5mm;color:#8FF0DD}.chips .bi b{color:#fff;font-size:4.5mm}.chips>b{font:700 9mm var(--disp)}
.esc{display:flex;align-items:center;justify-content:space-between;background:var(--tint);border-radius:6mm;padding:5mm 12mm;height:78mm}.en{text-align:center;width:54mm}.en .av{margin:0 auto 2mm;box-shadow:0 0 0 1mm #fff}.en.you .av{box-shadow:0 0 0 1.500mm var(--accent)}
.el{flex:1;position:relative;display:flex;align-items:center;justify-content:center;color:var(--accent);height:10mm}.el i{position:absolute;left:0;right:0;top:50%;border-top:.8mm dashed currentColor;opacity:.55}.el>svg{position:relative;background:var(--tint);padding:0 1mm;box-sizing:content-box}.el.late{color:var(--bad)}.el em{position:absolute;top:-8mm;font-style:normal;font-size:7mm}
.yn{display:flex;gap:2mm;justify-content:center;margin:2mm -8mm 0}.yn span{display:flex;gap:1mm;align-items:center;border-radius:9mm;padding:.8mm 3mm;font:700 3.7mm var(--mr);color:#fff;white-space:nowrap}.y{background:var(--ok)}.n{background:var(--bad)}
.bot{display:grid;grid-template-columns:1.45fr 1fr;gap:9mm;margin-top:12mm}.bot h3{font-size:6.500mm;margin-bottom:5mm}.bot h3 small{display:inline;font:500 4.2mm var(--disp);margin-left:2mm}.tk{border-left:.4mm solid var(--line);padding-left:9mm}
.strip{display:flex;justify-content:space-between}.s4{text-align:center;flex:1}.s4 .bi{margin-top:2mm}.s4 .bi b{font-size:4.2mm}.s4 .bi small{font-size:3.3mm}.strip .ar{padding-top:5mm;color:var(--accent)}` };
