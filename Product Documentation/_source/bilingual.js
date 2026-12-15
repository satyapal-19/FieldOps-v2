// Helpers shared by the Marathi + English brochures (field worker, inspector).
const k = require('./kit');
const bi = (mr, en, cls = '') => `<div class="bi ${cls}"><b class="mr">${mr}</b><small>${en}</small></div>`;
const bhead = (mr, en) => `<div class="head bh"><h2 class="mr">${mr}</h2><p>${en}</p></div>`;
const tabs = (n) => `<div class="ptabs">${['house', 'map', 'list-checks', 'message-circle', 'ellipsis'].map((i, x) => `<span class="${x === n ? 'on' : ''}">${k.icon(i)}</span>`).join('')}</div>`;
/** Decorative QR-like pattern (does not encode anything). */
function qr(size, color = '#16213A') {
  let s = 7, o = '';
  const eye = (x, y) => `<path d="M${x} ${y}h7v7h-7z" fill="${color}"/><path d="M${x + 1} ${y + 1}h5v5h-5z" fill="#fff"/><path d="M${x + 2} ${y + 2}h3v3h-3z" fill="${color}"/>`;
  for (let y = 0; y < 25; y++) for (let x = 0; x < 25; x++) {
    s = (s * 1103515245 + 12345) % 2147483648;
    if ((x < 8 && y < 8) || (x > 16 && y < 8) || (x < 8 && y > 16)) continue;
    if (s / 2147483648 > 0.52) o += `M${x} ${y}h1.02v1.02h-1.02z`;
  }
  return `<svg viewBox="-1 -1 27 27" style="width:${size};height:${size};background:#fff"><path d="${o}" fill="${color}"/>${eye(0, 0)}${eye(18, 0)}${eye(0, 18)}</svg>`;
}
const lightCity = (o) => k.city({ fill: '#DFE7F1', line: '#fff', river: '#A9D3F2', roads: '#fff', ...o });
/** Face inside the scan oval, for camera screens. */
const faceCam = (who, note, mood = '', h = '15em') => `<div class="cam" style="height:${h}"><svg viewBox="40 34 120 130">${k.person({ ...who, cap: null })}${mood}<ellipse cx="100" cy="90" rx="44" ry="52" fill="none" stroke="#5BE39A" stroke-width="3" stroke-dasharray="10 5"/></svg><span>${note}</span></div>`;
const CSS = `
.bi b{font-weight:700;display:block;font-size:4.9mm;line-height:1.3}.bi small{margin-top:.4mm;font-size:3.6mm}
.bh{margin-bottom:6mm}.bh h2{font-size:11mm}.bh p{margin-top:.5mm;font:500 5.4mm var(--disp)}
h1.mr{font-size:19mm;line-height:1.2}
.phone .mr{line-height:1.3}
.cam{background:#26324B;border-radius:1em;position:relative;overflow:hidden}.cam svg{width:100%;height:100%}.cam span{position:absolute;left:8%;right:8%;bottom:.7em;background:rgba(0,0,0,.62);color:#fff;border-radius:2em;text-align:center;padding:.3em;font:700 1.15em var(--mr)}
.lrow{display:flex;align-items:center;gap:.7em}.lrow .x{margin-left:auto}
.tag{font:700 .78em var(--mr);padding:.25em .7em;border-radius:2em;background:#DFF3E7;color:var(--ok);white-space:nowrap}.tag.w{background:#FDEFD3;color:#8A5200}.tag.b{background:#FBE1E2;color:var(--bad)}.tag.g{background:#E8ECF2;color:#536078}
`;
module.exports = { bi, bhead, tabs, qr, lightCity, faceCam, CSS };
