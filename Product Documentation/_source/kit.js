// Shared design kit for the FieldOps brochures. Every helper returns an HTML/SVG string.
const fs = require('fs'), path = require('path');
const ICONS = JSON.parse(fs.readFileSync(path.join(__dirname, 'icons.json'), 'utf8'));
const LOGO = 'data:image/png;base64,' + fs.readFileSync(path.join(__dirname, 'logo.png')).toString('base64');
const CSS = fs.readFileSync(path.join(__dirname, 'kit.css'), 'utf8');

/** Lucide icon. size is any CSS length; colour follows currentColor. */
function icon(name, size = '1em', sw = 1.8, extra = '') {
  if (!ICONS[name]) throw new Error('Unknown icon: ' + name);
  return `<svg class="ic" viewBox="0 0 24 24" style="width:${size};height:${size};${extra}" fill="none" stroke="currentColor" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round">${ICONS[name]}</svg>`;
}
/** Icon inside another SVG at x,y with pixel size s. */
function iconAt(name, x, y, s = 24, color = '#fff', sw = 1.8) {
  if (!ICONS[name]) throw new Error('Unknown icon: ' + name);
  return `<svg x="${x}" y="${y}" width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="${color}" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round">${ICONS[name]}</svg>`;
}
/** Solid rounded tile with an icon. tone: '' accent | 'soft' | 'ink' | 'line' | 'ok' | 'warn' | 'bad' */
const tile = (name, size = '13mm', tone = '') => `<span class="tile ${tone}" style="--s:${size}">${icon(name, '54%')}</span>`;

/** Big phone. inner uses em units; 1em = w/20. */
const phone = (inner, w = '58mm', style = '') =>
  `<div class="phone" style="--w:${w};${style}"><div class="phone-s"><div class="sb"><b>SMKMC</b><i></i><span>${icon('signal')}${icon('battery-full')}</span></div>${inner}</div></div>`;
/** Browser/laptop. inner uses em units; 1em = w/60. Screen ratio 16:10. */
const laptop = (inner, w = '150mm', style = '') =>
  `<div class="laptop" style="--w:${w};${style}"><div class="lap-s">${inner}</div><div class="lap-b"></div></div>`;
/** Dashboard frame for laptop(): menu = [[icon,label],...], active index, body html. */
const dash = (menu, active, title, body, who = '') =>
  `<div class="dash"><aside><div class="dl"><img src="${LOGO}">FieldOps</div>${menu.map(([i, l], n) => `<p class="${n === active ? 'on' : ''}">${icon(i)}${l}</p>`).join('')}</aside><main><header><b>${title}</b><span>${who}</span></header><section>${body}</section></main></div>`;

/** Flat full-height person, viewBox 200x420. o: {vest,shirt,pants,skin,hair,female,cap,prop,strips}
 * prop: 'phone' | 'clipboard' | 'broom' | 'tablet' | 'laptop' | null. Returns <g>; wrap with personSvg for standalone. */
function person(o = {}) {
  const c = { vest: '#F26B1D', shirt: '#2C4A7C', pants: '#24324A', skin: '#B97A52', hair: '#1E1A1C', strips: true, prop: null, ...o };
  const sh = 'rgba(0,0,0,.14)';
  const vest = c.vest === 'none' ? '' : `<path d="M66 138 L84 128 L100 152 L116 128 L134 138 L138 256 L62 256Z" fill="${c.vest}"/>
    ${c.strips ? `<path d="M63 208h74v11H63zM63 232h74v11H63z" fill="#F4F1DC"/><path d="M74 133l9-4v79h-9zM117 129l9 4v75h-9z" fill="#F4F1DC"/>` : ''}<path d="M100 152v104" stroke="${sh}" stroke-width="2"/>`;
  const coat = c.vest === 'none' ? `<path d="M84 128l16 22 16-22" fill="#fff"/><path d="M96 146h8l4 40-8 10-8-10z" fill="${c.tie || 'transparent'}"/>` : '';
  const hairBack = c.female ? `<path d="M70 72c0-30 60-30 60 0 2 22 4 40-4 50H74c-8-10-6-28-4-50z" fill="${c.hair}"/>` : '';
  const hair = c.female ? `<path d="M73 84c-4-42 58-42 54 0-6-16-16-22-27-24-11 2-21 8-27 24z" fill="${c.hair}"/><circle cx="100" cy="70" r="2.6" fill="#C8102E"/>`
    : `<path d="M72 82c-6-46 62-46 56 0-3-12-7-18-12-20-10 4-22 4-32 0-5 2-9 8-12 20z" fill="${c.hair}"/>`;
  const cap = c.cap ? `<path d="M70 66c0-38 60-38 60 0z" fill="${c.cap}"/><path d="M68 64h66c10 0 14 4 14 8H70z" fill="${c.cap}"/><path d="M68 64h66c10 0 14 4 14 8H70z" fill="${sh}"/>` : '';
  const props = {
    phone: `<rect x="90" y="176" width="24" height="42" rx="4" fill="#111827"/><rect x="92.500" y="180" width="19" height="33" rx="2" fill="#7FD4C1"/>`,
    tablet: `<rect x="72" y="172" width="58" height="44" rx="5" fill="#111827"/><rect x="76" y="176" width="50" height="36" rx="2" fill="#BFE3F5"/><path d="M82 204l10-12 9 7 14-16" stroke="#1F3864" stroke-width="3" fill="none"/>`,
    clipboard: `<rect x="76" y="168" width="48" height="60" rx="4" fill="#8A5A33"/><rect x="80" y="175" width="40" height="49" fill="#fff"/><rect x="91" y="163" width="18" height="9" rx="3" fill="#9AA6B8"/><path d="M86 187h28M86 197h28M86 207h18" stroke="#9AA6B8" stroke-width="3"/>`,
    laptop: `<path d="M66 178h68v42H66z" fill="#9AA6B8"/><path d="M60 220h80v6H60z" fill="#6C7890"/><circle cx="100" cy="199" r="6" fill="#fff" opacity=".7"/>`,
  };
  const arms = c.prop && c.prop !== 'broom'
    ? `<path d="M70 146c-18 22-22 44-18 58 10 8 26 8 36 2" fill="none" stroke="${c.shirt}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/><path d="M130 146c18 22 22 44 18 58-10 8-26 8-36 2" fill="none" stroke="${c.shirt}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>${props[c.prop]}<circle cx="${c.prop === 'phone' ? 88 : 72}" cy="207" r="10" fill="${c.skin}"/><circle cx="${c.prop === 'phone' ? 115 : 128}" cy="207" r="10" fill="${c.skin}"/>`
    : `<path d="M70 146c-14 24-18 50-18 84" fill="none" stroke="${c.shirt}" stroke-width="20" stroke-linecap="round"/><circle cx="52" cy="244" r="10" fill="${c.skin}"/>${c.prop === 'broom' ? `<path d="M168 90V340" stroke="#B98A52" stroke-width="7" stroke-linecap="round"/><path d="M158 336h20l12 56h-44z" fill="#E0B458"/><path d="M157 342h22" stroke="#C8102E" stroke-width="5"/>` : ''}<path d="M130 146c14 14 24 30 32 46" fill="none" stroke="${c.shirt}" stroke-width="20" stroke-linecap="round"/><circle cx="168" cy="202" r="10" fill="${c.skin}"/>`;
  return `${hairBack}<path d="M66 250h68l-5 146h-24l-5-110-5 110H71z" fill="${c.pants}"/><path d="M66 396h32v12H60c0-8 2-12 6-12zM102 396h32c4 0 6 4 6 12h-38z" fill="#17202F"/>
  <rect x="88" y="108" width="24" height="30" fill="${c.skin}"/><path d="M88 116c6 8 18 8 24 0v8c-6 8-18 8-24 0z" fill="${sh}"/>
  <path d="M60 150c2-14 14-20 26-22 6 12 22 12 28 0 12 2 24 8 26 22l2 108H58z" fill="${c.shirt}"/>${coat}${vest}${arms}
  <ellipse cx="100" cy="88" rx="27" ry="31" fill="${c.skin}"/><circle cx="90" cy="88" r="2.600" fill="#1b1416"/><circle cx="110" cy="88" r="2.600" fill="#1b1416"/><path d="M90 102c5 6 15 6 20 0" fill="none" stroke="#5b2c1c" stroke-width="2.600" stroke-linecap="round"/><path d="M84 80c3-3 8-3 11-1M105 79c3-2 8-2 11 1" stroke="${c.hair}" stroke-width="2.400" fill="none" stroke-linecap="round"/>${hair}${cap}`;
}
const personSvg = (o, h = '90mm', style = '') => `<svg viewBox="30 30 165 385" style="height:${h};${style}">${person(o)}</svg>`;
/** Round head-and-shoulders avatar. */
const avatar = (o, size = '16mm', bg = 'var(--tint)') => `<svg class="av" viewBox="42 44 116 116" style="width:${size};height:${size};background:${bg}">${person({ ...o, prop: null })}</svg>`;

/** The consistent cast: use these so each role looks the same across brochures. */
const CAST = {
  worker: { vest: '#F26B1D', shirt: '#33507F', cap: '#F26B1D', skin: '#A96A45' },
  worker2: { vest: '#F26B1D', shirt: '#7A3B69', female: true, skin: '#B97A52' },
  inspector: { vest: '#0E8F83', shirt: '#E7ECF3', pants: '#24324A', cap: '#0E8F83', skin: '#B97A52' },
  wardInspector: { vest: 'none', shirt: '#2B62C4', pants: '#1B2740', female: true, skin: '#C58B63' },
  office: { vest: 'none', shirt: '#7446B8', pants: '#2A2340', skin: '#BC8058' },
  admin: { vest: 'none', shirt: '#1F3864', pants: '#141E33', tie: '#C8102E', skin: '#B97A52' },
  citizen: { vest: 'none', shirt: '#2E8B57', pants: '#39424F', female: true, skin: '#C58B63' },
};

/** Schematic city of wards (NOT real boundaries). viewBox 0 0 600 420. o: {hi: ward index or -1, fill, line, hiFill, pins:[[x,y,color]], route, river} Returns <g>. */
const WARDS = ['40,60 170,30 205,130 120,180 30,150', '170,30 330,20 345,120 205,130', '330,20 480,45 500,140 345,120', '480,45 570,90 560,210 500,140',
  '30,150 120,180 135,290 45,300', '120,180 205,130 345,120 330,245 230,290 135,290', '345,120 500,140 470,250 330,245', '500,140 560,210 545,330 455,345 470,250',
  '45,300 135,290 230,290 215,390 90,385', '230,290 330,245 470,250 455,345 350,400 215,390'];
const WARD_C = [[112, 108], [262, 78], [415, 84], [530, 135], [85, 232], [232, 205], [412, 190], [510, 265], [145, 340], [335, 325]];
function city(o = {}) {
  const c = { hi: 5, fill: 'rgba(255,255,255,.08)', line: 'rgba(255,255,255,.45)', hiFill: 'var(--accent)', pins: [], river: 'rgba(120,190,255,.35)', roads: 'rgba(255,255,255,.16)', ...o };
  return `${WARDS.map((p, i) => `<polygon points="${p}" fill="${i === c.hi ? c.hiFill : c.fill}" stroke="${c.line}" stroke-width="${i === c.hi ? 4 : 2}" stroke-linejoin="round"/>`).join('')}
  <path d="M10 250C110 200 150 330 260 270S420 300 590 160" fill="none" stroke="${c.river}" stroke-width="11" stroke-linecap="round"/>
  <path d="M60 80C200 140 300 60 540 120M100 370C180 200 320 330 520 300M300 24C280 160 310 240 280 390" fill="none" stroke="${c.roads}" stroke-width="3"/>
  ${c.route ? `<path d="${c.route}" fill="none" stroke="#fff" stroke-width="4" stroke-dasharray="2 9" stroke-linecap="round"/>` : ''}
  ${c.pins.map(([x, y, col]) => pin(x, y, 1, col)).join('')}`;
}
/** Location pin whose tip is at x,y. */
const pin = (x, y, s = 1, color = '#C8102E') => `<g transform="translate(${x} ${y}) scale(${s})"><ellipse cx="0" cy="1" rx="9" ry="3" fill="rgba(0,0,0,.25)"/><path d="M0 0C-5-12-15-19-15-31a15 15 0 1 1 30 0C15-19 5-12 0 0z" fill="${color}" stroke="#fff" stroke-width="2"/><circle cy="-31" r="5.500" fill="#fff"/></g>`;
/** Skyline strip, viewBox 0 0 1200 160, bottom aligned. */
const skyline = (fill = 'rgba(255,255,255,.1)') => `<path fill="${fill}" d="M0 160V96h40V70h50v40h30V50l28-18 28 18v60h34V84h60v30h26V40h12V18h8v22h12v74h40V92c0-26 60-26 60 0v22h30V64h54v50h28V88l30-22 30 22v26h36V46h44v68h30V96h56v18h24V58l20-26 20 26v56h40V80h60v34h30V100c0-30 70-30 70 0v14h30V70h50v44h40V90h60v70z"/>`;

/** Circular progress. pct 0..100 */
const ring = (pct, label, size = '30mm', color = 'var(--accent)', track = 'var(--tint)') => `<svg viewBox="0 0 100 100" style="width:${size};height:${size}"><circle cx="50" cy="50" r="42" fill="none" stroke="${track}" stroke-width="10"/><circle cx="50" cy="50" r="42" fill="none" stroke="${color}" stroke-width="10" stroke-linecap="round" stroke-dasharray="${pct * 2.639} 264" transform="rotate(-90 50 50)"/><text x="50" y="58" text-anchor="middle" class="num" font-size="24" fill="currentColor">${label}</text></svg>`;
/** Horizontal numbered flow: steps = [{icon,t,s}] t = title, s = optional tiny subtitle. */
const flow = (steps, cls = '') => `<div class="flow ${cls}">${steps.map((s, i) => `<div class="fs"><div class="fi">${icon(s.icon, '9mm', 1.700)}<em>${i + 1}</em></div><b>${s.t}</b>${s.s ? `<small>${s.s}</small>` : ''}</div>`).join(`<div class="fa">${icon('chevron-right', '6mm', 2.200)}</div>`)}</div>`;
/** Big figure + short caption. */
const stat = (n, l) => `<div class="stat"><b>${n}</b><span>${l}</span></div>`;
const feature = (ic, t, s = '', tone = 'soft') => `<div class="feat">${tile(ic, '12mm', tone)}<div><b>${t}</b>${s ? `<small>${s}</small>` : ''}</div></div>`;

/** Page. cls: 'dark' (accent-deep full bleed) | 'tint' | '' ; inner is free layout. Footer is automatic unless cls has 'cover'. */
const page = (inner, cls = '') => ({ inner, cls });
/** Page heading: small label optional, title large. */
const head = (title, sub = '') => `<div class="head"><h2>${title}</h2>${sub ? `<p>${sub}</p>` : ''}</div>`;
const brand = (light = true) => `<div class="brand ${light ? 'light' : ''}"><img src="${LOGO}"><div><b>FieldOps</b><span>SMKMC</span></div></div>`;

/** Full document. accent = main colour, deep = dark full-bleed colour, tint = pale background. */
function doc({ title, name, accent, deep, tint, lang = 'en', css = '', pages }) {
  const body = pages.map((p, i) => `<section class="page ${p.cls}">${p.inner}${p.cls.includes('cover') ? '' : `<footer><img src="${LOGO}"><b>FieldOps</b><span>${name}</span><i>${i + 1}</i></footer>`}</section>`).join('\n');
  return `<!DOCTYPE html><html lang="${lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${title}</title><style>:root{--accent:${accent};--deep:${deep};--tint:${tint}}\n${CSS}\n${css}</style></head><body>${body}</body></html>`;
}
module.exports = { icon, iconAt, tile, phone, laptop, dash, person, personSvg, avatar, CAST, city, WARDS, WARD_C, pin, skyline, ring, flow, stat, feature, page, head, brand, doc, LOGO, ICONS };
