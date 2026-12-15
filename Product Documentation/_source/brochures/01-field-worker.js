const k = require('../kit'), b = require('../bilingual');
const { icon, iconAt, tile, page, brand, personSvg, person, avatar, CAST, skyline, pin, ring } = k;
const phone = (...a) => k.phone(...a).replace('9:41', '05:56');
const { bi, bhead, tabs, lightCity, faceCam } = b;

const smile = '<path d="M86 100c7 12 21 12 28 0z" fill="#fff" stroke="#5b2c1c" stroke-width="2"/>';
const wink = `<circle cx="90" cy="88" r="4" fill="${CAST.worker.skin}"/><circle cx="110" cy="88" r="4" fill="${CAST.worker.skin}"/><path d="M85 88c3 3 7 3 10 0M105 88c3 3 7 3 10 0" stroke="#1b1416" stroke-width="2.4" fill="none" stroke-linecap="round"/>`;
const steps3 = (n) => `<div class="st3">${['लोकेशन', 'चेहरा', 'निकाल'].map((t, i) => `<span class="${i < n ? 'd' : i === n ? 'n' : ''}"><i>${i < n ? icon('check', '.9em', 3) : i + 1}</i><b class="mr">${t}</b></span>`).join('')}</div>`;

const home = `<div class="pbar">FieldOps</div><div class="pbody"><div class="lrow">${avatar(CAST.worker, '3em', '#FEF0E6')}<b class="mr" style="font-size:1.15em">नमस्कार</b></div>
<div class="pcard"><div class="lrow"><b class="mr">आज</b><span class="tag g x">चेक-इन नाही</span></div><small>06:00 – 14:00</small></div>
<div class="bigbtn">${icon('fingerprint-pattern', '4.4em', 1.5)}<b class="mr">Check-in करा</b></div><small class="mr" style="text-align:center">कामावर पोहोचल्यावर हे बटण दाबा</small></div>${tabs(0)}`;
const gps = `${steps3(0)}<div class="pbody"><div class="gps"><svg viewBox="120 120 220 190" preserveAspectRatio="xMidYMid slice">${lightCity({ hi: 5, hiFill: '#FBD3B8' })}<circle cx="235" cy="212" r="52" fill="rgba(30,142,78,.16)" stroke="#1E8E4E" stroke-width="3"/><circle cx="235" cy="212" r="28" fill="rgba(30,142,78,.22)"/>${pin(235, 214, 1, '#E05A10')}</svg></div>
<div class="pcard lrow"><span class="dot"></span><b class="mr">सध्याची अचूकता: 12 मी.</b></div><small class="mr" style="text-align:center">मोकळ्या जागी उभे राहा</small></div>`;
const face = `${steps3(1)}<div class="pbody">${faceCam(CAST.worker, 'डोळे मिचकावा', wink, '12.6em')}${faceCam(CAST.worker, 'हसा', smile, '12.6em')}<div class="lrow" style="justify-content:center;color:var(--accent)">${icon('volume-2', '1.6em')}<small class="mr">आवाज चालू आहे</small></div></div>`;
const result = `${steps3(3)}<div class="pbody" style="align-items:center;justify-content:center;text-align:center"><div class="okc">${icon('check', '5.4em', 3)}</div><b class="mr" style="font-size:1.45em">चेक-इन नोंदवले</b><b class="num" style="font-size:3em;line-height:1">05:56</b><span class="tag" style="font-size:1.05em">उपस्थित</span><small class="mr">तुम्ही कामावर आहात</small></div>`;

const cover = page(`
<svg class="abs" viewBox="0 0 1122 794" preserveAspectRatio="xMidYMid slice" style="inset:0;width:100%;height:100%"><defs><radialGradient id="sun"><stop offset="0" stop-color="#FFD27A"/><stop offset="1" stop-color="#F58A2C"/></radialGradient><linearGradient id="sky" x2="0" y2="1"><stop offset="0" stop-color="#7A2C05"/><stop offset="1" stop-color="#D9560F"/></linearGradient></defs>
<rect width="1122" height="794" fill="url(#sky)"/><circle cx="745" cy="470" r="420" fill="#fff" opacity=".05"/><circle cx="745" cy="470" r="330" fill="#fff" opacity=".06"/><circle cx="745" cy="470" r="240" fill="url(#sun)"/>
<svg y="534" width="1122" height="200" viewBox="0 0 1200 160" preserveAspectRatio="none">${skyline('#8F360A')}</svg><path d="M0 730H1122V794H0z" fill="#5C2003"/><path d="M0 762H1122" stroke="#FFB547" stroke-width="5" stroke-dasharray="46 34"/></svg>
<div class="abs" style="left:16mm;top:15mm">${brand()}</div>
<div class="abs" style="left:16mm;top:50mm;width:150mm"><h1 class="mr">तुमची हजेरी.<br><span style="color:#FFC873">तुमच्या हातात.</span></h1><p style="font:500 7mm var(--disp);margin-top:5mm">Your attendance, in your hands</p></div>
<div class="abs" style="left:16mm;bottom:24mm;color:#fff"><b class="mr" style="font-size:6mm">कर्मचारी</b><div style="font:600 4.6mm var(--disp);opacity:.85">For field workers</div></div>
<div class="abs" style="right:118mm;bottom:7mm">${personSvg({ ...CAST.worker2 }, '112mm')}</div>
<div class="abs" style="right:66mm;bottom:5mm">${personSvg({ ...CAST.worker, prop: 'broom' }, '128mm')}</div>
${phone(result, '50mm', 'position:absolute;right:13mm;top:38mm;transform:rotate(7deg)')}`, 'dark cover');

const st = (n, scr, mr, en) => `<div class="ps">${phone(scr, '56mm')}<div class="psl"><i>${n}</i>${bi(mr, en)}</div></div>`;
const p2 = page(`${bhead('चेक-इन: फक्त ४ पायऱ्या', 'Check in, in 4 steps')}
<div class="pflow">${[st(1, home, 'बटण दाबा', 'Tap Check in'), st(2, gps, 'मोकळ्या जागी थांबा', 'In your ward, under open sky'), st(3, face, 'मिचकावा आणि हसा', 'Blink and smile'), st(4, result, 'नोंद झाली', 'Recorded, with server time')].join(`<span class="ar">${icon('chevron-right', '9mm', 2.4)}</span>`)}</div>`, 'tint');

// Example shift 06:00-14:00; x scale: 90px per hour from 05:00
const X = (h) => 30 + (h - 5) * 98;
const seg = (a, z, f, mr, en, tc = '#fff') => `<rect x="${X(a)}" y="120" width="${X(z) - X(a)}" height="76" fill="${f}"/>${mr ? `<text x="${(X(a) + X(z)) / 2}" y="153" text-anchor="middle" fill="${tc}" class="mrt" font-size="23">${mr}</text><text x="${(X(a) + X(z)) / 2}" y="180" text-anchor="middle" fill="${tc}" font-size="16">${en}</text>` : ''}`;
const tick = (h, t, mr, en, anchor = 'middle', dx = 0) => `<path d="M${X(h)} 196v18" stroke="#fff" stroke-width="3"/><text x="${X(h) + dx}" y="240" text-anchor="${anchor}" class="num" font-size="25" fill="#fff">${t}</text><text x="${X(h) + dx}" y="264" text-anchor="${anchor}" class="mrt" font-size="18" fill="#FFD9BC">${mr}</text><text x="${X(h) + dx}" y="285" text-anchor="${anchor}" font-size="15" fill="rgba(255,255,255,.75)">${en}</text>`;
const bar = `<svg viewBox="0 0 1060 292" style="width:265mm;height:73mm;margin-top:4mm">
<clipPath id="r"><rect x="${X(5)}" y="120" width="${X(15) - X(5)}" height="76" rx="18"/></clipPath>
<g clip-path="url(#r)">${seg(5, 6.25, '#1E8E4E', 'वेळेवर', 'On time')}${seg(6.25, 10, '#E08A00', 'उशिरा', 'Late')}${seg(10, 14, '#B93A2B', 'अर्धा दिवस', 'Half day')}${seg(14, 15, 'rgba(255,255,255,.22)', '', '')}</g>
${tick(5, '05:00', 'चेक-इन सुरू', '1 hour early', 'start', -4)}${tick(6.25, '06:15', '१५ मिनिटांपर्यंत', '15 min allowed', 'start', 4)}${tick(10, '10:00', 'अर्धी शिफ्ट', 'Half the shift')}${tick(14, '14:00', 'चेक-आउट', 'Check out', 'end', 0)}${tick(15, '15:00', 'आपोआप बंद', 'Auto close', 'end', 22)}
<g>${iconAt('sunrise', X(6) - 22, 42, 46, '#FFC873', 1.7)}<text x="${X(6) + 34}" y="62" class="mrt" font-size="19" fill="#fff">शिफ्ट सुरू</text><text x="${X(6) + 34}" y="82" font-size="15" fill="rgba(255,255,255,.75)">Shift starts 06:00</text><path d="M${X(6)} 94v100" stroke="#fff" stroke-width="3" stroke-dasharray="6 5"/></g>
<g>${iconAt('flag', X(14) - 22, 42, 46, '#FFC873', 1.7)}<text x="${X(14) - 34}" y="62" text-anchor="end" class="mrt" font-size="19" fill="#fff">शिफ्ट समाप्त</text><text x="${X(14) - 34}" y="82" text-anchor="end" font-size="15" fill="rgba(255,255,255,.75)">Shift ends 14:00</text><path d="M${X(14)} 94v100" stroke="#fff" stroke-width="3" stroke-dasharray="6 5"/></g></svg>`;
const spot = `<div class="pbody" style="background:#C8242B;color:#fff;align-items:center;text-align:center;gap:1em;padding-top:1.8em"><div class="sirn">${icon('siren', '5em', 1.7)}</div><b class="mr" style="font-size:1.7em">अचानक तपासणी</b><b class="num" style="font-size:3.6em;line-height:1">09:42</b><div class="pbtn mr" style="background:#fff;color:#C8242B;width:100%">आता उत्तर द्या</div></div>`;
const p3 = page(`${bhead('तुमचा दिवस, एका नजरेत', 'Your check-in time decides your mark. Example: 06:00 to 14:00 shift')}${bar}
<div class="spot"><div class="crop">${phone(spot, '47mm')}</div>
<div style="width:62mm"><h3 class="mr" style="font-size:8mm;line-height:1.25">अचानक तपासणी</h3><p style="font:500 5mm var(--disp);opacity:.8">A spot check can come any time in your shift</p></div>
<div class="sc">${ring(100, '10', '27mm', '#FFC873', 'rgba(255,255,255,.2)')}${bi('१० मिनिटे', '10 min to answer')}</div>
<div class="sc">${ring(100, '+10', '27mm', '#fff', 'rgba(255,255,255,.2)')}${bi('एकदाच जादा', '10 more, once')}</div>
<div class="sc"><div class="two">${icon('map-pin', '11mm')}${icon('scan-face', '11mm')}</div>${bi('स्थान + चेहरा', 'Location + face')}</div></div>`, 'dark');

const cell = (art, mr, en) => `<div class="cell"><div class="art">${art}</div>${bi(mr, en)}</div>`;
const aTask = `<div class="mini">${[['कचरा', 1], ['गटार', 1], ['झाड', 0]].map(([t, d]) => `<div class="lrow">${tile({ कचरा: 'trash', गटार: 'droplets', झाड: 'tree-pine' }[t], '6.500mm')}<b class="mr">${t}</b><span class="x" style="color:${d ? 'var(--ok)' : '#B7C0CE'}">${icon(d ? 'circle-check' : 'circle', '5.500mm', 2.200)}</span></div>`).join('')}</div>`;
const aMap = `<svg viewBox="60 60 420 250" preserveAspectRatio="xMidYMid slice" style="width:100%;height:100%">${lightCity({ hi: 5, hiFill: '#FBD3B8' })}<path d="M150 235C200 180 240 270 300 170" fill="none" stroke="#E05A10" stroke-width="7" stroke-dasharray="2 13" stroke-linecap="round"/>${pin(300, 172, 1.5, '#E05A10')}</svg>`;
const aChat = `<div class="mini"><div class="bub in"><span class="wave">${icon('mic', '5mm')}${[3, 6, 9, 5, 8, 4, 7, 3, 6].map((h) => `<i style="height:${h * 0.55}mm"></i>`).join('')}</span></div><div class="bub out">${icon('image', '6mm')}${icon('check-check', '4.500mm')}</div></div>`;
const aVoice = `<div class="langs">${['मराठी', 'हिंदी', 'English', 'ಕನ್ನಡ'].map((l) => `<span>${l}</span>`).join('')}<div>${tile('volume-2', '13mm')}</div></div>`.replace(/<span>(?=[^<]+<)/g, '<span class="lg">');
const aOff = `<div class="off">${tile('wifi-off', '13mm', 'ink')}<span class="dts">${[0, 1, 2].map(() => '<i></i>').join('')}</span>${tile('cloud-upload', '13mm', 'ok')}</div>`;
const aLeave = `<div class="cal">${Array.from({ length: 21 }, (_, i) => `<i class="${[9, 10].includes(i) ? 'l' : ''}">${i + 1}</i>`).join('')}</div>`;
const pr = (i, mr, en) => `<div class="pr">${tile(i, '13mm', 'soft')}${bi(mr, en)}</div>`;
const p4 = page(`<div class="p4"><div>${bhead('एका ॲपमध्ये सर्व काही', 'Everything else in one app')}<div class="cells">
${cell(aTask, 'कामे + फोटो', 'Tasks with photo')}${cell(aMap, 'नकाशा व आजचा मार्ग', 'Ward map and today’s route')}${cell(aChat, 'संदेश', 'Photos and voice notes')}
${cell(aVoice, '४ भाषांत आवाज', 'Speaks 4 languages')}${cell(aOff, 'नेटवर्क नाही? नंतर जाते', 'Task updates send themselves later')}${cell(aLeave, 'रजा अर्ज', 'Apply for leave')}</div>
<div class="appeal">${tile('message-circle-warning', '12mm', 'warn')}${bi('चेक-इन होत नाही? वरिष्ठांना कळवा', 'Check-in failed? Tell your supervisor')}<span class="x">${icon('arrow-right', '8mm', 2.200)}</span><b class="num" style="font-size:12mm;line-height:1">24</b>${bi('तासांत उत्तर', 'hours to answer')}</div></div>
<div class="priv"><div style="margin:0 0 4mm -2.5mm">${icon('shield-check', '20mm', 1.400)}</div><h3 class="mr" style="font-size:8mm;line-height:1.25">तुमची गोपनीयता</h3><p style="font:500 4.8mm var(--disp);opacity:.8;margin-bottom:3mm">Your privacy</p>
${pr('map-pin-off', 'चेक-आउटनंतर लोकेशन नाही', 'No tracking after check-out')}${pr('camera-off', 'सेल्फी साठवली जात नाही', 'Check-in selfie is never stored')}${pr('eye', 'नोंद सुरू असताना दिसते', 'The app shows when tracking is on')}${pr('undo-2', 'संमती कधीही मागे घ्या', 'Withdraw consent any time')}</div></div>`);

module.exports = { file: 'FieldOps_Brochure_01_Field_Worker', title: 'FieldOps SMKMC: field worker brochure', name: 'कर्मचारी · Field worker', accent: '#E05A10', deep: '#7A2C05', tint: '#FEF0E6', lang: 'mr', pages: [cover, p2, p3, p4],
  css: b.CSS + `
.mrt{font-family:var(--mr);font-weight:700}
.bigbtn{background:var(--accent);color:#fff;border-radius:1.4em;flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.6em;font-size:1.05em}.bigbtn b{font-size:1.5em}
.st3{display:flex;justify-content:space-around;background:#fff;padding:.8em .4em;border-bottom:.1em solid var(--line)}.st3 span{display:flex;flex-direction:column;align-items:center;font-size:.85em;color:#98A3B5}.st3 i{width:1.9em;height:1.9em;border-radius:50%;background:#E4E9F0;display:grid;place-items:center;font:700 1em var(--disp)}.st3 .n{color:var(--accent)}.st3 .n i{background:var(--accent);color:#fff}.st3 .d{color:var(--ok)}.st3 .d i{background:var(--ok);color:#fff}
.gps{flex:1;border-radius:1em;overflow:hidden;background:#EDF1F7}.gps svg{width:100%;height:100%}
.okc{width:8em;height:8em;border-radius:50%;background:var(--ok);color:#fff;display:grid;place-items:center;box-shadow:0 0 0 1em #DFF3E7;margin-bottom:1.2em}
.pflow{display:flex;justify-content:space-between;align-items:flex-start}.ar{color:var(--accent);margin-top:53mm}
.psl{display:flex;gap:2.5mm;margin-top:5mm;align-items:flex-start;width:60mm;margin-right:-4mm}.psl i{flex:none;width:9mm;height:9mm;border-radius:50%;background:var(--accent);color:#fff;font:700 5mm/9mm var(--disp);text-align:center}.psl .bi b{font-size:4.7mm}
.spot{display:flex;align-items:flex-start;gap:8mm;margin-top:13mm;background:rgba(255,255,255,.09);border-radius:6mm;height:58mm;padding:0 9mm;align-items:center}.crop{height:64mm;margin-top:-6mm;overflow:hidden;padding:0 1mm;align-self:flex-start}
.sirn{width:8em;height:8em;border-radius:50%;background:rgba(255,255,255,.18);display:grid;place-items:center}
.sc{text-align:center;flex:1}.sc>svg{margin:0 auto 2mm}.sc .two{height:27mm;margin-bottom:2mm;display:flex;gap:3mm;align-items:center;justify-content:center;color:#FFC873}
.p4{display:grid;grid-template-columns:1fr 78mm;gap:9mm}.cells{display:grid;grid-template-columns:repeat(3,1fr);gap:4.5mm}.cell{text-align:left}.art{height:42mm;border-radius:4mm;background:var(--tint);overflow:hidden;display:grid;place-items:center;margin-bottom:2mm}.cell .bi b{font-size:4.4mm}.cell .bi small{font-size:3.3mm}
.mini{width:82%;display:flex;flex-direction:column;gap:1.8mm}.mini .lrow{gap:2.5mm;font-size:4mm;background:#fff;border-radius:2mm;padding:1mm 2mm}
.bub{background:#fff;border-radius:3mm;padding:2.500mm 3mm;display:flex;align-items:center;gap:2mm;align-self:flex-start}.bub.out{background:var(--accent);color:#fff;align-self:flex-end}.wave{display:flex;align-items:center;gap:1mm;color:var(--accent)}.wave i{width:1mm;border-radius:1mm;background:var(--accent)}
.langs{position:relative;width:86%;display:grid;grid-template-columns:1fr 1fr;gap:9mm 15mm}.langs .lg{background:#fff;border-radius:2.5mm;padding:1.5mm 0;text-align:center;font-weight:600;font-size:4mm}.langs div{position:absolute;inset:0;display:grid;place-items:center}
.off{display:flex;align-items:center;gap:3mm}.off .dts{display:flex;gap:1.5mm}.off .dts i{width:2.200mm;height:2.200mm;border-radius:50%;background:var(--accent)}
.cal{display:grid;grid-template-columns:repeat(7,6mm);gap:1mm}.cal i{height:6mm;border-radius:1.500mm;background:#fff;font:500 3mm/6mm var(--disp);text-align:center}.cal .l{background:var(--accent);color:#fff}
.appeal{display:flex;align-items:center;gap:4mm;background:#FFF6E3;border-radius:4mm;padding:3.5mm 5mm;margin-top:5mm;color:var(--ink)}.appeal .x{margin-left:auto;color:var(--warn)}.appeal .bi b{font-size:4.4mm}
.priv{background:var(--deep);color:#fff;margin:-15mm -16mm -17mm 0;padding:17mm 10mm 12mm 9mm;min-height:210mm}.priv small{color:rgba(255,255,255,.75)}.pr{display:flex;gap:4mm;align-items:center;margin-top:12mm}.page:last-child footer i{color:#fff}.pr .tile{background:rgba(255,255,255,.15);color:#FFC873}.pr .bi b{font-size:4.6mm}` };
