// Marathi versions of the English-only brochure pages used in the guides: img/mr-<n>.pdf
const fs = require('fs'), path = require('path'), os = require('os'), { execFileSync } = require('child_process'), { pathToFileURL } = require('url');
const { doc } = require('../kit');
const T = Object.fromEntries(`Every worker.|प्रत्येक कर्मचारी.
Every ward.|प्रत्येक प्रभाग.
Verified.|खात्रीशीर.
Field presence for Sangli Miraj Kupwad Municipal Corporation|सांगली मिरज कुपवाड शहर महानगरपालिकेची क्षेत्रीय उपस्थिती प्रणाली
Three proofs in one check-in|एका चेक-इनमध्ये तीन पुरावे
Right person|योग्य व्यक्ती
Right place|योग्य ठिकाण
Right time|योग्य वेळ
Live face check: blink, smile, match|थेट चेहरा तपासणी: मिचकावा, हसा
GPS inside the assigned ward|GPS नेमलेल्या प्रभागात
Server clock, not the phone's|सर्व्हरची वेळ, फोनची नाही
Your whole ward.|तुमचा संपूर्ण प्रभाग.
Your whole|तुमचा संपूर्ण
ward.|प्रभाग.
One screen.|एका स्क्रीनवर.
For ward inspectors|प्रभाग निरीक्षकांसाठी
See your ward as it happens|तुमचा प्रभाग, आत्ता जसा आहे तसा
Live map|थेट नकाशा
Dashboard|डॅशबोर्ड
Planning|नियोजन
Spot checks|अचानक तपासण्या
Attendance|हजेरी
Reports|अहवाल
Alerts|सूचना
Leave & corrections|रजा व दुरुस्ती
Complaints|तक्रारी
Tasks|कामे
Chat|संवाद
Hierarchy|पदक्रम
Calendar|दिनदर्शिका
Staff|कर्मचारी
Wards and offices|प्रभाग व कार्यालये
Ward 12|प्रभाग १२
Silent 30+ min: 1|३०+ मि. संपर्क नाही: १
No update 15+ min: 1|१५+ मि. नोंद नाही: १
Active: 10|सक्रिय: १०
On duty|कामावर
M. Jadhav|एम. जाधव
L. Mane|एल. माने
V. Sawant|व्ही. सावंत
S. Pawar|एस. पवार
R. Shinde|आर. शिंदे
K. More|के. मोरे
seen 09:08|नोंद ०९:०८
seen 09:24|नोंद ०९:२४
seen 09:41|नोंद ०९:४१
30+ min|३०+ मि.
15+ min|१५+ मि.
Active|सक्रिय
No update 15+ min|१५+ मि. नोंद नाही
Silent 30+ min|३०+ मि. संपर्क नाही
30|३०
seconds|सेकंद
The map refreshes itself|नकाशा आपोआप अद्ययावत होतो
Replay a route|मार्ग पुन्हा पाहा
Any shift, last 90 days|मागील ९० दिवसांतील शिफ्ट
Alerts find you|सूचना तुमच्यापर्यंत
Late, absent, out of ward, silent phone|उशिरा, अनुपस्थित, प्रभागाबाहेर, गप्प फोन
Order a spot check|तपासणी मागवा
Face and location in 10 minutes|१० मिनिटांत चेहरा व ठिकाण
One city.|एक शहर.
One clear|एक स्पष्ट
picture.|चित्र.
For administrators|प्रशासकांसाठी
The whole corporation, this morning|संपूर्ण महानगरपालिका, आज सकाळी
Today|आज
All wards|सर्व प्रभाग
Present|उपस्थित
Late|उशिरा
Half day|अर्धा दिवस
Absent|अनुपस्थित
Attendance corrections to answer|उत्तर द्यायच्या हजेरी दुरुस्ती विनंत्या
Past their time limit|मुदत संपलेल्या विनंत्या
Latest alerts|नवीन खुल्या सूचना
Spot check missed, Ward 7|तपासणी चुकली, प्रभाग ७
Phone silent for 30 minutes, Ward 3|फोन ३० मिनिटे गप्प, प्रभाग ३
Outside the ward, Ward 9|प्रभागाबाहेर, प्रभाग ९
Third late mark this month, Ward 1|या महिन्यात तिसऱ्यांदा उशिरा, प्रभाग १
Late check-in, Ward 5|उशिरा चेक-इन, प्रभाग ५
field staff, by design|क्षेत्रीय कर्मचाऱ्यांसाठी रचना
Every ward|प्रत्येक प्रभाग
Live on one map|एकाच नकाशावर थेट
Every night|रोज रात्री
Reports prepared|अहवाल तयार
Every exception|प्रत्येक अडचण
One alert list|एकाच सूचना यादीत`.split('\n').map((l) => l.split('|')));
const browser = ['C:/Program Files/Google/Chrome/Application/chrome.exe', 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', '/usr/bin/google-chrome'].find((p) => fs.existsSync(p));
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'fo-mr-')); fs.mkdirSync(path.join(__dirname, 'img'), { recursive: true });
for (const [n, f] of [['00', '00-master'], ['03', '03-ward-inspector'], ['05', '05-administrator']]) {
  const b = require('../brochures/' + f), missed = new Set();
  const pages = b.pages.slice(0, 2).map((p) => ({ ...p, inner: p.inner.replace(/>([^<>]+)</g, (m, s) => { const t = s.trim(); if (!t) return m; if (T[t]) return '>' + T[t] + '<'; if (/[a-z]{2}/i.test(t)) missed.add(t); return m; }) }));
  const css = (b.css || '') + '\nbody{--disp:Bahnschrift,"Nirmala UI",sans-serif}h1{font-size:17mm;line-height:1.24;letter-spacing:0}h2,h3{line-height:1.25;letter-spacing:0}.dash aside p{font-size:.86em}';
  const html = path.join(tmp, n + '.html'); fs.writeFileSync(html, doc({ ...b, css, pages, lang: 'mr' }));
  execFileSync(browser, ['--headless=new', '--disable-gpu', '--no-first-run', '--user-data-dir=' + path.join(tmp, 'p'), '--no-pdf-header-footer', '--print-to-pdf=' + path.join(__dirname, 'img', `mr-${n}.pdf`), pathToFileURL(html).href], { stdio: 'ignore' });
  console.log(n, 'left in English:', [...missed].join(' | '));
}
