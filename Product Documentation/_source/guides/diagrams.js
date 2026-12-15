// Draws the two "how it works" pictures in English and Marathi into img/, with the brochure kit.
const fs = require('fs'), path = require('path'), os = require('os'), { execFileSync } = require('child_process'), { pathToFileURL } = require('url');
const k = require('../kit');
const D = {
  app: [
    ['satellite', '#E05A10', ['GPS', 'GPS'], ['Where are you?', 'तुम्ही कुठे आहात?'], ['“GPS is not accurate enough”', '“GPS पुरेसे अचूक नाही”']],
    ['scan-face', '#0E8F83', ['Camera', 'कॅमेरा'], ['Blink and smile', 'मिचकावा आणि हसा'], ['“Face could not be captured”', '“चेहरा टिपता आला नाही”']],
    ['wifi', '#2B62C4', ['Internet', 'इंटरनेट'], ['Sends it', 'माहिती पाठवते'], ['“No connection to the server”', '“सर्व्हरशी संपर्क नाही”']],
    ['server', '#1F3864', ['Server', 'सर्व्हर'], ['Checks and decides', 'तपासतो व ठरवतो'], ['“You are outside your ward”', '“तुम्ही प्रभागाबाहेर आहात”']],
    ['circle-check', '#1E8E4E', ['Result', 'निकाल'], ['Check-in recorded', 'चेक-इन नोंदवले'], ['Not shown? Not checked in.', 'दिसले नाही? चेक-इन नाही.']],
  ],
  web: [
    ['monitor', '#2B62C4', ['Browser', 'ब्राउझर'], ['Shows the page', 'पान दाखवतो'], ['Blank page', 'कोरे पान']],
    ['key-round', '#7446B8', ['Sign-in', 'साइन इन'], ['Who are you?', 'तुम्ही कोण?'], ['“Please sign in again”', '“पुन्हा साइन इन करा”']],
    ['wifi', '#0E8F83', ['Internet', 'इंटरनेट'], ['Carries the request', 'विनंती नेते'], ['Page does not load', 'पान लोड होत नाही']],
    ['server', '#1F3864', ['Server', 'सर्व्हर'], ['Checks and saves', 'तपासतो व जतन करतो'], ['“You are not allowed”', '“तुम्हाला परवानगी नाही”']],
    ['layout-dashboard', '#1E8E4E', ['Page data', 'माहिती'], ['New figures appear', 'नवी माहिती दिसते'], ['Red box with request ID', 'लाल चौकट, विनंती आयडी']],
  ],
};
const browser = ['C:/Program Files/Google/Chrome/Application/chrome.exe', 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', '/usr/bin/google-chrome'].find((p) => fs.existsSync(p));
const out = path.join(__dirname, 'img'); fs.mkdirSync(out, { recursive: true });
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'fo-guide-'));
for (const [name, steps] of Object.entries(D)) for (const L of [0, 1]) {
  const html = `<!DOCTYPE html><meta charset="utf-8"><style>*{box-sizing:border-box;margin:0}body{width:1160px;height:272px;background:#fff;font:19px/1.3 "${L ? 'Nirmala UI' : 'Segoe UI'}";color:#16213A;display:flex;align-items:flex-start;justify-content:space-between;padding:8px 4px}
  .s{width:196px;text-align:center}.c{width:104px;height:104px;border-radius:50%;margin:0 auto 12px;display:grid;place-items:center;color:#fff}b{font:700 25px/1.25 ${L ? '"Nirmala UI"' : 'Bahnschrift'};display:block}.d{color:#5C6880;margin:2px 0 14px}
  .e{background:#FBE9EA;color:#A51D25;border-radius:12px;padding:11px 8px;font-size:17px;line-height:1.3;min-height:68px;display:grid;place-items:center}.s:last-child .e{${name === 'app' ? 'background:#FFF1D6;color:#8A5200' : ''}}.a{color:#9AA6B8;padding-top:34px}</style>
  ${steps.map(([i, c, t, d, e]) => `<div class="s"><div class="c" style="background:${c}">${k.icon(i, '54px', 1.8)}</div><b>${t[L]}</b><div class="d">${d[L]}</div><div class="e">${e[L]}</div></div>`).join(`<div class="a">${k.icon('arrow-right', '34px', 2.2)}</div>`)}`;
  const f = path.join(tmp, `${name}-${L}.html`); fs.writeFileSync(f, html);
  execFileSync(browser, ['--headless=new', '--disable-gpu', '--no-first-run', '--hide-scrollbars', '--force-device-scale-factor=2', '--window-size=1160,272', '--user-data-dir=' + path.join(tmp, 'p'), '--screenshot=' + path.join(out, `${name}-${['en', 'mr'][L]}.png`), pathToFileURL(f).href], { stdio: 'ignore' });
}
