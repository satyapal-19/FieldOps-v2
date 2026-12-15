// node build.js [filter]  -> writes ../web/*.html and ../*.pdf (Chrome or Edge, headless)
const fs = require('fs'), path = require('path'), os = require('os'), { execFileSync } = require('child_process'), { pathToFileURL } = require('url');
const { doc } = require('./kit');
const root = path.join(__dirname, '..'), web = path.join(root, 'web');
fs.mkdirSync(web, { recursive: true });
const browser = ['C:/Program Files/Google/Chrome/Application/chrome.exe', 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', '/usr/bin/google-chrome', '/usr/bin/chromium'].find((p) => fs.existsSync(p));
if (!browser) throw new Error('Chrome or Edge is needed to write the PDFs');
for (const f of fs.readdirSync(path.join(__dirname, 'brochures')).filter((f) => f.endsWith('.js') && f.includes(process.argv[2] || '')).sort()) {
  const b = require('./brochures/' + f), html = path.join(web, b.file + '.html'), pdf = path.join(root, b.file + '.pdf');
  fs.writeFileSync(html, doc(b));
  const prof = fs.mkdtempSync(path.join(os.tmpdir(), 'fo-broch-'));
  execFileSync(browser, ['--headless=new', '--disable-gpu', '--no-first-run', '--user-data-dir=' + prof, '--no-pdf-header-footer', '--print-to-pdf=' + pdf, pathToFileURL(html).href], { stdio: 'ignore' });
  try { fs.rmSync(prof, { recursive: true, force: true }); } catch {}
  console.log(b.file, b.pages.length + ' pages');
}
